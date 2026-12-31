import { useEffect, useRef, useState } from 'react'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faChevronDown, faSearch, faTimes } from '@fortawesome/free-solid-svg-icons'

export interface MultiSelectOption {
  value: string | number
  displayName: string
}

interface MultiSelectDropdownProps {
  label: string
  options: MultiSelectOption[]
  selectedIds: number[]
  onToggle: (id: number) => void
  placeholder?: string
  searchPlaceholder?: string
  className?: string
  disabled?: boolean
}

/**
 * Reusable Select2-style searchable multi-select dropdown with chips and keyboard navigation.
 */
export function MultiSelectDropdown({
  label,
  options,
  selectedIds,
  onToggle,
  placeholder = 'Please Select',
  searchPlaceholder = 'Search...',
  className = '',
  disabled = false,
}: MultiSelectDropdownProps) {
  const [open, setOpen] = useState(false)
  const [search, setSearch] = useState('')
  const [activeIdx, setActiveIdx] = useState(0)
  const wrapRef = useRef<HTMLDivElement>(null)
  const triggerRef = useRef<HTMLDivElement>(null)
  const optionRefs = useRef<(HTMLButtonElement | null)[]>([])

  useEffect(() => {
    const onOutside = (e: MouseEvent) => {
      if (wrapRef.current && !wrapRef.current.contains(e.target as Node)) {
        setOpen(false)
      }
    }
    document.addEventListener('mousedown', onOutside)
    return () => document.removeEventListener('mousedown', onOutside)
  }, [])

  useEffect(() => {
    if (disabled) setOpen(false)
  }, [disabled])

  const filtered = options.filter(
    (d) =>
      Number(d.value) > 0 &&
      d.displayName.toLowerCase().includes(search.trim().toLowerCase())
  )

  return (
    <div ref={wrapRef} className={`relative ${className}`}>
      <label className="wms-label">{label}</label>
      <div
        ref={triggerRef}
        role="combobox"
        tabIndex={disabled ? -1 : 0}
        aria-expanded={open && !disabled}
        aria-disabled={disabled}
        onClick={() => !disabled && setOpen((o) => !o)}
        onKeyDown={(e) => {
          if (disabled) return
          if (e.key === 'Enter' || e.key === ' ' || e.key === 'ArrowDown') {
            e.preventDefault()
            setOpen(true)
            setActiveIdx(0)
          } else if (e.key === 'Escape' && open) {
            e.preventDefault()
            setOpen(false)
          }
        }}
        className={`flex min-h-[var(--wms-control-h)] w-full flex-wrap items-center gap-1 rounded-md border border-slate-300 px-2.5 py-0.5 text-xs outline-none transition dark:border-slate-700 ${
          disabled
            ? 'cursor-not-allowed bg-slate-100 text-slate-500 dark:bg-slate-800/60 dark:text-slate-400'
            : 'cursor-pointer bg-white focus:border-brand-500 focus:ring-1 focus:ring-brand-500 focus-within:border-brand-500 dark:bg-slate-950/70 dark:text-slate-100 dark:focus:border-brand-400'
        }`}
      >
        {selectedIds.length === 0 && (
          <span className="px-1 text-slate-400 dark:text-slate-500">{placeholder}</span>
        )}
        {selectedIds.map((idNum) => {
          const item = options.find((d) => Number(d.value) === idNum)
          return (
            <span
              key={idNum}
              className={`inline-flex items-center gap-1 rounded px-2 py-0.5 text-[11px] font-medium text-white ${
                disabled ? 'bg-brand-600/70' : 'bg-brand-600'
              }`}
            >
              {!disabled && (
                <button
                  type="button"
                  tabIndex={-1}
                  onClick={(e) => {
                    e.stopPropagation()
                    onToggle(idNum)
                  }}
                  className="hover:text-brand-200"
                >
                  <FontAwesomeIcon icon={faTimes} className="text-[9px]" />
                </button>
              )}
              {item?.displayName || idNum}
            </span>
          )
        })}
        <FontAwesomeIcon
          icon={faChevronDown}
          className={`ml-auto mr-1 text-[10px] text-slate-400 transition dark:text-slate-500 ${open && !disabled ? 'rotate-180' : ''}`}
        />
      </div>

      {open && !disabled && (
        <div className="absolute left-0 right-0 z-50 mt-1 overflow-hidden rounded-lg border border-slate-200 bg-white shadow-xl dark:border-slate-700 dark:bg-slate-900">
          <div className="relative border-b border-slate-100 p-2 dark:border-slate-800">
            <FontAwesomeIcon
              icon={faSearch}
              className="pointer-events-none absolute left-4 top-1/2 -translate-y-1/2 text-[11px] text-slate-400 dark:text-slate-500"
            />
            <input
              type="text"
              autoFocus
              value={search}
              onChange={(e) => {
                setSearch(e.target.value)
                setActiveIdx(0)
              }}
              onKeyDown={(e) => {
                if (e.key === 'ArrowDown') {
                  e.preventDefault()
                  const next = Math.min(activeIdx + 1, Math.max(0, filtered.length - 1))
                  setActiveIdx(next)
                  optionRefs.current[next]?.scrollIntoView({ block: 'nearest' })
                } else if (e.key === 'ArrowUp') {
                  e.preventDefault()
                  const prev = Math.max(activeIdx - 1, 0)
                  setActiveIdx(prev)
                  optionRefs.current[prev]?.scrollIntoView({ block: 'nearest' })
                } else if (e.key === 'Enter') {
                  e.preventDefault()
                  const target = filtered[activeIdx]
                  if (target) onToggle(Number(target.value))
                } else if (e.key === 'Escape') {
                  e.preventDefault()
                  e.stopPropagation()
                  setOpen(false)
                  window.setTimeout(() => triggerRef.current?.focus(), 0)
                } else if (e.key === 'Tab') {
                  setOpen(false)
                }
              }}
              placeholder={searchPlaceholder}
              className="h-8 w-full rounded-md border border-slate-200 bg-slate-50 pl-8 pr-3 text-xs text-slate-800 outline-none placeholder:text-slate-400 focus:border-brand-500 focus:bg-white dark:border-slate-700 dark:bg-slate-950/70 dark:text-slate-100 dark:placeholder:text-slate-500 dark:focus:border-brand-400 dark:focus:bg-slate-950"
            />
          </div>
          <div className="max-h-48 overflow-y-auto py-1">
            {filtered.length === 0 && (
              <div className="px-3 py-4 text-center text-xs text-slate-400 dark:text-slate-500">No records found</div>
            )}
            {filtered.map((d, idx) => {
              const idNum = Number(d.value)
              const selected = selectedIds.includes(idNum)
              const active = idx === activeIdx
              return (
                <button
                  key={d.value}
                  ref={(el) => {
                    optionRefs.current[idx] = el
                  }}
                  type="button"
                  onMouseEnter={() => setActiveIdx(idx)}
                  onClick={() => onToggle(idNum)}
                  className={`flex w-full items-center justify-between border-b border-slate-200/80 px-2.5 py-1 text-left text-xs transition last:border-b-0 dark:border-slate-700/70 ${
                    selected
                      ? 'bg-brand-50 font-semibold text-brand-700 dark:bg-brand-950/70 dark:text-brand-300'
                      : active
                        ? 'bg-slate-100 text-slate-900 dark:bg-slate-800 dark:text-white'
                        : 'text-slate-700 hover:bg-slate-50 dark:text-slate-200 dark:hover:bg-slate-800/70'
                  }${active && selected ? ' ring-1 ring-inset ring-brand-300 dark:ring-brand-600' : ''}`}
                >
                  <span className="truncate">{d.displayName}</span>
                  {selected && <span className="text-[10px] text-brand-600 dark:text-brand-400">Selected</span>}
                </button>
              )
            })}
          </div>
        </div>
      )}
    </div>
  )
}
