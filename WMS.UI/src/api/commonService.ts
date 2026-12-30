import { api } from './client'
import { API_ENDPOINTS } from './endpoints'

/**
 * Shared CRUD service helpers (EthicsConnect `CommonService.ts` style).
 * Keeps API call shapes consistent across Masters & Transactions.
 */
export const commonService = {
  getById: <T>(baseEndpoint: string, id: number | string, signal?: AbortSignal) =>
    api.get<T>(API_ENDPOINTS.byId(baseEndpoint, id), signal),

  save: <T = unknown>(baseEndpoint: string, payload: unknown) =>
    api.post<T>(baseEndpoint, payload),

  remove: <T = unknown>(baseEndpoint: string, id: number | string) =>
    api.del<T>(API_ENDPOINTS.byId(baseEndpoint, id)),

  getLookups: <T>(baseEndpoint: string, query?: string, signal?: AbortSignal) =>
    api.get<T>(API_ENDPOINTS.lookups(baseEndpoint, query), signal),

  generateQr: (payload: { data: string; name?: string; folderName?: string }) =>
    api.post<string>(API_ENDPOINTS.QR_GENERATE, payload),
}
