import { useCallback, useEffect, useMemo, useRef, useState } from 'react'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { formatFieldError } from './WmsInput'
import { getConfig } from './appConfig'
import { faChevronDown, faSearch, faTimes } from '@fortawesome/free-solid-svg-icons'
import { api } from '../api/client'
import { API_ENDPOINTS } from '../api/endpoints'
import { DropDownKeyValue, PagedResult } from '../api/types'

interface DropDownPagedRow {
  id: string
  name: string
}

export function LookupSelect({
  label,
  value,
  options = [],
  onChange,
  required,
  disabled,
  placeholder = 'Please Select',
  apiType,
  searchCriteria = '',
  formId = 0,
  pageSize = 20,
  initialLabel = '',
  error,
}: {
  label: string
  value: string | number
  options?: DropDownKeyValue[]
  onChange: (value: string) => void
  required?: boolean
  disabled?: boolean
  placeholder?: string
  /** Optional server-side dropdown type calling /api/common/dropdown/{apiType}/paged */
  apiType?: string
  searchCriteria?: string
  formId?: number
  pageSize?: number
  /** Display label shown before opening a lazy server-side dropdown (e.g. Edit mode) */
  initialLabel?: string
  /** Optional inline validation error text; adds a red border when set */
  error?: string
}) {
  const [open, setOpen] = useState(false)
  const [query, setQuery] = useState('')
  const [remoteItems, setRemoteItems] = useState<DropDownKeyValue[]>([])
  const [pageNumber, setPageNumber] = useState(1)
  const [totalRecords, setTotalRecords] = useState(0)
  const [loading, setLoading] = useState(false)
  const [selectedLabel, setSelectedLabel] = useState('')
  const [selectedValue, setSelectedValue] = useState('')
  const [activeIndex, setActiveIndex] = useState(0)
  const wrapRef = useRef<HTMLDivElement>(null)
  const triggerRef = useRef<HTMLButtonElement>(null)
  const optionRefs = useRef<(HTMLButtonElement | null)[]>([])
  const loadingRef = useRef(false)
  const reqIdRef = useRef(0)
  const abortRef = useRef<AbortController | null>(null)
  const shouldScrollRef = useRef(false)
  const lastLoadedKeyRef = useRef('')

  const strValue = String(value ?? '0')
  const strValueRef = useRef(strValue)
  strValueRef.current = strValue

  useEffect(() => {
    const onOutside = (e: MouseEvent) => {
      if (wrapRef.current && !wrapRef.current.contains(e.target as Node)) {
        setOpen(false)
      }
    }
    document.addEventListener('mousedown', onOutside)
    return () => {
      document.removeEventListener('mousedown', onOutside)
      abortRef.current?.abort()
    }
  }, [])

  const fetchRemote = useCallback(
    async (page: number, search: string, append: boolean) => {
      if (!apiType) return
      if (append && loadingRef.current) return
      if (!append) abortRef.current?.abort()
      const controller = new AbortController()
      abortRef.current = controller
      const reqId = ++reqIdRef.current
      loadingRef.current = true
      setLoading(true)
      try {
        const qs = new URLSearchParams({
          searchText: search,
          searchCriteria,
          formId: String(formId),
          pageNumber: String(page),
          pageSize: String(pageSize),
        }).toString()
        const res = await api.get<PagedResult<DropDownPagedRow>>(`${API_ENDPOINTS.COMMON_DROPDOWN_PAGED(apiType)}?${qs}`, controller.signal)
        if (controller.signal.aborted || reqId !== reqIdRef.current) return
        if (res.code === 200 && res.data) {
          const mapped = (res.data.data || []).map((r) => ({
            value: String(r.id),
            displayName: r.name,
          }))
          setRemoteItems((prev) => (append ? [...prev, ...mapped] : mapped))
          setTotalRecords(res.data.recordsTotal || 0)
          setPageNumber(page)
          if (!append) {
            lastLoadedKeyRef.current = `${apiType}|${searchCriteria}|${formId}|${search.trim()}`
            const selIdx = mapped.findIndex((o) => String(o.value) === strValueRef.current)
            setActiveIndex(selIdx >= 0 ? selIdx : 0)
          }
        }
      } catch {
        // Ignore aborted or transient fetch errors
      } finally {
        if (reqId === reqIdRef.current) {
          loadingRef.current = false
          setLoading(false)
        }
      }
    },
    [apiType, searchCriteria, formId, pageSize]
  )

  const handleScroll = (e: React.UIEvent<HTMLDivElement>) => {
    if (!apiType || loadingRef.current || !hasMore) return
    const el = e.currentTarget
    if (el.scrollHeight - el.scrollTop - el.clientHeight <= 24) {
      fetchRemote(pageNumber + 1, query, true)
    }
  }

  // Abort any in-flight request when closing dropdown
  useEffect(() => {
    if (!open) {
      reqIdRef.current += 1
      abortRef.current?.abort()
      loadingRef.current = false
      setLoading(false)
    }
  }, [open])

  // Reset stale remote items when apiType, searchCriteria, or formId changes
  useEffect(() => {
    reqIdRef.current += 1
    abortRef.current?.abort()
    loadingRef.current = false
    lastLoadedKeyRef.current = ''
    setLoading(false)
    setRemoteItems([])
    setPageNumber(1)
    setTotalRecords(0)
  }, [apiType, searchCriteria, formId])

  // Debounced server-side fetch while dropdown is open (skip if same query already loaded)
  useEffect(() => {
    if (!open || !apiType) return
    const currentKey = `${apiType}|${searchCriteria}|${formId}|${query.trim()}`
    if (lastLoadedKeyRef.current === currentKey) return
    const timer = window.setTimeout(() => {
      fetchRemote(1, query, false)
    }, getConfig().debounceTime)
    return () => window.clearTimeout(timer)
  }, [open, apiType, searchCriteria, formId, query, fetchRemote])

  const localFiltered = useMemo(() => {
    if (apiType) return []
    const q = query.trim().toLowerCase()
    if (!q) return options
    return options.filter((o) => o.displayName.toLowerCase().includes(q))
  }, [apiType, options, query])

  const displayList = apiType ? remoteItems : localFiltered
  const hasMore = apiType ? remoteItems.length < totalRecords : false

  const activeLabel = useMemo(() => {
    if (!strValue || strValue === '0') return ''
    const fromOptions = options.find((o) => String(o.value) === strValue)
    if (fromOptions) return fromOptions.displayName
    const fromRemote = remoteItems.find((o) => String(o.value) === strValue)
    if (fromRemote) return fromRemote.displayName
    if (selectedValue === strValue && selectedLabel) return selectedLabel
    return initialLabel
  }, [strValue, options, remoteItems, selectedLabel, selectedValue, initialLabel])

  const handleSelect = (opt: DropDownKeyValue) => {
    setSelectedValue(String(opt.value))
    setSelectedLabel(opt.displayName)
    onChange(String(opt.value))
    setOpen(false)
    setQuery('')
    window.setTimeout(() => triggerRef.current?.focus(), 0)
  }

  useEffect(() => {
    if (!open || apiType) return
    const selIdx = displayList.findIndex((o) => String(o.value) === strValue)
    setActiveIndex(selIdx >= 0 ? selIdx : 0)
  }, [open, query, strValue, apiType, options, displayList])

  useEffect(() => {
    if (!open || displayList.length === 0 || !shouldScrollRef.current) return
    shouldScrollRef.current = false
    optionRefs.current[activeIndex]?.scrollIntoView({ block: 'nearest' })
  }, [activeIndex, open, displayList.length])

  const handleSearchKeyDown = (e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'ArrowDown') {
      e.preventDefault()
      if (displayList.length === 0) return
      const next = Math.min(activeIndex + 1, displayList.length - 1)
      shouldScrollRef.current = true
      setActiveIndex(next)
      if (apiType && next >= displayList.length - 1 && hasMore && !loadingRef.current) {
        fetchRemote(pageNumber + 1, query, true)
      }
    } else if (e.key === 'ArrowUp') {
      e.preventDefault()
      if (displayList.length === 0) return
      shouldScrollRef.current = true
      setActiveIndex((prev) => Math.max(prev - 1, 0))
    } else if (e.key === 'Enter') {
      e.preventDefault()
      if (!loading && displayList[activeIndex]) {
        handleSelect(displayList[activeIndex])
      }
    } else if (e.key === 'Escape') {
      e.preventDefault()
      e.stopPropagation()
      setOpen(false)
      window.setTimeout(() => triggerRef.current?.focus(), 0)
    } else if (e.key === 'Tab') {
      setOpen(false)
    }
  }

  const displayError = formatFieldError(error, label)

  return (
    <div ref={wrapRef} className="relative">
      <label className={`wms-label${error ? ' text-rose-600' : ''}`}>
        {label} {required && <span className="text-rose-500">*</span>}
      </label>

      <button
        ref={triggerRef}
        type="button"
        disabled={disabled}
        title={activeLabel || undefined}
        onClick={() => !disabled && setOpen((o) => !o)}
        onKeyDown={(e) => {
          if (!disabled && (e.key === 'ArrowDown' || e.key === 'ArrowUp')) {
            e.preventDefault()
            setOpen(true)
          }
        }}
        className={`wms-input flex items-center justify-between gap-1 pl-2.5 pr-1.5 text-left ${error ? 'wms-input-error' : ''}`}
      >
        <span className={`truncate ${activeLabel ? 'text-slate-800 dark:text-slate-100' : 'text-slate-400 dark:text-slate-500'}`}>
          {activeLabel || placeholder}
        </span>
        <span className="flex shrink-0 items-center gap-1 text-slate-400 dark:text-slate-500">
          {!disabled && strValue && strValue !== '0' && (
            <span
              role="button"
              tabIndex={-1}
              title="Clear"
              onClick={(e) => {
                e.stopPropagation()
                setSelectedLabel('')
                setSelectedValue('')
                onChange('0')
              }}
              className="rounded p-0.5 hover:bg-slate-100 hover:text-rose-500 dark:hover:bg-slate-800 dark:hover:text-rose-400"
            >
              <FontAwesomeIcon icon={faTimes} className="text-[10px]" />
            </span>
          )}
          <FontAwesomeIcon icon={faChevronDown} className={`text-[9px] transition ${open ? 'rotate-180' : ''}`} />
        </span>
      </button>

      {open && !disabled && (
        <div className="absolute left-0 right-0 z-50 mt-1 overflow-hidden rounded-lg border border-slate-200 bg-white shadow-lg dark:border-slate-700 dark:bg-slate-900">
          <div className="relative border-b border-slate-100 p-2 dark:border-slate-800">
            <FontAwesomeIcon
              icon={faSearch}
              className="pointer-events-none absolute left-4 top-1/2 -translate-y-1/2 text-[11px] text-slate-400 dark:text-slate-500"
            />
            <input
              type="text"
              autoFocus
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              onKeyDown={handleSearchKeyDown}
              placeholder={`Search ${label.toLowerCase()}...`}
              className="h-8 w-full rounded-md border border-slate-200 bg-slate-50 pl-8 pr-3 text-xs text-slate-800 outline-none transition-colors duration-100 placeholder:text-slate-400 focus:border-brand-500 focus:bg-white dark:border-slate-700 dark:bg-slate-950/70 dark:text-slate-100 dark:placeholder:text-slate-500 dark:focus:border-brand-400 dark:focus:bg-slate-950"
            />
          </div>

          <div onScroll={handleScroll} className="max-h-60 overflow-y-auto py-1">
            {!loading && displayList.length === 0 && (
              <div className="px-3 py-4 text-center text-xs text-slate-400 dark:text-slate-500">No records found</div>
            )}

            {displayList.map((opt, idx) => {
              const isSelected = String(opt.value) === strValue
              const isActive = idx === activeIndex
              return (
                <button
                  key={`${opt.value}-${opt.displayName}`}
                  ref={(el) => { optionRefs.current[idx] = el }}
                  type="button"
                  onMouseEnter={() => setActiveIndex(idx)}
                  onClick={() => handleSelect(opt)}
                  className={`flex w-full items-center justify-between border-b border-slate-200/80 px-2.5 py-1 text-left text-xs transition last:border-b-0 dark:border-slate-700/70 ${isSelected
                      ? 'bg-brand-50 font-semibold text-brand-700 dark:bg-brand-950/70 dark:text-brand-300'
                      : isActive
                        ? 'bg-slate-100 text-slate-900 dark:bg-slate-800 dark:text-white'
                        : 'text-slate-700 hover:bg-slate-50 dark:text-slate-200 dark:hover:bg-slate-800/70'
                    }${isActive && isSelected ? ' ring-1 ring-inset ring-brand-300 dark:ring-brand-600' : ''}`}
                >
                  <span className="truncate">{opt.displayName}</span>
                </button>
              )
            })}

            {loading && (
              <div aria-busy="true" aria-label="Loading">
                {(displayList.length > 0
                  ? ['w-3/4', 'w-1/2', 'w-2/3']
                  : ['w-3/4', 'w-1/2', 'w-2/3', 'w-3/5', 'w-1/2']
                ).map((w, i) => (
                  <div key={i} className="px-3 py-1.5">
                    <div className={`h-4 ${w} animate-pulse rounded bg-slate-200/80 dark:bg-slate-700`} />
                  </div>
                ))}
              </div>
            )}
          </div>

          {apiType && totalRecords > 0 && (
            <div className="border-t border-slate-100 bg-slate-50/70 px-3 py-1.5 text-center text-[11px] font-medium text-slate-400 dark:border-slate-800 dark:bg-slate-800/60 dark:text-slate-500">
              {remoteItems.length} / {totalRecords}
              {hasMore ? ' • Scroll for more' : ''}
            </div>
          )}
        </div>
      )}
      {displayError && <span className="wms-field-error">{displayError}</span>}
    </div>
  )
}
