import { ReactNode, useMemo } from 'react'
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
}: ResponsiveDetailTableProps<TRow>) {
  const { detailColumns } = useControlSetting(controller)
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
  const bodyCols = effectiveColumns.filter(
    (c) => c.mobile !== 'primary' && c.mobile !== 'action' && c.mobile !== 'hide'
  )

  const hasFooter = effectiveColumns.some((c) => typeof c.footer === 'function')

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
      <div className={`${scrollClassName} hidden md:block`}>
        <table className={`w-full text-left text-xs ${tableClassName}`}>
          <thead className="wms-detail-thead">
            <tr className="select-none whitespace-nowrap">
              {effectiveColumns.map((col) => {
                const sortable = Boolean(col.sortKey && onSort)
                const colMeta = detailColumns[col.key]
                const isFrozenLeft = col.sticky === 'left' || Boolean(colMeta?.frozen)
                const stickyCls =
                  isFrozenLeft
                    ? 'md:sticky md:left-0 md:z-40 md:bg-slate-50 md:shadow-[1px_0_0_0_#e2e8f0] dark:md:bg-slate-800 dark:md:shadow-[1px_0_0_0_#334155]'
                    : col.sticky === 'right'
                      ? 'sticky right-0 z-40 bg-slate-50 shadow-[-1px_0_0_0_#e2e8f0] dark:bg-slate-800 dark:shadow-[-1px_0_0_0_#334155]'
                      : ''
                return (
                  <th
                    key={col.key}
                    onClick={sortable ? () => onSort!(col.sortKey!) : undefined}
                    style={colMeta?.width ? { width: colMeta.width, minWidth: colMeta.width } : undefined}
                    className={`px-3 py-2.5 ${getAlignCls(col.align)} ${sortable ? 'cursor-pointer hover:bg-slate-100 dark:hover:bg-slate-700/70' : ''
                      } ${stickyCls} ${col.headerClassName || ''}`}
                  >
                    {col.headerNode ?? col.header}
                    {col.required ? <span className="ml-0.5 text-rose-500">*</span> : null}
                    {sortable && renderSortIcon ? renderSortIcon(col.sortKey!) : null}
                  </th>
                )
              })}
            </tr>
          </thead>

          <tbody className="divide-y divide-slate-100 dark:divide-slate-800">
            {loading &&
              Array.from({ length: loadingRows }).map((_, rIdx) => (
                <tr key={`sk-row-${rIdx}`} className="animate-pulse">
                  {effectiveColumns.map((col, cIdx) => (
                    <td key={col.key} className="px-3 py-2.5">
                      <div className={`h-3.5 rounded bg-slate-200/80 dark:bg-slate-700 ${cIdx === 0 ? 'w-32' : 'w-16'}`} />
                    </td>
                  ))}
                </tr>
              ))}

            {!loading && rows.map(({ row, origIdx }) => (
              <tr
                key={rowKey(row, origIdx)}
                onClick={onRowClick ? () => onRowClick(row, origIdx) : undefined}
                className={`group transition-all duration-150 ${rowClassName ? rowClassName(row, origIdx) : 'bg-white hover:bg-brand-50/60 hover:shadow-[inset_3px_0_0_0_#2563eb] dark:bg-slate-900 dark:hover:bg-brand-950/35 dark:hover:shadow-[inset_3px_0_0_0_#3b82f6]'}`}
              >
                {effectiveColumns.map((col) => {
                  const colMeta = detailColumns[col.key]
                  const isFrozenLeft = col.sticky === 'left' || Boolean(colMeta?.frozen)
                  const stickyCls =
                    isFrozenLeft
                      ? 'bg-inherit md:sticky md:left-0 md:z-10 md:shadow-[1px_0_0_0_#e2e8f0] dark:md:shadow-[1px_0_0_0_#334155]'
                      : col.sticky === 'right'
                        ? 'sticky right-0 z-10 bg-inherit shadow-[-1px_0_0_0_#e2e8f0] dark:shadow-[-1px_0_0_0_#334155]'
                        : ''
                  return (
                    <td
                      key={col.key}
                      style={colMeta?.width ? { width: colMeta.width, minWidth: colMeta.width } : undefined}
                      className={`px-3 py-2 ${getAlignCls(col.align)} ${stickyCls} ${col.cellClassName || ''}`}
                    >
                      {col.render(row, origIdx)}
                    </td>
                  )
                })}
              </tr>
            ))}

            {!loading && rows.length === 0 && (
              <tr>
                <td colSpan={effectiveColumns.length} className="px-3 py-10 text-center">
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
                {effectiveColumns.map((col) => {
                  const colMeta = detailColumns[col.key]
                  const isFrozenLeft = col.sticky === 'left' || Boolean(colMeta?.frozen)
                  const stickyCls =
                    isFrozenLeft
                      ? 'bg-slate-50 md:sticky md:left-0 md:z-20 md:shadow-[1px_0_0_0_#e2e8f0] dark:bg-slate-800 dark:md:shadow-[1px_0_0_0_#334155]'
                      : col.sticky === 'right'
                        ? 'sticky right-0 z-20 bg-slate-50 shadow-[-1px_0_0_0_#e2e8f0] dark:bg-slate-800 dark:shadow-[-1px_0_0_0_#334155]'
                        : ''
                  return (
                    <td
                      key={col.key}
                      style={colMeta?.width ? { width: colMeta.width, minWidth: colMeta.width } : undefined}
                      className={`px-3 py-2.5 ${getAlignCls(col.align)} ${stickyCls} ${col.footerClassName || ''}`}
                    >
                      {col.footer ? col.footer() : null}
                    </td>
                  )
                })}
              </tr>
            </tfoot>
          )}
        </table>
      </div>
    </>
  )
}
