import { ReactNode, useEffect, useLayoutEffect, useMemo, useRef, useState } from 'react'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faQrcode } from '@fortawesome/free-solid-svg-icons'
import { sortByOrder, useControlSetting } from '../hooks/useControlSetting'

export interface DetailColumn<TRow> {
  key: string
  header: string
  headerNode?: ReactNode
  required?: boolean
  sortKey?: string
  align?: 'left' | 'right' | 'center'
  headerClassName?: string
  cellClassName?: string
  sticky?: 'left' | 'right'
  /** Controls placement inside mobile card (< md). Default: 'half' */
  mobile?: 'primary' | 'action' | 'full' | 'half' | 'hide'
  mobileLabel?: (row: TRow, origIdx: number) => ReactNode
  render: (row: TRow, origIdx: number) => ReactNode
  footer?: () => ReactNode
  footerClassName?: string
}

interface ResponsiveDetailTableProps<TRow> {
  /** Optional controller name to enable UI-only column overrides from controlSettings/*.json */
  controller?: string
  rows: Array<{ row: TRow; origIdx: number }>
  columns: DetailColumn<TRow>[]
  tableClassName?: string
  scrollClassName?: string
  rowKey?: (row: TRow, origIdx: number) => string | number
  rowClassName?: (row: TRow, origIdx: number) => string
  onRowClick?: (row: TRow, origIdx: number) => void
  onSort?: (key: string) => void
  renderSortIcon?: (key: string) => ReactNode
  emptyTitle?: string
  emptyHint?: string
  emptyIcon?: typeof faQrcode
  mobileSummaryLeft?: ReactNode
  mobileSummaryRight?: ReactNode
  loading?: boolean
  loadingRows?: number
  /** Show a leading sticky Sr No column (1, 2, 3...) */
  showSrNo?: boolean
  /** Header label for the leading Sr No column. Default: '#' */
  srNoLabel?: string
  /** Fixed pixel width for the leading Sr No / checkbox column. Default: 48 */
  srNoWidth?: number
  /** Tighter vertical row padding for dense grids and modals */
  compact?: boolean
  /** When true, hides the permanent desktop Action column and shows a floating hover pill on each row */
  floatingActions?: boolean
  /** When provided with toggle handlers, renders row & header checkboxes inside the Sr No column */
  selectedIndices?: Set<number>
  isRowSelectable?: (row: TRow, origIdx: number) => boolean
  onToggleSelect?: (origIdx: number) => void
  onToggleSelectAll?: (checked: boolean) => void
}

/**
 * Shared dynamic line-item table for Transaction Edit pages:
 * - Desktop / Tablet (`md+`): full horizontal scrollable table with optional sticky left/right columns
 * - Mobile (`< md`): automatic compact card layout driven by the same column definitions
 */
