import React, { useEffect, useMemo, useRef, useState } from 'react'
import * as XLSX from 'xlsx'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { useAuth } from '../contexts/AuthContext'
import { WmsButton } from './WmsButton'
import { WmsInput } from './WmsInput'
import { APP_ICONS } from './appIcons'
import { appConfig } from './appConfig'
import { sortByOrder, useControlSetting } from '../hooks/useControlSetting'
import {
  faBars,
  faChevronLeft,
  faChevronRight,
  faFileExcel,
  faGripLines,
  faMinus,
  faPlus,
  faSearch,
  faSort,
  faSortDown,
  faSortUp,
} from '@fortawesome/free-solid-svg-icons'

export interface Column<T> {
  key: string
  header: string
  render?: (row: T) => React.ReactNode
  exportValue?: (row: T) => string | number | boolean
  className?: string
  sortable?: boolean
  sortKey?: string
  footer?: (rows: T[]) => React.ReactNode
}

export function formatQty(val: unknown): string {
  const n = Number(val ?? 0)
  return Number.isNaN(n) ? '0.000' : n.toFixed(3)
}

export function sumQty<T extends Record<string, unknown>>(rows: T[], key: string): string {
  const total = rows.reduce((acc, r) => acc + (Number(r[key]) || 0), 0)
  return total.toFixed(3)
}

const MAX_CELL_CHARS = 100

function getSmartColWidth<T extends Record<string, unknown>>(col: Column<T>): string {
  const custom = col.className || ''
  if (/\b(min-w-|w-)/.test(custom)) return ''
  const h = String(col.header || col.key || '').toLowerCase()
  if (/item\s*name|description/.test(h)) return 'min-w-[240px]'
  if (/branch|party|account|company|customer|supplier/.test(h)) return 'min-w-[200px]'
  if (/remark|note|address/.test(h)) return 'min-w-[160px]'
  if (/pallet|location|division|godown/.test(h)) return 'min-w-[125px]'
  return 'whitespace-nowrap'
}

function renderCellContent<T extends Record<string, unknown>>(
  col: Column<T>,
  row: T
): { content: React.ReactNode; title?: string } {
  const raw = col.render ? col.render(row) : String(row[col.key] ?? '')
  if (typeof raw === 'string' && raw.length > MAX_CELL_CHARS) {
    return { content: `${raw.slice(0, MAX_CELL_CHARS)}...`, title: raw }
  }
  return { content: raw, title: undefined }
}

