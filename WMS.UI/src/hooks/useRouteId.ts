import { useCallback } from 'react'
import { useParams, useSearchParams } from 'react-router-dom'

/**
 * Safely parses either a `:id` route param OR an `?id=...` query param
 * (EthicsConnect-style inline form mode) into `{ id, numericId, isEdit, isViewMode, exitViewMode }`.
 * Treats `'new'`, `'add'`, and non-numeric values as `numericId = 0, isEdit = false`.
 * Supports `?mode=view` query param for read-only row-click viewing.
 */
export function useRouteId(): {
  id: string | undefined
  numericId: number
  isEdit: boolean
  isViewMode: boolean
  exitViewMode: () => void
} {
  const { id: routeId } = useParams<{ id: string }>()
  const [searchParams, setSearchParams] = useSearchParams()
  const queryId = searchParams.get('id') || undefined
  const id = routeId ?? queryId
  const numericId = id && id !== 'new' && /^\d+$/.test(id) ? Number(id) : 0
  const isEdit = numericId > 0
  const isViewMode = isEdit && searchParams.get('mode') === 'view'

  const exitViewMode = useCallback(() => {
    setSearchParams(
      (prev) => {
        const next = new URLSearchParams(prev)
        next.delete('mode')
        return next
      },
      { replace: true }
    )
  }, [setSearchParams])

  return { id, numericId, isEdit, isViewMode, exitViewMode }
}
