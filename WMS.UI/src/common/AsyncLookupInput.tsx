import { useCallback, useEffect, useLayoutEffect, useRef, useState } from 'react'
import { createPortal } from 'react-dom'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { formatFieldError } from './WmsInput'
import { getConfig } from './appConfig'
import { faChevronDown, faQrcode, faSearch, faSpinner, faXmark } from '@fortawesome/free-solid-svg-icons'

export interface LookupOption<T = Record<string, unknown>> {
  id: number
  label: string
  subLabel?: string
  raw: T
}

export interface LookupPagedResult<T = Record<string, unknown>> {
  items: LookupOption<T>[]
  total: number
}

export function AsyncLookupInput<T = Record<string, unknown>>({
  label,
  value,
  placeholder = 'Type to search...',
  required,
  disabled,
  minChars = 0,
  debounceMs = getConfig().debounceTime,
  pageSize = 20,
  fetchOptions,
  fetchPaged,
  onSelect,
  onClear,
  showChevron = false,
  dropdownMode = false,
  clearOnSelect = false,
  error,
  onQrClick,
  qrTitle = 'Scan QR',
  qrDisabled,
  hideQrWhenDisabled = false,
}: {
  label: string
  value: string
  placeholder?: string
  required?: boolean
  disabled?: boolean
  minChars?: number
  debounceMs?: number
  pageSize?: number
  fetchOptions?: (query: string, signal?: AbortSignal) => Promise<LookupOption<T>[]>
  fetchPaged?: (
    query: string,
    pageNumber: number,
    pageSize: number,
    signal?: AbortSignal
  ) => Promise<LookupPagedResult<T>>
  onSelect: (option: LookupOption<T>) => void
  onClear?: () => void
  showChevron?: boolean
  /** Shows a clean dropdown button with a dedicated search input inside the portal menu */
  dropdownMode?: boolean
  /** Clears the search input immediately after selecting an option (ideal for "search to add" bars) */
  clearOnSelect?: boolean
  /** Optional inline validation error text; adds a red border when set */
  error?: string
  /** Optional QR scan button rendered inline next to the input */
  onQrClick?: () => void
  qrTitle?: string
  qrDisabled?: boolean
  /** When true, hides the QR button instead of disabling it when disabled=true */
  hideQrWhenDisabled?: boolean
}) {
  const [input, setInput] = useState(value ?? '')
  const [menuSearch, setMenuSearch] = useState('')
  const [options, setOptions] = useState<LookupOption<T>[]>([])
  const [open, setOpen] = useState(false)
  const [loading, setLoading] = useState(false)
  const [loadingMore, setLoadingMore] = useState(false)
  const [page, setPage] = useState(1)
  const [total, setTotal] = useState(0)
  const [activeIndex, setActiveIndex] = useState(0)
  const [dropdownStyle, setDropdownStyle] = useState<React.CSSProperties>({})
  const containerRef = useRef<HTMLDivElement>(null)
  const shouldScrollRef = useRef(false)
  const inputWrapRef = useRef<HTMLDivElement>(null)
  const dropdownRef = useRef<HTMLDivElement>(null)
  const menuSearchRef = useRef<HTMLInputElement>(null)
  const triggerBtnRef = useRef<HTMLButtonElement>(null)
  const optionRefs = useRef<(HTMLButtonElement | null)[]>([])
  const skipNextFetch = useRef(false)
  const reqIdRef = useRef(0)
  const abortRef = useRef<AbortController | null>(null)
  const loadingMoreRef = useRef(false)

  const updateDropdownPosition = useCallback(() => {
    const el = inputWrapRef.current
    if (!el) return
    const rect = el.getBoundingClientRect()
    const spaceBelow = window.innerHeight - rect.bottom
    const spaceAbove = rect.top
    const openUp = spaceBelow < 270 && spaceAbove > spaceBelow
    const width = Math.min(window.innerWidth - 16, Math.max(rect.width, dropdownMode ? 280 : 200))
    const left = Math.min(rect.left, Math.max(8, window.innerWidth - width - 8))
    if (openUp) {
      setDropdownStyle({
        position: 'fixed',
        left,
        width,
        bottom: window.innerHeight - rect.top + 4,
        zIndex: 9999,
      })
    } else {
      setDropdownStyle({
        position: 'fixed',
        left,
        width,
        top: rect.bottom + 4,
        zIndex: 9999,
      })
    }
  }, [dropdownMode])

  useEffect(() => {
    setInput(value ?? '')
  }, [value])

  useEffect(() => {
    const handleOutside = (e: MouseEvent) => {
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
  }, [open, disabled, options.length, dropdownMode, updateDropdownPosition])

  useEffect(() => {
    if (!open || disabled || !dropdownMode) return
    const timer = window.setTimeout(() => menuSearchRef.current?.focus(), 0)
    return () => window.clearTimeout(timer)
  }, [open, disabled, dropdownMode])

  const trimmed = (dropdownMode ? menuSearch : (input ?? '')).trim()
  const belowMin = trimmed.length < minChars
  const hasMore = Boolean(fetchPaged) && options.length < total

  useEffect(() => {
    if (!open || disabled) {
      skipNextFetch.current = false
      return
    }
    if (skipNextFetch.current) {
      skipNextFetch.current = false
      return
    }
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
        if (fetchPaged) {
          const res = await fetchPaged(trimmed, 1, pageSize, controller.signal)
          if (controller.signal.aborted || reqId !== reqIdRef.current) return
          setOptions(res.items)
          setTotal(res.total)
          setActiveIndex(0)
        } else if (fetchOptions) {
          const res = await fetchOptions(trimmed, controller.signal)
          if (controller.signal.aborted || reqId !== reqIdRef.current) return
          setOptions(res)
          setTotal(res.length)
          setActiveIndex(0)
        }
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
  }, [trimmed, open, disabled, belowMin, debounceMs, pageSize])

  const loadMore = async () => {
    if (!fetchPaged || !hasMore || loading || loadingMoreRef.current) return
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
      // Keep existing loaded options on transient errors
    } finally {
      if (!controller?.signal.aborted && reqId === reqIdRef.current) {
        setLoadingMore(false)
        loadingMoreRef.current = false
      }
    }
  }

  const handleScroll = (e: React.UIEvent<HTMLDivElement>) => {
    const el = e.currentTarget
    if (el.scrollTop + el.clientHeight >= el.scrollHeight - 24) {
      loadMore()
    }
  }

  useEffect(() => {
    if (!open || options.length === 0 || !shouldScrollRef.current) return
    shouldScrollRef.current = false
    optionRefs.current[activeIndex]?.scrollIntoView({ block: 'nearest' })
  }, [activeIndex, open, options.length])

  const selectOption = (opt: LookupOption<T>) => {
    skipNextFetch.current = true
    if (clearOnSelect) {
      setInput('')
      setOptions([])
      setTotal(0)
      setPage(1)
    } else {
      setInput(opt.label)
    }
    setMenuSearch('')
    setActiveIndex(0)
    setOpen(false)
    onSelect(opt)
    if (dropdownMode) {
      window.setTimeout(() => triggerBtnRef.current?.focus(), 0)
    }
  }

  const handleKeyDown = (e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'ArrowDown') {
      e.preventDefault()
      if (!open) {
        setOpen(true)
        return
      }
      if (options.length === 0) return
      const next = Math.min(activeIndex + 1, options.length - 1)
      shouldScrollRef.current = true
      setActiveIndex(next)
      if (next >= options.length - 1 && hasMore) {
        loadMore()
      }
    } else if (e.key === 'ArrowUp') {
      e.preventDefault()
      if (options.length === 0) return
      shouldScrollRef.current = true
      setActiveIndex((prev) => Math.max(prev - 1, 0))
    } else if (e.key === 'Enter') {
      e.preventDefault()
      if (open && !loading && options[activeIndex]) {
        selectOption(options[activeIndex])
      }
    } else if (e.key === 'Escape') {
      if (open) {
        e.preventDefault()
        e.stopPropagation()
        setOpen(false)
        if (dropdownMode) {
          window.setTimeout(() => triggerBtnRef.current?.focus(), 0)
        }
      }
    } else if (e.key === 'Tab') {
      if (open) {
        setOpen(false)
      }
    }
  }

  const showQrButton = Boolean(onQrClick && !(hideQrWhenDisabled && (qrDisabled ?? disabled)))
  const showInlineQr = showQrButton && !dropdownMode
  const showSideQr = showQrButton && dropdownMode
  const hasRightAdornment =
    loading ||
    Boolean(input && !disabled && onClear) ||
    Boolean(showChevron && !disabled)
  const displayError = formatFieldError(error, label)

  return (
    <div ref={containerRef} className="relative min-w-0 flex-1">
      {label && (
        <label className={`wms-label${error ? ' text-rose-600' : ''}`}>
          {label} {required && <span className="text-rose-500">*</span>}
        </label>
      )}
      <div className={showSideQr ? 'flex items-center gap-1' : undefined}>
        <div ref={inputWrapRef} className={showSideQr ? 'relative min-w-0 flex-1' : 'relative'}>
          {dropdownMode ? (
            <button
              ref={triggerBtnRef}
              type="button"
              disabled={disabled}
              title={value || undefined}
              onClick={() => {
                if (!open) setMenuSearch('')
                setOpen((o) => !o)
              }}
              onKeyDown={(e) => {
                if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
                  e.preventDefault()
                  if (!open) {
                    setMenuSearch('')
                    setOpen(true)
                  }
                }
              }}
              className={`wms-input flex w-full items-center justify-between gap-1 pl-2 pr-1.5 text-left disabled:cursor-not-allowed disabled:bg-slate-100 disabled:text-slate-500 dark:disabled:bg-slate-800/60 dark:disabled:text-slate-400 ${error ? 'wms-input-error' : ''}`}
            >
              <span className={value ? 'truncate text-slate-800 dark:text-slate-100' : 'truncate text-slate-400 dark:text-slate-500'}>
                {value || placeholder}
              </span>
              <FontAwesomeIcon
                icon={faChevronDown}
                className={`shrink-0 text-[9px] text-slate-400 transition-transform ${open ? 'rotate-180' : ''}`}
              />
            </button>
          ) : (
            <>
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
                disabled={disabled}
                required={required}
                placeholder={placeholder}
                title={input || undefined}
                onFocus={() => {
                  if (input && input === (value ?? '') && minChars > 0) {
                    return
                  }
                  setOpen(true)
                }}
                onChange={(e) => {
                  setInput(e.target.value)
                  setOpen(true)
                }}
                onKeyDown={handleKeyDown}
                className={`wms-input ${showInlineQr ? 'pl-6' : ''} ${hasRightAdornment ? 'pr-4' : 'pr-1.5'} ${error ? 'wms-input-error' : ''}`}
              />
              {loading ? (
                <FontAwesomeIcon
                  icon={faSpinner}
                  spin
                  className="pointer-events-none absolute right-1 top-1/2 -translate-y-1/2 text-[10px] text-slate-400"
                />
              ) : input && !disabled && onClear ? (
                <button
                  type="button"
                  tabIndex={-1}
                  onClick={() => {
                    reqIdRef.current += 1
                    abortRef.current?.abort()
                    setLoading(false)
                    setLoadingMore(false)
                    loadingMoreRef.current = false
                    setInput('')
                    setOptions([])
                    setTotal(0)
                    setPage(1)
                    onClear()
                  }}
                  className="absolute right-1 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-700"
                >
                  <FontAwesomeIcon icon={faXmark} className="text-[10px]" />
                </button>
              ) : (
                showChevron && !disabled && (
                  <button
                    type="button"
                    tabIndex={-1}
                    onClick={() => setOpen((o) => !o)}
                    className="absolute right-1 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600"
                  >
                    <FontAwesomeIcon icon={faChevronDown} className="text-[9px]" />
                  </button>
                )
              )}
            </>
          )}
        </div>
        {showSideQr && (
          <button
            type="button"
            disabled={qrDisabled ?? disabled}
            title={qrTitle}
            onClick={onQrClick}
            className="wms-btn-qr shrink-0"
          >
            <FontAwesomeIcon icon={faQrcode} />
          </button>
        )}
      </div>
      {displayError && <span className="wms-field-error">{displayError}</span>}

      {open && !disabled && createPortal(
        <div
          ref={dropdownRef}
          style={dropdownStyle}
          className="overflow-hidden rounded-lg border border-slate-200 bg-white shadow-xl dark:border-slate-700 dark:bg-slate-900"
        >
          {dropdownMode && (
            <div className="border-b border-slate-100 bg-slate-50/70 p-2 dark:border-slate-800 dark:bg-slate-800/60">
              <div className="relative">
                <FontAwesomeIcon
                  icon={loading ? faSpinner : faSearch}
                  spin={loading}
                  className="pointer-events-none absolute left-2.5 top-1/2 -translate-y-1/2 text-[11px] text-slate-400 dark:text-slate-500"
                />
                <input
                  ref={menuSearchRef}
                  type="text"
                  value={menuSearch}
                  onChange={(e) => setMenuSearch(e.target.value)}
                  onKeyDown={handleKeyDown}
                  placeholder={placeholder}
                  className="w-full rounded-md border border-slate-200 bg-white py-1.5 pl-7 pr-7 text-xs text-slate-800 outline-none focus:border-brand-500 focus:ring-1 focus:ring-brand-500 dark:border-slate-700 dark:bg-slate-950/70 dark:text-slate-100 dark:placeholder:text-slate-500 dark:focus:border-brand-400"
                />
                {menuSearch && (
                  <button
                    type="button"
                    tabIndex={-1}
                    onClick={() => setMenuSearch('')}
                    className="absolute right-2 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600 dark:hover:text-slate-200"
                  >
                    <FontAwesomeIcon icon={faXmark} className="text-[10px]" />
                  </button>
                )}
              </div>
            </div>
          )}
          <div onScroll={handleScroll} className="max-h-56 overflow-y-auto">
            {belowMin && (
              <div className="px-3 py-3 text-center text-xs text-slate-400 dark:text-slate-500">
                Type at least {minChars} character{minChars > 1 ? 's' : ''} to search...
              </div>
            )}
            {!belowMin && loading && (
              <div className="px-3 py-3 text-center text-xs text-slate-400 dark:text-slate-500">Searching...</div>
            )}
            {!belowMin && !loading && options.length === 0 && (
              <div className="px-3 py-3 text-center text-xs text-slate-400 dark:text-slate-500">No matches found</div>
            )}
            {!belowMin && !loading &&
              options.map((opt, idx) => {
                const isActive = idx === activeIndex
                return (
                  <button
                    key={`${opt.id}-${opt.label}`}
                    ref={(el) => { optionRefs.current[idx] = el }}
                    type="button"
                    onMouseEnter={() => setActiveIndex(idx)}
                    onClick={() => selectOption(opt)}
                    className={`flex w-full flex-col items-start border-b border-slate-200/80 px-2.5 py-1 text-left text-xs leading-tight transition last:border-b-0 dark:border-slate-700/70 ${isActive ? 'bg-brand-50 ring-1 ring-inset ring-brand-200 dark:bg-brand-950/60 dark:ring-brand-700' : 'hover:bg-brand-50 dark:hover:bg-slate-800'
                      }`}
                  >
                    <span className="font-semibold text-slate-800 dark:text-slate-100">{opt.label}</span>
                    {opt.subLabel && <span className="text-[10.5px] leading-tight text-slate-500 dark:text-slate-400">{opt.subLabel}</span>}
                  </button>
                )
              })}
            {!belowMin && !loading && loadingMore && (
              <div className="px-3 py-2 text-center text-[11px] text-slate-400 dark:text-slate-500">
                <FontAwesomeIcon icon={faSpinner} spin className="mr-1.5" />
                Loading more...
              </div>
            )}
            {!belowMin && !loading && !loadingMore && fetchPaged && options.length > 0 && (
              <div className="border-t border-slate-100 bg-slate-50/70 px-3 py-1.5 text-center text-[11px] text-slate-400 dark:border-slate-800 dark:bg-slate-800/60 dark:text-slate-500">
                Showing {options.length} of {total}
              </div>
            )}
          </div>
        </div>,
        document.body
      )}
    </div>
  )
}
