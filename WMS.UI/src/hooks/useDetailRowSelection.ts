import { useCallback, useState } from 'react'
import { api } from '../api/client'
import { useConfirm } from '../common/ConfirmDialog'

type AlertFn = (alert: { type: 'success' | 'error' | 'warning'; message: string } | null) => void

export interface UseDetailRowSelectionOptions<T> {
  rows: T[]
  endpoint: string
  getDetailId: (row: T) => number
  isSelectable?: (row: T) => boolean
  onRemoved: (removeSet: Set<number>) => void
  setAlert: AlertFn
}

/**
 * Reusable row selection & sequential bulk-delete hook for Transaction Detail grids.
 */
export function useDetailRowSelection<T>({
  rows,
  endpoint,
  getDetailId,
  isSelectable = () => true,
  onRemoved,
  setAlert,
}: UseDetailRowSelectionOptions<T>) {
  const confirm = useConfirm()
  const [selectedRows, setSelectedRows] = useState<Set<number>>(() => new Set())

  const toggleRowSelect = useCallback((idx: number) => {
    setSelectedRows((prev) => {
      const next = new Set(prev)
      if (next.has(idx)) next.delete(idx)
      else next.add(idx)
      return next
    })
  }, [])

  const toggleSelectAllRows = useCallback(
    (checked: boolean) => {
      if (!checked) {
        setSelectedRows(new Set())
        return
      }
      const next = new Set<number>()
      rows.forEach((row, idx) => {
        if (isSelectable(row)) next.add(idx)
      })
      setSelectedRows(next)
    },
    [rows, isSelectable]
  )

  const clearSelection = useCallback(() => {
    setSelectedRows(new Set())
  }, [])

  const bulkDeleteSelected = useCallback(async () => {
    const indices = Array.from(selectedRows).filter(
      (idx) => idx >= 0 && idx < rows.length && isSelectable(rows[idx])
    )
    if (indices.length === 0) return
    if (rows.length - indices.length < 1) {
      setAlert({ type: 'error', message: 'Do not delete all row in document.' })
      return
    }
    const savedEntries = indices
      .map((idx) => ({ idx, detailId: Number(getDetailId(rows[idx]) || 0) }))
      .filter((e) => e.detailId > 0)
    const unsavedIndices = indices.filter((idx) => Number(getDetailId(rows[idx]) || 0) <= 0)

    const removedIndices = new Set<number>(unsavedIndices)
    let errorMessage: string | null = null

    if (savedEntries.length > 0) {
      const ok = await confirm({
        title: 'Remove Selected Items',
        message: `Are you sure you want to remove ${indices.length} selected item(s)?`,
        confirmText: 'Remove',
      })
      if (!ok) return
      // Sequential deletes prevent concurrent SqlDbConnection collisions on the backend.
      for (const { idx, detailId } of savedEntries) {
        try {
          const res = await api.del(`${endpoint}/${detailId}`)
          if (res.code !== 200) {
            errorMessage = res.message || 'Unable to remove selected line item.'
            break
          }
          removedIndices.add(idx)
        } catch {
          errorMessage = 'Unable to remove selected line item. Please try again.'
          break
        }
      }
    }

    if (removedIndices.size > 0) {
      onRemoved(removedIndices)
      setSelectedRows(new Set())
    }
    if (errorMessage) {
      setAlert({ type: 'error', message: errorMessage })
    }
  }, [selectedRows, rows, isSelectable, getDetailId, confirm, endpoint, onRemoved, setAlert])

  return {
    selectedRows,
    toggleRowSelect,
    toggleSelectAllRows,
    clearSelection,
    bulkDeleteSelected,
  }
}
