import { ReactNode } from 'react'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faQrcode } from '@fortawesome/free-solid-svg-icons'

export interface DetailColumn<TRow> {
  key: string
  header: string
  headerNode?: ReactNode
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
  const primaryCol = columns.find((c) => c.mobile === 'primary')
  const actionCol = columns.find((c) => c.mobile === 'action')
  const bodyCols = columns.filter(
    (c) => c.mobile !== 'primary' && c.mobile !== 'action' && c.mobile !== 'hide'
  )

  const hasFooter = columns.some((c) => typeof c.footer === 'function')

  const getAlignCls = (align?: 'left' | 'right' | 'center') =>
    align === 'right' ? 'text-right' : align === 'center' ? 'text-center' : 'text-left'

  return (
    <>
      {/* Mobile Card View (< md) */}
      <div className="space-y-2.5 p-2.5 md:hidden">
        {loading &&
          Array.from({ length: loadingRows }).map((_, i) => (
            <div key={`sk-card-${i}`} className="animate-pulse space-y-2.5 rounded-lg border border-slate-200 bg-white p-3">
              <div className="h-3 w-20 rounded bg-slate-200/80" />
              <div className="h-8 w-full rounded-md bg-slate-200/80" />
              <div className="grid grid-cols-2 gap-2">
                <div className="h-8 rounded-md bg-slate-200/80" />
                <div className="h-8 rounded-md bg-slate-200/80" />
              </div>
            </div>
          ))}

        {!loading && rows.map(({ row, origIdx }) => (
          <div
            key={rowKey(row, origIdx)}
            onClick={onRowClick ? () => onRowClick(row, origIdx) : undefined}
            className={`space-y-2.5 rounded-lg border border-slate-200 p-3 shadow-[0_1px_2px_rgba(15,23,42,0.04)] ${rowClassName ? rowClassName(row, origIdx) : 'bg-white'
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
                    </label>
                    {col.render(row, origIdx)}
                  </div>
                ))}
              </div>
            )}
          </div>
        ))}

        {!loading && rows.length === 0 && (
          <div className="flex flex-col items-center gap-1.5 rounded-lg border border-dashed border-slate-300 bg-slate-50/50 px-3 py-8 text-center text-slate-400">
            <span className="flex h-10 w-10 items-center justify-center rounded-full bg-slate-100 text-slate-400">
              <FontAwesomeIcon icon={emptyIcon} className="text-base" />
            </span>
            <p className="text-xs font-semibold text-slate-600">{emptyTitle}</p>
            <p className="text-[11px] text-slate-400">{emptyHint}</p>
          </div>
        )}

        {(mobileSummaryLeft || mobileSummaryRight) && (
          <div className="flex items-center justify-between rounded-lg border border-slate-200 bg-slate-50 px-3 py-2 text-xs">
            <span className="font-semibold text-slate-600">{mobileSummaryLeft}</span>
            <span className="font-bold text-slate-900 tabular-nums">{mobileSummaryRight}</span>
          </div>
        )}
      </div>

      {/* Desktop / Tablet Table View (md+) */}
      <div className={`${scrollClassName} hidden md:block`}>
        <table className={`w-full text-left text-xs ${tableClassName}`}>
          <thead className="wms-detail-thead">
            <tr className="select-none whitespace-nowrap">
              {columns.map((col) => {
                const sortable = Boolean(col.sortKey && onSort)
                const stickyCls =
                  col.sticky === 'left'
                    ? 'md:sticky md:left-0 md:z-20 md:bg-slate-50 md:shadow-[1px_0_0_0_#e2e8f0]'
                    : col.sticky === 'right'
                      ? 'sticky right-0 z-20 bg-slate-50 shadow-[-1px_0_0_0_#e2e8f0]'
                      : ''
                return (
                  <th
                    key={col.key}
                    onClick={sortable ? () => onSort!(col.sortKey!) : undefined}
                    className={`px-3 py-2.5 ${getAlignCls(col.align)} ${sortable ? 'cursor-pointer hover:bg-slate-100' : ''
                      } ${stickyCls} ${col.headerClassName || ''}`}
                  >
                    {col.headerNode ?? col.header}
                    {sortable && renderSortIcon ? renderSortIcon(col.sortKey!) : null}
                  </th>
                )
              })}
            </tr>
          </thead>

          <tbody className="divide-y divide-slate-100">
            {loading &&
              Array.from({ length: loadingRows }).map((_, rIdx) => (
                <tr key={`sk-row-${rIdx}`} className="animate-pulse">
                  {columns.map((col, cIdx) => (
                    <td key={col.key} className="px-3 py-2.5">
                      <div className={`h-3.5 rounded bg-slate-200/80 ${cIdx === 0 ? 'w-32' : 'w-16'}`} />
                    </td>
                  ))}
                </tr>
              ))}

            {!loading && rows.map(({ row, origIdx }) => (
              <tr
                key={rowKey(row, origIdx)}
                onClick={onRowClick ? () => onRowClick(row, origIdx) : undefined}
                className={`group ${rowClassName ? rowClassName(row, origIdx) : 'bg-white hover:bg-slate-50/70'}`}
              >
                {columns.map((col) => {
                  const stickyCls =
                    col.sticky === 'left'
                      ? 'bg-white group-hover:bg-slate-50/70 md:sticky md:left-0 md:z-10 md:shadow-[1px_0_0_0_#e2e8f0]'
                      : col.sticky === 'right'
                        ? 'sticky right-0 z-10 bg-white group-hover:bg-slate-50/70 shadow-[-1px_0_0_0_#e2e8f0]'
                        : ''
                  return (
                    <td
                      key={col.key}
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
                <td colSpan={columns.length} className="px-3 py-10 text-center">
                  <div className="mx-auto flex max-w-xs flex-col items-center gap-1.5 text-slate-400">
                    <span className="flex h-10 w-10 items-center justify-center rounded-full bg-slate-100 text-slate-400">
                      <FontAwesomeIcon icon={emptyIcon} className="text-base" />
                    </span>
                    <p className="text-xs font-semibold text-slate-600">{emptyTitle}</p>
                    <p className="text-[11px] text-slate-400">{emptyHint}</p>
                  </div>
                </td>
              </tr>
            )}
          </tbody>

          {hasFooter && (
            <tfoot className="wms-detail-tfoot">
              <tr>
                {columns.map((col) => {
                  const stickyCls =
                    col.sticky === 'left'
                      ? 'bg-slate-50 md:sticky md:left-0 md:z-20 md:shadow-[1px_0_0_0_#e2e8f0]'
                      : col.sticky === 'right'
                        ? 'sticky right-0 z-20 bg-slate-50 shadow-[-1px_0_0_0_#e2e8f0]'
                        : ''
                  return (
                    <td
                      key={col.key}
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
