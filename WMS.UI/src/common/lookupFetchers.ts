import { api } from '../api/client'
import { API_ENDPOINTS } from '../api/endpoints'
import { PagedResult } from '../api/types'
import { LookupPagedResult } from './AsyncLookupInput'

export interface PalletLookupRaw {
  palletMasterId: number
  palletName: string
  palletCode?: string
  locationMasterId?: number
  locationName?: string
  godownMasterId?: number
  godownName?: string
}

export interface LocationLookupRaw {
  locationMasterId: number
  locationName: string
  locationCode?: string
  godownMasterId?: number
  godownName?: string
}

export interface ItemLookupRaw {
  itemMasterId: number
  itemName: string
  itemCode?: string
  productCode?: string
  unit?: string
}

export interface PartyLookupRaw {
  accountMasterId: number
  accountName: string
  accountCode?: string
}

export async function fetchPalletsPaged(
  query: string,
  pageNumber: number,
  pageSize: number,
  extra?: {
    type?: number
    dataFlag?: number
    unallocated?: number
    itemMasterId?: number
    batchNo?: string
  },
  signal?: AbortSignal
): Promise<LookupPagedResult<PalletLookupRaw>> {
  const qs = new URLSearchParams({
    palletName: query,
    type: String(extra?.type ?? 0),
    dataFlag: String(extra?.dataFlag ?? 0),
    unallocated: String(extra?.unallocated ?? 0),
    itemMasterId: String(extra?.itemMasterId ?? 0),
    batchNo: extra?.batchNo ?? '',
    pageNumber: String(pageNumber),
    pageSize: String(pageSize),
  }).toString()
  const res = await api.get<PagedResult<PalletLookupRaw>>(`${API_ENDPOINTS.COMMON_PALLETS_PAGED}?${qs}`, signal)
  const list = Array.isArray(res.data?.data) ? res.data.data : []
  return {
    total: res.data?.recordsTotal ?? list.length,
    items: list.map((p) => ({
      id: p.palletMasterId,
      label: p.palletName,
      subLabel: [p.palletCode, p.locationName, p.godownName].filter(Boolean).join(' • '),
      raw: p,
    })),
  }
}

export async function fetchLocationsPaged(
  query: string,
  pageNumber: number,
  pageSize: number,
  extra?: { palletMasterId?: number; godownMasterId?: number; type?: number },
  signal?: AbortSignal
): Promise<LookupPagedResult<LocationLookupRaw>> {
  const qs = new URLSearchParams({
    locationName: query,
    palletMasterId: String(extra?.palletMasterId ?? 0),
    godownMasterId: String(extra?.godownMasterId ?? 0),
    type: String(extra?.type ?? 0),
    pageNumber: String(pageNumber),
    pageSize: String(pageSize),
  }).toString()
  const res = await api.get<PagedResult<LocationLookupRaw>>(`${API_ENDPOINTS.COMMON_LOCATIONS_PAGED}?${qs}`, signal)
  const list = Array.isArray(res.data?.data) ? res.data.data : []
  return {
    total: res.data?.recordsTotal ?? list.length,
    items: list.map((l) => ({
      id: l.locationMasterId,
      label: l.locationName,
      subLabel: [l.locationCode, l.godownName].filter(Boolean).join(' • '),
      raw: l,
    })),
  }
}

export async function fetchItemsPaged(
  query: string,
  pageNumber: number,
  pageSize: number,
  type = 0,
  signal?: AbortSignal
): Promise<LookupPagedResult<ItemLookupRaw>> {
  const qs = new URLSearchParams({
    itemName: query,
    type: String(type),
    pageNumber: String(pageNumber),
    pageSize: String(pageSize),
  }).toString()
  const res = await api.get<PagedResult<ItemLookupRaw>>(`${API_ENDPOINTS.COMMON_ITEMS_PAGED}?${qs}`, signal)
  const list = Array.isArray(res.data?.data) ? res.data.data : []
  return {
    total: res.data?.recordsTotal ?? list.length,
    items: list.map((it) => ({
      id: it.itemMasterId,
      label: it.itemName,
      subLabel: [it.itemCode, it.productCode, it.unit].filter(Boolean).join(' • '),
      raw: it,
    })),
  }
}