export function ResponsiveDetailTable<TRow>({
  controller,
  rows,
  columns,
  tableClassName = 'min-w-[1000px]',
  scrollClassName = 'wms-detail-scroll',
  rowKey = (_, origIdx) => origIdx,
  rowClassName,
  onRowClick,
  onSort,
  renderSortIcon,
  emptyTitle = 'No line items added yet',
  emptyHint = 'Search an item above or scan a QR code to add rows.',
  emptyIcon = faQrcode,
  mobileSummaryLeft,
  mobileSummaryRight,
  loading = false,
  loadingRows = 5,
  showSrNo = false,
  srNoLabel = '#',
  srNoWidth = 48,
  compact = false,
  floatingActions = false,
  selectedIndices,
  isRowSelectable,
  onToggleSelect,
  onToggleSelectAll,
}: ResponsiveDetailTableProps<TRow>) {
  const { detailColumns } = useControlSetting(controller)
  const hasCheckbox = Boolean(selectedIndices && onToggleSelect && onToggleSelectAll)
  const hasLeadingCol = showSrNo || hasCheckbox
  const leadingColStyle = hasLeadingCol
    ? { width: srNoWidth, minWidth: srNoWidth, maxWidth: srNoWidth }
    : undefined
  const getStickyLeftStyle = (
    colMetaWidth?: number,
    isFrozenLeft?: boolean,
    allowExpand?: boolean
  ): React.CSSProperties | undefined => {
    const base: React.CSSProperties = colMetaWidth
      ? allowExpand
        ? { width: colMetaWidth, minWidth: colMetaWidth }
        : { width: colMetaWidth, minWidth: colMetaWidth, maxWidth: colMetaWidth }
      : {}
    if (isFrozenLeft && hasLeadingCol) {
      base.left = srNoWidth
    }
    return Object.keys(base).length > 0 ? base : undefined
  }
  const selectAllRef = useRef<HTMLInputElement>(null)
  const scrollWrapRef = useRef<HTMLDivElement>(null)
  const [dynamicMaxHeight, setDynamicMaxHeight] = useState<number | null>(null)

  useLayoutEffect(() => {
    const el = scrollWrapRef.current
    if (!el) return

    let rafId = 0
    const calcHeight = () => {
      if (window.innerWidth < 768) {
        setDynamicMaxHeight(null)
        return
      }
      const rect = el.getBoundingClientRect()
      const footerEl = document.querySelector('footer')
      const footerH = footerEl ? footerEl.getBoundingClientRect().height : 36
      const avail = Math.max(220, Math.floor(window.innerHeight - rect.top - footerH - 20))
      setDynamicMaxHeight((prev) => (prev === avail ? prev : avail))
    }

    const scheduleCalc = () => {
      window.cancelAnimationFrame(rafId)
      rafId = window.requestAnimationFrame(calcHeight)
    }

    calcHeight()
    scheduleCalc()

    const ro = typeof ResizeObserver !== 'undefined' ? new ResizeObserver(scheduleCalc) : null
    const mainEl = el.closest('main')
    if (ro && mainEl) {
      ro.observe(mainEl)
      for (const child of Array.from(mainEl.children)) {
        if (!child.contains(el)) {
          ro.observe(child)
        }
      }
    }

    const mo = typeof MutationObserver !== 'undefined' && mainEl
      ? new MutationObserver(scheduleCalc)
      : null
    if (mo && mainEl) {
      mo.observe(mainEl, {
        childList: true,
        subtree: true,
        attributes: true,
        attributeFilter: ['aria-expanded'],
      })
    }

    window.addEventListener('resize', scheduleCalc)
    return () => {
      window.cancelAnimationFrame(rafId)
      ro?.disconnect()
      mo?.disconnect()
      window.removeEventListener('resize', scheduleCalc)
    }
  }, [])

  const selectableIndices = useMemo(() => {
    if (!hasCheckbox) return []
    return rows
      .filter(({ row, origIdx }) => (isRowSelectable ? isRowSelectable(row, origIdx) : true))
      .map(({ origIdx }) => origIdx)
  }, [hasCheckbox, rows, isRowSelectable])

  const selectedSelectableCount = useMemo(() => {
    if (!selectedIndices || selectableIndices.length === 0) return 0
    return selectableIndices.filter((idx) => selectedIndices.has(idx)).length
  }, [selectedIndices, selectableIndices])

  const allSelected = selectableIndices.length > 0 && selectedSelectableCount === selectableIndices.length
  const someSelected = selectedSelectableCount > 0 && !allSelected

  useEffect(() => {
    if (selectAllRef.current) {
      selectAllRef.current.indeterminate = someSelected
    }
  }, [someSelected])
  const effectiveColumns = useMemo(() => {
    const hasOverrides = Object.keys(detailColumns).length > 0
    if (!hasOverrides) return columns
    const filtered = columns
      .filter((col) => detailColumns[col.key]?.visible !== false)
      .map((col) => {
        const label = detailColumns[col.key]?.label
        return label !== undefined ? { ...col, header: label } : col
      })
    return sortByOrder(filtered, (col) => detailColumns[col.key]?.order)
  }, [columns, detailColumns])

  const primaryCol = effectiveColumns.find((c) => c.mobile === 'primary')
  const actionCol = effectiveColumns.find((c) => c.mobile === 'action')
  const useFloatingActions = Boolean(floatingActions && actionCol)
  const desktopColumns = useMemo(
    () => (useFloatingActions ? effectiveColumns.filter((c) => c.mobile !== 'action') : effectiveColumns),
    [effectiveColumns, useFloatingActions]
  )
  const bodyCols = effectiveColumns.filter(
    (c) => c.mobile !== 'primary' && c.mobile !== 'action' && c.mobile !== 'hide'
  )

  const hasFooter = desktopColumns.some((c) => typeof c.footer === 'function')

  const getAlignCls = (align?: 'left' | 'right' | 'center') =>
    align === 'right' ? 'text-right' : align === 'center' ? 'text-center' : 'text-left'

  return (
    <>
      {/* Mobile Card View (< md) */}
      <div className="space-y-2.5 p-2.5 md:hidden">
        {loading &&
          Array.from({ length: loadingRows }).map((_, i) => (
            <div key={`sk-card-${i}`} className="animate-pulse space-y-2.5 rounded-lg border border-slate-200 bg-white p-3 dark:border-slate-800 dark:bg-slate-900">
              <div className="h-3 w-20 rounded bg-slate-200/80 dark:bg-slate-700" />
              <div className="h-8 w-full rounded-md bg-slate-200/80 dark:bg-slate-700" />
              <div className="grid grid-cols-2 gap-2">
                <div className="h-8 rounded-md bg-slate-200/80 dark:bg-slate-700" />
                <div className="h-8 rounded-md bg-slate-200/80 dark:bg-slate-700" />
              </div>
            </div>
          ))}

        {!loading && rows.map(({ row, origIdx }) => (
          <div
            key={rowKey(row, origIdx)}
            onClick={onRowClick ? () => onRowClick(row, origIdx) : undefined}
            className={`space-y-2.5 rounded-lg border border-slate-200 p-3 shadow-[0_1px_2px_rgba(15,23,42,0.04)] transition-all duration-150 hover:border-brand-300 hover:shadow-md dark:border-slate-800 dark:hover:border-brand-500/60 ${rowClassName ? rowClassName(row, origIdx) : 'bg-white dark:bg-slate-900'
              }`}
          >
            {(primaryCol || actionCol) && (
              <div className="flex items-start gap-2">
                {primaryCol && (
                  <div className="min-w-0 flex-1">
                    <label className="wms-label">
                      {primaryCol.mobileLabel
                        ? primaryCol.mobileLabel(row, origIdx)
                        : primaryCol.header}
                      {primaryCol.required ? <span className="ml-0.5 text-rose-500">*</span> : null}
                    </label>
                    {primaryCol.render(row, origIdx)}
                  </div>
                )}
                {actionCol && (
                  <div className={`${primaryCol ? 'mt-5' : ''} shrink-0`}>
                    {actionCol.render(row, origIdx)}
                  </div>
                )}
              </div>
            )}

            {bodyCols.length > 0 && (
              <div className="grid grid-cols-2 gap-2">
                {bodyCols.map((col) => (
                  <div
                    key={col.key}
                    className={col.mobile === 'full' ? 'col-span-2' : 'col-span-1'}
                  >
                    <label className="wms-label">
                      {col.mobileLabel ? col.mobileLabel(row, origIdx) : col.header}
                      {col.required ? <span className="ml-0.5 text-rose-500">*</span> : null}
                    </label>
                    {col.render(row, origIdx)}
                  </div>
                ))}
              </div>
            )}
          </div>
        ))}

        {!loading && rows.length === 0 && (
          <div className="flex flex-col items-center gap-1.5 rounded-lg border border-dashed border-slate-300 bg-slate-50/50 px-3 py-8 text-center text-slate-400 dark:border-slate-700 dark:bg-slate-900/50 dark:text-slate-500">
            <span className="flex h-10 w-10 items-center justify-center rounded-full bg-slate-100 text-slate-400 dark:bg-slate-800 dark:text-slate-500">
              <FontAwesomeIcon icon={emptyIcon} className="text-base" />
            </span>
            <p className="text-xs font-semibold text-slate-600 dark:text-slate-300">{emptyTitle}</p>
            <p className="text-[11px] text-slate-400 dark:text-slate-500">{emptyHint}</p>
          </div>
        )}

        {(mobileSummaryLeft || mobileSummaryRight) && (
          <div className="flex items-center justify-between rounded-lg border border-slate-200 bg-slate-50 px-3 py-2 text-xs dark:border-slate-700 dark:bg-slate-800/70">
            <span className="font-semibold text-slate-600 dark:text-slate-300">{mobileSummaryLeft}</span>
            <span className="font-bold text-slate-900 tabular-nums dark:text-slate-100">{mobileSummaryRight}</span>
          </div>
        )}
      </div>

      {/* Desktop / Tablet Table View (md+) */}
      <div
        ref={scrollWrapRef}
        style={dynamicMaxHeight !== null ? { maxHeight: dynamicMaxHeight } : undefined}
        className={`${scrollClassName} hidden md:block`}
      >
        <table className={`w-full text-left text-xs ${tableClassName}`}>
          <thead className="wms-detail-thead">
            <tr className="select-none whitespace-nowrap">
              {hasLeadingCol && (
                <th
                  style={leadingColStyle}
                  className="whitespace-nowrap px-1 py-2 text-center md:sticky md:left-0 md:z-40 md:bg-slate-50 md:shadow-[1px_0_0_0_#e2e8f0] dark:md:bg-slate-800 dark:md:shadow-[1px_0_0_0_#334155]"
                >
                  <div className="flex items-center justify-center gap-1">
                    {hasCheckbox && (
                      <input
                        ref={selectAllRef}
                        type="checkbox"
                        checked={allSelected}
                        disabled={selectableIndices.length === 0}
                        onChange={(e) => onToggleSelectAll?.(e.target.checked)}
                        aria-label="Select all rows"
                        className="wms-checkbox shrink-0"
                      />
                    )}
                    {showSrNo && <span>{srNoLabel}</span>}
                  </div>
                </th>
              )}
              {desktopColumns.map((col) => {
                const sortable = Boolean(col.sortKey && onSort)
                const colMeta = detailColumns[col.key]
                const isFrozenLeft = col.sticky === 'left' || Boolean(colMeta?.frozen)
                const stickyCls =
                  isFrozenLeft
                    ? 'md:sticky md:z-40 md:bg-slate-50 md:shadow-[1px_0_0_0_#e2e8f0] dark:md:bg-slate-800 dark:md:shadow-[1px_0_0_0_#334155]'
                    : col.sticky === 'right'
                      ? 'sticky right-0 z-40 bg-slate-50 shadow-[-1px_0_0_0_#e2e8f0] dark:bg-slate-800 dark:shadow-[-1px_0_0_0_#334155]'
                      : ''
                return (
                  <th
                    key={col.key}
                    onClick={sortable ? () => onSort!(col.sortKey!) : undefined}
                    style={getStickyLeftStyle(colMeta?.width, isFrozenLeft, col.key === 'remarks')}
                    className={`px-1 ${compact ? 'py-1.5' : 'py-2'} ${getAlignCls(col.align)} ${sortable ? 'cursor-pointer hover:bg-slate-100 dark:hover:bg-slate-700/70' : ''
                      } ${stickyCls} ${col.headerClassName || ''}`}
                  >
                    {col.headerNode ?? col.header}
                    {col.required ? <span className="ml-0.5 text-rose-500">*</span> : null}
                    {sortable && renderSortIcon ? renderSortIcon(col.sortKey!) : null}
                  </th>
                )
              })}
              {useFloatingActions && <th aria-hidden className="w-0 p-0" />}
            </tr>
          </thead>

          <tbody className="divide-y divide-slate-100 dark:divide-slate-800">
            {loading &&
              Array.from({ length: loadingRows }).map((_, rIdx) => (
                <tr key={`sk-row-${rIdx}`} className="animate-pulse">
                  {hasLeadingCol && (
                    <td className="px-1 py-2">
                      <div className="h-3.5 w-8 rounded bg-slate-200/80 dark:bg-slate-700" />
                    </td>
                  )}
                  {desktopColumns.map((col, cIdx) => (
                    <td key={col.key} className="px-1 py-2">
                      <div className={`h-3.5 rounded bg-slate-200/80 dark:bg-slate-700 ${cIdx === 0 ? 'w-32' : 'w-16'}`} />
                    </td>
                  ))}
                  {useFloatingActions && <td className="w-0 p-0" />}
                </tr>
              ))}

            {!loading && rows.map(({ row, origIdx }, displayIdx) => {
              const rowSelectable = hasCheckbox && (isRowSelectable ? isRowSelectable(row, origIdx) : true)
              const rowChecked = Boolean(selectedIndices?.has(origIdx))
              return (
                <tr
                  key={rowKey(row, origIdx)}
                  onClick={onRowClick ? () => onRowClick(row, origIdx) : undefined}
                  className={`group transition-all duration-150 ${rowClassName ? rowClassName(row, origIdx) : rowChecked ? 'bg-brand-50/70 dark:bg-brand-950/40' : 'bg-white hover:bg-brand-50/60 hover:shadow-[inset_3px_0_0_0_rgb(var(--brand-600))] dark:bg-slate-900 dark:hover:bg-brand-950/35 dark:hover:shadow-[inset_3px_0_0_0_rgb(var(--brand-500))]'}`}
                >
                  {hasLeadingCol && (
                    <td
                      onClick={(e) => e.stopPropagation()}
                      style={leadingColStyle}
                      className="bg-inherit px-1 py-1.5 text-center md:sticky md:left-0 md:z-10 md:shadow-[1px_0_0_0_#e2e8f0] dark:md:shadow-[1px_0_0_0_#334155]"
                    >
                      <div className="flex items-center justify-center gap-1">
                        {hasCheckbox && (
                          <input
                            type="checkbox"
                            checked={rowChecked}
                            disabled={!rowSelectable}
                            onChange={() => onToggleSelect?.(origIdx)}
                            aria-label={`Select row ${displayIdx + 1}`}
                            className="wms-checkbox shrink-0"
                          />
                        )}
                        {showSrNo && (
                          <span className="font-medium tabular-nums text-slate-600 dark:text-slate-300">
                            {displayIdx + 1}
                          </span>
                        )}
                      </div>
                    </td>
                  )}
                  {desktopColumns.map((col) => {
                    const colMeta = detailColumns[col.key]
                    const isFrozenLeft = col.sticky === 'left' || Boolean(colMeta?.frozen)
                    const stickyCls =
                      isFrozenLeft
                        ? 'bg-inherit md:sticky md:z-10 md:shadow-[1px_0_0_0_#e2e8f0] dark:md:shadow-[1px_0_0_0_#334155]'
                        : col.sticky === 'right'
                          ? 'sticky right-0 z-10 bg-inherit shadow-[-1px_0_0_0_#e2e8f0] dark:shadow-[-1px_0_0_0_#334155]'
                          : ''
                    return (
                      <td
                        key={col.key}
                        style={getStickyLeftStyle(colMeta?.width, isFrozenLeft, col.key === 'remarks')}
                        className={`px-1 ${compact ? 'py-1' : useFloatingActions ? 'py-1.5' : 'py-2'} ${getAlignCls(col.align)} ${stickyCls} ${col.cellClassName || ''}`}
                      >
                        {col.render(row, origIdx)}
                      </td>
                    )
                  })}
                  {useFloatingActions && actionCol && (
                    <td
                      onClick={(e) => e.stopPropagation()}
                      className="sticky right-0 z-30 w-0 overflow-visible border-0 p-0 align-top"
                    >
                      <div className="pointer-events-none relative w-0">
                        <div className="pointer-events-auto invisible absolute right-0 top-0.5 flex items-center gap-0.5 rounded-l-md rounded-r-none border border-r-0 border-slate-200 bg-white/95 px-1 py-0.5 opacity-0 shadow-md backdrop-blur-sm transition-all duration-150 group-hover:visible group-hover:opacity-100 dark:border-slate-700 dark:bg-slate-900/95 [&_.wms-icon-btn]:!h-[20px] [&_.wms-icon-btn]:!w-[20px] [&_.wms-icon-btn]:!border-0 [&_.wms-icon-btn]:!bg-transparent [&_.wms-icon-btn]:!text-[10.5px] [&_.wms-icon-btn]:!shadow-none">
                          {actionCol.render(row, origIdx)}
                        </div>
                      </div>
                    </td>
                  )}
                </tr>
              )
            })}

            {!loading && rows.length === 0 && (
              <tr>
                <td colSpan={desktopColumns.length + (hasLeadingCol ? 1 : 0) + (useFloatingActions ? 1 : 0)} className="px-3 py-10 text-center">
                  <div className="mx-auto flex max-w-xs flex-col items-center gap-1.5 text-slate-400 dark:text-slate-500">
                    <span className="flex h-10 w-10 items-center justify-center rounded-full bg-slate-100 text-slate-400 dark:bg-slate-800 dark:text-slate-500">
                      <FontAwesomeIcon icon={emptyIcon} className="text-base" />
                    </span>
                    <p className="text-xs font-semibold text-slate-600 dark:text-slate-300">{emptyTitle}</p>
                    <p className="text-[11px] text-slate-400 dark:text-slate-500">{emptyHint}</p>
                  </div>
                </td>
              </tr>
            )}
          </tbody>

          {hasFooter && (
            <tfoot className="wms-detail-tfoot">
              <tr>
                {hasLeadingCol && (
                  <td
                    style={leadingColStyle}
                    className="bg-slate-50 px-1 py-2 md:sticky md:left-0 md:z-20 md:shadow-[1px_0_0_0_#e2e8f0] dark:bg-slate-800 dark:md:shadow-[1px_0_0_0_#334155]"
                  />
                )}
                {desktopColumns.map((col) => {
                  const colMeta = detailColumns[col.key]
                  const isFrozenLeft = col.sticky === 'left' || Boolean(colMeta?.frozen)
                  const stickyCls =
                    isFrozenLeft
                      ? 'bg-slate-50 md:sticky md:z-20 md:shadow-[1px_0_0_0_#e2e8f0] dark:bg-slate-800 dark:md:shadow-[1px_0_0_0_#334155]'
                      : col.sticky === 'right'
                        ? 'sticky right-0 z-20 bg-slate-50 shadow-[-1px_0_0_0_#e2e8f0] dark:bg-slate-800 dark:shadow-[-1px_0_0_0_#334155]'
                        : ''
                  return (
                    <td
                      key={col.key}
                      style={getStickyLeftStyle(colMeta?.width, isFrozenLeft, col.key === 'remarks')}
                      className={`px-1 ${compact ? 'py-1.5' : 'py-2'} ${getAlignCls(col.align)} ${stickyCls} ${col.footerClassName || ''}`}
                    >
                      {col.footer ? col.footer() : null}
                    </td>
                  )
                })}
                {useFloatingActions && <td className="w-0 p-0" />}
              </tr>
            </tfoot>
          )}
        </table>
      </div>
    </>
  )
}
