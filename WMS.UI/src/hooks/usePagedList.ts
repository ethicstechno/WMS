import { useCallback, useEffect, useRef, useState } from 'react'
import { api } from '../api/client'
import { PagedResult } from '../api/types'
import { useConfirm } from '../common/ConfirmDialog'
import { startOfMonthDdMmYyyy, todayDdMmYyyy } from '../common/dateUtils'
import { useDebouncedDate } from './useDebouncedDate'

export type PagedAlert = { type: 'success' | 'error' | 'warning'; message: string } | null

export interface UsePagedListOptions {
  /** Base API endpoint without `/paged`, e.g. `/stock-receipts` or `/locations`. */
  endpoint: string
  defaultSortColumn: string
  defaultSortDirection: 'ASC' | 'DESC'
  defaultPageSize?: number
  /** Error message shown when the paged fetch throws. */
  loadErrorMessage: string
  /** Enable From Date / To Date state with debounced DD/MM/YYYY values. */
  withDateRange?: boolean
  /** Additional query parameters appended to `/paged?...` (values converted with String). */
  extraParams?: Record<string, string | number>
}

export interface DeleteRowOptions {
  id: number | string
  title: string
  message: string
  successFallback: string
  errorFallback: string
  catchMessage: string
}

/**
 * Shared server-side paged list state, fetching, sorting, searching,
 * optional debounced date range, delete confirmation, and DataTable bindings.
 */
export function usePagedList<T extends Record<string, unknown>>({
  endpoint,
  defaultSortColumn,
  defaultSortDirection,
  defaultPageSize = 10,
  loadErrorMessage,
  withDateRange = false,
  extraParams,
}: UsePagedListOptions) {
  const confirm = useConfirm()

  const [rows, setRows] = useState<T[]>([])
  const [totals, setTotals] = useState<Record<string, number> | undefined>(undefined)
  const [totalRecords, setTotalRecords] = useState(0)
  const [pageNumber, setPageNumber] = useState(1)
  const [pageSize, setPageSize] = useState(defaultPageSize)
  const [searchText, setSearchText] = useState('')
  const [sortColumn, setSortColumn] = useState(defaultSortColumn)
  const [sortDirection, setSortDirection] = useState<'ASC' | 'DESC'>(defaultSortDirection)
  const [loading, setLoading] = useState(true)
  const [alert, setAlert] = useState<PagedAlert>(null)

  const [fromDate, setFromDate] = useState(startOfMonthDdMmYyyy)
  const [toDate, setToDate] = useState(todayDdMmYyyy)
  const debouncedFromDate = useDebouncedDate(fromDate)
  const debouncedToDate = useDebouncedDate(toDate)

  const extraParamsKey = extraParams ? JSON.stringify(extraParams) : ''
  const reqIdRef = useRef(0)
  const abortRef = useRef<AbortController | null>(null)
  const prevSearchRef = useRef(searchText)
  const prevFiltersKeyRef = useRef(`${debouncedFromDate}|${debouncedToDate}|${extraParamsKey}`)

  // Reset to page 1 if date range or extraParams changed
  useEffect(() => {
    const nextKey = `${debouncedFromDate}|${debouncedToDate}|${extraParamsKey}`
    if (prevFiltersKeyRef.current !== nextKey) {
      prevFiltersKeyRef.current = nextKey
      setPageNumber((p) => (p === 1 ? p : 1))
    }
  }, [debouncedFromDate, debouncedToDate, extraParamsKey])

  useEffect(() => {
    return () => {
      reqIdRef.current += 1
      abortRef.current?.abort()
    }
  }, [])

  const loadData = useCallback(async () => {
    abortRef.current?.abort()
    const controller = new AbortController()
    abortRef.current = controller
    const reqId = ++reqIdRef.current
    setLoading(true)
    try {
      const params: Record<string, string> = {
        pageNumber: String(pageNumber),
        pageSize: String(pageSize),
        searchText,
        sortColumn,
        sortDirection,
      }
      if (withDateRange) {
        params.fromDate = debouncedFromDate
        params.toDate = debouncedToDate
      }
      if (extraParamsKey) {
        const parsed = JSON.parse(extraParamsKey) as Record<string, string | number>
        for (const [k, v] of Object.entries(parsed)) {
          params[k] = String(v)
        }
      }
      const qs = new URLSearchParams(params).toString()
      const res = await api.get<PagedResult<T>>(`${endpoint}/paged?${qs}`, controller.signal)
      if (controller.signal.aborted || reqId !== reqIdRef.current) return
      if (res.code === 200 && res.data) {
        setRows(res.data.data || [])
        setTotalRecords(res.data.recordsTotal || 0)
        setTotals(res.data.totals)
      }
    } catch {
      if (controller.signal.aborted || reqId !== reqIdRef.current) return
      setAlert({ type: 'error', message: loadErrorMessage })
    } finally {
      if (!controller.signal.aborted && reqId === reqIdRef.current) {
        setLoading(false)
      }
    }
  }, [
    endpoint,
    pageNumber,
    pageSize,
    searchText,
    sortColumn,
    sortDirection,
    withDateRange,
    debouncedFromDate,
    debouncedToDate,
    extraParamsKey,
    loadErrorMessage,
  ])

  useEffect(() => {
    loadData()
  }, [loadData])

  const deleteRow = useCallback(
    async ({ id, title, message, successFallback, errorFallback, catchMessage }: DeleteRowOptions) => {
      const ok = await confirm({ title, message })
      if (!ok) return
      try {
        const res = await api.del(`${endpoint}/${id}`)
        if (res.code === 200) {
          setAlert({ type: 'success', message: res.message || successFallback })
          if (rows.length === 1 && pageNumber > 1) {
            setPageNumber((p) => Math.max(1, p - 1))
          } else {
            loadData()
          }
        } else {
          setAlert({ type: 'error', message: res.message || errorFallback })
        }
      } catch {
        setAlert({ type: 'error', message: catchMessage })
      }
    },
    [confirm, endpoint, loadData, rows.length, pageNumber]
  )

  const handlePageSizeChange = useCallback((sz: number) => {
    setPageSize(sz)
    setPageNumber(1)
  }, [])

  const handleSearchChange = useCallback((txt: string) => {
    if (prevSearchRef.current === txt) return
    prevSearchRef.current = txt
    setSearchText(txt)
    setPageNumber(1)
  }, [])

  const handleSortChange = useCallback((col: string, dir: 'ASC' | 'DESC') => {
    setSortColumn(col)
    setSortDirection(dir)
    setPageNumber(1)
  }, [])

  const tableProps = {
    rows,
    loading,
    serverSide: true as const,
    totalRecords,
    pageNumber,
    pageSize,
    sortColumn,
    sortDirection,
    onPageChange: setPageNumber,
    onPageSizeChange: handlePageSizeChange,
    onSearchChange: handleSearchChange,
    onSortChange: handleSortChange,
  }

  return {
    rows,
    totals,
    totalRecords,
    pageNumber,
    setPageNumber,
    pageSize,
    searchText,
    sortColumn,
    sortDirection,
    loading,
    alert,
    setAlert,
    fromDate,
    setFromDate,
    toDate,
    setToDate,
    loadData,
    deleteRow,
    tableProps,
  }
}
