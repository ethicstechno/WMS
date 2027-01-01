import { useCallback, useEffect } from 'react'
import { useSearchParams } from 'react-router-dom'

export interface OpenEditOptions {
  /** Replace current history entry (use when switching from View -> Edit so Back returns to the list). */
  replace?: boolean
}

/**
 * EthicsConnect-style query-param form mode controller:
 * Keeps the list page mounted (hidden) while Add / View / Edit is open via URL query params:
 *   - List:  /path
 *   - Add:   /path?add=true
 *   - Edit:  /path?id=123
 *   - View:  /path?id=123&mode=view
 *
 * Closing removes only `add`, `id`, and `mode` so any other query params remain untouched.
 */
export function useListFormMode() {
  const [searchParams, setSearchParams] = useSearchParams()

  const addParam = searchParams.get('add')
  const idParam = searchParams.get('id')
  const modeParam = searchParams.get('mode')

  const isAdd = addParam === 'true'
  const parsedId = idParam ? Number(idParam) : 0
  const recordId = Number.isFinite(parsedId) && parsedId > 0 ? parsedId : 0
  const isView = modeParam === 'view' && recordId > 0
  const isFormOpen = isAdd || recordId > 0

  useEffect(() => {
    if (isFormOpen) {
      window.scrollTo(0, 0)
    }
  }, [isFormOpen, recordId, isAdd])

  const openAdd = useCallback(() => {
    setSearchParams((prev) => {
      const next = new URLSearchParams(prev)
      next.set('add', 'true')
      next.delete('id')
      next.delete('mode')
      return next
    })
  }, [setSearchParams])

  const openView = useCallback(
    (id: number | string) => {
      setSearchParams((prev) => {
        const next = new URLSearchParams(prev)
        next.delete('add')
        next.set('id', String(id))
        next.set('mode', 'view')
        return next
      })
    },
    [setSearchParams],
  )

  const openEdit = useCallback(
    (id: number | string, options?: OpenEditOptions) => {
      setSearchParams(
        (prev) => {
          const next = new URLSearchParams(prev)
          next.delete('add')
          next.set('id', String(id))
          next.delete('mode')
          return next
        },
        options?.replace ? { replace: true } : undefined,
      )
    },
    [setSearchParams],
  )

  const closeForm = useCallback(() => {
    setSearchParams(
      (prev) => {
        const next = new URLSearchParams(prev)
        next.delete('add')
        next.delete('id')
        next.delete('mode')
        return next
      },
      { replace: true },
    )
  }, [setSearchParams])

  return {
    isFormOpen,
    isAdd,
    isView,
    recordId,
    openAdd,
    openView,
    openEdit,
    closeForm,
  }
}

/**
 * Shared optional props accepted by every EditPage when rendered inline
 * inside its parent ListPage (keeping the list mounted in memory).
 */
export interface InlineFormProps {
  recordId?: number
  isViewMode?: boolean
  onClose?: () => void
  onSaved?: () => void
  onSwitchToEdit?: () => void
}
