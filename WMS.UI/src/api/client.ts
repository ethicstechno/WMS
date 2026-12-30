import { ApiResponse } from './types'
import { getConfig } from '../common/appConfig'

const TOKEN_KEY = 'wms_access_token'
const USER_KEY = 'wms_user'
const MENU_KEY = 'wms_menu'
let currentFormId = 0

export function getCurrentFormId(): number {
  return currentFormId
}

export function setCurrentFormId(formId: number): void {
  currentFormId = Number.isFinite(formId) && formId > 0 ? formId : 0
}

function appendFormId(path: string): string {
  if (path.startsWith('/auth') || /[?&]formId=/.test(path) || currentFormId <= 0) {
    return path
  }
  const sep = path.includes('?') ? '&' : '?'
  return `${path}${sep}formId=${encodeURIComponent(currentFormId)}`
}

export function getToken(): string | null {
  return localStorage.getItem(TOKEN_KEY)
}

export function setToken(token: string | null): void {
  if (token) {
    localStorage.setItem(TOKEN_KEY, token)
  } else {
    localStorage.clear()
    sessionStorage.clear()
  }
}

export function getLoginUserId(): number | null {
  try {
    const raw = localStorage.getItem(USER_KEY)
    if (!raw) return null
    const parsed = JSON.parse(raw) as { userMasterId?: number }
    const num = Number(parsed?.userMasterId)
    return Number.isFinite(num) && num > 0 ? num : null
  } catch {
    return null
  }
}

export async function apiRequest<T>(
  path: string,
  options: RequestInit = {}
): Promise<ApiResponse<T>> {
  const token = getToken()
  const headers: Record<string, string> = {
    'Content-Type': 'application/json',
    ...(options.headers as Record<string, string> | undefined),
  }

  if (token) {
    headers['Authorization'] = `Bearer ${token}`
  }

  const controller = new AbortController()
  let timedOut = false
  const callerSignal = options.signal
  const onCallerAbort = () => controller.abort(callerSignal?.reason)

  if (callerSignal) {
    if (callerSignal.aborted) {
      controller.abort(callerSignal.reason)
    } else {
      callerSignal.addEventListener('abort', onCallerAbort, { once: true })
    }
  }

  const timeoutMs = getConfig().timeout
  const timeoutId =
    timeoutMs > 0
      ? window.setTimeout(() => {
          timedOut = true
          controller.abort()
        }, timeoutMs)
      : undefined

  let response: Response
  try {
    response = await fetch(`${getConfig().apiBaseUrl}${path}`, {
      ...options,
      headers,
      signal: controller.signal,
    })
  } catch (err) {
    if (timedOut) {
      return { code: 408, message: 'Request timed out. Please try again.' }
    }
    throw err
  } finally {
    if (timeoutId !== undefined) window.clearTimeout(timeoutId)
    if (callerSignal) callerSignal.removeEventListener('abort', onCallerAbort)
  }

  if (response.status === 401) {
    setToken(null)
    if (!window.location.pathname.startsWith('/login')) {
      window.location.href = '/login'
    }
    return { code: 401, message: 'SESSION_EXPIRED' }
  }

  const text = await response.text()
  if (!text) {
    return { code: response.status, message: response.statusText }
  }

  try {
    return JSON.parse(text) as ApiResponse<T>
  } catch {
    return {
      code: response.status >= 400 ? response.status : 500,
      message: text.slice(0, 200) || response.statusText || 'Invalid server response.',
    }
  }
}

export const api = {
  get: <T>(path: string, signal?: AbortSignal) => apiRequest<T>(appendFormId(path), { method: 'GET', signal }),
  post: <T>(path: string, body?: unknown) => {
    const loginUserId = getLoginUserId()
    const isAuth = path.startsWith('/auth')
    const baseBody =
      !isAuth && body !== undefined && body !== null && typeof body === 'object' && !Array.isArray(body)
        ? {
          ...(body as Record<string, unknown>),
          ...(loginUserId ? { actionByUserMasterId: loginUserId } : {}),
          ...(currentFormId > 0 && (body as Record<string, unknown>).formId === undefined
            ? { formId: currentFormId }
            : {}),
        }
        : body
    return apiRequest<T>(appendFormId(path), {
      method: 'POST',
      body: baseBody !== undefined ? JSON.stringify(baseBody) : undefined,
    })
  },
  del: <T>(path: string) => {
    const loginUserId = getLoginUserId()
    const sep = path.includes('?') ? '&' : '?'
    const withUser = loginUserId ? `${path}${sep}actionByUserMasterId=${encodeURIComponent(loginUserId)}` : path
    return apiRequest<T>(appendFormId(withUser), { method: 'DELETE' })
  },
}
