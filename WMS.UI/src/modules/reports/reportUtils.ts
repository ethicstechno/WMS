import { DropDownKeyValue } from '../../api/types'
import { startOfMonthDdMmYyyy, todayDdMmYyyy, toInputDate } from '../../common/dateUtils'

export interface ReportParameterDef {
  controlName: string
  controlType?: string
  parameterType?: string
  displayText?: string
  lableName?: string
  databasefieldName?: string
  compareCriteria?: string
  className?: string
  spName?: string
}

export function isDateParam(p: ReportParameterDef): boolean {
  const t = (p.parameterType || p.controlType || '').trim().toLowerCase()
  const name = (p.controlName || '').trim().toLowerCase()
  return t === 'date' || t === 'datetime' || name === 'fromdate' || name === 'todate'
}

export function getParamLabel(p: ReportParameterDef): string {
  return p.lableName || p.displayText || p.controlName
}

export function getDefaultReportParams(parameters: ReportParameterDef[]): Record<string, string> {
  const defaults: Record<string, string> = {}
  const firstOfMonth = toInputDate(startOfMonthDdMmYyyy())
  const today = toInputDate(todayDdMmYyyy())
  for (const p of parameters || []) {
    const key = p.controlName
    const lower = key.toLowerCase()
    if (isDateParam(p)) {
      if (lower.includes('from')) defaults[key] = firstOfMonth
      else if (lower.includes('to')) defaults[key] = today
      else defaults[key] = today
    }
  }
  return defaults
}

export function sanitizeReportInput(value: string, className?: string): string {
  const cls = (className || '').toLowerCase()
  if (cls === 'numeric') return value.replace(/[^0-9]/g, '')
  if (cls === 'numericdecimal') return value.replace(/[^0-9.]/g, '')
  if (cls === 'numericdecimalnegativeallow') return value.replace(/[^0-9.-]/g, '')
  return value
}

/**
 * Matches legacy WMS.Web SQL-style criteria construction:
 *  - date: AND {databasefieldName} {compareCriteria} '{yyyy-MM-dd}'
 *  - dropdown (> 0): AND {databasefieldName} {compareCriteria} {value}
 *  - text: AND {databasefieldName} {compareCriteria} '{value}'
 *  - numeric / numericdecimal (> 0): AND {databasefieldName} {compareCriteria} {value}
 *  - numericdecimalnegativeallow: AND {databasefieldName} {compareCriteria} {value}
 */
export function getLookupOptions(
  lookups: Record<string, DropDownKeyValue[]> | undefined,
  key: string
): DropDownKeyValue[] | undefined {
  if (!lookups || !key) return undefined
  if (key in lookups) return lookups[key]
  const lower = key.toLowerCase()
  const matchedKey = Object.keys(lookups).find((k) => k.toLowerCase() === lower)
  return matchedKey ? lookups[matchedKey] : undefined
}

export function isPagedLookup(pagedLookups: string[] | undefined, key: string): boolean {
  if (!pagedLookups?.length || !key) return false
  const lower = key.toLowerCase()
  return pagedLookups.some((k) => k.toLowerCase() === lower)
}

export function buildReportCriteria(
  parameters: ReportParameterDef[],
  values: Record<string, string>,
  lookups?: Record<string, DropDownKeyValue[]>,
  pagedLookups?: string[]
): string {
  let criteria = ''
  for (const p of parameters || []) {
    const key = p.controlName
    const rawVal = (values[key] ?? '').trim()
    if (!rawVal) continue

    const field = p.databasefieldName || key
    const op = p.compareCriteria || '='
    const hasLookup = Boolean(getLookupOptions(lookups, key)?.length) || isPagedLookup(pagedLookups, key)
    const cls = (p.className || '').toLowerCase()

    if (isDateParam(p)) {
      criteria += ` AND ${field} ${op} '${rawVal.replace(/'/g, "''")}'`
    } else if (hasLookup) {
      if (Number(rawVal) > 0) {
        criteria += ` AND ${field} ${op} ${rawVal}`
      }
    } else if (cls === 'numeric' || cls === 'numericdecimal') {
      if (rawVal !== '' && Number.isFinite(Number(rawVal)) && /^\d+(\.\d+)?$/.test(rawVal)) {
        criteria += ` AND ${field} ${op} ${rawVal}`
      }
    } else if (cls === 'numericdecimalnegativeallow') {
      if (Number.isFinite(Number(rawVal)) && /^-?\d+(\.\d+)?$/.test(rawVal)) {
        criteria += ` AND ${field} ${op} ${rawVal}`
      }
    } else {
      criteria += ` AND ${field} ${op} '${rawVal.replace(/'/g, "''")}'`
    }
  }
  return criteria
}
