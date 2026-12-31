import type { ReactNode } from 'react'

/**
 * Shared loading skeletons matching DataTable's shimmer style
 * (`animate-pulse` + `bg-slate-200/80` rounded bars).
 */

interface TableSkeletonRowsProps {
  columns: number
  rows?: number
  compact?: boolean
}

export function TableSkeletonRows({ columns, rows = 6, compact = false }: TableSkeletonRowsProps) {
  const cellPad = compact ? 'px-3 py-1' : 'px-3 py-2'
  return (
    <>
      {Array.from({ length: rows }).map((_, rowIdx) => (
        <tr key={`sk-row-${rowIdx}`} className="animate-pulse leading-none">
          {Array.from({ length: columns }).map((__, colIdx) => {
            const widthCls = colIdx === 0 ? 'w-14' : colIdx % 3 === 0 ? 'w-20' : colIdx % 2 === 0 ? 'w-24' : 'w-28'
            return (
              <td key={`sk-col-${colIdx}`} className={`${cellPad} align-middle`}>
                <div className={`block h-3.5 max-w-full rounded bg-slate-200/80 dark:bg-slate-700 ${widthCls}`} />
              </td>
            )
          })}
        </tr>
      ))}
    </>
  )
}

interface FormSkeletonProps {
  fields?: number
  showTable?: boolean
  tableColumns?: number
  tableRows?: number
}

export function FormSkeleton({
  fields = 6,
  showTable = false,
  tableColumns = 6,
  tableRows = 5,
}: FormSkeletonProps) {
  return (
    <div className="space-y-3" aria-busy="true" aria-label="Loading">
      <div className="animate-pulse rounded-xl border border-slate-200/90 border-t-2 border-t-brand-600 bg-white shadow-[0_2px_10px_-4px_rgba(15,23,42,0.08)] dark:border-slate-800 dark:border-t-brand-500 dark:bg-slate-900 dark:shadow-none">
        <div className="flex items-center justify-between border-b border-slate-200 px-3 py-2 dark:border-slate-700">
          <div className="h-4 w-44 rounded bg-slate-200/80 dark:bg-slate-700" />
          <div className="h-3.5 w-32 rounded bg-slate-200/80 dark:bg-slate-700" />
        </div>
        <div className="grid grid-cols-1 gap-x-3 gap-y-3 p-3 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
          {Array.from({ length: fields }).map((_, idx) => (
            <div key={`sk-field-${idx}`} className="space-y-1.5">
              <div className="h-3 w-20 rounded bg-slate-200/80 dark:bg-slate-700" />
              <div className="h-8 w-full rounded-md bg-slate-200/80 dark:bg-slate-700" />
            </div>
          ))}
        </div>
      </div>

      {showTable && (
        <div className="animate-pulse rounded-xl border border-slate-200/90 border-t-2 border-t-brand-600 bg-white shadow-[0_2px_10px_-4px_rgba(15,23,42,0.08)] dark:border-slate-800 dark:border-t-brand-500 dark:bg-slate-900 dark:shadow-none">
          <div className="flex items-center justify-between border-b border-slate-200 px-3 py-2 dark:border-slate-700">
            <div className="h-4 w-40 rounded bg-slate-200/80 dark:bg-slate-700" />
            <div className="h-6 w-24 rounded bg-slate-200/80 dark:bg-slate-700" />
          </div>
          <div className="overflow-hidden">
            <table className="w-full text-left text-xs">
              <thead className="border-b border-slate-200 bg-slate-50 dark:border-slate-700 dark:bg-slate-800/80">
                <tr>
                  {Array.from({ length: tableColumns }).map((_, colIdx) => (
                    <th key={`sk-th-${colIdx}`} className="px-3 py-2.5">
                      <div className="h-3 w-16 rounded bg-slate-200/80 dark:bg-slate-700" />
                    </th>
                  ))}
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100 dark:divide-slate-800">
                <TableSkeletonRows columns={tableColumns} rows={tableRows} />
              </tbody>
            </table>
          </div>
        </div>
      )}
    </div>
  )
}

