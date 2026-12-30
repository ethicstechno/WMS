export interface RuntimeConfig {
  BASE_URL?: string
  TIMEOUT?: number
  DEBOUNCE_TIME?: number
  APP_NAME?: string
  COMPANY_NAME?: string
  COMPANY_SHORT_NAME?: string
  VERSION?: string
  LOGO_URL?: string
  COMPACT_LOGO_URL?: string
  LOGIN_BG_URL?: string
}

/**
 * Centralized application branding, version, and API configuration.
 * Values are loaded at runtime from /config.json (with defaults as fallback).
 */
export const appConfig = {
  appName: 'Warehouse Management System',
  companyName: 'Exxaro Tiles',
  companyShortName: 'Exxaro',
  version: '1.0.0',
  logoUrl: '/img/exxaro-white.png',
  compactLogoUrl: '/favicon-192x192.png',
  loginBgUrl: '/img/background.jpg',
  apiBaseUrl: 'https://localhost:7080/api',
  timeout: 60000,
  debounceTime: 300,
}

/**
 * Loads runtime configuration from /config.json before the app renders.
 * Falls back to the defaults above if the file cannot be fetched or parsed.
 */
export async function loadConfig(): Promise<typeof appConfig> {
  try {
    const response = await fetch(`/config.json?_t=${Date.now()}`, {
      cache: 'no-store',
      headers: {
        'Cache-Control': 'no-cache, no-store, must-revalidate',
        Pragma: 'no-cache',
      },
    })
    if (!response.ok) {
      return appConfig
    }
    const json = (await response.json()) as RuntimeConfig
    if (typeof json.BASE_URL === 'string' && json.BASE_URL.trim()) {
      appConfig.apiBaseUrl = json.BASE_URL.trim().replace(/\/+$/, '')
    }
    if (typeof json.APP_NAME === 'string' && json.APP_NAME.trim()) {
      appConfig.appName = json.APP_NAME.trim()
    }
    if (typeof json.COMPANY_NAME === 'string' && json.COMPANY_NAME.trim()) {
      appConfig.companyName = json.COMPANY_NAME.trim()
    }
    if (typeof json.COMPANY_SHORT_NAME === 'string' && json.COMPANY_SHORT_NAME.trim()) {
      appConfig.companyShortName = json.COMPANY_SHORT_NAME.trim()
    }
    if (typeof json.VERSION === 'string' && json.VERSION.trim()) {
      appConfig.version = json.VERSION.trim()
    }
    if (typeof json.LOGO_URL === 'string' && json.LOGO_URL.trim()) {
      appConfig.logoUrl = json.LOGO_URL.trim()
    }
    if (typeof json.COMPACT_LOGO_URL === 'string' && json.COMPACT_LOGO_URL.trim()) {
      appConfig.compactLogoUrl = json.COMPACT_LOGO_URL.trim()
    }
    if (typeof json.LOGIN_BG_URL === 'string' && json.LOGIN_BG_URL.trim()) {
      appConfig.loginBgUrl = json.LOGIN_BG_URL.trim()
    }
    if (typeof json.TIMEOUT === 'number' && Number.isFinite(json.TIMEOUT) && json.TIMEOUT > 0) {
      appConfig.timeout = json.TIMEOUT
    }
    if (
      typeof json.DEBOUNCE_TIME === 'number' &&
      Number.isFinite(json.DEBOUNCE_TIME) &&
      json.DEBOUNCE_TIME >= 0
    ) {
      appConfig.debounceTime = json.DEBOUNCE_TIME
    }
  } catch (err) {
    console.error('Failed to load /config.json, using defaults:', err)
  }
  return appConfig
}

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
