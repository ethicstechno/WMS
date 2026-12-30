import { useCallback, useEffect, useState } from 'react'
import { api } from '../api/client'
import { API_ENDPOINTS } from '../api/endpoints'
import { fromInputDate, toInputDate } from '../common/dateUtils'

export interface DataLockRule {
  categoryMasterId: number
  dataLockTillDate: string
}

export interface DataLockCheckResult {
  locked: boolean
  lockDate?: string
  message?: string
}

function normalizeRules(raw: unknown): DataLockRule[] {
  const list = Array.isArray(raw) ? raw : raw ? [raw] : []
  return list
    .map((item) => {
      const r = item as Record<string, unknown>
      const rawCat = r.categoryMasterId ?? r.categoryId ?? r.CategoryMasterId ?? r.CategoryId ?? 0
      const rawDate = r.dataLockTillDate ?? r.date ?? r.DataLockTillDate ?? r.Date ?? ''
      return {
        categoryMasterId: Number(rawCat) || 0,
        dataLockTillDate: toInputDate(String(rawDate || '')),
      }
    })
    .filter((r) => /^\d{4}-\d{2}-\d{2}$/.test(r.dataLockTillDate))
}

/**
 * Fetches data-lock rules for a transaction form in Add/Edit mode (`enabled === true`).
 * Validates without disabling dates in the calendar picker:
 * - If a rule matches `categoryId`, checks against that rule's date.
 * - Otherwise falls back to a global rule (`categoryMasterId === 0`), if present.
 * - Any date `<= lockDate` is treated as locked.
 */
export function useDataLock(formId: number, enabled: boolean) {
  const [rules, setRules] = useState<DataLockRule[]>([])

  useEffect(() => {
    if (!enabled || !formId || formId <= 0) {
      setRules([])
      return
    }
    let active = true
    const qs = new URLSearchParams({ formId: String(formId) }).toString()
    api
      .get<DataLockRule[] | DataLockRule>(`${API_ENDPOINTS.COMMON_DATA_LOCK}?${qs}`)
      .then((res) => {
        if (!active) return
        if (res.code === 200 && res.data) {
          setRules(normalizeRules(res.data))
        } else {
          setRules([])
        }
      })
      .catch(() => {
        if (active) setRules([])
      })
    return () => {
      active = false
    }
  }, [formId, enabled])

  const getLockDate = useCallback(
    (categoryId?: number): string | null => {
      if (rules.length === 0) return null
      const cat = Number(categoryId || 0)
      const candidates: string[] = []

      const globalRule = rules.find((r) => r.categoryMasterId === 0)
      if (globalRule) candidates.push(globalRule.dataLockTillDate)

      if (cat > 0) {
        const match = rules.find((r) => r.categoryMasterId === cat)
        if (match) candidates.push(match.dataLockTillDate)
      }

      if (candidates.length === 0) return null
      // ISO yyyy-MM-dd strings sort chronologically: pick the strictest (latest) lock date
      return candidates.reduce((latest, curr) => (curr > latest ? curr : latest))
    },
    [rules]
  )

  const checkDateLock = useCallback(
    (selectedDate: string, categoryId?: number): DataLockCheckResult => {
      const lockDate = getLockDate(categoryId)
      if (!lockDate) return { locked: false }
      const isoSelected = toInputDate(selectedDate)
      if (!/^\d{4}-\d{2}-\d{2}$/.test(isoSelected)) return { locked: false }
      if (isoSelected <= lockDate) {
        const displayDate = fromInputDate(lockDate)
        return {
          locked: true,
          lockDate,
          message: `Data is locked up to ${displayDate}. You cannot add or edit on this date or an earlier date.`,
        }
      }
      return { locked: false }
    },
    [getLockDate]
  )

  return { rules, getLockDate, checkDateLock }
}
