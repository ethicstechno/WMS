import { useMemo, useState } from 'react'
import { Link } from 'react-router-dom'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faArrowRight, faSearch, faXmark } from '@fortawesome/free-solid-svg-icons'
import { useAuth } from '../../contexts/AuthContext'
import { resolveCardVisual, resolveRoute } from '../../common/menuMetadata'
import { WmsButton } from '../../common/WmsButton'

export function DashboardPage() {
  const { menus } = useAuth()
  const [search, setSearch] = useState('')

  const cards = useMemo(() => {
    const q = search.trim().toLowerCase()
    return menus
      .filter((m) => m.parentId > 1 && m.hasAccess)
      .sort((a, b) => a.displayRank - b.displayRank)
      .filter((m) => {
        if (!q) return true
        const visual = resolveCardVisual(m)
        return (
          (m.menuText || '').toLowerCase().includes(q) ||
          (m.controller || '').toLowerCase().includes(q) ||
          visual.badge.toLowerCase().includes(q)
        )
      })
  }, [menus, search])

  return (
    <div className="space-y-4">
      {/* Page Title & Search */}
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <h1 className="text-xl font-bold tracking-tight text-slate-900 dark:text-slate-100">Dashboard</h1>

        <div className="relative w-full shrink-0 sm:w-72 md:w-80">
          <FontAwesomeIcon
            icon={faSearch}
            className="pointer-events-none absolute left-3.5 top-1/2 -translate-y-1/2 text-xs text-slate-400 dark:text-slate-500"
          />
          <input
            type="text"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Search modules (e.g. Stock, Pallet, Report)..."
            className="h-[var(--wms-control-h)] w-full rounded-md border border-slate-300 bg-white pl-9 pr-8 text-xs text-slate-800 placeholder:text-slate-400 shadow-sm outline-none transition-all duration-150 hover:border-brand-400/70 focus:border-brand-500 focus:ring-2 focus:ring-brand-500/20 dark:border-slate-700 dark:bg-slate-900 dark:text-slate-100 dark:placeholder:text-slate-500 dark:hover:border-brand-500/60 dark:focus:border-brand-400 dark:focus:ring-brand-400/25"
          />
          {search && (
            <button
              type="button"
              aria-label="Clear search"
              onClick={() => setSearch('')}
              className="absolute right-2.5 top-1/2 -translate-y-1/2 rounded-full p-1 text-slate-400 transition hover:bg-slate-100 hover:text-slate-700 dark:hover:bg-slate-800 dark:hover:text-slate-200"
            >
              <FontAwesomeIcon icon={faXmark} className="text-xs" />
            </button>
          )}
        </div>
      </div>

      {/* Module Cards Grid */}
      <div className="grid grid-cols-1 gap-2.5 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
        {cards.map((item) => {
          const visual = resolveCardVisual(item)
          return (
            <Link
              key={`${item.formId}-${item.menuText}`}
              to={resolveRoute(item)}
              className="group flex flex-col justify-between rounded-xl border border-slate-200/90 border-t-2 border-t-brand-600 bg-white px-3.5 pb-2.5 pt-3 shadow-[0_2px_10px_-4px_rgba(15,23,42,0.08)] transition-all duration-150 ease-out hover:-translate-y-0.5 hover:border-brand-300 hover:border-t-brand-600 hover:shadow-md active:scale-[0.99] dark:border-slate-800 dark:border-t-brand-500 dark:bg-slate-900 dark:shadow-none dark:hover:border-slate-700 dark:hover:border-t-brand-500"
            >
              <div className="relative h-[64px]">
                <span className="absolute left-0 top-0 flex h-9 w-9 shrink-0 items-center justify-center rounded-lg bg-slate-50 ring-1 ring-slate-200/80 transition-all duration-300 ease-out group-hover:translate-y-[26px] group-hover:bg-brand-50 group-hover:ring-brand-200 dark:bg-slate-800 dark:ring-slate-700 dark:group-hover:bg-brand-950/60 dark:group-hover:ring-brand-500/40">
                  {visual.iconSrc ? (
                    <img src={visual.iconSrc} alt="" className={`h-5 w-5 object-contain ${visual.iconDarkClass || ''}`} />
                  ) : (
                    <FontAwesomeIcon icon={visual.icon} className="text-[16px] text-brand-600 dark:text-brand-400" />
                  )}
                </span>

                <span className="absolute right-0 top-0 rounded bg-slate-100 px-2 py-0.5 text-[10px] font-semibold uppercase tracking-wide text-slate-600 dark:bg-slate-800 dark:text-slate-300">
                  {visual.badge}
                </span>

                <h2 className="absolute left-0 right-0 top-[44px] truncate text-sm font-semibold leading-5 text-slate-800 transition-all duration-300 ease-out group-hover:-translate-y-[44px] group-hover:pr-[78px] group-hover:text-brand-600 dark:text-slate-100 dark:group-hover:text-brand-400">
                  {item.menuText}
                </h2>
              </div>

              <div className="mt-2.5 flex items-center justify-between border-t border-slate-100 pt-2 text-xs font-medium text-slate-500 transition-colors duration-150 group-hover:text-brand-600 dark:border-slate-800 dark:text-slate-400 dark:group-hover:text-brand-400">
                <span>Open module</span>
                <span className="flex h-6 w-6 items-center justify-center rounded-md bg-slate-100 text-slate-500 transition-colors duration-150 group-hover:bg-brand-600 group-hover:text-white dark:bg-slate-800 dark:text-slate-300 dark:group-hover:bg-brand-500">
                  <FontAwesomeIcon icon={faArrowRight} className="text-[10px] transition-transform duration-150 group-hover:translate-x-0.5" />
                </span>
              </div>
            </Link>
          )
        })}
      </div>

      {cards.length === 0 && (
        <div className="flex flex-col items-center justify-center gap-2 rounded-xl border border-dashed border-slate-300 bg-white px-6 py-12 text-center dark:border-slate-700 dark:bg-slate-900">
          <span className="flex h-11 w-11 items-center justify-center rounded-full bg-slate-100 text-slate-400 dark:bg-slate-800 dark:text-slate-500">
            <FontAwesomeIcon icon={faSearch} className="text-base" />
          </span>
          <p className="text-sm font-semibold text-slate-700 dark:text-slate-200">No matching modules found</p>
          <p className="text-xs text-slate-500 dark:text-slate-400">
            Try searching with another keyword like <span className="font-medium">Stock</span>,{' '}
            <span className="font-medium">Pallet</span>, or <span className="font-medium">Report</span>.
          </p>
          {search && (
            <WmsButton variant="secondary" onClick={() => setSearch('')} className="mt-1">
              Clear search
            </WmsButton>
          )}
        </div>
      )}
    </div>
  )
}
