import { useParams } from 'react-router-dom'

/**
 * Safely parses a `:id` route param into `{ numericId, isEdit }`.
 * Treats `'new'` and non-numeric values as `numericId = 0, isEdit = false`.
 */
export function useRouteId(): { id: string | undefined; numericId: number; isEdit: boolean } {
  const { id } = useParams<{ id: string }>()
  const numericId = id && id !== 'new' && /^\d+$/.test(id) ? Number(id) : 0
  return { id, numericId, isEdit: numericId > 0 }
}
