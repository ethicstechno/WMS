export interface ParsedItemQr {
  itemCode: string
  itemBatch: string
  valid: boolean
}

/**
 * Matches legacy WMS.Web 10-character item code + up to 40-character batch slicing:
 *   itemCode = val.slice(0, 10).trim()
 *   itemBatch = val.substr(10, 40).trim()
 */
export function parseItemQr(raw: string | null | undefined): ParsedItemQr {
  const val = String(raw ?? '').trim()
  const itemCode = val.slice(0, 10).trim()
  const itemBatch = val.slice(10, 50).trim()
  return {
    itemCode,
    itemBatch,
    valid: itemCode.length === 10,
  }
}
