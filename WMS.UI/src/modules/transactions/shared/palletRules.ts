/** Rounds a number to 3 decimal places to avoid float drift in qty comparisons. */
export function round3(n: number): number {
  return Math.round(n * 1000) / 1000
}

export interface PalletLocationRow {
  palletMasterId?: number
  locationMasterId?: number
  locationName?: string
  toPalletMasterId?: number
  toLocationMasterId?: number
  toLocationName?: string
}

/**
 * Checks if another row (`i !== idx`) already uses the same pallet with a different location.
 * Supports optional header fallback IDs for receipt rows that inherit header pallet/location.
 */
export function findPalletLocationConflict<T extends PalletLocationRow>(
  rows: T[],
  idx: number,
  palletId: number,
  locationId: number,
  fallbackPalletId = 0,
  fallbackLocationId = 0
): T | null {
  if (!palletId || !locationId) return null
  return (
    rows.find(
      (r, i) =>
        i !== idx &&
        Number(r.palletMasterId || fallbackPalletId || 0) === palletId &&
        Number(r.locationMasterId || fallbackLocationId || 0) > 0 &&
        Number(r.locationMasterId || fallbackLocationId) !== locationId
    ) || null
  )
}

/**
 * Same-pallet / same-location check for destination (`toPalletMasterId` / `toLocationMasterId`) rows.
 */
export function findToPalletLocationConflict<T extends PalletLocationRow>(
  rows: T[],
  idx: number,
  toPalletId: number,
  toLocationId: number
): T | null {
  if (!toPalletId || !toLocationId) return null
  return (
    rows.find(
      (r, i) =>
        i !== idx &&
        Number(r.toPalletMasterId || 0) === toPalletId &&
        Number(r.toLocationMasterId || 0) > 0 &&
        Number(r.toLocationMasterId) !== toLocationId
    ) || null
  )
}
