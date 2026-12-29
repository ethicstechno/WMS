import { useMemo, useState } from 'react'
import { Link } from 'react-router-dom'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faArrowRight, faSearch, faXmark } from '@fortawesome/free-solid-svg-icons'
import { useAuth } from '../../contexts/AuthContext'
import { resolveCardVisual, resolveRoute } from '../../common/menuMetadata'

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
        <h1 className="text-xl font-bold tracking-tight text-slate-900">Dashboard</h1>

        <div className="relative w-full shrink-0 sm:w-72 md:w-80">
          <FontAwesomeIcon
            icon={faSearch}
            className="pointer-events-none absolute left-3.5 top-1/2 -translate-y-1/2 text-xs text-slate-400"
          />
          <input
            type="text"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Search modules (e.g. Stock, Pallet, Report)..."
            className="h-9 w-full rounded-full border border-slate-200 bg-white pl-9 pr-8 text-xs text-slate-800 placeholder:text-slate-400 shadow-sm outline-none transition focus:border-brand-400 focus:ring-2 focus:ring-brand-500/15 sm:text-[13px]"
          />
          {search && (
            <button
              type="button"
              aria-label="Clear search"
              onClick={() => setSearch('')}
              className="absolute right-2.5 top-1/2 -translate-y-1/2 rounded-full p-1 text-slate-400 transition hover:bg-slate-100 hover:text-slate-700"
            >
              <FontAwesomeIcon icon={faXmark} className="text-xs" />
            </button>
          )}
        </div>
      </div>

      {/* Module Cards Grid */}
      <div className="grid grid-cols-1 gap-3.5 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
        {cards.map((item) => {
          const visual = resolveCardVisual(item)
          return (
            <Link
              key={`${item.formId}-${item.menuText}`}
              to={resolveRoute(item)}
              className="group flex flex-col justify-between rounded-xl border border-slate-200/90 bg-white px-4 pb-3.5 pt-4 shadow-[0_1px_2px_rgba(15,23,42,0.04)] transition-all duration-150 hover:-translate-y-0.5 hover:border-brand-300/80 hover:shadow-md"
            >
              <div>
                <div className="flex items-start justify-between gap-2">
                  <span className={`flex h-10 w-10 shrink-0 items-center justify-center rounded-lg ${visual.tone}`}>
                    <FontAwesomeIcon icon={visual.icon} className="text-[17px]" />
                  </span>
                  <span className="rounded-full bg-slate-100 px-2.5 py-0.5 text-[10px] font-semibold uppercase tracking-wide text-slate-600">
                    {visual.badge}
                  </span>
                </div>
                <h2 className="mt-3 text-sm font-semibold leading-snug text-slate-800 transition-colors group-hover:text-[#0e4ca1]">
                  {item.menuText}
                </h2>
              </div>

              <div className="mt-4 flex items-center justify-between border-t border-slate-100 pt-2.5 text-xs font-medium text-slate-500 transition-colors group-hover:text-[#0e4ca1]">
                <span>Open module</span>
                <FontAwesomeIcon icon={faArrowRight} className="text-[11px] transition-transform group-hover:translate-x-1" />
              </div>
            </Link>
          )
        })}
      </div>

      {cards.length === 0 && (
        <div className="flex flex-col items-center justify-center gap-2 rounded-xl border border-dashed border-slate-300 bg-white px-6 py-12 text-center">
          <span className="flex h-11 w-11 items-center justify-center rounded-full bg-slate-100 text-slate-400">
            <FontAwesomeIcon icon={faSearch} className="text-base" />
          </span>
          <p className="text-sm font-semibold text-slate-700">No matching modules found</p>
          <p className="text-xs text-slate-500">
            Try searching with another keyword like <span className="font-medium">Stock</span>,{' '}
            <span className="font-medium">Pallet</span>, or <span className="font-medium">Report</span>.
          </p>
          {search && (
            <button
              type="button"
              onClick={() => setSearch('')}
              className="mt-1 rounded-md border border-slate-300 bg-white px-3 py-1.5 text-xs font-semibold text-slate-700 transition hover:bg-slate-50"
            >
              Clear search
            </button>
          )}
        </div>
      )}
    </div>
  )
}