export function DashboardSkeleton() {
  return (
    <div className="space-y-4" aria-busy="true" aria-label="Loading dashboard">
      {/* Page Title & Search Skeleton */}
      <div className="flex animate-pulse flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div className="h-7 w-32 rounded bg-slate-200/80 dark:bg-slate-700" />
        <div className="h-[var(--wms-control-h)] w-full shrink-0 rounded-md bg-slate-200/80 dark:bg-slate-700 sm:w-72 md:w-80" />
      </div>

      {/* Module Cards Grid Skeleton */}
      <div className="grid grid-cols-1 gap-2.5 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
        {Array.from({ length: 12 }).map((_, idx) => (
          <div
            key={`sk-card-${idx}`}
            className="animate-pulse rounded-xl border border-slate-200/90 border-t-2 border-t-brand-600 bg-white px-3.5 pb-2.5 pt-3 shadow-[0_2px_10px_-4px_rgba(15,23,42,0.08)] dark:border-slate-800 dark:border-t-brand-500 dark:bg-slate-900 dark:shadow-none"
          >
            <div className="flex items-start justify-between gap-2">
              <div className="h-9 w-9 shrink-0 rounded-lg bg-slate-200/80 dark:bg-slate-700" />
              <div className="h-4 w-16 rounded bg-slate-200/80 dark:bg-slate-700" />
            </div>
            <div className="mt-2.5 h-4 w-36 max-w-full rounded bg-slate-200/80 dark:bg-slate-700" />
            <div className="mt-2.5 flex items-center justify-between border-t border-slate-100 pt-2 dark:border-slate-800">
              <div className="h-3 w-20 rounded bg-slate-200/80 dark:bg-slate-700" />
              <div className="h-6 w-6 rounded-md bg-slate-200/80 dark:bg-slate-700" />
            </div>
          </div>
        ))}
      </div>
    </div>
  )
}

export function PageSkeleton() {
  return (
    <div aria-busy="true" aria-label="Loading page">
      <FormSkeleton fields={4} showTable tableColumns={5} tableRows={6} />
    </div>
  )
}

export function AppShellSkeleton({ children }: { children: ReactNode }) {
  return (
    <div className="flex h-[100dvh] overflow-hidden bg-slate-50 dark:bg-[#0b1120]" aria-busy="true" aria-label="Loading application">
      {/* Desktop Sidebar Skeleton */}
      <aside className="hidden w-64 shrink-0 flex-col border-r border-slate-200 bg-white dark:border-slate-800 dark:bg-slate-900 lg:flex">
        <div className="flex h-14 items-center justify-center border-b border-slate-200 px-4 dark:border-slate-800">
          <div className="h-7 w-28 animate-pulse rounded bg-slate-200/80 dark:bg-slate-700" />
        </div>
        <div className="flex-1 space-y-2.5 p-3">
          {Array.from({ length: 6 }).map((_, i) => (
            <div key={`sk-nav-${i}`} className="h-9 w-full animate-pulse rounded-lg bg-slate-100 dark:bg-slate-800" />
          ))}
        </div>
        <div className="border-t border-slate-200 p-3 dark:border-slate-800">
          <div className="h-9 w-full animate-pulse rounded-lg bg-slate-100 dark:bg-slate-800" />
        </div>
      </aside>

      {/* Main Column Skeleton */}
      <div className="flex min-w-0 flex-1 flex-col">
        <header className="flex h-14 shrink-0 items-center justify-between border-b border-slate-200 bg-white px-4 dark:border-slate-800 dark:bg-slate-900">
          <div className="flex items-center gap-3">
            <div className="h-6 w-6 animate-pulse rounded bg-slate-200/80 dark:bg-slate-700 lg:hidden" />
            <div className="h-4 w-56 max-w-[50vw] animate-pulse rounded bg-slate-200/80 dark:bg-slate-700" />
          </div>
          <div className="flex items-center gap-2">
            <div className="hidden h-4 w-20 animate-pulse rounded bg-slate-200/80 dark:bg-slate-700 sm:block" />
            <div className="h-8 w-8 animate-pulse rounded-full bg-slate-200/80 dark:bg-slate-700" />
          </div>
        </header>
        <main className="flex-1 overflow-y-auto p-3 sm:p-4">{children}</main>
      </div>
    </div>
  )
}
