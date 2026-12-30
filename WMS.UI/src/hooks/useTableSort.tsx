import { useCallback, useMemo, useState } from 'react'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faSort, faSortDown, faSortUp } from '@fortawesome/free-solid-svg-icons'

export type SortDir = 'asc' | 'desc'

export interface IndexedRow<T> {
  row: T
  origIdx: number
}

function parseDdMmYyyy(s: string): string {
  const m = /^(\d{2})[-/](\d{2})[-/](\d{4})$/.exec(s.trim())
  return m ? `${m[3]}${m[2]}${m[1]}` : s
}

export function compareValues(a: unknown, b: unknown, type: 'string' | 'number' | 'boolean' | 'date' = 'string'): number {
  if (type === 'number') return Number(a ?? 0) - Number(b ?? 0)
  if (type === 'boolean') return Number(Boolean(a)) - Number(Boolean(b))
  if (type === 'date') return parseDdMmYyyy(String(a ?? '')).localeCompare(parseDdMmYyyy(String(b ?? '')))
  return String(a ?? '').localeCompare(String(b ?? ''), undefined, { numeric: true, sensitivity: 'base' })
}

export function useTableSort<T>() {
  const [{ sortCol, sortDir }, setSort] = useState<{ sortCol: string; sortDir: SortDir }>({
    sortCol: '',
    sortDir: 'asc',
  })

  const handleSort = useCallback((col: string) => {
    setSort((prev) =>
      prev.sortCol === col
        ? { sortCol: prev.sortCol, sortDir: prev.sortDir === 'asc' ? 'desc' : 'asc' }
        : { sortCol: col, sortDir: 'asc' }
    )
  }, [])

  const renderSortIcon = useCallback(
    (col: string) => {
      if (sortCol !== col) return <FontAwesomeIcon icon={faSort} className="ml-1 text-[10px] text-slate-300 dark:text-slate-600" />
      return (
        <FontAwesomeIcon
          icon={sortDir === 'asc' ? faSortUp : faSortDown}
          className="ml-1 text-[10px] text-brand-600 dark:text-brand-400"
        />
      )
    },
    [sortCol, sortDir]
  )

  const sortRows = useCallback(
    (rows: T[], comparator: (a: T, b: T, col: string) => number): IndexedRow<T>[] => {
      const indexed = rows.map((row, origIdx) => ({ row, origIdx }))
      if (!sortCol) return indexed
      const dir = sortDir === 'asc' ? 1 : -1
      return [...indexed].sort((a, b) => comparator(a.row, b.row, sortCol) * dir)
    },
    [sortCol, sortDir]
  )

  const resetSort = useCallback(() => {
    setSort((prev) => (prev.sortCol ? { sortCol: '', sortDir: 'asc' } : prev))
  }, [])

  return { sortCol, sortDir, handleSort, renderSortIcon, sortRows, resetSort }
}

/**
 * Maps each row object reference back to its original index in the unsorted source array.
 */
export function useRowIndexLookup<T>(rows: T[]) {
  const rowIdxMap = useMemo(() => new Map(rows.map((r, i) => [r, i])), [rows])
  return useCallback((d: T) => rowIdxMap.get(d) ?? -1, [rowIdxMap])
}
