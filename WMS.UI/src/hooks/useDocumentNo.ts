import { useCallback, useRef } from 'react'
import { api } from '../api/client'
import { API_ENDPOINTS } from '../api/endpoints'
import { toInputDate } from '../common/dateUtils'
import { useAuth } from '../contexts/AuthContext'

/**
 * Shared auto-generate document number fetcher for Transaction Edit pages.
 * Only calls `/common/document-no` in New mode (`!isEdit`).
 */
export function useDocumentNo(
  tableName: string,
  isEdit: boolean,
  onDocNo: (docNo: number) => void
) {
  const { user } = useAuth()
  const onDocNoRef = useRef(onDocNo)
  onDocNoRef.current = onDocNo
  const reqIdRef = useRef(0)

  return useCallback(
    async (categoryId: number, docDate: string) => {
      if (isEdit) return
      const companyId = user?.companyMasterId || 0
      if (!companyId) return
      const reqId = ++reqIdRef.current
      // Convert dd/MM/yyyy -> yyyy-MM-dd so server Convert.ToDateTime parses cleanly in any OS culture
      const isoDate = toInputDate(docDate)
      const qs = new URLSearchParams({
        tableName,
        companyMasterId: String(companyId),
        branchGodownMasterId: String(user?.branchGodownMasterId || 0),
        categoryMasterId: String(categoryId || 0),
        documentDate: isoDate,
      }).toString()
      try {
        const res = await api.get<number>(`${API_ENDPOINTS.COMMON_DOCUMENT_NO}?${qs}`)
        if (reqId === reqIdRef.current && res.code === 200 && res.data) {
          onDocNoRef.current(Number(res.data))
        }
      } catch {
        // Ignore transient doc-no lookup errors so typing date never causes unhandled rejection
      }
    },
    [tableName, isEdit, user?.companyMasterId, user?.branchGodownMasterId]
  )
}