export function DataTable<T extends Record<string, unknown>>({
  controller,
  title,
  subtitle,
  rows,
  columns,
  loading,
  onAdd,
  addLabel = 'Create New',
  exportFileName = 'wms-export',
  actions,
  onRowClick,
  pageSize: initialPageSize = 10,
  serverSide = false,
  totalRecords,
  pageNumber,
  onPageChange,
  onPageSizeChange,
  onSearchChange,
  sortColumn,
  sortDirection,
  onSortChange,
  filterBar,
  compactErp = false,
}: {
  /** Optional MenuMaster.Controller name to resolve dynamic page title from menus */
  controller?: string
  title: string
  subtitle?: string
  rows: T[]
  columns: Column<T>[]
  loading?: boolean
  onAdd?: () => void
  addLabel?: string
  exportFileName?: string
  actions?: (row: T) => React.ReactNode
  /** Optional click handler on table rows and grid cards (e.g. open record in View Mode). Action buttons stop propagation automatically. */
  onRowClick?: (row: T) => void
  pageSize?: number
  serverSide?: boolean
  totalRecords?: number
  pageNumber?: number
  onPageChange?: (page: number) => void
  onPageSizeChange?: (size: number) => void
  onSearchChange?: (searchText: string) => void
  sortColumn?: string
  sortDirection?: 'ASC' | 'DESC'
  onSortChange?: (column: string, direction: 'ASC' | 'DESC') => void
  filterBar?: React.ReactNode
  compactErp?: boolean
}) {
  const { menus } = useAuth()
  const { listConfig } = useControlSetting(controller)
  const effectiveAddLabel = listConfig.addLabel ?? addLabel
  const effectiveSearchPlaceholder = listConfig.searchPlaceholder ?? 'Search records...'
  const showExport = listConfig.showExport !== false
  const effectiveExportLabel = listConfig.exportLabel ?? 'Export'
  const effectiveColumns = useMemo(() => {
    const colOverrides = listConfig.columns
    if (!colOverrides) return columns
    const mapped = columns
      .filter((col) => colOverrides[col.key]?.visible !== false)
      .map((col) => {
        const ov = colOverrides[col.key]
        if (!ov) return col
        return {
          ...col,
          header: ov.label !== undefined ? ov.label : col.header,
          sortable: ov.sortable !== undefined ? ov.sortable : col.sortable,
        }
      })
    return sortByOrder(mapped, (col) => colOverrides[col.key]?.order)
  }, [columns, listConfig.columns])

  const displayTitle = useMemo(() => {
    if (!controller) return title
    const key = controller.trim().toLowerCase()
    const menuEntry = menus.find((m) => (m.controller || '').trim().toLowerCase() === key)
    return menuEntry?.menuText || title
  }, [controller, menus, title])

  const [searchInput, setSearchInput] = useState('')
  const [debouncedSearch, setDebouncedSearch] = useState('')
  const [localPage, setLocalPage] = useState(1)
  const [localPageSize, setLocalPageSize] = useState(initialPageSize)
  const [localSortCol, setLocalSortCol] = useState<string>('')
  const [localSortDir, setLocalSortDir] = useState<'ASC' | 'DESC'>('ASC')
  const [viewMode, setViewMode] = useState<'list' | 'grid'>('list')
  const [density, setDensity] = useState<'comfortable' | 'compact'>('comfortable')
  const isCompact = density === 'compact'
  const [filterCollapsed, setFilterCollapsed] = useState(false)

  const activeSortCol = serverSide ? (sortColumn ?? '') : localSortCol
  const activeSortDir = serverSide ? (sortDirection ?? 'DESC') : localSortDir

  const handleSort = (col: Column<T>) => {
    if (!col.sortable) return
    const key = col.sortKey || col.key
    const nextDir: 'ASC' | 'DESC' =
      activeSortCol === key ? (activeSortDir === 'ASC' ? 'DESC' : 'ASC') : 'ASC'
    if (serverSide && onSortChange) {
      onSortChange(key, nextDir)
    } else {
      setLocalSortCol(key)
      setLocalSortDir(nextDir)
      setLocalPage(1)
    }
  }

  const onSearchChangeRef = useRef(onSearchChange)
  onSearchChangeRef.current = onSearchChange

  const lastEmittedSearchRef = useRef(searchInput)

  // Debounce search input; skip emitting unchanged search so StrictMode/mount doesn't fire duplicate API calls
  useEffect(() => {
    if (lastEmittedSearchRef.current === searchInput) return
    const timer = window.setTimeout(() => {
      lastEmittedSearchRef.current = searchInput
      setDebouncedSearch(searchInput)
      if (serverSide && onSearchChangeRef.current) {
        onSearchChangeRef.current(searchInput)
      }
    }, appConfig.debounceTime)
    return () => window.clearTimeout(timer)
  }, [searchInput, serverSide])

  const effectivePageSize = serverSide ? initialPageSize : localPageSize

  const filtered = useMemo(() => {
    if (serverSide) return rows
    const q = debouncedSearch.trim().toLowerCase()
    const base = !q
      ? rows
      : rows.filter((row) =>
        columns.some((col) => {
          if (listConfig.columns?.[col.key]?.searchable === false) return false
          const val = col.exportValue ? col.exportValue(row) : row[col.key]
          return String(val ?? '').toLowerCase().includes(q)
        })
      )
    if (!localSortCol) return base
    return [...base].sort((a, b) => {
      const av = a[localSortCol]
      const bv = b[localSortCol]
      if (av === bv) return 0
      if (av == null) return 1
      if (bv == null) return -1
      const isNum = (v: unknown) =>
        (typeof v === 'number' && !Number.isNaN(v)) ||
        (typeof v === 'string' && v.trim() !== '' && !Number.isNaN(Number(v)))
      const toSortableDate = (v: unknown) => {
        const m = /^(\d{2})[-/](\d{2})[-/](\d{4})$/.exec(String(v ?? '').trim())
        return m ? `${m[3]}${m[2]}${m[1]}` : null
      }
      const ad = toSortableDate(av)
      const bd = toSortableDate(bv)
      const cmp =
        ad !== null && bd !== null
          ? ad.localeCompare(bd)
          : isNum(av) && isNum(bv)
            ? Number(av) - Number(bv)
            : String(av).localeCompare(String(bv), undefined, { numeric: true, sensitivity: 'base' })
      return localSortDir === 'ASC' ? cmp : -cmp
    })
  }, [rows, debouncedSearch, columns, listConfig.columns, serverSide, localSortCol, localSortDir])

  const effectiveTotal = serverSide ? (totalRecords ?? rows.length) : filtered.length
  const totalPages = Math.max(1, Math.ceil(effectiveTotal / effectivePageSize))
  const currentPage = Math.min(serverSide ? (pageNumber ?? 1) : localPage, totalPages)

  const displayRows = useMemo(() => {
    if (serverSide) return rows
    return filtered.slice((currentPage - 1) * effectivePageSize, currentPage * effectivePageSize)
  }, [serverSide, rows, filtered, currentPage, effectivePageSize])

  const setPage = (next: number) => {
    const clamped = Math.max(1, Math.min(next, totalPages))
    if (serverSide && onPageChange) {
      onPageChange(clamped)
    } else {
      setLocalPage(clamped)
    }
  }

  const handlePageSizeSelect = (nextSize: number) => {
    if (serverSide && onPageSizeChange) {
      onPageSizeChange(nextSize)
    } else {
      setLocalPageSize(nextSize)
      setLocalPage(1)
    }
  }

  const switchViewMode = (nextMode: 'list' | 'grid') => {
    setViewMode(nextMode)
    if (nextMode === 'grid' && effectivePageSize === 10) {
      handlePageSizeSelect(12)
    } else if (nextMode === 'list' && effectivePageSize === 12) {
      handlePageSizeSelect(10)
    }
  }

  const handleExport = () => {
    const source = serverSide ? rows : filtered
    const sheetRows = source.map((row) => {
      const obj: Record<string, unknown> = {}
      effectiveColumns.forEach((col) => {
        obj[col.header] = col.exportValue ? col.exportValue(row) : row[col.key]
      })
      return obj
    })
    const ws = XLSX.utils.json_to_sheet(sheetRows)
    const wb = XLSX.utils.book_new()
    XLSX.utils.book_append_sheet(wb, ws, 'Data')
    XLSX.writeFile(wb, `${exportFileName}.xlsx`)
  }

  const pageItems = useMemo(() => {
    const items: (number | 'ellipsis-start' | 'ellipsis-end')[] = []
    if (totalPages <= 7) {
      for (let i = 1; i <= totalPages; i++) items.push(i)
      return items
    }
    items.push(1)
    const start = Math.max(2, currentPage - 1)
    const end = Math.min(totalPages - 1, currentPage + 1)

    if (start > 2) items.push('ellipsis-start')
    for (let i = start; i <= end; i++) items.push(i)
    if (end < totalPages - 1) items.push('ellipsis-end')

    items.push(totalPages)
    return items
  }, [currentPage, totalPages])

  const startIndex = effectiveTotal === 0 ? 0 : (currentPage - 1) * effectivePageSize + 1
  const endIndex = Math.min(currentPage * effectivePageSize, effectiveTotal)

  const renderCards = (gridClasses: string) => (
    <div className={`${gridClasses} p-1.5`}>
      {loading &&
        Array.from({ length: Math.min(effectivePageSize || 12, 24) }).map((_, idx) => {
          const secondaryCols = effectiveColumns.slice(1)
          const hasOddSecondary = secondaryCols.length % 2 === 1
          return (
            <div
              key={`sk-card-${idx}`}
              className="flex animate-pulse flex-col justify-between rounded-2xl border border-slate-200/90 bg-white p-3.5 shadow-[0_1px_3px_rgba(15,23,42,0.05)] dark:border-slate-800 dark:bg-slate-900"
            >
              <div className="flex h-full flex-col gap-3">
                <div className="flex items-start justify-between gap-2.5 border-b border-slate-100 pb-2.5 dark:border-slate-800/80">
                  <div className="min-w-0 space-y-1.5">
                    <div className="h-2.5 w-16 rounded bg-slate-200/80 dark:bg-slate-700" />
                    <div className="h-4 w-28 rounded bg-slate-200/80 dark:bg-slate-700" />
                  </div>
                  {actions && (
                    <div className="flex shrink-0 gap-1.5 pt-0.5">
                      <div className="h-[26px] w-[26px] rounded-md bg-slate-200/80 dark:bg-slate-700" />
                      <div className="h-[26px] w-[26px] rounded-md bg-slate-200/80 dark:bg-slate-700" />
                    </div>
                  )}
                </div>
                {secondaryCols.length > 0 && (
                  <div className="grid grid-cols-2 gap-x-4 gap-y-2.5">
                    {secondaryCols.map((col, sIdx) => {
                      const isLastOdd = hasOddSecondary && sIdx === secondaryCols.length - 1
                      return (
                        <div
                          key={col.key}
                          className={`min-w-0 ${isLastOdd ? 'col-span-2 flex items-center justify-between gap-2 rounded-lg bg-slate-50/90 px-2.5 py-1.5 dark:bg-slate-800/50' : 'space-y-1.5'}`}
                        >
                          <div className="h-2.5 w-14 rounded bg-slate-200/70 dark:bg-slate-800" />
                          <div className="h-3.5 w-20 rounded bg-slate-200/80 dark:bg-slate-700" />
                        </div>
                      )
                    })}
                  </div>
                )}
              </div>
            </div>
          )
        })}
      {!loading && displayRows.length === 0 && (
        <div className="col-span-full flex flex-col items-center justify-center rounded-lg border border-dashed border-slate-300 bg-white py-12 text-center dark:border-slate-700 dark:bg-slate-900">
          <p className="text-sm font-semibold text-slate-700 dark:text-slate-200">No data found</p>
          <p className="mt-1 text-xs text-slate-400 dark:text-slate-500">No records available to display.</p>
          {searchInput.trim() && (
            <button
              type="button"
              onClick={() => {
                setSearchInput('')
                if (!serverSide) setLocalPage(1)
              }}
              className="mt-3 rounded-md border border-slate-200 bg-slate-50 px-3 py-1.5 text-xs font-medium text-slate-700 transition hover:border-brand-300 hover:bg-brand-50 hover:text-brand-700 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-200 dark:hover:border-brand-500/60 dark:hover:bg-slate-700"
            >
              Clear Search
            </button>
          )}
        </div>
      )}
      {!loading &&
        displayRows.map((row, idx) => {
          const primaryCol = effectiveColumns[0]
          const secondaryCols = effectiveColumns.slice(1)
          const hasOddSecondary = secondaryCols.length % 2 === 1
          return (
            <div
              key={idx}
              onClick={onRowClick ? () => onRowClick(row) : undefined}
              className={`group relative flex flex-col justify-between overflow-hidden rounded-2xl border border-slate-200/90 bg-gradient-to-br from-white via-white to-slate-50/70 p-3.5 shadow-[0_1px_3px_rgba(15,23,42,0.05)] transition-all duration-200 ease-out hover:-translate-y-1 hover:border-brand-300 hover:shadow-[0_14px_28px_-12px_rgba(14,76,161,0.24)] hover:ring-2 hover:ring-brand-400/25 active:scale-[0.99] dark:border-slate-800 dark:from-slate-900 dark:via-slate-900 dark:to-slate-950/60 dark:hover:border-brand-500/60 dark:hover:shadow-[0_14px_28px_-12px_rgba(59,130,246,0.28)] dark:hover:ring-brand-500/30 ${onRowClick ? 'cursor-pointer' : ''}`}
            >
              {/* Animated top accent stripe on hover */}
              <span
                aria-hidden="true"
                className="pointer-events-none absolute inset-x-0 top-0 h-[3px] origin-left scale-x-0 bg-gradient-to-r from-[#b71b1f] via-brand-500 to-rose-400 transition-transform duration-300 ease-out group-hover:scale-x-100"
              />

              {/* Subtle sheen sweep on hover */}
              <span
                aria-hidden="true"
                className="pointer-events-none absolute inset-0 -translate-x-full bg-gradient-to-r from-transparent via-white/35 to-transparent transition-transform duration-700 ease-out group-hover:translate-x-full dark:via-white/5"
              />

              <div className="relative z-10 flex h-full flex-col gap-3">
                {primaryCol && (() => {
                  const { content, title } = renderCellContent(primaryCol, row)
                  return (
                    <div className="flex items-start justify-between gap-2.5 border-b border-slate-100 pb-2.5 dark:border-slate-800/80">
                      <div className="min-w-0 flex-1">
                        <div className="text-[10px] font-semibold uppercase tracking-wider text-brand-600/80 dark:text-brand-400">
                          {primaryCol.header}
                        </div>
                        <div
                          title={title}
                          className="mt-0.5 whitespace-normal break-words text-[15px] font-bold leading-snug tracking-tight text-slate-900 transition-colors group-hover:text-[#ed3237] dark:text-white dark:group-hover:text-brand-300"
                        >
                          {content}
                        </div>
                      </div>
                      {actions && (
                        <div className="shrink-0 pt-0.5" onClick={(e) => e.stopPropagation()}>
                          {actions(row)}
                        </div>
                      )}
                    </div>
                  )
                })()}

                {secondaryCols.length > 0 && (
                  <div className="grid grid-cols-2 gap-x-4 gap-y-2.5">
                    {secondaryCols.map((col, sIdx) => {
                      const { content, title } = renderCellContent(col, row)
                      const isLastOdd = hasOddSecondary && sIdx === secondaryCols.length - 1
                      return (
                        <div
                          key={col.key}
                          className={`min-w-0 ${isLastOdd ? 'col-span-2 flex items-center justify-between gap-2 rounded-lg bg-slate-50/90 px-2.5 py-1.5 dark:bg-slate-800/50' : ''}`}
                        >
                          <div className="text-[10px] font-semibold uppercase tracking-wider text-slate-400 dark:text-slate-500">
                            {col.header}
                          </div>
                          <div
                            title={title}
                            className={`whitespace-normal break-words text-xs font-semibold tabular-nums text-slate-700 dark:text-slate-200 ${isLastOdd ? '' : 'mt-0.5'}`}
                          >
                            {content}
                          </div>
                        </div>
                      )
                    })}
                  </div>
                )}
              </div>
            </div>
          )
        })}
    </div>
  )

  const renderViewToggle = () => (
    <div className="hidden h-[34px] items-center rounded-md border border-slate-300 bg-slate-100 p-0.5 dark:border-slate-700 dark:bg-slate-800 md:flex">
      <button
        type="button"
        onClick={() => switchViewMode('list')}
        title="List View"
        className={`flex h-7 w-7 items-center justify-center rounded text-xs transition-colors ${viewMode === 'list' ? 'bg-white text-brand-600 shadow-sm dark:bg-slate-900 dark:text-brand-400' : 'text-slate-400 hover:text-slate-700 dark:text-slate-500 dark:hover:text-slate-200'}`}
      >
        <img src={APP_ICONS.list} alt="List View" className={`h-3.5 w-3.5 object-contain dark:invert ${viewMode === 'list' ? 'opacity-100' : 'opacity-50'}`} />
      </button>
      <button
        type="button"
        onClick={() => switchViewMode('grid')}
        title="Card Grid View"
        className={`flex h-7 w-7 items-center justify-center rounded text-xs transition-colors ${viewMode === 'grid' ? 'bg-white text-brand-600 shadow-sm dark:bg-slate-900 dark:text-brand-400' : 'text-slate-400 hover:text-slate-700 dark:text-slate-500 dark:hover:text-slate-200'}`}
      >
        <img src={APP_ICONS.grid} alt="Card Grid View" className={`h-3.5 w-3.5 object-contain dark:invert ${viewMode === 'grid' ? 'opacity-100' : 'opacity-50'}`} />
      </button>
    </div>
  )

  return (
    <div className="flex flex-col gap-2.5 md:max-h-[calc(100dvh-124px)] lg:max-h-[calc(100dvh-120px)]">
      {compactErp ? (
        <div className="shrink-0 rounded-xl border border-slate-200/90 bg-white shadow-[0_2px_10px_-4px_rgba(15,23,42,0.08)] dark:border-slate-800 dark:bg-slate-900 dark:shadow-none">
          {/* Compact ERP Header Bar */}
          <div className={`flex flex-wrap items-center gap-2 rounded-t-xl bg-slate-50/60 px-3.5 py-2 dark:bg-slate-800/50 ${filterBar && !filterCollapsed ? 'border-b border-slate-100 dark:border-slate-800' : 'rounded-b-xl'}`}>
            <h1 className="shrink-0 text-xs font-bold uppercase tracking-wide text-slate-700 dark:text-slate-100">
              {displayTitle}
            </h1>

            {onAdd && (
              <WmsButton variant="primary" icon={faPlus} onClick={onAdd}>
                {effectiveAddLabel}
              </WmsButton>
            )}

            <div className="flex w-full flex-wrap items-center gap-1.5 sm:ml-auto sm:w-auto">
              <div className="relative min-w-[140px] flex-1 sm:w-56 sm:flex-none">
                <FontAwesomeIcon
                  icon={faSearch}
                  className="pointer-events-none absolute left-2.5 top-1/2 -translate-y-1/2 text-[11px] text-slate-400 dark:text-slate-500"
                />
                <input
                  type="text"
                  value={searchInput}
                  onChange={(e) => {
                    setSearchInput(e.target.value)
                    if (!serverSide) setLocalPage(1)
                  }}
                  placeholder={effectiveSearchPlaceholder}
                  className="wms-input pl-8 pr-2.5"
                />
              </div>

              {renderViewToggle()}

              {viewMode === 'list' && (
                <button
                  type="button"
                  onClick={() => setDensity((d) => (d === 'compact' ? 'comfortable' : 'compact'))}
                  title={isCompact ? 'Switch to Comfortable rows' : 'Switch to Compact rows'}
                  aria-label={isCompact ? 'Switch to Comfortable rows' : 'Switch to Compact rows'}
                  className={`hidden h-[34px] w-[34px] shrink-0 items-center justify-center rounded-md border text-xs transition-colors md:inline-flex ${isCompact
                    ? 'border-brand-300 bg-brand-50 text-brand-600 dark:border-brand-500/60 dark:bg-brand-950/60 dark:text-brand-400'
                    : 'border-slate-300 bg-white text-slate-500 hover:border-brand-300 hover:bg-brand-50 hover:text-brand-600 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-300 dark:hover:border-brand-500/60 dark:hover:bg-slate-700 dark:hover:text-brand-400'
                    }`}
                >
                  <FontAwesomeIcon icon={isCompact ? faBars : faGripLines} />
                </button>
              )}

              {showExport && (
                <WmsButton variant="export" icon={faFileExcel} onClick={handleExport}>
                  {effectiveExportLabel}
                </WmsButton>
              )}

              {filterBar && (
                <button
                  type="button"
                  onClick={() => setFilterCollapsed((c) => !c)}
                  title={filterCollapsed ? 'Show filters' : 'Minimize filters'}
                  className="inline-flex h-[34px] w-[34px] shrink-0 items-center justify-center rounded-md border border-slate-300 bg-white text-xs text-slate-500 transition hover:border-brand-300 hover:bg-brand-50 hover:text-brand-600 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-300 dark:hover:border-brand-500/60 dark:hover:bg-slate-700 dark:hover:text-brand-400"
                >
                  <FontAwesomeIcon icon={filterCollapsed ? faPlus : faMinus} />
                </button>
              )}
            </div>
          </div>

          {/* Collapsible Filter Bar */}
          {filterBar && !filterCollapsed && (
            <div className="px-3.5 py-2">
              {filterBar}
            </div>
          )}
        </div>
      ) : (
        <>
          {/* Unified Page Header (Title always on top) */}
          <div className="flex shrink-0 flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
            <div className="min-w-0">
              <h1 className="wms-title">{displayTitle}</h1>
              {subtitle && <p className="wms-subtitle">{subtitle}</p>}
            </div>

            <div className="flex flex-wrap items-center gap-2">
              {renderViewToggle()}

              {showExport && (
                <button
                  type="button"
                  onClick={handleExport}
                  className="wms-btn-export"
                >
                  <FontAwesomeIcon icon={faFileExcel} />
                  {effectiveExportLabel}
                </button>
              )}

              {onAdd && (
                <button
                  type="button"
                  onClick={onAdd}
                  className="wms-btn-primary"
                >
                  <FontAwesomeIcon icon={faPlus} />
                  {effectiveAddLabel}
                </button>
              )}
            </div>
          </div>

          {/* Optional Filter Bar — ALWAYS below Page Title */}
          {filterBar && (
            <div className="wms-card shrink-0">
              {filterBar}
            </div>
          )}

          {/* Uniform Toolbar Bar */}
          <div className="flex shrink-0 flex-col gap-2 rounded-lg border border-slate-200 bg-white px-3 py-2 shadow-[0_1px_2px_rgba(15,23,42,0.04)] dark:border-slate-800 dark:bg-slate-900 sm:flex-row sm:items-center sm:justify-between">
            <div className="relative w-full sm:w-80">
              <FontAwesomeIcon
                icon={faSearch}
                className="pointer-events-none absolute left-3 top-1/2 -translate-y-1/2 text-xs text-slate-400 dark:text-slate-500"
              />
              <input
                type="text"
                value={searchInput}
                onChange={(e) => {
                  setSearchInput(e.target.value)
                  if (!serverSide) setLocalPage(1)
                }}
                placeholder={effectiveSearchPlaceholder}
                className="wms-input pl-9"
              />
            </div>
          </div>
        </>
      )}

      {/* Mobile View (Always Card Grid) */}
      <div className="md:hidden">
        {renderCards('grid grid-cols-1 gap-3')}
      </div>

      {/* Desktop View (Toggle between Table List & Card Grid) */}
      <div key={viewMode} className="wms-view-enter hidden min-h-0 flex-1 flex-col md:flex">
        {viewMode === 'grid' ? (
          <div className="min-h-0 flex-1 overflow-y-auto">
            {renderCards('grid grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-3.5')}
          </div>
        ) : (
          <div className={compactErp
            ? 'flex min-h-0 flex-1 flex-col overflow-hidden rounded-xl border border-slate-200/90 bg-white shadow-[0_2px_10px_-4px_rgba(15,23,42,0.08)] dark:border-slate-800 dark:bg-slate-900 dark:shadow-none'
            : 'flex min-h-0 flex-1 flex-col overflow-hidden rounded-xl border border-slate-200/90 bg-white shadow-[0_2px_10px_-4px_rgba(15,23,42,0.08)] dark:border-slate-800 dark:bg-slate-900 dark:shadow-none'
          }>
            <div className="min-h-0 flex-1 overflow-auto">
              <table className={`w-full min-w-full text-left ${isCompact ? 'text-xs' : 'text-sm'}`}>
                <thead className="sticky top-0 z-10 border-b border-slate-200 bg-slate-50 text-[11px] font-semibold uppercase tracking-wider text-slate-600 shadow-[0_1px_0_0_#e2e8f0] dark:border-slate-700 dark:bg-slate-800/95 dark:text-slate-300 dark:shadow-[0_1px_0_0_#334155]">
                  <tr>
                    {effectiveColumns.map((col) => {
                      const sortKey = col.sortKey || col.key
                      const isSorted = col.sortable && activeSortCol === sortKey
                      const colMeta = listConfig.columns?.[col.key]
                      const widthCls = colMeta?.width ? '' : getSmartColWidth(col)
                      const frozenCls = colMeta?.frozen
                        ? 'sticky left-0 z-20 bg-slate-50 shadow-[1px_0_0_0_#e2e8f0] dark:bg-slate-800 dark:shadow-[1px_0_0_0_#334155]'
                        : ''
                      return (
                        <th
                          key={col.key}
                          onClick={() => handleSort(col)}
                          style={colMeta?.width ? { width: colMeta.width, minWidth: colMeta.width } : undefined}
                          className={`whitespace-nowrap ${isCompact ? 'px-2.5 py-1.5' : 'px-3 py-2'} ${col.sortable ? 'cursor-pointer select-none transition-colors duration-100 hover:text-brand-600 dark:hover:text-brand-400' : ''} ${frozenCls} ${widthCls} ${col.className || ''}`}
                        >
                          <span className="inline-flex items-center gap-1.5">
                            <span>{col.header}</span>
                            {col.sortable && (
                              <FontAwesomeIcon
                                icon={isSorted ? (activeSortDir === 'ASC' ? faSortUp : faSortDown) : faSort}
                                className={`text-[10px] ${isSorted ? 'text-brand-600 dark:text-brand-400' : 'text-slate-300 dark:text-slate-600'}`}
                              />
                            )}
                          </span>
                        </th>
                      )
                    })}
                    {actions && <th className={`w-[108px] text-right ${isCompact ? 'px-2.5 py-1.5' : 'px-3 py-2'}`}>Actions</th>}
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100 dark:divide-slate-800">
                  {loading &&
                    Array.from({ length: Math.min(effectivePageSize || 10, 25) }).map((_, rowIdx) => (
                      <tr key={`sk-row-${rowIdx}`} className={`${isCompact ? 'h-[30px]' : 'h-[39px]'} animate-pulse leading-none`}>
                        {effectiveColumns.map((col, colIdx) => {
                          const isRight = col.className?.includes('text-right')
                          const widthClass = colIdx === 0 ? 'w-14' : colIdx % 3 === 0 ? 'w-20' : 'w-28'
                          return (
                            <td key={col.key} className={`${isCompact ? 'px-2.5 py-0.5' : 'px-3 py-1.5'} align-middle ${col.className || ''}`}>
                              <div
                                className={`block h-3.5 max-w-full rounded bg-slate-200/80 dark:bg-slate-700 ${widthClass} ${isRight ? 'ml-auto' : ''}`}
                              />
                            </td>
                          )
                        })}
                        {actions && (
                          <td className={`${isCompact ? 'px-2.5 py-0.5' : 'px-3 py-1.5'} text-right align-middle`}>
                            <div className="flex items-center justify-end gap-1.5">
                              <div className="h-[26px] w-[26px] rounded-md bg-slate-200/80 dark:bg-slate-700" />
                              <div className="h-[26px] w-[26px] rounded-md bg-slate-200/80 dark:bg-slate-700" />
                            </div>
                          </td>
                        )}
                      </tr>
                    ))}
                  {!loading && displayRows.length === 0 && (
                    <tr>
                      <td
                        colSpan={effectiveColumns.length + (actions ? 1 : 0)}
                        className="px-4 py-12 text-center text-sm text-slate-400 dark:text-slate-500"
                      >
                        <div>No records found.</div>
                        {searchInput.trim() && (
                          <button
                            type="button"
                            onClick={() => {
                              setSearchInput('')
                              if (!serverSide) setLocalPage(1)
                            }}
                            className="mt-3 rounded-md border border-slate-200 bg-slate-50 px-3 py-1.5 text-xs font-medium text-slate-700 transition hover:border-brand-300 hover:bg-brand-50 hover:text-brand-700 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-200 dark:hover:border-brand-500/60 dark:hover:bg-slate-700"
                          >
                            Clear Search
                          </button>
                        )}
                      </td>
                    </tr>
                  )}
                  {!loading &&
                    displayRows.map((row, idx) => (
                      <tr
                        key={idx}
                        onClick={onRowClick ? () => onRowClick(row) : undefined}
                        className={`${isCompact ? 'h-[30px]' : 'h-[39px]'} transition-all duration-150 even:bg-slate-50/45 hover:bg-brand-50/75 hover:shadow-[inset_3px_0_0_0_#2563eb] dark:even:bg-slate-800/20 dark:hover:bg-brand-950/35 dark:hover:shadow-[inset_3px_0_0_0_#3b82f6] ${onRowClick ? 'cursor-pointer' : ''}`}
                      >
                        {effectiveColumns.map((col) => {
                          const { content, title } = renderCellContent(col, row)
                          const colMeta = listConfig.columns?.[col.key]
                          const widthCls = colMeta?.width ? '' : getSmartColWidth(col)
                          const frozenCls = colMeta?.frozen
                            ? 'sticky left-0 z-10 bg-white shadow-[1px_0_0_0_#e2e8f0] dark:bg-slate-900 dark:shadow-[1px_0_0_0_#334155]'
                            : ''
                          return (
                            <td
                              key={col.key}
                              title={title}
                              style={colMeta?.width ? { width: colMeta.width, minWidth: colMeta.width } : undefined}
                              className={`whitespace-normal break-words ${isCompact ? 'px-2.5 py-0.5' : 'px-3 py-1.5'} text-slate-700 dark:text-slate-200 ${frozenCls} ${widthCls} ${col.className || ''}`}
                            >
                              {content}
                            </td>
                          )
                        })}
                        {actions && (
                          <td
                            className={`${isCompact ? 'px-2.5 py-0.5' : 'px-3 py-1.5'} text-right whitespace-nowrap`}
                            onClick={(e) => e.stopPropagation()}
                          >
                            {actions(row)}
                          </td>
                        )}
                      </tr>
                    ))}
                </tbody>
                {effectiveColumns.some((c) => !!c.footer) && (loading || displayRows.length > 0) && (
                  <tfoot className="sticky bottom-0 z-10 border-t border-slate-200 bg-slate-50 text-xs font-bold text-slate-900 shadow-[0_-1px_0_0_#e2e8f0] dark:border-slate-700 dark:bg-slate-800/95 dark:text-slate-100 dark:shadow-[0_-1px_0_0_#334155]">
                    <tr>
                      {effectiveColumns.map((col, i) => (
                        <td key={col.key} className={`${isCompact ? 'px-2.5 py-1' : 'px-3 py-2'} ${col.className || ''}`}>
                          {loading ? (
                            i === 0 ? (
                              'Total'
                            ) : col.footer ? (
                              <div className="ml-auto h-3.5 w-20 animate-pulse rounded bg-slate-200/80 dark:bg-slate-700" />
                            ) : (
                              ''
                            )
                          ) : col.footer ? (
                            col.footer(displayRows)
                          ) : i === 0 ? (
                            'Total'
                          ) : (
                            ''
                          )}
                        </td>
                      ))}
                      {actions && <td className="px-3 py-2" />}
                    </tr>
                  </tfoot>
                )}
              </table>
            </div>
          </div>
        )}
      </div>

      {/* Single Bottom Pagination & Summary Bar (Reference Style) */}
      {effectiveTotal > 0 && (
        <div className="flex shrink-0 flex-col items-center gap-2 rounded-xl border border-slate-200/90 bg-white px-3.5 py-2 text-xs text-slate-600 shadow-[0_2px_10px_-4px_rgba(15,23,42,0.08)] dark:border-slate-800 dark:bg-slate-900 dark:text-slate-300 dark:shadow-none sm:flex-row sm:justify-between">
          <div className="flex flex-wrap items-center justify-center gap-3 sm:justify-start">
            <span className="font-medium text-slate-600 dark:text-slate-300">Result per Page</span>
            <WmsInput
              type="select"
              value={effectivePageSize}
              onChange={(e) => handlePageSizeSelect(Number(e.target.value))}
              options={(viewMode === 'grid' ? [12, 25, 50, 100] : [10, 25, 50, 100]).map((sz) => ({ value: sz, label: String(sz) }))}
              className="min-w-[68px]"
            />
            <span className="text-slate-500 dark:text-slate-400">
              {startIndex}-{endIndex} of {effectiveTotal}
            </span>
          </div>

          {totalPages > 1 && (
            <div className="flex flex-wrap items-center justify-center gap-1 sm:justify-end">
              <button
                type="button"
                disabled={currentPage <= 1}
                onClick={() => setPage(currentPage - 1)}
                className="inline-flex h-8 items-center gap-1.5 rounded-md border border-transparent px-2 text-xs font-medium text-slate-600 transition-colors duration-100 hover:border-slate-200 hover:bg-slate-50 hover:text-slate-900 disabled:cursor-not-allowed disabled:text-slate-300 disabled:hover:border-transparent disabled:hover:bg-transparent dark:text-slate-300 dark:hover:border-slate-700 dark:hover:bg-slate-800 dark:hover:text-white dark:disabled:text-slate-600"
              >
                <FontAwesomeIcon icon={faChevronLeft} className="text-[10px]" />
                <span>Previous</span>
              </button>

              {pageItems.map((item) =>
                typeof item === 'number' ? (
                  <button
                    key={item}
                    type="button"
                    onClick={() => setPage(item)}
                    className={`flex h-8 min-w-[32px] items-center justify-center rounded-md border px-2.5 text-xs font-semibold transition-all duration-150 active:scale-95 ${item === currentPage
                      ? 'border-brand-600 bg-brand-600 text-white shadow-sm'
                      : 'border-slate-200 bg-white text-slate-700 hover:-translate-y-0.5 hover:border-brand-300 hover:bg-brand-50 hover:text-brand-700 hover:shadow-sm dark:border-slate-700 dark:bg-slate-800 dark:text-slate-200 dark:hover:border-brand-500/60 dark:hover:bg-slate-700'
                      }`}
                  >
                    {item}
                  </button>
                ) : (
                  <span key={item} className="px-1 text-slate-400 dark:text-slate-500">
                    …
                  </span>
                )
              )}

              <button
                type="button"
                disabled={currentPage >= totalPages}
                onClick={() => setPage(currentPage + 1)}
                className="inline-flex h-8 items-center gap-1.5 rounded-md border border-transparent px-2 text-xs font-medium text-slate-600 transition-colors duration-100 hover:border-slate-200 hover:bg-slate-50 hover:text-slate-900 disabled:cursor-not-allowed disabled:text-slate-300 disabled:hover:border-transparent disabled:hover:bg-transparent dark:text-slate-300 dark:hover:border-slate-700 dark:hover:bg-slate-800 dark:hover:text-white dark:disabled:text-slate-600"
              >
                <span>Next</span>
                <FontAwesomeIcon icon={faChevronRight} className="text-[10px]" />
              </button>
            </div>
          )}
        </div>
      )}
    </div>
  )
}
