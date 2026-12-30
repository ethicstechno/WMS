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
  PRIMARY_COLOR?: string
}

export interface AppConfig {
  appName: string
  companyName: string
  companyShortName: string
  version: string
  logoUrl: string
  compactLogoUrl: string
  loginBgUrl: string
  primaryColor: string
  apiBaseUrl: string
  timeout: number
  debounceTime: number
}

let _config: AppConfig | null = null

/**
 * Returns the runtime configuration loaded from /config.json.
 * Call `await loadConfig()` in main.tsx before rendering the app.
 */
export function getConfig(): AppConfig {
  if (!_config) {
    throw new Error('Config not loaded. Call loadConfig() before accessing getConfig().')
  }
  return _config
}

type Rgb = [number, number, number]

function parseHexColor(hex: string): Rgb | null {
  const clean = hex.trim().replace(/^#/, '')
  const full =
    clean.length === 3
      ? clean
        .split('')
        .map((c) => c + c)
        .join('')
      : clean
  if (!/^[0-9a-fA-F]{6}$/.test(full)) return null
  return [
    parseInt(full.slice(0, 2), 16),
    parseInt(full.slice(2, 4), 16),
    parseInt(full.slice(4, 6), 16),
  ]
}

function mixRgb(a: Rgb, b: Rgb, weight: number): Rgb {
  return [
    Math.round(a[0] + (b[0] - a[0]) * weight),
    Math.round(a[1] + (b[1] - a[1]) * weight),
    Math.round(a[2] + (b[2] - a[2]) * weight),
  ]
}

/**
 * Generates --brand-50..--brand-950 CSS variables (RGB triplets) from a hex color
 * so Tailwind opacity modifiers (e.g. bg-brand-500/20) work dynamically at runtime.
 */
export function applyPrimaryColor(hex: string): void {
  const base = parseHexColor(hex)
  if (!base || typeof document === 'undefined') return
  const white: Rgb = [255, 255, 255]
  const black: Rgb = [0, 0, 0]
  const scale: Record<string, Rgb> = {
    50: mixRgb(base, white, 0.92),
    100: mixRgb(base, white, 0.84),
    200: mixRgb(base, white, 0.68),
    300: mixRgb(base, white, 0.5),
    400: mixRgb(base, white, 0.28),
    500: mixRgb(base, white, 0.12),
    600: base,
    700: mixRgb(base, black, 0.16),
    800: mixRgb(base, black, 0.3),
    900: mixRgb(base, black, 0.44),
    950: mixRgb(base, black, 0.68),
  }
  const root = document.documentElement.style
  for (const [shade, rgb] of Object.entries(scale)) {
    root.setProperty(`--brand-${shade}`, `${rgb[0]} ${rgb[1]} ${rgb[2]}`)
  }
}

/**
 * Loads runtime configuration from /config.json before the app renders.
 */
export async function loadConfig(): Promise<AppConfig> {
  const next: AppConfig = {
    appName: '',
    companyName: '',
    companyShortName: '',
    version: '',
    logoUrl: '',
    compactLogoUrl: '',
    loginBgUrl: '',
    primaryColor: '',
    apiBaseUrl: '',
    timeout: 60000,
    debounceTime: 300,
  }
  try {
    const response = await fetch(`/config.json?_t=${Date.now()}`, {
      cache: 'no-store',
      headers: {
        'Cache-Control': 'no-cache, no-store, must-revalidate',
        Pragma: 'no-cache',
      },
    })
    if (response.ok) {
      const json = (await response.json()) as RuntimeConfig
      if (typeof json.BASE_URL === 'string' && json.BASE_URL.trim()) {
        next.apiBaseUrl = json.BASE_URL.trim().replace(/\/+$/, '')
      }
      if (typeof json.APP_NAME === 'string' && json.APP_NAME.trim()) {
        next.appName = json.APP_NAME.trim()
      }
      if (typeof json.COMPANY_NAME === 'string' && json.COMPANY_NAME.trim()) {
        next.companyName = json.COMPANY_NAME.trim()
      }
      if (typeof json.COMPANY_SHORT_NAME === 'string' && json.COMPANY_SHORT_NAME.trim()) {
        next.companyShortName = json.COMPANY_SHORT_NAME.trim()
      }
      if (typeof json.VERSION === 'string' && json.VERSION.trim()) {
        next.version = json.VERSION.trim()
      }
      if (typeof json.LOGO_URL === 'string' && json.LOGO_URL.trim()) {
        next.logoUrl = json.LOGO_URL.trim()
      }
      if (typeof json.COMPACT_LOGO_URL === 'string' && json.COMPACT_LOGO_URL.trim()) {
        next.compactLogoUrl = json.COMPACT_LOGO_URL.trim()
      }
      if (typeof json.LOGIN_BG_URL === 'string' && json.LOGIN_BG_URL.trim()) {
        next.loginBgUrl = json.LOGIN_BG_URL.trim()
      }
      if (typeof json.PRIMARY_COLOR === 'string' && json.PRIMARY_COLOR.trim()) {
        next.primaryColor = json.PRIMARY_COLOR.trim()
        applyPrimaryColor(next.primaryColor)
      }
      if (typeof json.TIMEOUT === 'number' && Number.isFinite(json.TIMEOUT) && json.TIMEOUT > 0) {
        next.timeout = json.TIMEOUT
      }
      if (
        typeof json.DEBOUNCE_TIME === 'number' &&
        Number.isFinite(json.DEBOUNCE_TIME) &&
        json.DEBOUNCE_TIME >= 0
      ) {
        next.debounceTime = json.DEBOUNCE_TIME
      }
    }
  } catch (err) {
    console.error('Failed to load /config.json:', err)
  }
  _config = next
  return next
}

/**
 * Resolves a backend relative asset path (e.g. "/Attachment/files/ProfilePic/...")
 * against the API origin instead of the Vite dev server origin.
 */
export function resolveAssetUrl(path?: string | null): string {
  const raw = (path || '').trim()
  if (!raw) return ''
  if (/^(https?:|data:|blob:)/i.test(raw)) return raw
  const origin = (_config?.apiBaseUrl || '').replace(/\/api\/?$/i, '')
  return `${origin}${raw.startsWith('/') ? '' : '/'}${raw}`
}
