import { useCallback } from 'react'
import { api } from '../api/client'
import { useConfirm } from '../common/ConfirmDialog'

type AlertFn = (alert: { type: 'success' | 'error' | 'warning'; message: string } | null) => void

export interface RemoveDetailRowOptions {
  /** Base detail delete endpoint, e.g. `/item-converts/details`. */
  endpoint: string
  /** Current total row count. */
  rowCount: number
  /** Primary key of the saved detail row (0/undefined for unsaved rows). */
  detailId?: number
  /** Confirm modal title, default 'Remove Line Item'. */
  confirmTitle?: string
  /** Confirm modal message. */
  confirmMessage?: string
  /** Confirm button text, default 'Remove'. */
  confirmText?: string
  /** Guard message when trying to delete the last remaining row. */
  minRowMessage?: string
  /** Fallback error message when API returns non-200. */
  errorFallback?: string
  /** Error message on network/unexpected error. */
  catchMessage?: string
  /** Success alert message, default 'Line item removed.'. */
  successMessage?: string
  /** Callback executed to remove the row from local form state. */
  onRemoved: () => void
  /** Alert setter for displaying feedback. */
  setAlert: AlertFn
}

/**
 * Shared row-removal handler for Transaction Edit pages:
 * checks last-row guard, prompts confirmation, deletes persisted rows via API,
 * and invokes `onRemoved()` to update local state.
 */
export function useRemoveDetailRow() {
  const confirm = useConfirm()

  return useCallback(
    async ({
      endpoint,
      rowCount,
      detailId,
      confirmTitle = 'Remove Line Item',
      confirmMessage = 'Are you sure you want to remove this saved line item?',
      confirmText = 'Remove',
      minRowMessage = 'Do not delete all row in document.',
      errorFallback = 'Unable to remove line item.',
      catchMessage = 'Unable to remove line item. Please try again.',
      successMessage = 'Line item removed.',
      onRemoved,
      setAlert,
    }: RemoveDetailRowOptions) => {
      if (rowCount <= 1) {
        setAlert({ type: 'error', message: minRowMessage })
        return
      }
      if (detailId && detailId > 0) {
        const ok = await confirm({ title: confirmTitle, message: confirmMessage, confirmText })
        if (!ok) return
        try {
          const res = await api.del(`${endpoint}/${detailId}`)
          if (res.code !== 200) {
            setAlert({ type: 'error', message: res.message || errorFallback })
            return
          }
          setAlert({ type: 'success', message: res.message || successMessage })
        } catch {
          setAlert({ type: 'error', message: catchMessage })
          return
        }
      }
      onRemoved()
    },
    [confirm]
  )
}