export async function fetchPartiesPaged(
  query: string,
  pageNumber: number,
  pageSize: number,
  type = 0,
  signal?: AbortSignal
): Promise<LookupPagedResult<PartyLookupRaw>> {
  const qs = new URLSearchParams({
    partyAccountName: query,
    type: String(type),
    pageNumber: String(pageNumber),
    pageSize: String(pageSize),
  }).toString()
  const res = await api.get<PagedResult<PartyLookupRaw>>(`${API_ENDPOINTS.COMMON_PARTIES_PAGED}?${qs}`, signal)
  const list = Array.isArray(res.data?.data) ? res.data.data : []
  return {
    total: res.data?.recordsTotal ?? list.length,
    items: list.map((pt) => ({
      id: pt.accountMasterId,
      label: pt.accountName,
      subLabel: pt.accountCode || undefined,
      raw: pt,
    })),
  }
}

/**
 * Shared active pallet paged fetcher (`type: 1, dataFlag: 0`) used across transaction list filter bars.
 */
export function fetchActivePallets(
  query: string,
  pageNumber: number,
  pageSize: number,
  signal?: AbortSignal
): Promise<LookupPagedResult<PalletLookupRaw>> {
  return fetchPalletsPaged(query, pageNumber, pageSize, { type: 1, dataFlag: 0 }, signal)
}

/**
 * First-match lookup helper for pallet QR scan codes.
 */
export async function lookupPalletByCode<T extends PalletLookupRaw = PalletLookupRaw>(
  code: string,
  extra?: {
    type?: number
    dataFlag?: number
    unallocated?: number
    itemMasterId?: number
    batchNo?: string
    topRecord?: number
  }
): Promise<T | null> {
  const params: Record<string, string> = {
    palletName: code,
    type: String(extra?.type ?? 1),
    dataFlag: String(extra?.dataFlag ?? 0),
  }
  if (extra?.unallocated !== undefined) params.unallocated = String(extra.unallocated)
  if (extra?.itemMasterId !== undefined) params.itemMasterId = String(extra.itemMasterId)
  if (extra?.batchNo !== undefined) params.batchNo = extra.batchNo
  if (extra?.topRecord !== undefined) params.topRecord = String(extra.topRecord)
  const qs = new URLSearchParams(params).toString()
  const res = await api.get<T[]>(`${API_ENDPOINTS.COMMON_PALLETS}?${qs}`)
  return Array.isArray(res.data) && res.data.length > 0 ? res.data[0] : null
}

/**
 * First-match lookup helper for location QR scan codes.
 */
export async function lookupLocationByCode<T extends LocationLookupRaw = LocationLookupRaw>(
  code: string,
  extra?: { palletMasterId?: number; godownMasterId?: number; type?: number }
): Promise<T | null> {
  const params: Record<string, string> = {
    locationName: code,
    type: String(extra?.type ?? 1),
  }
  if (extra?.palletMasterId !== undefined) params.palletMasterId = String(extra.palletMasterId)
  if (extra?.godownMasterId !== undefined) params.godownMasterId = String(extra.godownMasterId)
  const qs = new URLSearchParams(params).toString()
  const res = await api.get<T[]>(`${API_ENDPOINTS.COMMON_LOCATIONS}?${qs}`)
  return Array.isArray(res.data) && res.data.length > 0 ? res.data[0] : null
}

/**
 * First-match lookup helper for item QR scan codes.
 */
export async function lookupItemByCode<T extends ItemLookupRaw = ItemLookupRaw>(
  code: string,
  type = 1
): Promise<T | null> {
  const qs = new URLSearchParams({
    itemName: code,
    type: String(type),
  }).toString()
  const res = await api.get<T[]>(`${API_ENDPOINTS.COMMON_ITEMS}?${qs}`)
  return Array.isArray(res.data) && res.data.length > 0 ? res.data[0] : null
}
