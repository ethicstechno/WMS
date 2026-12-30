/**
 * Centralized API endpoint registry for WMS.UI (single source of truth).
 * All paths are relative to `getConfig().apiBaseUrl` (defined in `common/appConfig.ts`).
 */
export const API_ENDPOINTS = {
  // Masters (4)
  USERS: '/users',
  USER_ROLES: '/user-roles',
  PALLETS: '/pallets',
  LOCATIONS: '/locations',

  // Transactions (7)
  STOCK_RECEIPTS: '/stock-receipts',
  LOCATION_TRANSFERS: '/location-transfers',
  PALLET_TRANSFERS: '/pallet-transfers',
  ITEM_CONVERTS: '/item-converts',
  MATERIAL_LOADINGS: '/material-loadings',
  PROD_REC_JOB_WORKERS: '/prod-rec-job-workers',
  ITEM_CONVERT_PRAJW: '/item-convert-prajw',

  // Common helpers
  AUTH_LOGIN: '/auth/login',
  AUTH_CHANGE_PASSWORD: '/users/change-password',
  USER_CHANGE_PROFILE: '/users/change-profile',
  LOOKUPS: '/lookups',
  AUDIT_HISTORY: '/common/audit-history',
  COMMON_DOCUMENT_NO: '/common/document-no',
  COMMON_DATA_LOCK: '/common/data-lock',
  COMMON_PALLETS: '/common/pallets',
  COMMON_PALLETS_PAGED: '/common/pallets/paged',
  COMMON_LOCATIONS: '/common/locations',
  COMMON_LOCATIONS_PAGED: '/common/locations/paged',
  COMMON_ITEMS: '/common/items',
  COMMON_ITEMS_PAGED: '/common/items/paged',
  COMMON_PARTIES_PAGED: '/common/parties/paged',
  COMMON_DROPDOWN_PAGED: (apiType: string) => `/common/dropdown/${apiType}/paged`,
  QR_GENERATE: '/qr-codes/generate',
  REPORTS: '/reports',
  REPORTS_DATA: '/reports/data',
  REPORTS_CRYSTAL: '/reports/crystal',
  REPORTS_EDIT: '/reports/edit',
  REPORTS_UPDATE: (type: string, table: string, id: string) =>
    `/reports/update/${encodeURIComponent(type)}/${encodeURIComponent(table)}/${encodeURIComponent(id)}`,

  // Path builders
  byId: (base: string, id: number | string) => `${base}/${id}`,
  details: (base: string) => `${base}/details`,
  lookups: (base: string, query?: string) =>
    query ? `${base}/lookups?${query}` : `${base}/lookups`,
} as const
