import React, { createContext, useContext, useEffect, useState } from 'react'
import { api, getToken, setToken } from '../api/client'
import { API_ENDPOINTS } from '../api/endpoints'
import { MenuMaster, UserInfo } from '../api/types'

export type RightType = 'view' | 'add' | 'edit' | 'delete' | 'rights'

interface LoginPayload {
  token: string
  expiresAt: string
  user: UserInfo
  menus: MenuMaster[]
}

interface AuthContextValue {
  user: UserInfo | null
  menus: MenuMaster[]
  loading: boolean
  isAuthenticated: boolean
  login: (username: string, password: string) => Promise<{ ok: boolean; message?: string }>
  logout: () => void
  updateUser: (patch: Partial<UserInfo>) => void
  hasPermission: (controller: string, right?: RightType) => boolean
  getFormId: (controller: string) => number
}

const AuthContext = createContext<AuthContextValue | null>(null)

const USER_KEY = 'wms_user'
const MENU_KEY = 'wms_menu'

function readStoredUser(): UserInfo | null {
  try {
    const cached = localStorage.getItem(USER_KEY)
    return cached ? (JSON.parse(cached) as UserInfo) : null
  } catch {
    return null
  }
}

function readStoredMenus(): MenuMaster[] {
  try {
    const cached = localStorage.getItem(MENU_KEY)
    return cached ? (JSON.parse(cached) as MenuMaster[]) : []
  } catch {
    return []
  }
}

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [user, setUser] = useState<UserInfo | null>(() => (getToken() ? readStoredUser() : null))
  const [menus, setMenus] = useState<MenuMaster[]>(() => (getToken() ? readStoredMenus() : []))
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    const token = getToken()
    if (!token) {
      setLoading(false)
      return
    }

    // Hydrate immediately from localStorage for fast paint, then refresh /auth/me in background
    const cachedUser = readStoredUser()
    const cachedMenus = readStoredMenus()
    if (cachedUser && cachedMenus.length > 0) {
      setUser(cachedUser)
      setMenus(cachedMenus)
      setLoading(false)
    }

    let cancelled = false
    const meParams = cachedUser
      ? `?userMasterId=${encodeURIComponent(cachedUser.userMasterId)}&userRoleId=${encodeURIComponent(cachedUser.userRoleId)}`
      : ''
    api
      .get<{ user: UserInfo; menus: MenuMaster[] }>(`/auth/me${meParams}`)
      .then((res) => {
        if (cancelled) return
        if (res.code === 200 && res.data) {
          const nextMenus = res.data.menus ?? []
          setUser(res.data.user)
          setMenus(nextMenus)
          localStorage.setItem(USER_KEY, JSON.stringify(res.data.user))
          localStorage.setItem(MENU_KEY, JSON.stringify(nextMenus))
        } else {
          setToken(null)
          localStorage.removeItem(USER_KEY)
          localStorage.removeItem(MENU_KEY)
          setUser(null)
          setMenus([])
        }
      })
      .catch(() => {
        if (cancelled) return
        // Only force logout if there was no cached session or token was rejected (401 handled by interceptor)
        if (!cachedUser || cachedMenus.length === 0) {
          setToken(null)
        }
      })
      .finally(() => {
        if (!cancelled) setLoading(false)
      })

    return () => {
      cancelled = true
    }
  }, [])

  const login = async (username: string, password: string) => {
    try {
      const res = await api.post<LoginPayload>(API_ENDPOINTS.AUTH_LOGIN, { username, password })
      if (res.code === 200 && res.data?.token) {
        const nextMenus = res.data.menus ?? []
        setToken(res.data.token)
        setUser(res.data.user)
        setMenus(nextMenus)
        localStorage.setItem(USER_KEY, JSON.stringify(res.data.user))
        localStorage.setItem(MENU_KEY, JSON.stringify(nextMenus))
        return { ok: true }
      }
      return { ok: false, message: res.message || 'Invalid username or password' }
    } catch {
      return { ok: false, message: 'Unable to connect to server' }
    }
  }

  const logout = () => {
    const finish = () => {
      setToken(null)
      localStorage.clear()
      sessionStorage.clear()
      setUser(null)
      setMenus([])
      window.location.href = '/login'
    }
    api.post('/auth/logout').catch(() => {}).finally(finish)
  }

  const updateUser = (patch: Partial<UserInfo>) => {
    setUser((prev) => {
      if (!prev) return prev
      const next = { ...prev, ...patch }
      localStorage.setItem(USER_KEY, JSON.stringify(next))
      return next
    })
  }

  const getFormId = (controller: string) => {
    const key = controller.trim().toLowerCase()
    const entry = menus.find((m) => (m.controller || '').trim().toLowerCase() === key)
    return entry?.formId ?? 0
  }

  const hasPermission = (controller: string, right: RightType = 'view') => {
    const key = controller.trim().toLowerCase()
    const entry = menus.find((m) => (m.controller || '').trim().toLowerCase() === key)
    if (!entry) return false
    switch (right) {
      case 'add':
        return entry.allowAdd
      case 'edit':
        return entry.allowEdit
      case 'delete':
        return entry.allowDelete
      case 'rights':
        return entry.allowRights
      case 'view':
      default:
        return entry.allowView || entry.allowRights
    }
  }

  return (
    <AuthContext.Provider
      value={{
        user,
        menus,
        loading,
        isAuthenticated: !!user,
        login,
        logout,
        updateUser,
        hasPermission,
        getFormId,
      }}
    >
      {children}
    </AuthContext.Provider>
  )
}

export function useAuth() {
  const ctx = useContext(AuthContext)
  if (!ctx) throw new Error('useAuth must be used inside AuthProvider')
  return ctx
}
