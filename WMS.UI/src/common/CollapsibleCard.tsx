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
    <div className="rounded-md border border-slate-300 border-t-2 border-t-brand-600 bg-white shadow-sm">
      <div
        className={`flex flex-wrap items-center gap-2 bg-slate-50/70 px-3.5 py-1.5 ${collapsed ? '' : 'border-b border-slate-200'
          }`}
      >
        <h3 className="shrink-0 text-xs font-bold uppercase tracking-wide text-slate-800">
          {title}
        </h3>

        {!collapsed && headerCenter && (
          <div className="order-last flex w-full min-w-0 items-center gap-1.5 sm:order-none sm:w-auto sm:min-w-[200px] sm:flex-1">
            {headerCenter}
          </div>
        )}

        {collapsed && collapsedSummary && (
          <div className="min-w-0 flex-1 truncate text-xs text-slate-500">
            {collapsedSummary}
          </div>
        )}

        <button
          type="button"
          tabIndex={-1}
          onClick={() => setCollapsed((c) => !c)}
          title={collapsed ? 'Expand section' : 'Minimize section'}
          aria-expanded={!collapsed}
          className="ml-auto inline-flex h-6 w-6 shrink-0 items-center justify-center rounded border border-slate-200 bg-white text-[10px] text-slate-500 transition hover:border-brand-300 hover:bg-brand-50 hover:text-brand-600"
        >
          <FontAwesomeIcon icon={collapsed ? faPlus : faMinus} />
        </button>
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
    <div className="flex min-w-0 flex-wrap items-center gap-x-2 text-xs text-slate-600">
      <span className="hidden text-slate-300 sm:inline">|</span>
      <span className="truncate">
        <span className="font-medium text-slate-500">Company:</span>{' '}
        <span className="font-semibold text-slate-800">{companyName || '—'}</span>
      </span>
      <span className="text-slate-300">•</span>
      <span className="truncate">
        <span className="font-medium text-slate-500">Branch:</span>{' '}
        <span className="font-semibold text-slate-800">{branchName || '—'}</span>
      </span>
    </div>
  )
}
