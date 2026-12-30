import { api } from '../../../api/client'
import type { LookupOption } from '../../../common/AsyncLookupInput'
import { findPalletLocationConflict } from './palletRules'

export interface ReceiptItemOptionRaw {
  itemMasterId: number
  itemCode?: string
  itemName: string
  unit?: string
}

export interface ReceiptDetailBase {
  itemMasterId: number
  batchNo: string
  quantity: number
  palletMasterId: number
  palletName: string
  locationMasterId: number
  locationName: string
  batchStatus: string
  remarks: string
}

/**
 * Merges fetched receipt detail rows into an existing detail list while skipping
 * duplicate (itemMasterId, batchNo) entries and applying header pallet/location defaults.
 */
export function mergeReceiptDetailRows<T extends ReceiptDetailBase>({
  existing,
  fetched,
  defaultStatus,
  palletMasterId,
  palletName,
  locationMasterId,
  locationName,
}: {
  existing: T[]
  fetched: T[]
  defaultStatus: string
  palletMasterId: number
  palletName: string
  locationMasterId: number
  locationName: string
}): { rows: T[]; addedCount: number; skippedDupCount: number } {
  const seenKeys = new Set(
    existing.map((ex) => `${ex.itemMasterId}|${(ex.batchNo || '').trim().toLowerCase()}`)
  )
  const headerLocConflict =
    palletMasterId > 0 && locationMasterId > 0
      ? findPalletLocationConflict(
          existing,
          -1,
          palletMasterId,
          locationMasterId,
          palletMasterId,
          locationMasterId
        )
      : undefined

  const newRows: T[] = []
  let skippedDupCount = 0

  for (const d of fetched) {
    const key = `${d.itemMasterId}|${(d.batchNo || '').trim().toLowerCase()}`
    if (seenKeys.has(key)) {
      skippedDupCount += 1
      continue
    }
    seenKeys.add(key)
    newRows.push({
      ...d,
      batchNo: d.batchNo || '',
      quantity: d.quantity || 0,
      palletMasterId,
      palletName,
      locationMasterId: headerLocConflict ? 0 : locationMasterId,
      locationName: headerLocConflict ? '' : locationName,
      batchStatus: d.batchStatus || defaultStatus,
      remarks: d.remarks || '',
    })
  }

  return {
    rows: newRows.length > 0 ? [...existing, ...newRows] : existing,
    addedCount: newRows.length,
    skippedDupCount,
  }
}

/**
 * Fetches `/item-details` in parallel for multiple selected items and merges them
 * cleanly into a transaction's details list with a single summary alert.
 */
export async function fetchAndAddMultipleReceiptItems<T extends ReceiptDetailBase>({
  endpoint,
  selected,
  defaultStatus,
  type = '1',
  onMerge,
  setAlert,
  onDone,
}: {
  endpoint: string
  selected: LookupOption<ReceiptItemOptionRaw>[]
  defaultStatus: string
  type?: string
  onMerge: (fetched: T[], defaultStatus: string) => { addedCount: number; skippedDupCount: number }
  setAlert: (alert: { type: 'success' | 'warning' | 'error'; message: string }) => void
  onDone?: () => void
}) {
  if (selected.length === 0) return

  const fetchedRows: T[] = []
  let failedCount = 0
  // Sequential calls prevent concurrent SqlDbConnection collisions on the backend.
  for (const opt of selected) {
    try {
      const queryItem = (opt.raw.itemCode || opt.raw.itemName).trim()
      const qs = new URLSearchParams({ itemName: queryItem, batchNo: '', type }).toString()
      const res = await api.get<T[]>(`${endpoint}/item-details?${qs}`)
      if (res.code === 200 && Array.isArray(res.data) && res.data.length > 0) {
        fetchedRows.push(...res.data)
      } else {
        failedCount += 1
      }
    } catch {
      failedCount += 1
    }
  }

  if (fetchedRows.length === 0) {
    setAlert({ type: 'warning', message: 'No matching items found.' })
    return false
  }

  const { addedCount, skippedDupCount } = onMerge(fetchedRows, defaultStatus)
  onDone?.()

  if (addedCount > 0) {
    if (skippedDupCount > 0 || failedCount > 0) {
      const parts = [`${addedCount} item${addedCount === 1 ? '' : 's'} added`]
      if (skippedDupCount > 0) parts.push(`${skippedDupCount} already exist`)
      if (failedCount > 0) parts.push(`${failedCount} not found`)
      setAlert({ type: 'warning', message: parts.join(', ') })
    }
  } else if (skippedDupCount > 0) {
    setAlert({ type: 'warning', message: 'Selected item(s) already exist in the list.' })
  }
  return true
}
