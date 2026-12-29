export function todayDdMmYyyy(): string {
  const now = new Date()
  const dd = String(now.getDate()).padStart(2, '0')
  const mm = String(now.getMonth() + 1).padStart(2, '0')
  const yyyy = now.getFullYear()
  return `${dd}/${mm}/${yyyy}`
}

export function startOfMonthDdMmYyyy(): string {
  const now = new Date()
  const mm = String(now.getMonth() + 1).padStart(2, '0')
  const yyyy = now.getFullYear()
  return `01/${mm}/${yyyy}`
}

export function toInputDate(value: string): string {
  if (!value) return ''
  const datePart = String(value).trim().split(/[T\s]/)[0]
  if (/^\d{4}-\d{2}-\d{2}$/.test(datePart)) return datePart
  const sep = datePart.includes('/') ? '/' : datePart.includes('-') ? '-' : null
  if (!sep) return datePart
  const parts = datePart.split(sep)
  if (parts.length !== 3) return datePart
  if (parts[0].length === 4) {
    return `${parts[0]}-${parts[1].padStart(2, '0')}-${parts[2].padStart(2, '0')}`
  }
  return `${parts[2]}-${parts[1].padStart(2, '0')}-${parts[0].padStart(2, '0')}`
}

export function fromInputDate(isoDate: string): string {
  if (!isoDate) return ''
  const parts = isoDate.split('-')
  if (parts.length !== 3) return isoDate
  return `${parts[2]}/${parts[1]}/${parts[0]}`
}

export function getFinancialYearBounds(yearId?: number): { min?: string; max?: string } {
  if (!yearId || yearId < 2000) return {}
  const now = new Date()
  const todayIso = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-${String(now.getDate()).padStart(2, '0')}`
  const fyStart = `${yearId}-04-01`
  const fyEnd = `${yearId + 1}-03-31`
  const inActiveFy = todayIso >= fyStart && todayIso <= fyEnd
  return {
    min: fyStart,
    max: inActiveFy ? todayIso : fyEnd,
  }
}

/** Returns true when value is empty or a complete DD/MM/YYYY date with a realistic year (1900–2100). */
export function isValidFilterDate(ddMmYyyy: string): boolean {
  const s = (ddMmYyyy || '').trim()
  if (!s) return true
  const m = /^(\d{2})\/(\d{2})\/(\d{4})$/.exec(s)
  if (!m) return false
  const day = Number(m[1])
  const month = Number(m[2])
  const year = Number(m[3])
  if (year < 1900 || year > 2100 || month < 1 || month > 12 || day < 1 || day > 31) return false
  const d = new Date(year, month - 1, day)
  return d.getFullYear() === year && d.getMonth() === month - 1 && d.getDate() === day
}
