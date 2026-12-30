import { ReactNode, useState } from 'react'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faMinus, faPlus } from '@fortawesome/free-solid-svg-icons'

interface CollapsibleCardProps {
  title: string
  /** Optional inline content placed next to the title (e.g. search bar + QR button) */
  headerCenter?: ReactNode
  /** Optional compact summary shown in the header bar when collapsed (or always if alwaysShowSummary) */
  collapsedSummary?: ReactNode
  /** Start collapsed? Default false */
  defaultCollapsed?: boolean
  /** Body padding class (default 'px-3.5 py-2.5'; use '' for flush tables) */
  bodyClassName?: string
  children: ReactNode
}

export function CollapsibleCard({
  title,
  headerCenter,
  collapsedSummary,
  defaultCollapsed = false,
  bodyClassName = 'px-3.5 py-2.5',
  children,
}: CollapsibleCardProps) {
  const [collapsed, setCollapsed] = useState(defaultCollapsed)

  return (
    <div className="rounded-xl border border-slate-200/90 border-t-2 border-t-brand-600 bg-white shadow-[0_2px_10px_-4px_rgba(15,23,42,0.08)] transition-shadow duration-200 hover:shadow-md dark:border-slate-800 dark:border-t-brand-500 dark:bg-slate-900 dark:shadow-none">
      <div
        className={`flex flex-wrap items-center gap-2 rounded-t-xl bg-slate-50/60 px-4 py-2 dark:bg-slate-800/50 ${collapsed ? 'rounded-b-xl' : 'border-b border-slate-100 dark:border-slate-800'
          }`}
      >
        <h3 className="shrink-0 text-xs font-bold uppercase tracking-wide text-slate-800 dark:text-slate-100">
          {title}
        </h3>

        {!collapsed && headerCenter && (
          <div className="order-last flex w-full min-w-0 items-center gap-1.5 sm:order-none sm:w-auto sm:min-w-[200px] sm:flex-1">
            {headerCenter}
          </div>
        )}

        {collapsed && collapsedSummary && (
          <div className="min-w-0 flex-1 truncate text-xs text-slate-500 dark:text-slate-400">
            {collapsedSummary}
          </div>
        )}

        <span
          role="button"
          tabIndex={-1}
          onClick={() => setCollapsed((c) => !c)}
          onKeyDown={(e) => {
            if (e.key === 'Enter' || e.key === ' ') {
              e.preventDefault()
              setCollapsed((c) => !c)
            }
          }}
          title={collapsed ? 'Expand section' : 'Minimize section'}
          aria-expanded={!collapsed}
          className="ml-auto inline-flex h-6 w-6 shrink-0 cursor-pointer select-none items-center justify-center rounded border border-slate-200 bg-white text-[10px] text-slate-500 transition-all duration-150 hover:scale-110 hover:border-brand-300 hover:bg-brand-50 hover:text-brand-600 active:scale-95 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-300 dark:hover:border-brand-500/60 dark:hover:bg-slate-700 dark:hover:text-brand-400"
        >
          <FontAwesomeIcon icon={collapsed ? faPlus : faMinus} />
        </span>
      </div>

      {!collapsed && <div className={bodyClassName}>{children}</div>}
    </div>
  )
}

export function CardCompanyBranch({
  companyName,
  branchName,
}: {
  companyName?: string
  branchName?: string
}) {
  return (
    <div className="flex min-w-0 flex-wrap items-center gap-x-2 text-xs text-slate-600 dark:text-slate-300">
      <span className="hidden text-slate-300 dark:text-slate-600 sm:inline">|</span>
      <span className="truncate">
        <span className="font-medium text-slate-500 dark:text-slate-400">Company:</span>{' '}
        <span className="font-semibold text-slate-800 dark:text-slate-100">{companyName || '—'}</span>
      </span>
      <span className="text-slate-300 dark:text-slate-600">•</span>
      <span className="truncate">
        <span className="font-medium text-slate-500 dark:text-slate-400">Branch:</span>{' '}
        <span className="font-semibold text-slate-800 dark:text-slate-100">{branchName || '—'}</span>
      </span>
    </div>
  )
}
