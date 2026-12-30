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
            className="h-9 w-full rounded-full border border-slate-200/90 bg-white/90 pl-9 pr-8 text-xs text-slate-800 placeholder:text-slate-400 shadow-sm backdrop-blur-sm outline-none transition-all duration-200 focus:border-brand-400 focus:bg-white focus:ring-4 focus:ring-brand-500/15 dark:border-slate-700 dark:bg-slate-900/90 dark:text-slate-100 dark:placeholder:text-slate-500 dark:focus:border-brand-400 dark:focus:ring-brand-500/20 sm:text-[13px]"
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
      <div className="grid grid-cols-1 gap-3.5 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
        {cards.map((item) => {
          const visual = resolveCardVisual(item)
          return (
            <Link
              key={`${item.formId}-${item.menuText}`}
              to={resolveRoute(item)}
              className={`group relative flex flex-col justify-between overflow-hidden rounded-xl border border-slate-300/70 px-4 pb-3.5 pt-4 shadow-[0_2px_10px_-4px_rgba(15,23,42,0.08)] ring-1 ring-inset ring-white/70 transition-all duration-300 ease-out hover:-translate-y-1.5 hover:scale-[1.02] hover:border-brand-300 hover:shadow-[0_18px_36px_-12px_theme(colors.brand.600/28%)] hover:ring-2 hover:ring-brand-400/35 active:scale-[0.98] dark:border-slate-700/80 dark:ring-white/5 dark:shadow-none dark:hover:shadow-[0_18px_36px_-12px_theme(colors.brand.500/32%)] dark:hover:ring-brand-500/40 ${visual.cardTone}`}
            >
              {/* Soft corner glow orb on hover */}
              <span
                aria-hidden="true"
                className="pointer-events-none absolute -right-8 -top-8 h-24 w-24 rounded-full bg-brand-400/25 opacity-0 blur-2xl transition-all duration-500 ease-out group-hover:scale-150 group-hover:opacity-100 dark:bg-brand-500/25"
              />

              {/* Glossy shimmer sweep on hover */}
              <span
                aria-hidden="true"
                className="pointer-events-none absolute inset-0 -translate-x-full bg-gradient-to-r from-transparent via-white/55 to-transparent transition-transform duration-700 ease-out group-hover:translate-x-full dark:via-white/15"
              />

              {/* Animated top gradient bar */}
              <span
                aria-hidden="true"
                className="pointer-events-none absolute inset-x-0 top-0 h-[3px] origin-left scale-x-0 bg-gradient-to-r from-brand-700 via-brand-500 to-brand-400 transition-transform duration-300 ease-out group-hover:scale-x-100"
              />

              <div className="relative z-10">
                <div className="flex items-start justify-between gap-2">
                  <span className={`flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-white shadow-sm ring-1 ring-slate-200/70 transition-all duration-300 ease-out group-hover:-rotate-6 group-hover:scale-110 group-hover:shadow-md dark:bg-white/10 dark:ring-white/10 ${visual.tone}`}>
                    {visual.iconSrc ? (
                      <img src={visual.iconSrc} alt="" className={`h-5 w-5 object-contain ${visual.iconDarkClass || ''}`} />
                    ) : (
                      <FontAwesomeIcon icon={visual.icon} className="text-[17px] text-rose-500 dark:text-rose-400" />
                    )}
                  </span>
                  <span className="rounded-full bg-white/85 px-2.5 py-0.5 text-[10px] font-semibold uppercase tracking-wide text-slate-600 ring-1 ring-slate-200/60 transition-all duration-200 group-hover:bg-white group-hover:text-slate-900 group-hover:shadow-sm dark:bg-slate-800/80 dark:text-slate-300 dark:ring-slate-700 dark:group-hover:bg-slate-800 dark:group-hover:text-white">
                    {visual.badge}
                  </span>
                </div>
                <h2 className="mt-3.5 text-sm font-semibold leading-snug text-slate-800 transition-colors duration-200 group-hover:text-brand-600 dark:text-slate-100 dark:group-hover:text-brand-400">
                  {item.menuText}
                </h2>
              </div>

              <div className="relative z-10 mt-4 flex items-center justify-between pt-2 text-xs font-medium text-slate-500 transition-colors duration-200 group-hover:text-brand-600 dark:text-slate-400 dark:group-hover:text-brand-400">
                <span className="transition-transform duration-200 group-hover:translate-x-0.5">Open module</span>
                <span className="flex h-7 w-7 items-center justify-center rounded-full bg-white/90 text-slate-500 shadow-sm ring-1 ring-slate-200/60 transition-all duration-300 ease-out group-hover:scale-110 group-hover:bg-gradient-to-tr group-hover:from-brand-500 group-hover:to-brand-700 group-hover:text-white group-hover:shadow-md group-hover:ring-transparent dark:bg-slate-800 dark:text-slate-300 dark:ring-slate-700">
                  <FontAwesomeIcon icon={faArrowRight} className="text-[10px] transition-transform duration-300 group-hover:-rotate-45" />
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
