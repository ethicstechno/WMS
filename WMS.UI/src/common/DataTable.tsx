import React, { useEffect, useMemo, useRef, useState } from 'react'
import * as XLSX from 'xlsx'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { useAuth } from '../contexts/AuthContext'
import { WmsButton } from './WmsButton'
import { WmsInput } from './WmsInput'
import {
  faChevronLeft,
  faChevronRight,
  faFileExcel,
  faGrip,
  faList,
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

  // 300ms debounce; skip emitting unchanged search so StrictMode/mount doesn't fire duplicate API calls
  useEffect(() => {
    if (lastEmittedSearchRef.current === searchInput) return
    const timer = window.setTimeout(() => {
      lastEmittedSearchRef.current = searchInput
      setDebouncedSearch(searchInput)
      if (serverSide && onSearchChangeRef.current) {
        onSearchChangeRef.current(searchInput)
      }
    }, 300)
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
  }, [rows, debouncedSearch, columns, serverSide, localSortCol, localSortDir])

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

  const handleExport = () => {
    const source = serverSide ? rows : filtered
    const sheetRows = source.map((row) => {
      const obj: Record<string, unknown> = {}
      columns.forEach((col) => {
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
    <div className={gridClasses}>
      {loading &&
        Array.from({ length: Math.min(effectivePageSize || 6, 6) }).map((_, idx) => (
          <div
            key={`sk-card-${idx}`}
            className="animate-pulse rounded-lg border border-slate-200 bg-white p-3.5 shadow-[0_1px_2px_rgba(15,23,42,0.04)]"
          >
            <div className="mb-3 flex items-center justify-between border-b border-slate-100 pb-2">
              <div className="h-3.5 w-24 rounded bg-slate-200/80" />
              <div className="flex gap-1.5">
                <div className="h-6 w-6 rounded bg-slate-200/80" />
                <div className="h-6 w-6 rounded bg-slate-200/80" />
              </div>
            </div>
            <div className="space-y-2">
              {columns.slice(1, 5).map((col) => (
                <div key={col.key} className="flex items-center justify-between gap-4">
                  <div className="h-2.5 w-16 rounded bg-slate-100" />
                  <div className="h-3 w-28 rounded bg-slate-200/80" />
                </div>
              ))}
            </div>
          </div>
        ))}
      {!loading && displayRows.length === 0 && (
        <div className="col-span-full flex flex-col items-center justify-center rounded-lg border border-dashed border-slate-300 bg-white py-12 text-center">
          <p className="text-sm font-semibold text-slate-700">No data found</p>
          <p className="mt-1 text-xs text-slate-400">No records available to display.</p>
        </div>
      )}
      {!loading &&
        displayRows.map((row, idx) => {
          const primaryCol = columns[0]
          const secondaryCols = columns.slice(1)
          return (
            <div
              key={idx}
              className="flex flex-col justify-between rounded-lg border border-slate-200 bg-white p-3 transition-colors duration-100 hover:border-brand-300"
            >
              <div className="space-y-2">
                {primaryCol && (() => {
                  const { content, title } = renderCellContent(primaryCol, row)
                  return (
                    <div className="flex items-start justify-between gap-2">
                      <div className="min-w-0">
                        <div className="text-[10px] font-semibold uppercase tracking-wider text-slate-400">
                          {primaryCol.header}
                        </div>
                        <div title={title} className="mt-0.5 whitespace-normal break-words text-sm font-bold text-slate-900">
                          {content}
                        </div>
                      </div>
                      {actions && <div className="shrink-0">{actions(row)}</div>}
                    </div>
                  )
                })()}

                {secondaryCols.length > 0 && (
                  <div className="grid grid-cols-2 gap-x-3 gap-y-1.5 rounded-md border border-slate-100 bg-slate-50/80 p-2.5">
                    {secondaryCols.map((col) => {
                      const { content, title } = renderCellContent(col, row)
                      return (
                        <div key={col.key} className="min-w-0">
                          <div className="text-[10px] font-semibold uppercase tracking-wider text-slate-400">
                            {col.header}
                          </div>
                          <div title={title} className="mt-0.5 whitespace-normal break-words text-xs font-medium text-slate-700">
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

  return (
    <div className="space-y-2.5">
      {compactErp ? (
        <div className="rounded-md border border-slate-300 border-t-2 border-t-brand-600 bg-white shadow-sm">
          {/* Compact ERP Header Bar */}
          <div className={`flex flex-wrap items-center gap-2 bg-slate-50/70 px-3.5 py-1.5 ${filterBar && !filterCollapsed ? 'border-b border-slate-200' : ''}`}>
            <h1 className="shrink-0 text-xs font-bold uppercase tracking-wide text-slate-700">
              {displayTitle}
            </h1>

            {onAdd && (
              <WmsButton variant="primary" icon={faPlus} onClick={onAdd}>
                {addLabel}
              </WmsButton>
            )}

            <div className="flex w-full flex-wrap items-center gap-1.5 sm:ml-auto sm:w-auto">
              <div className="relative min-w-[140px] flex-1 sm:w-56 sm:flex-none">
                <FontAwesomeIcon
                  icon={faSearch}
                  className="pointer-events-none absolute left-2.5 top-1/2 -translate-y-1/2 text-[11px] text-slate-400"
                />
                <input
                  type="text"
                  value={searchInput}
                  onChange={(e) => {
                    setSearchInput(e.target.value)
                    if (!serverSide) setLocalPage(1)
                  }}
                  placeholder="Search records..."
                  className="h-[34px] w-full rounded-md border border-slate-300 bg-white pl-8 pr-2.5 text-xs text-slate-800 outline-none transition focus:border-brand-500 focus:ring-1 focus:ring-brand-500/20"
                />
              </div>

              <div className="hidden h-[34px] items-center rounded-md border border-slate-300 bg-slate-100 p-0.5 md:flex">
                <button
                  type="button"
                  onClick={() => setViewMode('list')}
                  title="List View"
                  className={`flex h-7 w-7 items-center justify-center rounded text-xs transition-colors ${viewMode === 'list' ? 'bg-white text-brand-600 shadow-sm' : 'text-slate-400 hover:text-slate-700'}`}
                >
                  <FontAwesomeIcon icon={faList} />
                </button>
                <button
                  type="button"
                  onClick={() => setViewMode('grid')}
                  title="Card Grid View"
                  className={`flex h-7 w-7 items-center justify-center rounded text-xs transition-colors ${viewMode === 'grid' ? 'bg-white text-brand-600 shadow-sm' : 'text-slate-400 hover:text-slate-700'}`}
                >
                  <FontAwesomeIcon icon={faGrip} />
                </button>
              </div>

              <WmsButton variant="export" icon={faFileExcel} onClick={handleExport}>
                Export
              </WmsButton>

              {filterBar && (
                <button
                  type="button"
                  onClick={() => setFilterCollapsed((c) => !c)}
                  title={filterCollapsed ? 'Show filters' : 'Minimize filters'}
                  className="inline-flex h-[34px] w-[34px] shrink-0 items-center justify-center rounded-md border border-slate-300 bg-white text-xs text-slate-500 transition hover:border-brand-300 hover:bg-brand-50 hover:text-brand-600"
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
          <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
            <div className="min-w-0">
              <h1 className="wms-title">{displayTitle}</h1>
              {subtitle && <p className="wms-subtitle">{subtitle}</p>}
            </div>

            <div className="flex flex-wrap items-center gap-2">
              {/* Grid / List View Toggle (Desktop) */}
              <div className="hidden h-[34px] items-center rounded-md border border-slate-300 bg-slate-100 p-0.5 md:flex">
                <button
                  type="button"
                  onClick={() => setViewMode('list')}
                  title="List View"
                  className={`flex h-7 w-7 items-center justify-center rounded transition-colors duration-100 ${viewMode === 'list'
                    ? 'bg-white text-brand-600 shadow-sm'
                    : 'text-slate-400 hover:text-slate-700'
                    }`}
                >
                  <FontAwesomeIcon icon={faList} className="text-xs" />
                </button>
                <button
                  type="button"
                  onClick={() => setViewMode('grid')}
                  title="Card Grid View"
                  className={`flex h-7 w-7 items-center justify-center rounded transition-colors duration-100 ${viewMode === 'grid'
                    ? 'bg-white text-brand-600 shadow-sm'
                    : 'text-slate-400 hover:text-slate-700'
                    }`}
                >
                  <FontAwesomeIcon icon={faGrip} className="text-xs" />
                </button>
              </div>

              <button
                type="button"
                onClick={handleExport}
                className="wms-btn-secondary text-emerald-700 hover:border-emerald-200 hover:bg-emerald-50"
              >
                <FontAwesomeIcon icon={faFileExcel} />
                Export
              </button>

              {onAdd && (
                <button
                  type="button"
                  onClick={onAdd}
                  className="wms-btn-primary"
                >
                  <FontAwesomeIcon icon={faPlus} />
                  {addLabel}
                </button>
              )}
            </div>
          </div>

          {/* Optional Filter Bar — ALWAYS below Page Title */}
          {filterBar && (
            <div className="wms-card">
              {filterBar}
            </div>
          )}

          {/* Uniform Toolbar Bar */}
          <div className="flex flex-col gap-2 rounded-lg border border-slate-200 bg-white px-3 py-2 shadow-[0_1px_2px_rgba(15,23,42,0.04)] sm:flex-row sm:items-center sm:justify-between">
            <div className="relative w-full sm:w-80">
              <FontAwesomeIcon
                icon={faSearch}
                className="pointer-events-none absolute left-3 top-1/2 -translate-y-1/2 text-xs text-slate-400"
              />
              <input
                type="text"
                value={searchInput}
                onChange={(e) => {
                  setSearchInput(e.target.value)
                  if (!serverSide) setLocalPage(1)
                }}
                placeholder="Search records..."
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
      <div className="hidden md:block">
        {viewMode === 'grid' ? (
          renderCards('grid grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-3')
        ) : (
          <div className={compactErp
            ? 'overflow-hidden rounded-md border border-slate-300 border-t-2 border-t-brand-600 bg-white shadow-sm'
            : 'overflow-hidden rounded-lg border border-slate-200 bg-white shadow-[0_1px_2px_rgba(15,23,42,0.04)]'
          }>
            <div className="overflow-x-auto">
              <table className="w-full min-w-full text-left text-sm">
                <thead className="border-b border-slate-200 bg-slate-50 text-[11px] font-semibold uppercase tracking-wider text-slate-600">
                  <tr>
                    {columns.map((col) => {
                      const sortKey = col.sortKey || col.key
                      const isSorted = col.sortable && activeSortCol === sortKey
                      const widthCls = getSmartColWidth(col)
                      return (
                        <th
                          key={col.key}
                          onClick={() => handleSort(col)}
                          className={`whitespace-nowrap px-3 py-2 ${col.sortable ? 'cursor-pointer select-none transition-colors duration-100 hover:text-brand-600' : ''} ${widthCls} ${col.className || ''}`}
                        >
                          <span className="inline-flex items-center gap-1.5">
                            <span>{col.header}</span>
                            {col.sortable && (
                              <FontAwesomeIcon
                                icon={isSorted ? (activeSortDir === 'ASC' ? faSortUp : faSortDown) : faSort}
                                className={`text-[10px] ${isSorted ? 'text-brand-600' : 'text-slate-300'}`}
                              />
                            )}
                          </span>
                        </th>
                      )
                    })}
                    {actions && <th className="w-[108px] px-3 py-2 text-right">Actions</th>}
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {loading &&
                    Array.from({ length: Math.min(effectivePageSize || 10, 25) }).map((_, rowIdx) => (
                      <tr key={`sk-row-${rowIdx}`} className="animate-pulse leading-none">
                        {columns.map((col, colIdx) => {
                          const isRight = col.className?.includes('text-right')
                          const widthClass = colIdx === 0 ? 'w-14' : colIdx % 3 === 0 ? 'w-20' : 'w-28'
                          return (
                            <td key={col.key} className={`px-3 py-1.5 align-middle ${col.className || ''}`}>
                              <div
                                className={`block h-3.5 max-w-full rounded bg-slate-200/80 ${widthClass} ${isRight ? 'ml-auto' : ''}`}
                              />
                            </td>
                          )
                        })}
                        {actions && (
                          <td className="px-3 py-1.5 text-right align-middle">
                            <div className="flex items-center justify-end gap-1.5">
                              <div className="h-7 w-7 rounded-md bg-slate-200/80" />
                              <div className="h-7 w-7 rounded-md bg-slate-200/80" />
                            </div>
                          </td>
                        )}
                      </tr>
                    ))}
                  {!loading && displayRows.length === 0 && (
                    <tr>
                      <td
                        colSpan={columns.length + (actions ? 1 : 0)}
                        className="px-4 py-12 text-center text-sm text-slate-400"
                      >
                        No records found.
                      </td>
                    </tr>
                  )}
                  {!loading &&
                    displayRows.map((row, idx) => (
                      <tr key={idx} className="transition-colors duration-75 hover:bg-slate-50/90">
                        {columns.map((col) => {
                          const { content, title } = renderCellContent(col, row)
                          const widthCls = getSmartColWidth(col)
                          return (
                            <td
                              key={col.key}
                              title={title}
                              className={`whitespace-normal break-words px-3 py-1.5 text-slate-700 ${widthCls} ${col.className || ''}`}
                            >
                              {content}
                            </td>
                          )
                        })}
                        {actions && (
                          <td className="px-3 py-1.5 text-right whitespace-nowrap">{actions(row)}</td>
                        )}
                      </tr>
                    ))}
                </tbody>
                {columns.some((c) => !!c.footer) && (loading || displayRows.length > 0) && (
                  <tfoot className="border-t border-slate-200 bg-slate-50/90 text-xs font-bold text-slate-900">
                    <tr>
                      {columns.map((col, i) => (
                        <td key={col.key} className={`px-3 py-2 ${col.className || ''}`}>
                          {loading ? (
                            i === 0 ? (
                              'Total'
                            ) : col.footer ? (
                              <div className="ml-auto h-3.5 w-20 animate-pulse rounded bg-slate-200/80" />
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
        <div className="flex flex-col items-center gap-2 rounded-lg border border-slate-200 bg-white px-3 py-2 text-xs text-slate-600 shadow-[0_1px_2px_rgba(15,23,42,0.04)] sm:flex-row sm:justify-between">
          <div className="flex flex-wrap items-center justify-center gap-3 sm:justify-start">
            <span className="font-medium text-slate-600">Result per Page</span>
            <WmsInput
              type="select"
              value={effectivePageSize}
              onChange={(e) => handlePageSizeSelect(Number(e.target.value))}
              options={[10, 25, 50, 100].map((sz) => ({ value: sz, label: String(sz) }))}
              className="min-w-[68px]"
            />
            <span className="text-slate-500">
              {startIndex}-{endIndex} of {effectiveTotal}
            </span>
          </div>

          {totalPages > 1 && (
            <div className="flex flex-wrap items-center justify-center gap-1 sm:justify-end">
              <button
                type="button"
                disabled={currentPage <= 1}
                onClick={() => setPage(currentPage - 1)}
                className="inline-flex h-8 items-center gap-1.5 rounded-md border border-transparent px-2 text-xs font-medium text-slate-600 transition-colors duration-100 hover:border-slate-200 hover:bg-slate-50 hover:text-slate-900 disabled:cursor-not-allowed disabled:text-slate-300 disabled:hover:border-transparent disabled:hover:bg-transparent"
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
                    className={`flex h-8 min-w-[32px] items-center justify-center rounded-md border px-2.5 text-xs font-semibold transition-colors duration-100 ${item === currentPage
                      ? 'border-brand-600 bg-brand-600 text-white'
                      : 'border-slate-200 bg-white text-slate-700 hover:border-slate-300 hover:bg-slate-50'
                      }`}
                  >
                    {item}
                  </button>
                ) : (
                  <span key={item} className="px-1 text-slate-400">
                    …
                  </span>
                )
              )}

              <button
                type="button"
                disabled={currentPage >= totalPages}
                onClick={() => setPage(currentPage + 1)}
                className="inline-flex h-8 items-center gap-1.5 rounded-md border border-transparent px-2 text-xs font-medium text-slate-600 transition-colors duration-100 hover:border-slate-200 hover:bg-slate-50 hover:text-slate-900 disabled:cursor-not-allowed disabled:text-slate-300 disabled:hover:border-transparent disabled:hover:bg-transparent"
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
