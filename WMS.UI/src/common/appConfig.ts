/**
 * Centralized application branding, version, and API configuration.
 * Override any value via Vite environment variables (VITE_*).
 */
export const appConfig = {
  appName: import.meta.env.VITE_APP_NAME || 'Warehouse Management System',
  companyName: import.meta.env.VITE_COMPANY_NAME || 'Exxaro Tiles',
  companyShortName: import.meta.env.VITE_COMPANY_SHORT_NAME || 'Exxaro',
  version: import.meta.env.VITE_APP_VERSION || '1.0.0',
  logoUrl: import.meta.env.VITE_APP_LOGO_URL || '/img/exxaro-white.png',
  compactLogoUrl: import.meta.env.VITE_APP_COMPACT_LOGO_URL || '/favicon-192x192.png',
  apiBaseUrl: (import.meta.env.VITE_API_BASE_URL || 'https://localhost:7080/api').replace(/\/$/, ''),
} as const

/**
 * Resolves a backend relative asset path (e.g. "/Attachment/files/ProfilePic/...")
 * against the API origin instead of the Vite dev server origin.
 */
export function resolveAssetUrl(path?: string | null): string {
  const raw = (path || '').trim()
  if (!raw) return ''
  if (/^(https?:|data:|blob:)/i.test(raw)) return raw
  const origin = appConfig.apiBaseUrl.replace(/\/api\/?$/i, '')
  return `${origin}${raw.startsWith('/') ? '' : '/'}${raw}`
}
