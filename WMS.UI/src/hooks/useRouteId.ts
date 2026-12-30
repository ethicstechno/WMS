import { useCallback } from 'react'
import { useParams, useSearchParams } from 'react-router-dom'

/**
 * Safely parses a `:id` route param into `{ id, numericId, isEdit, isViewMode, exitViewMode }`.
 * Treats `'new'` and non-numeric values as `numericId = 0, isEdit = false`.
 * Supports `?mode=view` query param for read-only row-click viewing.
 */
export function useRouteId(): {
  id: string | undefined
  numericId: number
  isEdit: boolean
  isViewMode: boolean
  exitViewMode: () => void
} {
  const { id } = useParams<{ id: string }>()
  const [searchParams, setSearchParams] = useSearchParams()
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
