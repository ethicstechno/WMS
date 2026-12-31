import { useCallback, useEffect, useLayoutEffect, useMemo, useRef, useState } from 'react'
import { createPortal } from 'react-dom'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import {
  faCheck,
  faPlus,
  faQrcode,
  faSpinner,
  faXmark,
} from '@fortawesome/free-solid-svg-icons'
import { getConfig } from './appConfig'
import type { LookupOption, LookupPagedResult } from './AsyncLookupInput'

type TabKey = 'all' | 'selected'

export function AsyncMultiLookupInput<T = Record<string, unknown>>({
  value,
  placeholder = 'Search item name or code...',
  disabled = false,
  minChars = 1,
  debounceMs = getConfig().debounceTime,
  pageSize = 20,
  fetchPaged,
  existingIds,
  onAddSelected,
  onChange,
  onClear,
  onQrClick,
  qrTitle = 'Scan QR',
  qrDisabled,
  allTabLabel = 'All Products',
  itemWordSingular = 'product',
  itemWordPlural = 'products',
  addButtonLabel = 'Add Products',
}: {
  value: string
  placeholder?: string
  disabled?: boolean
  minChars?: number
  debounceMs?: number
  pageSize?: number
  fetchPaged: (
    query: string,
    pageNumber: number,
    pageSize: number,
    signal?: AbortSignal
  ) => Promise<LookupPagedResult<T>>
  /** IDs already present in the target table — shown as disabled to prevent duplicates */
  existingIds?: Set<number>
  /** Called with all staged selections when clicking the footer CTA button. Return false to keep selections open. */
  onAddSelected: (options: LookupOption<T>[]) => boolean | void | Promise<boolean | void>
  onChange?: (value: string) => void
  onClear?: () => void
  onQrClick?: () => void
  qrTitle?: string
  qrDisabled?: boolean
  allTabLabel?: string
  itemWordSingular?: string
  itemWordPlural?: string
  addButtonLabel?: string
}) {
  const [input, setInput] = useState(value ?? '')
  const [options, setOptions] = useState<LookupOption<T>[]>([])
  const [open, setOpen] = useState(false)
  const [tab, setTab] = useState<TabKey>('all')
  const [selectedMap, setSelectedMap] = useState<Map<number, LookupOption<T>>>(() => new Map())
  const [loading, setLoading] = useState(false)
  const [loadingMore, setLoadingMore] = useState(false)
  const [submitting, setSubmitting] = useState(false)
  const [page, setPage] = useState(1)
  const [total, setTotal] = useState(0)
  const [activeIndex, setActiveIndex] = useState(0)
  const [dropdownStyle, setDropdownStyle] = useState<React.CSSProperties>({})

  const containerRef = useRef<HTMLDivElement>(null)
  const inputWrapRef = useRef<HTMLDivElement>(null)
  const dropdownRef = useRef<HTMLDivElement>(null)
  const rowRefs = useRef<(HTMLDivElement | null)[]>([])
  const shouldScrollRef = useRef(false)
  const reqIdRef = useRef(0)
  const abortRef = useRef<AbortController | null>(null)
  const loadingMoreRef = useRef(false)
  const submittingRef = useRef(false)

  useEffect(() => {
    submittingRef.current = submitting
  }, [submitting])

  useEffect(() => {
    setInput(value ?? '')
  }, [value])

  // Remove any staged item that already got added externally (e.g. via QR scan)
  useEffect(() => {
    if (!existingIds || existingIds.size === 0) return
    setSelectedMap((prev) => {
      let changed = false
      for (const id of prev.keys()) {
        if (existingIds.has(id)) {
          changed = true
          break
        }
      }
      if (!changed) return prev
      const next = new Map(prev)
      for (const id of Array.from(next.keys())) {
        if (existingIds.has(id)) next.delete(id)
      }
      return next
    })
  }, [existingIds])

  const selectedItems = useMemo(() => Array.from(selectedMap.values()), [selectedMap])
  const selectedCount = selectedItems.length
  const displayedList = tab === 'all' ? options : selectedItems

  const updateDropdownPosition = useCallback(() => {
    const el = inputWrapRef.current
    if (!el) return
    const rect = el.getBoundingClientRect()
    const spaceBelow = window.innerHeight - rect.bottom
    const spaceAbove = rect.top
    const openUp = spaceBelow < 340 && spaceAbove > spaceBelow
    const availableHeight = Math.max(180, (openUp ? spaceAbove : spaceBelow) - 12)
    const maxHeight = Math.min(420, availableHeight)
    const width = Math.min(window.innerWidth - 16, Math.max(rect.width, 460))
    const left = Math.min(rect.left, Math.max(8, window.innerWidth - width - 8))
    if (openUp) {
      setDropdownStyle({
        position: 'fixed',
        left,
        width,
        maxHeight,
        bottom: window.innerHeight - rect.top + 4,
        zIndex: 9999,
      })
    } else {
      setDropdownStyle({
        position: 'fixed',
        left,
        width,
        maxHeight,
        top: rect.bottom + 4,
        zIndex: 9999,
      })
    }
  }, [])

  useEffect(() => {
    const handleOutside = (e: MouseEvent) => {
      if (submittingRef.current) return
      const target = e.target as Node
      if (containerRef.current?.contains(target)) return
      if (dropdownRef.current?.contains(target)) return
      setOpen(false)
    }
    document.addEventListener('mousedown', handleOutside)
    return () => {
      document.removeEventListener('mousedown', handleOutside)
      abortRef.current?.abort()
    }
  }, [])

  useLayoutEffect(() => {
    if (!open || disabled) return
    updateDropdownPosition()
    window.addEventListener('scroll', updateDropdownPosition, true)
    window.addEventListener('resize', updateDropdownPosition)
    return () => {
      window.removeEventListener('scroll', updateDropdownPosition, true)
      window.removeEventListener('resize', updateDropdownPosition)
    }
  }, [open, disabled, options.length, selectedCount, tab, updateDropdownPosition])

  const trimmed = (input ?? '').trim()
  const belowMin = trimmed.length < minChars
  const hasMore = options.length < total

  useEffect(() => {
    if (!open || disabled || tab !== 'all') return
    if (belowMin) {
      reqIdRef.current += 1
      abortRef.current?.abort()
      setLoading(false)
      setLoadingMore(false)
      loadingMoreRef.current = false
      setOptions([])
      setPage(1)
      setTotal(0)
      setActiveIndex(0)
      return
    }

    const timer = window.setTimeout(async () => {
      abortRef.current?.abort()
      const controller = new AbortController()
      abortRef.current = controller
      const reqId = ++reqIdRef.current
      setLoading(true)
      setLoadingMore(false)
      loadingMoreRef.current = false
      setPage(1)
      try {
        const res = await fetchPaged(trimmed, 1, pageSize, controller.signal)
        if (controller.signal.aborted || reqId !== reqIdRef.current) return
        setOptions(res.items)
        setTotal(res.total)
        setActiveIndex(0)
      } catch {
        if (!controller.signal.aborted && reqId === reqIdRef.current) {
          setOptions([])
          setTotal(0)
        }
      } finally {
        if (!controller.signal.aborted && reqId === reqIdRef.current) setLoading(false)
      }
    }, debounceMs)

    return () => window.clearTimeout(timer)
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [trimmed, open, disabled, tab, belowMin, debounceMs, pageSize])

  const loadMore = async () => {
    if (tab !== 'all' || !hasMore || loading || loadingMoreRef.current) return
    const nextPage = page + 1
    loadingMoreRef.current = true
    setLoadingMore(true)
    const reqId = reqIdRef.current
    const controller = abortRef.current
    try {
      const res = await fetchPaged(trimmed, nextPage, pageSize, controller?.signal)
      if (controller?.signal.aborted || reqId !== reqIdRef.current) return
      setOptions((prev) => {
        const seen = new Set(prev.map((o) => `${o.id}-${o.label}`))
        const merged = [...prev]
        for (const item of res.items) {
          const key = `${item.id}-${item.label}`
          if (!seen.has(key)) {
            seen.add(key)
            merged.push(item)
          }
        }
        return merged
      })
      setTotal(res.total)
      setPage(nextPage)
    } catch {
      // keep existing loaded options on transient errors
    } finally {
      if (!controller?.signal.aborted && reqId === reqIdRef.current) {
        setLoadingMore(false)
        loadingMoreRef.current = false
      }
    }
  }

  const handleScroll = (e: React.UIEvent<HTMLDivElement>) => {
    if (tab !== 'all') return
    const el = e.currentTarget
    if (el.scrollTop + el.clientHeight >= el.scrollHeight - 24) {
      loadMore()
    }
  }

  useEffect(() => {
    if (!open || displayedList.length === 0) return
    setActiveIndex((prev) => (prev >= displayedList.length ? displayedList.length - 1 : prev))
    if (!shouldScrollRef.current) return
    shouldScrollRef.current = false
    rowRefs.current[Math.min(activeIndex, displayedList.length - 1)]?.scrollIntoView({ block: 'nearest' })
  }, [activeIndex, open, displayedList.length])

  const toggleOption = (opt: LookupOption<T>) => {
    if (existingIds?.has(opt.id)) return
    setSelectedMap((prev) => {
      const next = new Map(prev)
      if (next.has(opt.id)) {
        next.delete(opt.id)
      } else {
        next.set(opt.id, opt)
      }
      return next
    })
  }

  const handleCommit = async () => {
    if (selectedCount === 0 || submitting || disabled) return
    const batch = selectedItems
    setSubmitting(true)
    submittingRef.current = true
    try {
      const result = await onAddSelected(batch)
      if (result === false) return
      setSelectedMap(new Map())
      setInput('')
      onChange?.('')
      setOptions([])
      setTotal(0)
      setPage(1)
      setTab('all')
      setOpen(false)
    } finally {
      submittingRef.current = false
      setSubmitting(false)
    }
  }

  const handleKeyDown = (e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'ArrowDown') {
      e.preventDefault()
      if (!open) {
        setOpen(true)
        return
      }
      if (displayedList.length === 0) return
      const next = Math.min(activeIndex + 1, displayedList.length - 1)
      shouldScrollRef.current = true
      setActiveIndex(next)
      if (tab === 'all' && next >= options.length - 1 && hasMore) {
        loadMore()
      }
    } else if (e.key === 'ArrowUp') {
      e.preventDefault()
      if (displayedList.length === 0) return
      shouldScrollRef.current = true
      setActiveIndex((prev) => Math.max(prev - 1, 0))
    } else if (e.key === 'Enter') {
      e.preventDefault()
      if (open && !(tab === 'all' && loading) && displayedList[activeIndex]) {
        toggleOption(displayedList[activeIndex])
      }
    } else if (e.key === 'Escape') {
      if (open && !submittingRef.current) {
        e.preventDefault()
        e.stopPropagation()
        setOpen(false)
      }
    }
  }

  const word = selectedCount === 1 ? itemWordSingular : itemWordPlural
  const showInlineQr = Boolean(onQrClick)
  const hasClearBtn = Boolean((input || selectedCount > 0) && !disabled && !submitting)
  const hasRightAdornment = loading || hasClearBtn

  return (
    <div ref={containerRef} className="relative min-w-0 flex-1">
      <div ref={inputWrapRef} className="relative">
        {showInlineQr && (
          <button
            type="button"
            tabIndex={-1}
            disabled={qrDisabled ?? disabled}
            title={qrTitle}
            onClick={onQrClick}
            className="absolute left-0.5 top-1/2 flex h-5 w-5 -translate-y-1/2 items-center justify-center rounded text-brand-600 transition hover:bg-brand-50 hover:text-brand-700 disabled:cursor-not-allowed disabled:opacity-40 dark:text-brand-400 dark:hover:bg-brand-950/60 dark:hover:text-brand-300"
          >
            <FontAwesomeIcon icon={faQrcode} className="text-[11px]" />
          </button>
        )}
        <input
          type="text"
          value={input ?? ''}
          disabled={disabled || submitting}
          placeholder={placeholder}
          title={input || undefined}
          onFocus={() => {
            if (!disabled) setOpen(true)
          }}
          onChange={(e) => {
            const nextVal = e.target.value
            setInput(nextVal)
            onChange?.(nextVal)
            if (tab !== 'all') setTab('all')
            setOpen(true)
          }}
          onKeyDown={handleKeyDown}
          className={`wms-input ${showInlineQr ? 'pl-6' : ''} ${hasRightAdornment ? 'pr-4' : 'pr-1.5'}`}
        />
        {loading ? (
          <FontAwesomeIcon
            icon={faSpinner}
            spin
            className="pointer-events-none absolute right-1 top-1/2 -translate-y-1/2 text-[10px] text-slate-400"
          />
        ) : hasClearBtn && (
          <button
            type="button"
            tabIndex={-1}
            title={input ? 'Clear search' : 'Clear selection'}
            onClick={() => {
              reqIdRef.current += 1
              abortRef.current?.abort()
              setLoading(false)
              setLoadingMore(false)
              loadingMoreRef.current = false
              setInput('')
              onChange?.('')
              setOptions([])
              setTotal(0)
              setPage(1)
              onClear?.()
            }}
            className="absolute right-1 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-700 dark:hover:text-slate-200"
          >
            <FontAwesomeIcon icon={faXmark} className="text-[10px]" />
          </button>
        )}
      </div>

      {open && !disabled && createPortal(
        <div
          ref={dropdownRef}
          style={dropdownStyle}
          className="flex flex-col overflow-hidden rounded-lg border border-slate-200 bg-white shadow-2xl dark:border-slate-700 dark:bg-slate-900"
        >
          {/* Tabs header */}
          <div className="flex shrink-0 items-center justify-between border-b border-slate-200 bg-slate-50/70 px-3 dark:border-slate-700 dark:bg-slate-800/60">
            <div className="flex items-center gap-4">
              <button
                type="button"
                onClick={() => {
                  setTab('all')
                  setActiveIndex(0)
                }}
                className={`border-b-2 py-2.5 text-xs font-semibold transition ${
                  tab === 'all'
                    ? 'border-brand-600 text-brand-700 dark:border-brand-400 dark:text-brand-300'
                    : 'border-transparent text-slate-500 hover:text-slate-800 dark:text-slate-400 dark:hover:text-slate-200'
                }`}
              >
                {allTabLabel} ({total})
              </button>
              <button
                type="button"
                onClick={() => {
                  setTab('selected')
                  setActiveIndex(0)
                }}
                className={`flex items-center gap-1.5 border-b-2 py-2.5 text-xs font-semibold transition ${
                  tab === 'selected'
                    ? 'border-brand-600 text-brand-700 dark:border-brand-400 dark:text-brand-300'
                    : 'border-transparent text-slate-500 hover:text-slate-800 dark:text-slate-400 dark:hover:text-slate-200'
                }`}
              >
                Selected
                <span
                  className={`inline-flex min-w-[18px] items-center justify-center rounded-full px-1.5 py-0.5 text-[10px] font-bold leading-none ${
                    selectedCount > 0
                      ? 'bg-brand-600 text-white dark:bg-brand-500'
                      : 'bg-slate-200 text-slate-600 dark:bg-slate-700 dark:text-slate-300'
                  }`}
                >
                  {selectedCount}
                </span>
              </button>
            </div>
            {tab === 'selected' && selectedCount > 0 && (
              <button
                type="button"
                onClick={() => setSelectedMap(new Map())}
                className="text-[11px] font-medium text-rose-600 hover:underline dark:text-rose-400"
              >
                Clear all
              </button>
            )}
          </div>

          {/* Item list */}
          <div onScroll={handleScroll} className="min-h-0 flex-1 overflow-y-auto">
            {tab === 'all' && belowMin && (
              <div className="px-3 py-6 text-center text-xs text-slate-400 dark:text-slate-500">
                Type at least {minChars} character{minChars > 1 ? 's' : ''} to search...
              </div>
            )}
            {tab === 'all' && !belowMin && loading && (
              <div className="px-3 py-6 text-center text-xs text-slate-400 dark:text-slate-500">
                <FontAwesomeIcon icon={faSpinner} spin className="mr-1.5" />
                Searching...
              </div>
            )}
            {tab === 'all' && !belowMin && !loading && options.length === 0 && (
              <div className="px-3 py-6 text-center text-xs text-slate-400 dark:text-slate-500">
                No matches found
              </div>
            )}
            {tab === 'selected' && selectedItems.length === 0 && (
              <div className="px-3 py-6 text-center text-xs text-slate-400 dark:text-slate-500">
                No {itemWordPlural} selected yet. Search and click <strong>+ Add</strong>.
              </div>
            )}

            {((tab === 'all' && !belowMin && !loading) || tab === 'selected') &&
              displayedList.map((opt, idx) => {
                const isActive = idx === activeIndex
                const isExisting = Boolean(existingIds?.has(opt.id))
                const isSelected = selectedMap.has(opt.id)
                return (
                  <div
                    key={`${opt.id}-${opt.label}`}
                    ref={(el) => {
                      rowRefs.current[idx] = el
                    }}
                    role="option"
                    aria-selected={isSelected}
                    onMouseEnter={() => setActiveIndex(idx)}
                    onClick={() => !isExisting && toggleOption(opt)}
                    className={`flex items-center justify-between gap-3 border-b border-slate-100 px-3 py-2.5 text-left transition last:border-b-0 dark:border-slate-800 ${
                      isExisting
                        ? 'cursor-not-allowed bg-slate-50/70 opacity-60 dark:bg-slate-800/40'
                        : isSelected
                          ? 'cursor-pointer bg-brand-50/80 dark:bg-brand-950/50'
                          : isActive
                            ? 'cursor-pointer bg-slate-50 dark:bg-slate-800/70'
                            : 'cursor-pointer hover:bg-slate-50 dark:hover:bg-slate-800/50'
                    }`}
                  >
                    <div className="min-w-0 flex-1">
                      <div className="truncate text-xs font-semibold text-slate-800 dark:text-slate-100">
                        {opt.label}
                      </div>
                      {opt.subLabel && (
                        <div className="mt-0.5 truncate text-[11px] text-slate-500 dark:text-slate-400">
                          {opt.subLabel}
                        </div>
                      )}
                    </div>
                    <button
                      type="button"
                      disabled={isExisting}
                      onClick={(e) => {
                        e.stopPropagation()
                        toggleOption(opt)
                      }}
                      className={`inline-flex shrink-0 items-center gap-1 rounded-full px-2.5 py-1 text-[11px] font-semibold transition ${
                        isExisting
                          ? 'cursor-not-allowed bg-slate-200 text-slate-500 dark:bg-slate-700 dark:text-slate-400'
                          : isSelected
                            ? 'bg-brand-600 text-white hover:bg-brand-700 dark:bg-brand-500 dark:hover:bg-brand-600'
                            : 'border border-slate-200 bg-white text-slate-600 hover:border-brand-400 hover:text-brand-700 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-300 dark:hover:border-brand-500 dark:hover:text-brand-300'
                      }`}
                    >
                      <FontAwesomeIcon
                        icon={isExisting || isSelected ? faCheck : faPlus}
                        className="text-[9px]"
                      />
                      {isExisting ? 'In List' : isSelected ? 'Added' : 'Add'}
                    </button>
                  </div>
                )
              })}

            {tab === 'all' && !belowMin && !loading && loadingMore && (
              <div className="px-3 py-2 text-center text-[11px] text-slate-400 dark:text-slate-500">
                <FontAwesomeIcon icon={faSpinner} spin className="mr-1.5" />
                Loading more...
              </div>
            )}
          </div>

          {/* Sticky footer bar */}
          <div className="flex shrink-0 items-center justify-between gap-2 border-t border-slate-200 bg-slate-50 px-3 py-2 dark:border-slate-700 dark:bg-slate-800/80">
            <div className="flex min-w-0 items-center gap-1.5 text-xs text-slate-600 dark:text-slate-300">
              <span
                className={`inline-block h-2 w-2 shrink-0 rounded-full ${
                  selectedCount > 0 ? 'bg-brand-600 dark:bg-brand-400' : 'bg-slate-300 dark:bg-slate-600'
                }`}
              />
              <span className="truncate">
                <strong>{selectedCount}</strong> {word} selected
              </span>
              {selectedCount > 0 && tab === 'all' && (
                <button
                  type="button"
                  onClick={() => {
                    setTab('selected')
                    setActiveIndex(0)
                  }}
                  className="shrink-0 font-medium text-brand-600 hover:underline dark:text-brand-400"
                >
                  (View Selected)
                </button>
              )}
            </div>
            <button
              type="button"
              disabled={selectedCount === 0 || submitting}
              onClick={handleCommit}
              className="inline-flex shrink-0 items-center gap-1.5 rounded-full bg-brand-600 px-3.5 py-1.5 text-xs font-semibold text-white transition hover:bg-brand-700 disabled:cursor-not-allowed disabled:opacity-50 dark:bg-brand-500 dark:hover:bg-brand-600"
            >
              {submitting ? (
                <>
                  <FontAwesomeIcon icon={faSpinner} spin className="text-[11px]" />
                  Adding...
                </>
              ) : (
                <>
                  {addButtonLabel}
                  <FontAwesomeIcon icon={faPlus} className="text-[10px]" />
                </>
              )}
            </button>
          </div>
        </div>,
        document.body
      )}
    </div>
  )
}
