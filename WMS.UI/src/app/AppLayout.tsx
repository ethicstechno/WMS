import { useEffect, useMemo, useRef, useState } from 'react'
import { Link, Outlet, useLocation } from 'react-router-dom'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import {
  faBars,
  faCamera,
  faChevronDown,
  faChevronRight,
  faDesktop,
  faKey,
  faMoon,
  faSearch,
  faSun,
  faXmark,
} from '@fortawesome/free-solid-svg-icons'
import { useAuth } from '../contexts/AuthContext'
import { useTheme, type ThemeMode } from '../contexts/ThemeContext'
import { api, setCurrentFormId } from '../api/client'
import { API_ENDPOINTS } from '../api/endpoints'
import { ErrorBoundary } from '../common/ErrorBoundary'
import { useToast } from '../common/Toast'
import { getConfig, resolveAssetUrl } from '../common/appConfig'
import { APP_ICONS, DASHBOARD_ICON_SRC, getGroupIconSrc } from '../common/appIcons'
import { resolveCardVisual, resolveRoute } from '../common/menuMetadata'
import { useFormKeyboardShortcuts } from '../hooks/useFormKeyboardShortcuts'
import { ChangePasswordModal } from './ChangePasswordModal'

export { resolveRoute }

export function AppLayout() {
  const { user, menus, logout, updateUser } = useAuth()
  const { theme, isDark, setTheme, toggleTheme } = useTheme()
  const toast = useToast()
  const location = useLocation()
  const [sidebarOpen, setSidebarOpen] = useState(true)
  const [sidebarHovered, setSidebarHovered] = useState(false)
  const [mobileOpen, setMobileOpen] = useState(false)
  const [openGroupId, setOpenGroupId] = useState<number | null>(null)
  const [menuSearch, setMenuSearch] = useState('')
  const [profileOpen, setProfileOpen] = useState(false)
  const [avatarError, setAvatarError] = useState(false)
  const [pwOpen, setPwOpen] = useState(false)
  const profileRef = useRef<HTMLDivElement>(null)
  const avatarInputRef = useRef<HTMLInputElement>(null)
  const leaveTimerRef = useRef<number | null>(null)

  const handleSidebarEnter = () => {
    if (leaveTimerRef.current) {
      window.clearTimeout(leaveTimerRef.current)
      leaveTimerRef.current = null
    }
    if (!sidebarOpen && window.innerWidth >= 1024) {
      setSidebarHovered(true)
    }
  }

  const handleSidebarLeave = () => {
    if (leaveTimerRef.current) window.clearTimeout(leaveTimerRef.current)
    leaveTimerRef.current = window.setTimeout(() => {
      setSidebarHovered(false)
    }, 160)
  }

  useEffect(() => {
    return () => {
      if (leaveTimerRef.current) window.clearTimeout(leaveTimerRef.current)
    }
  }, [])

  useFormKeyboardShortcuts()

  const compressAvatar = (file: File, maxSize = 512, quality = 0.85): Promise<{ dataUrl: string; fileName: string }> =>
    new Promise((resolve, reject) => {
      const objectUrl = URL.createObjectURL(file)
      const img = new Image()
      img.onload = () => {
        try {
          URL.revokeObjectURL(objectUrl)
          let { width, height } = img
          if (width > maxSize || height > maxSize) {
            const scale = maxSize / Math.max(width, height)
            width = Math.max(1, Math.round(width * scale))
            height = Math.max(1, Math.round(height * scale))
          }
          const canvas = document.createElement('canvas')
          canvas.width = width
          canvas.height = height
          const ctx = canvas.getContext('2d')
          if (!ctx) {
            reject(new Error('Canvas context unavailable'))
            return
          }
          ctx.fillStyle = '#ffffff'
          ctx.fillRect(0, 0, width, height)
          ctx.drawImage(img, 0, 0, width, height)
          const dataUrl = canvas.toDataURL('image/jpeg', quality)
          const baseName = file.name.replace(/\.[^.]+$/, '') || 'profile'
          resolve({ dataUrl, fileName: `${baseName}.jpg` })
        } catch (err) {
          reject(err)
        }
      }
      img.onerror = () => {
        URL.revokeObjectURL(objectUrl)
        reject(new Error('Unable to load image'))
      }
      img.src = objectUrl
    })

  const handleAvatarUpload = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0]
    e.target.value = ''
    if (!file || !user) return
    if (!file.type.startsWith('image/')) {
      toast.error('Please select a valid image file.')
      return
    }
    try {
      const { dataUrl, fileName } = await compressAvatar(file)
      const res = await api.post<{ profilePic?: string }>(API_ENDPOINTS.USER_CHANGE_PROFILE, {
        userMasterId: user.userMasterId,
        attachmentData: dataUrl,
        attachmentFileName: fileName,
      })
      if (res.code === 200) {
        const newPic = res.data?.profilePic
        updateUser({ profilePic: newPic || dataUrl })
        setAvatarError(false)
        toast.success('Profile image updated.')
      } else {
        toast.error(res.message || 'Failed to update profile image.')
      }
    } catch {
      toast.error('Unable to upload profile image. Please try again.')
    }
  }

  useEffect(() => {
    const onOutside = (e: MouseEvent) => {
      if (profileRef.current && !profileRef.current.contains(e.target as Node)) {
        setProfileOpen(false)
      }
    }
    document.addEventListener('mousedown', onOutside)
    return () => document.removeEventListener('mousedown', onOutside)
  }, [])

  const topGroups = useMemo(
    () => menus.filter((m) => m.parentId === 1).sort((a, b) => a.displayRank - b.displayRank),
    [menus]
  )

  const activeMenu = useMemo(
    () =>
      menus.find((m) => {
        if (m.parentId === 1 || !m.hasAccess) return false
        const target = resolveRoute(m)
        if (target === '/') return false
        return location.pathname === target || location.pathname.startsWith(`${target}/`)
      }) ?? null,
    [location.pathname, menus]
  )
  // Sync active formId only when it changes so child pages always have it before their first API call
  const nextFormId = activeMenu?.formId ?? 0
  const lastFormIdRef = useRef<number | null>(null)
  if (lastFormIdRef.current !== nextFormId) {
    lastFormIdRef.current = nextFormId
    setCurrentFormId(nextFormId)
  }

  // Dynamic breadcrumbs derived from activeMenu & current URL
  const breadcrumb = useMemo(() => {
    if (!activeMenu) return null
    const group = topGroups.find((g) => g.formId === activeMenu.parentId) ?? null
    const baseRoute = resolveRoute(activeMenu)
    const rest = baseRoute !== '/' && location.pathname.startsWith(`${baseRoute}/`)
      ? location.pathname.slice(baseRoute.length + 1)
      : ''
    let modeLabel: string | null = null
    if (rest === 'new') modeLabel = 'Create'
    else if (rest) modeLabel = new URLSearchParams(location.search).get('mode') === 'view' ? 'View' : 'Update'
    return {
      groupText: group?.menuText ?? null,
      menuText: activeMenu.menuText,
      baseRoute,
      modeLabel,
    }
  }, [activeMenu, topGroups, location.pathname, location.search])

  // Mobile drawer swipe gestures (edge-swipe right to open, swipe left to close)
  const touchStartRef = useRef<{ x: number; y: number; edge: boolean } | null>(null)
  useEffect(() => {
    const onTouchStart = (e: TouchEvent) => {
      if (window.innerWidth >= 1024) return
      const t = e.touches[0]
      if (!t) return
      touchStartRef.current = { x: t.clientX, y: t.clientY, edge: t.clientX <= 28 }
    }
    const onTouchEnd = (e: TouchEvent) => {
      if (window.innerWidth >= 1024 || !touchStartRef.current) return
      const t = e.changedTouches[0]
      if (!t) return
      const { x, y, edge } = touchStartRef.current
      touchStartRef.current = null
      const dx = t.clientX - x
      const dy = Math.abs(t.clientY - y)
      if (Math.abs(dx) < 60 || Math.abs(dx) < dy * 1.5) return
      if (!mobileOpen && edge && dx > 60) setMobileOpen(true)
      else if (mobileOpen && dx < -60) setMobileOpen(false)
    }
    window.addEventListener('touchstart', onTouchStart, { passive: true })
    window.addEventListener('touchend', onTouchEnd, { passive: true })
    return () => {
      window.removeEventListener('touchstart', onTouchStart)
      window.removeEventListener('touchend', onTouchEnd)
    }
  }, [mobileOpen])

  // Auto-open ONLY the group that contains the active route (accordion behavior)
  useEffect(() => {
    const activeGroup = topGroups.find((group) =>
      menus.some((m) => {
        if (m.parentId !== group.formId || !m.hasAccess) return false
        const target = resolveRoute(m)
        if (target === '/') return false
        return location.pathname === target || location.pathname.startsWith(`${target}/`)
      })
    )
    setOpenGroupId(activeGroup ? activeGroup.formId : null)
  }, [location.pathname, topGroups, menus])

  const handleGroupClick = (formId: number) => {
    if (!sidebarOpen && !sidebarHovered && window.innerWidth >= 1024) {
      setSidebarOpen(true)
      setOpenGroupId(formId)
      return
    }
    setOpenGroupId((prev) => (prev === formId ? null : formId))
  }

  const renderSidebarContent = (isMobile = false) => {
    const expanded = isMobile || sidebarOpen || sidebarHovered

    return (
      <div className="flex h-full flex-col border-r border-slate-200/90 bg-white text-slate-700 transition-colors duration-150 dark:border-slate-800 dark:bg-slate-900 dark:text-slate-200">
        {/* Brand Header */}
        <div className="flex h-11 shrink-0 items-center justify-between border-b border-slate-200/80 px-3 dark:border-slate-800">
          <Link
            to="/"
            className={`flex items-center justify-center ${!expanded ? 'mx-auto' : 'flex-1'}`}
            title={`WMS — ${getConfig().companyName}`}
          >
            {expanded ? (
              <img
                src={getConfig().logoUrl}
                alt={getConfig().companyName}
                className="h-7 w-auto max-w-[145px] object-contain dark:rounded-md dark:bg-white/95 dark:px-2 dark:py-0.5"
              />
            ) : (
              <img
                src={getConfig().compactLogoUrl}
                alt={getConfig().companyShortName}
                className="h-6 w-6 object-contain"
              />
            )}
          </Link>
          {isMobile && (
            <button
              onClick={() => setMobileOpen(false)}
              className="rounded-lg p-1.5 text-slate-400 hover:bg-slate-100 hover:text-slate-700 dark:hover:bg-slate-800 dark:hover:text-slate-200"
            >
              <FontAwesomeIcon icon={faXmark} />
            </button>
          )}
        </div>

        {/* Dynamic Menu Search (EthicsConnect-style) */}
        {expanded && (
          <div className="shrink-0 px-2.5 pt-2 pb-1">
            <div className="relative">
              <FontAwesomeIcon
                icon={faSearch}
                className="pointer-events-none absolute left-2.5 top-1/2 -translate-y-1/2 text-[10px] text-slate-400 dark:text-slate-500"
              />
              <input
                type="text"
                value={menuSearch}
                onChange={(e) => setMenuSearch(e.target.value)}
                placeholder="Search menu..."
                className="h-7 w-full rounded-md border border-slate-200 bg-slate-50/80 pl-7 pr-6 text-xs text-slate-700 placeholder:text-slate-400 outline-none transition focus:border-brand-400 focus:bg-white focus:ring-2 focus:ring-brand-500/15 dark:border-slate-700 dark:bg-slate-950/60 dark:text-slate-100 dark:placeholder:text-slate-500 dark:focus:border-brand-400 dark:focus:bg-slate-950"
              />
              {menuSearch && (
                <button
                  type="button"
                  aria-label="Clear menu search"
                  onClick={() => setMenuSearch('')}
                  className="absolute right-2 top-1/2 -translate-y-1/2 rounded p-0.5 text-slate-400 hover:text-slate-700 dark:hover:text-slate-200"
                >
                  <FontAwesomeIcon icon={faXmark} className="text-[10px]" />
                </button>
              )}
            </div>
          </div>
        )}

        {/* Navigation */}
        <nav className={`flex-1 overflow-y-auto py-2 ${!expanded ? 'space-y-2 px-1.5' : 'space-y-0.5 px-2'}`}>
          {(() => {
            const q = menuSearch.trim().toLowerCase()
            const dashboardMatches = !q || 'dashboard'.includes(q)
            const isDashboardActive = location.pathname === '/'
            if (!dashboardMatches) return null
            if (!expanded) {
              return (
                <Link
                  to="/"
                  onClick={() => setMobileOpen(false)}
                  title="Dashboard"
                  className={`flex flex-col items-center justify-center gap-1 rounded-xl px-1 py-2 transition-all duration-150 outline-none focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-400/50 ${
                    isDashboardActive
                      ? 'text-brand-700 dark:text-brand-300'
                      : 'text-slate-600 hover:bg-slate-100/80 hover:text-slate-900 dark:text-slate-300 dark:hover:bg-slate-800/70 dark:hover:text-white'
                  }`}
                >
                  <span
                    className={`flex h-9 w-9 shrink-0 items-center justify-center rounded-full transition-all ${
                      isDashboardActive
                        ? 'bg-brand-50 ring-2 ring-brand-500/80 shadow-sm dark:bg-brand-950/60 dark:ring-brand-400'
                        : 'bg-slate-100/90 dark:bg-slate-800/90'
                    }`}
                  >
                    <img src={DASHBOARD_ICON_SRC} alt="" className="h-5 w-5 object-contain" />
                  </span>
                  <span className={`max-w-full truncate text-center text-[10.5px] leading-tight ${isDashboardActive ? 'font-bold' : 'font-medium'}`}>
                    Dashboard
                  </span>
                </Link>
              )
            }
            return (
              <Link
                to="/"
                onClick={() => setMobileOpen(false)}
                title="Dashboard"
                className={`flex items-center gap-2 rounded-full px-2 py-1 text-xs font-medium transition-all duration-150 outline-none focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-400/50 ${isDashboardActive
                  ? 'bg-gradient-to-r from-brand-500 to-brand-700 font-semibold text-white shadow-sm'
                  : 'text-slate-700 hover:bg-slate-100 hover:text-slate-900 dark:text-slate-200 dark:hover:bg-slate-800 dark:hover:text-white'
                  }`}
              >
                <span
                  className={`flex h-6 w-6 shrink-0 items-center justify-center rounded-full ${isDashboardActive
                    ? 'bg-white shadow-sm'
                    : 'bg-transparent'
                    }`}
                >
                  <img src={DASHBOARD_ICON_SRC} alt="" className="h-3.5 w-3.5 object-contain" />
                </span>
                <span className="truncate">Dashboard</span>
              </Link>
            )
          })()}

          {topGroups.map((group) => {
            const q = menuSearch.trim().toLowerCase()
            const allChildren = menus
              .filter((m) => m.parentId === group.formId && m.hasAccess)
              .sort((a, b) => a.displayRank - b.displayRank)

            if (allChildren.length === 0) return null

            const groupMatches = q && (group.menuText || '').toLowerCase().includes(q)
            const children = !q || groupMatches
              ? allChildren
              : allChildren.filter((c) => (c.menuText || '').toLowerCase().includes(q))

            if (children.length === 0) return null

            const isGroupOpen = Boolean(q) || openGroupId === group.formId
            const hasActiveChild = allChildren.some((c) => {
              const route = resolveRoute(c)
              return route !== '/' && (location.pathname === route || location.pathname.startsWith(`${route}/`))
            })

            if (!expanded) {
              return (
                <div key={group.formId}>
                  <button
                    type="button"
                    title={group.menuText}
                    onClick={() => handleGroupClick(group.formId)}
                    className={`flex w-full flex-col items-center justify-center gap-1 rounded-xl px-1 py-2 transition-all duration-150 outline-none focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-400/50 ${
                      hasActiveChild
                        ? 'text-brand-700 dark:text-brand-300'
                        : 'text-slate-600 hover:bg-slate-100/80 hover:text-slate-900 dark:text-slate-300 dark:hover:bg-slate-800/70 dark:hover:text-white'
                    }`}
                  >
                    <span
                      className={`relative flex h-9 w-9 shrink-0 items-center justify-center rounded-full transition-all ${
                        hasActiveChild
                          ? 'bg-brand-50 ring-2 ring-brand-500/80 shadow-sm dark:bg-brand-950/60 dark:ring-brand-400'
                          : 'bg-slate-100/90 dark:bg-slate-800/90'
                      }`}
                    >
                      <img src={getGroupIconSrc(group.menuText)} alt="" className="h-5 w-5 object-contain" />
                      <span className="absolute -right-1 -top-1 flex h-4 min-w-[16px] items-center justify-center rounded-full bg-brand-600 px-1 text-[9px] font-bold leading-none text-white shadow-sm">
                        {children.length}
                      </span>
                    </span>
                    <span className={`max-w-full truncate text-center text-[10.5px] leading-tight ${hasActiveChild ? 'font-bold' : 'font-medium'}`}>
                      {group.menuText}
                    </span>
                  </button>
                </div>
              )
            }

            return (
              <div key={group.formId} className="space-y-0.5">
                <button
                  type="button"
                  title={group.menuText}
                  onClick={() => handleGroupClick(group.formId)}
                  className={`flex w-full items-center justify-between rounded-full px-2 py-1 text-xs font-medium transition-all duration-150 outline-none focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-400/50 ${hasActiveChild
                    ? 'bg-gradient-to-r from-brand-500 to-brand-700 font-semibold text-white shadow-sm'
                    : isGroupOpen
                      ? 'bg-slate-100 text-slate-900 dark:bg-slate-800 dark:text-white'
                      : 'text-slate-700 hover:bg-slate-100 hover:text-slate-900 dark:text-slate-200 dark:hover:bg-slate-800 dark:hover:text-white'
                    }`}
                >
                  <span className="flex min-w-0 items-center gap-2">
                    <span
                      className={`flex h-6 w-6 shrink-0 items-center justify-center rounded-full ${hasActiveChild
                        ? 'bg-white shadow-sm'
                        : 'bg-transparent'
                        }`}
                    >
                      <img src={getGroupIconSrc(group.menuText)} alt="" className="h-3.5 w-3.5 object-contain" />
                    </span>
                    <span className="truncate">{group.menuText}</span>
                  </span>
                  <span className="flex shrink-0 items-center gap-1 pr-1">
                    <span
                      className={`rounded-full px-1.5 py-0.5 text-[9.5px] font-semibold ${hasActiveChild
                        ? 'bg-white/20 text-white'
                        : 'bg-slate-200/80 text-slate-600 dark:bg-slate-700 dark:text-slate-300'
                        }`}
                    >
                      {children.length}
                    </span>
                    <FontAwesomeIcon
                      icon={isGroupOpen ? faChevronDown : faChevronRight}
                      className={`text-[9px] ${hasActiveChild ? 'text-white/80' : 'text-slate-400 dark:text-slate-500'}`}
                    />
                  </span>
                </button>

                {expanded && isGroupOpen && (
                  <div className="ml-4 space-y-0.5 border-l border-slate-200 py-0.5 pl-2 dark:border-slate-700">
                    {children.map((child) => {
                      const to = resolveRoute(child)
                      const active = to !== '/' && (location.pathname === to || location.pathname.startsWith(`${to}/`))
                      const visual = resolveCardVisual(child)
                      return (
                        <Link
                          key={`${child.formId}-${child.menuText}`}
                          to={to}
                          onClick={() => setMobileOpen(false)}
                          className={`flex items-center gap-2 rounded-md px-2 py-1 text-xs transition-colors duration-100 outline-none focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-400/50 ${active
                            ? 'bg-brand-50 font-semibold text-brand-600 dark:bg-brand-950/70 dark:text-brand-300'
                            : 'text-slate-700 hover:bg-slate-100 hover:text-slate-900 dark:text-slate-300 dark:hover:bg-slate-800 dark:hover:text-white'
                            }`}
                        >
                          <span
                            className={`flex h-4 w-4 shrink-0 items-center justify-center ${visual.iconSrc ? '' : visual.tone.split(' ').filter((c) => c.startsWith('text-') || c.startsWith('dark:text-')).join(' ')}`}
                          >
                            {visual.iconSrc ? (
                              <img
                                src={visual.iconSrc}
                                alt=""
                                className={`h-3.5 w-3.5 object-contain ${visual.iconDarkClass || ''}`}
                              />
                            ) : (
                              <FontAwesomeIcon
                                icon={visual.icon}
                                className="text-[11px]"
                              />
                            )}
                          </span>
                          <span className="truncate">{child.menuText}</span>
                        </Link>
                      )
                    })}
                  </div>
                )}
              </div>
            )
          })}
        </nav>

        {/* Sign Out Footer */}
        <div className="shrink-0 border-t border-slate-200/80 p-2 dark:border-slate-800">
          <button
            onClick={logout}
            title="Sign Out"
            className={`flex w-full items-center justify-center rounded-md border border-rose-200 bg-rose-50 font-semibold text-rose-600 transition outline-none hover:border-rose-300 hover:bg-rose-100 hover:text-rose-700 focus:outline-none focus-visible:ring-2 focus-visible:ring-rose-300 dark:border-rose-900/60 dark:bg-rose-950/40 dark:text-rose-400 dark:hover:border-rose-800 dark:hover:bg-rose-950/70 dark:hover:text-rose-300 ${
              !expanded ? 'flex-col gap-0.5 px-1 py-1.5 text-[10px]' : 'gap-1.5 px-2.5 py-1.5 text-xs'
            }`}
          >
            <img
              src={APP_ICONS.logout}
              alt=""
              className="h-3.5 w-3.5 object-contain [filter:brightness(0)_saturate(100%)_invert(23%)_sepia(89%)_saturate(2697%)_hue-rotate(334deg)_brightness(92%)_contrast(96%)] dark:[filter:brightness(0)_saturate(100%)_invert(64%)_sepia(55%)_saturate(1867%)_hue-rotate(312deg)_brightness(99%)_contrast(99%)]"
            />
            <span>Sign Out</span>
          </button>
        </div>
      </div>
    )
  }

  return (
    <div className="flex h-[100dvh] overflow-hidden bg-[linear-gradient(166.24deg,#E8F0EF_0.28%,#DFDFED_99.72%)] transition-colors duration-150 dark:bg-none dark:bg-[#060a12]">
      {/* Desktop Sidebar */}
      <aside
        className={`relative hidden shrink-0 transition-all duration-200 lg:block ${sidebarOpen ? 'w-56' : 'w-[80px]'
          }`}
      >
        <div
          onMouseEnter={handleSidebarEnter}
          onMouseLeave={handleSidebarLeave}
          className={`h-full transition-all duration-200 ${!sidebarOpen && sidebarHovered
            ? 'absolute inset-y-0 left-0 z-40 w-56 shadow-2xl'
            : 'w-full'
            }`}
        >
          {renderSidebarContent(false)}
        </div>
      </aside>

      {/* Mobile Drawer (with smooth slide transition + swipe gesture support) */}
      <div
        className={`fixed inset-0 z-50 flex transition-opacity duration-200 lg:hidden ${mobileOpen ? 'pointer-events-auto opacity-100' : 'pointer-events-none opacity-0'}`}
        aria-hidden={!mobileOpen}
      >
        <div
          className="fixed inset-0 bg-slate-900/60 backdrop-blur-sm"
          onClick={() => setMobileOpen(false)}
        />
        <aside
          className={`relative z-10 h-full w-72 max-w-[85vw] shadow-2xl transition-transform duration-200 ease-out ${mobileOpen ? 'translate-x-0' : '-translate-x-full'}`}
        >
          {renderSidebarContent(true)}
        </aside>
      </div>

      {/* Main Content */}
      <div className="flex flex-1 flex-col overflow-hidden">
        <header className="flex h-11 shrink-0 items-center justify-between border-b border-slate-300/80 bg-white px-2.5 shadow-[0_1px_2px_rgba(15,23,42,0.04)] transition-colors duration-150 dark:border-slate-800 dark:bg-slate-900 dark:shadow-none lg:px-3">
          <div className="flex items-center gap-2 min-w-0">
            <button
              onClick={() => {
                if (leaveTimerRef.current) {
                  window.clearTimeout(leaveTimerRef.current)
                  leaveTimerRef.current = null
                }
                if (window.innerWidth < 1024) setMobileOpen(true)
                else {
                  setSidebarHovered(false)
                  setSidebarOpen((s) => !s)
                }
              }}
              className="rounded-md p-1.5 text-navy-800 transition hover:bg-slate-100 dark:text-slate-200 dark:hover:bg-slate-800"
              title="Toggle Sidebar"
            >
              <FontAwesomeIcon icon={faBars} className="h-3.5 w-3.5 text-[14px]" />
            </button>
            <Link to="/" className="flex items-center sm:hidden" title={getConfig().companyName}>
              <img
                src={getConfig().logoUrl}
                alt={getConfig().companyName}
                className="h-7 w-auto object-contain dark:rounded dark:bg-white/95 dark:px-1.5 dark:py-0.5"
              />
            </Link>

            {/* Dynamic Breadcrumbs (Tablet & Desktop) */}
            <nav aria-label="Breadcrumb" className="hidden min-w-0 items-center gap-1.5 text-xs sm:flex">
              <Link
                to="/"
                className="shrink-0 font-medium text-slate-400 transition-colors hover:text-brand-600 dark:text-slate-500 dark:hover:text-brand-400"
              >
                Dashboard
              </Link>
              {breadcrumb && (
                <>
                  {breadcrumb.groupText && (
                    <>
                      <FontAwesomeIcon icon={faChevronRight} className="shrink-0 text-[9px] text-slate-300 dark:text-slate-600" />
                      <span className="shrink-0 font-medium text-slate-500 dark:text-slate-400">{breadcrumb.groupText}</span>
                    </>
                  )}
                  <FontAwesomeIcon icon={faChevronRight} className="shrink-0 text-[9px] text-slate-300 dark:text-slate-600" />
                  {breadcrumb.modeLabel ? (
                    <>
                      <Link
                        to={breadcrumb.baseRoute}
                        className="truncate font-medium text-slate-500 transition-colors hover:text-brand-600 dark:text-slate-400 dark:hover:text-brand-400"
                      >
                        {breadcrumb.menuText}
                      </Link>
                      <FontAwesomeIcon icon={faChevronRight} className="shrink-0 text-[9px] text-slate-300 dark:text-slate-600" />
                      <span className="shrink-0 font-semibold text-slate-800 dark:text-slate-100">{breadcrumb.modeLabel}</span>
                    </>
                  ) : (
                    <span className="truncate font-semibold text-slate-800 dark:text-slate-100">{breadcrumb.menuText}</span>
                  )}
                </>
              )}
            </nav>
          </div>

          <div ref={profileRef} className="relative flex items-center gap-1.5 shrink-0 sm:gap-2">
            <button
              type="button"
              onClick={toggleTheme}
              title={isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode'}
              aria-label={isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode'}
              className="flex h-7 w-7 items-center justify-center rounded-full border border-slate-200 bg-slate-50 text-slate-600 transition hover:border-brand-300 hover:bg-brand-50 hover:text-brand-600 dark:border-slate-700 dark:bg-slate-800 dark:text-amber-300 dark:hover:border-amber-400/50 dark:hover:bg-slate-700"
            >
              <FontAwesomeIcon icon={isDark ? faSun : faMoon} className="text-xs" />
            </button>

            <button
              type="button"
              onClick={() => setProfileOpen((p) => !p)}
              className="flex items-center gap-2 rounded-full py-0.5 pl-1 pr-1 transition hover:bg-slate-100 dark:hover:bg-slate-800 sm:pl-2.5"
            >
              <div className="hidden text-right leading-tight sm:block">
                <div className="text-xs font-semibold text-navy-900 dark:text-slate-100">{user?.userName}</div>
                {/* <div className="text-xs text-slate-500">Role #{user?.userRoleId}</div> */}
              </div>
              {user?.profilePic && !avatarError ? (
                <img
                  src={resolveAssetUrl(user.profilePic)}
                  alt={user.userName}
                  className="h-7 w-7 shrink-0 rounded-full border border-navy-800/15 object-cover dark:border-slate-600"
                  onError={() => setAvatarError(true)}
                />
              ) : (
                <div className="flex h-7 w-7 shrink-0 items-center justify-center rounded-full bg-gradient-to-br from-brand-500 to-brand-700 text-xs font-bold text-white shadow-sm">
                  {(user?.userName || 'U').slice(0, 1).toUpperCase()}
                </div>
              )}
            </button>

            {profileOpen && (
              <div className="absolute right-0 top-full z-50 mt-1.5 w-60 overflow-hidden rounded-lg border border-slate-200 bg-white shadow-lg dark:border-slate-700 dark:bg-slate-900">
                <div className="border-b border-slate-100 px-4 py-3 dark:border-slate-800">
                  <div className="text-sm font-bold text-slate-800 truncate dark:text-slate-100">{user?.userName}</div>
                  <div className="text-[11px] text-slate-500 truncate dark:text-slate-400">{user?.companyName}</div>
                </div>
                <div className="border-b border-slate-100 px-4 py-2.5 dark:border-slate-800">
                  <div className="mb-1.5 text-[10px] font-semibold uppercase tracking-wider text-slate-400 dark:text-slate-500">
                    Appearance
                  </div>
                  <div className="grid grid-cols-3 gap-1 rounded-md bg-slate-100 p-1 dark:bg-slate-800">
                    {(
                      [
                        { id: 'light', label: 'Light', icon: faSun },
                        { id: 'dark', label: 'Dark', icon: faMoon },
                        { id: 'system', label: 'Auto', icon: faDesktop },
                      ] as { id: ThemeMode; label: string; icon: typeof faSun }[]
                    ).map((opt) => (
                      <button
                        key={opt.id}
                        type="button"
                        onClick={() => setTheme(opt.id)}
                        className={`flex items-center justify-center gap-1 rounded px-2 py-1 text-[11px] font-medium transition ${theme === opt.id
                          ? 'bg-white text-brand-600 shadow-sm dark:bg-slate-900 dark:text-brand-400'
                          : 'text-slate-600 hover:text-slate-900 dark:text-slate-400 dark:hover:text-slate-100'
                          }`}
                      >
                        <FontAwesomeIcon icon={opt.icon} className="text-[10px]" />
                        <span>{opt.label}</span>
                      </button>
                    ))}
                  </div>
                </div>
                <button
                  type="button"
                  onClick={() => {
                    setProfileOpen(false)
                    avatarInputRef.current?.click()
                  }}
                  className="flex w-full items-center gap-2.5 px-4 py-2.5 text-left text-xs font-medium text-slate-700 hover:bg-slate-50 dark:text-slate-200 dark:hover:bg-slate-800"
                >
                  <FontAwesomeIcon icon={faCamera} className="text-brand-500 dark:text-brand-400" />
                  Change Profile Pic
                </button>
                <button
                  type="button"
                  onClick={() => {
                    setProfileOpen(false)
                    setPwOpen(true)
                  }}
                  className="flex w-full items-center gap-2.5 border-t border-slate-100 px-4 py-2.5 text-left text-xs font-medium text-slate-700 hover:bg-slate-50 dark:border-slate-800 dark:text-slate-200 dark:hover:bg-slate-800"
                >
                  <FontAwesomeIcon icon={faKey} className="text-amber-500 dark:text-amber-400" />
                  Change Password
                </button>
                <button
                  type="button"
                  onClick={logout}
                  className="flex w-full items-center gap-2.5 border-t border-slate-100 px-4 py-2.5 text-left text-xs font-medium text-rose-600 hover:bg-rose-50 dark:border-slate-800 dark:text-rose-400 dark:hover:bg-rose-950/50"
                >
                  <img
                    src={APP_ICONS.logout}
                    alt=""
                    className="h-3.5 w-3.5 object-contain [filter:brightness(0)_saturate(100%)_invert(23%)_sepia(89%)_saturate(2697%)_hue-rotate(334deg)_brightness(92%)_contrast(96%)] dark:[filter:brightness(0)_saturate(100%)_invert(64%)_sepia(55%)_saturate(1867%)_hue-rotate(312deg)_brightness(99%)_contrast(99%)]"
                  />
                  Sign Out
                </button>
              </div>
            )}
            <input
              ref={avatarInputRef}
              type="file"
              accept="image/*"
              onChange={handleAvatarUpload}
              className="hidden"
            />
          </div>
        </header>

        <main className="flex-1 overflow-y-auto p-2 pb-4 sm:p-2 lg:p-2">
          <ErrorBoundary resetKey={location.pathname}>
            <div key={location.pathname} className="wms-page-enter">
              <Outlet />
            </div>
          </ErrorBoundary>
        </main>

        <footer className="flex shrink-0 items-center justify-between gap-2 border-t border-slate-200/80 bg-white px-3 py-1 text-[10.5px] text-slate-500 transition-colors duration-150 dark:border-slate-800 dark:bg-slate-900 dark:text-slate-400 lg:px-3">
          <span className="shrink-0">
            <span className="font-semibold text-slate-700 dark:text-slate-200">Version</span> {getConfig().version}
          </span>
          <span className="truncate font-medium text-slate-700 dark:text-slate-300">
            <span className="hidden sm:inline">Copyright </span>&copy; {new Date().getFullYear()}{' '}
            <span className="font-semibold text-brand-600 dark:text-brand-400">{getConfig().companyName}.</span>
          </span>
          <span className="hidden shrink-0 sm:inline">All rights reserved.</span>
        </footer>
      </div>

      <ChangePasswordModal
        open={pwOpen}
        userMasterId={user?.userMasterId || 0}
        userName={user?.userName || ''}
        onClose={() => setPwOpen(false)}
      />
    </div>
  )
}
