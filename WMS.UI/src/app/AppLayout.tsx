import { useEffect, useMemo, useRef, useState } from 'react'
import { Link, Outlet, useLocation } from 'react-router-dom'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import {
  faBars,
  faCamera,
  faChevronDown,
  faChevronRight,
  faHome,
  faKey,
  faRightFromBracket,
  faSearch,
  faXmark,
} from '@fortawesome/free-solid-svg-icons'
import { useAuth } from '../contexts/AuthContext'
import { api, setCurrentFormId } from '../api/client'
import { ErrorBoundary } from '../common/ErrorBoundary'
import { useToast } from '../common/Toast'
import { appConfig, resolveAssetUrl } from '../common/appConfig'
import { getChildIcon, getGroupIcon, resolveRoute } from '../common/menuMetadata'
import { useFormKeyboardShortcuts } from '../hooks/useFormKeyboardShortcuts'
import { ChangePasswordModal } from './ChangePasswordModal'

export { resolveRoute }

export function AppLayout() {
  const { user, menus, logout, updateUser } = useAuth()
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
      const res = await api.post<{ profilePic?: string }>('/users/change-profile', {
        userMasterId: user.userMasterId,
        attachmentData: dataUrl,
        attachmentFileName: fileName,
      })
      if (res.code === 200) {
        const newPic = res.data?.profilePic
        if (newPic) {
          updateUser({ profilePic: newPic })
          setAvatarError(false)
        } else {
          localStorage.removeItem('wms_user')
        }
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
  // Set synchronously so child pages always have the active formId before their first API call
  setCurrentFormId(activeMenu?.formId ?? 0)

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
      <div className="flex h-full flex-col border-r border-slate-200/90 bg-white text-slate-700">
        {/* Brand Header */}
        <div className="flex h-14 shrink-0 items-center justify-between border-b border-slate-200/80 px-4">
          <Link
            to="/"
            className={`flex items-center justify-center ${!expanded ? 'mx-auto' : 'flex-1'}`}
            title={`WMS — ${appConfig.companyName}`}
          >
            {expanded ? (
              <img
                src={appConfig.logoUrl}
                alt={appConfig.companyName}
                className="h-9 w-auto max-w-[160px] object-contain"
              />
            ) : (
              <img
                src={appConfig.compactLogoUrl}
                alt={appConfig.companyShortName}
                className="h-7 w-7 object-contain"
              />
            )}
          </Link>
          {isMobile && (
            <button
              onClick={() => setMobileOpen(false)}
              className="rounded-lg p-1.5 text-slate-400 hover:bg-slate-100 hover:text-slate-700"
            >
              <FontAwesomeIcon icon={faXmark} />
            </button>
          )}
        </div>

        {/* Dynamic Menu Search (EthicsConnect-style) */}
        {expanded && (
          <div className="shrink-0 px-3 pt-3 pb-1">
            <div className="relative">
              <FontAwesomeIcon
                icon={faSearch}
                className="pointer-events-none absolute left-3 top-1/2 -translate-y-1/2 text-[11px] text-slate-400"
              />
              <input
                type="text"
                value={menuSearch}
                onChange={(e) => setMenuSearch(e.target.value)}
                placeholder="Search menu..."
                className="h-8 w-full rounded-lg border border-slate-200 bg-slate-50/80 pl-8 pr-7 text-xs text-slate-700 placeholder:text-slate-400 outline-none transition focus:border-brand-400 focus:bg-white focus:ring-2 focus:ring-brand-500/15"
              />
              {menuSearch && (
                <button
                  type="button"
                  aria-label="Clear menu search"
                  onClick={() => setMenuSearch('')}
                  className="absolute right-2 top-1/2 -translate-y-1/2 rounded p-0.5 text-slate-400 hover:text-slate-700"
                >
                  <FontAwesomeIcon icon={faXmark} className="text-[10px]" />
                </button>
              )}
            </div>
          </div>
        )}

        {/* Navigation */}
        <nav className="flex-1 space-y-1.5 overflow-y-auto px-2.5 py-2.5">
          {(() => {
            const q = menuSearch.trim().toLowerCase()
            const dashboardMatches = !q || 'dashboard'.includes(q)
            const isDashboardActive = location.pathname === '/'
            if (!dashboardMatches) return null
            return (
              <Link
                to="/"
                onClick={() => setMobileOpen(false)}
                title="Dashboard"
                className={`flex items-center gap-2.5 rounded-full px-2.5 py-1.5 text-sm font-medium transition-all duration-150 outline-none focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-400/50 ${!expanded ? 'justify-center px-1.5' : ''
                  } ${isDashboardActive
                    ? 'bg-gradient-to-r from-[#0e4ca1] to-[#1a68d1] font-semibold text-white shadow-sm'
                    : 'text-slate-700 hover:bg-slate-100 hover:text-slate-900'
                  }`}
              >
                <span
                  className={`flex h-7 w-7 shrink-0 items-center justify-center rounded-full ${isDashboardActive
                    ? 'bg-white text-[#0e4ca1] shadow-sm'
                    : 'bg-brand-50 text-brand-600'
                    }`}
                >
                  <FontAwesomeIcon icon={faHome} className="text-xs" />
                </span>
                {expanded && <span className="truncate">Dashboard</span>}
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

            return (
              <div key={group.formId} className="space-y-0.5">
                <button
                  type="button"
                  title={group.menuText}
                  onClick={() => handleGroupClick(group.formId)}
                  className={`flex w-full items-center rounded-full px-2.5 py-1.5 text-sm font-medium transition-all duration-150 outline-none focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-400/50 ${!expanded ? 'justify-center px-1.5' : 'justify-between'
                    } ${hasActiveChild
                      ? 'bg-gradient-to-r from-[#0e4ca1] to-[#1a68d1] font-semibold text-white shadow-sm'
                      : isGroupOpen
                        ? 'bg-slate-100 text-slate-900'
                        : 'text-slate-700 hover:bg-slate-100 hover:text-slate-900'
                    }`}
                >
                  <span className="flex min-w-0 items-center gap-2.5">
                    <span
                      className={`flex h-7 w-7 shrink-0 items-center justify-center rounded-full ${hasActiveChild
                        ? 'bg-white text-[#0e4ca1] shadow-sm'
                        : 'bg-slate-100 text-slate-500'
                        }`}
                    >
                      <FontAwesomeIcon icon={getGroupIcon(group.menuText)} className="text-xs" />
                    </span>
                    {expanded && <span className="truncate">{group.menuText}</span>}
                  </span>
                  {expanded && (
                    <span className="flex shrink-0 items-center gap-1.5 pr-1">
                      <span
                        className={`rounded-full px-1.5 py-0.5 text-[10px] font-semibold ${hasActiveChild
                          ? 'bg-white/20 text-white'
                          : 'bg-slate-200/80 text-slate-600'
                          }`}
                      >
                        {children.length}
                      </span>
                      <FontAwesomeIcon
                        icon={isGroupOpen ? faChevronDown : faChevronRight}
                        className={`text-[10px] ${hasActiveChild ? 'text-white/80' : 'text-slate-400'}`}
                      />
                    </span>
                  )}
                </button>

                {expanded && isGroupOpen && (
                  <div className="ml-5 space-y-0.5 border-l border-slate-200 py-1 pl-2.5">
                    {children.map((child) => {
                      const to = resolveRoute(child)
                      const active = to !== '/' && (location.pathname === to || location.pathname.startsWith(`${to}/`))
                      return (
                        <Link
                          key={`${child.formId}-${child.menuText}`}
                          to={to}
                          onClick={() => setMobileOpen(false)}
                          className={`flex items-center gap-2.5 rounded-lg px-2.5 py-1.5 text-sm transition-colors duration-100 outline-none focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-400/50 ${active
                            ? 'bg-brand-50 font-semibold text-[#0e4ca1]'
                            : 'text-slate-700 hover:bg-slate-100 hover:text-slate-900'
                            }`}
                        >
                          <FontAwesomeIcon
                            icon={getChildIcon(child)}
                            className={`w-3.5 shrink-0 text-xs ${active ? 'text-[#0e4ca1]' : 'text-slate-400'}`}
                          />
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
        <div className="shrink-0 border-t border-slate-200/80 p-2.5">
          <button
            onClick={logout}
            title="Sign Out"
            className="flex w-full items-center justify-center gap-2 rounded-lg border border-rose-200 bg-rose-50 px-3 py-2 text-xs font-semibold text-rose-600 transition outline-none hover:border-rose-300 hover:bg-rose-100 hover:text-rose-700 focus:outline-none focus-visible:ring-2 focus-visible:ring-rose-300"
          >
            <FontAwesomeIcon icon={faRightFromBracket} />
            {expanded && <span>Sign Out</span>}
          </button>
        </div>
      </div>
    )
  }

  return (
    <div className="flex h-[100dvh] overflow-hidden bg-[#f4f6fa]">
      {/* Desktop Sidebar */}
      <aside
        className={`relative hidden shrink-0 transition-all duration-200 lg:block ${sidebarOpen ? 'w-64' : 'w-[72px]'
          }`}
      >
        <div
          onMouseEnter={handleSidebarEnter}
          onMouseLeave={handleSidebarLeave}
          className={`h-full transition-all duration-200 ${!sidebarOpen && sidebarHovered
            ? 'absolute inset-y-0 left-0 z-40 w-64 shadow-2xl'
            : 'w-full'
            }`}
        >
          {renderSidebarContent(false)}
        </div>
      </aside>

      {/* Mobile Drawer */}
      {mobileOpen && (
        <div className="fixed inset-0 z-50 flex lg:hidden">
          <div
            className="fixed inset-0 bg-slate-900/60 backdrop-blur-sm"
            onClick={() => setMobileOpen(false)}
          />
          <aside className="relative z-10 h-full w-72 max-w-[85vw] shadow-2xl">
            {renderSidebarContent(true)}
          </aside>
        </div>
      )}

      {/* Main Content */}
      <div className="flex flex-1 flex-col overflow-hidden">
        <header className="flex h-14 shrink-0 items-center justify-between border-b border-slate-300/80 bg-white px-3 shadow-[0_1px_2px_rgba(15,23,42,0.04)] lg:px-4">
          <div className="flex items-center gap-3 min-w-0">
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
              className="rounded-lg p-2 text-navy-800 transition hover:bg-slate-100"
              title="Toggle Sidebar"
            >
              <FontAwesomeIcon icon={faBars} />
            </button>
            <Link to="/" className="flex items-center sm:hidden" title={appConfig.companyName}>
              <img
                src={appConfig.logoUrl}
                alt={appConfig.companyName}
                className="h-7 w-auto object-contain"
              />
            </Link>
          </div>

          <div ref={profileRef} className="relative flex items-center gap-3 shrink-0">
            <button
              type="button"
              onClick={() => setProfileOpen((p) => !p)}
              className="flex items-center gap-2.5 rounded-full py-1 pl-1 pr-1 transition hover:bg-slate-100 sm:pl-4"
            >
              <div className="hidden text-right leading-tight sm:block">
                <div className="text-sm font-semibold text-navy-900">{user?.userName}</div>
                {/* <div className="text-xs text-slate-500">Role #{user?.userRoleId}</div> */}
              </div>
              {user?.profilePic && !avatarError ? (
                <img
                  src={resolveAssetUrl(user.profilePic)}
                  alt={user.userName}
                  className="h-9 w-9 shrink-0 rounded-full border-2 border-navy-800/15 object-cover"
                  onError={() => setAvatarError(true)}
                />
              ) : (
                <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-gradient-to-br from-[#0e4ca1] to-[#1a68d1] text-sm font-bold text-white shadow-sm">
                  {(user?.userName || 'U').slice(0, 1).toUpperCase()}
                </div>
              )}
            </button>

            {profileOpen && (
              <div className="absolute right-0 top-full z-50 mt-1.5 w-56 overflow-hidden rounded-lg border border-slate-200 bg-white shadow-lg">
                <div className="border-b border-slate-100 px-4 py-3">
                  <div className="text-sm font-bold text-slate-800 truncate">{user?.userName}</div>
                  <div className="text-[11px] text-slate-500 truncate">{user?.companyName}</div>
                </div>
                <button
                  type="button"
                  onClick={() => {
                    setProfileOpen(false)
                    avatarInputRef.current?.click()
                  }}
                  className="flex w-full items-center gap-2.5 px-4 py-2.5 text-left text-xs font-medium text-slate-700 hover:bg-slate-50"
                >
                  <FontAwesomeIcon icon={faCamera} className="text-brand-500" />
                  Change Profile Pic
                </button>
                <button
                  type="button"
                  onClick={() => {
                    setProfileOpen(false)
                    setPwOpen(true)
                  }}
                  className="flex w-full items-center gap-2.5 border-t border-slate-100 px-4 py-2.5 text-left text-xs font-medium text-slate-700 hover:bg-slate-50"
                >
                  <FontAwesomeIcon icon={faKey} className="text-amber-500" />
                  Change Password
                </button>
                <button
                  type="button"
                  onClick={logout}
                  className="flex w-full items-center gap-2.5 border-t border-slate-100 px-4 py-2.5 text-left text-xs font-medium text-rose-600 hover:bg-rose-50"
                >
                  <FontAwesomeIcon icon={faRightFromBracket} />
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

        <main className="flex-1 overflow-y-auto p-2.5 pb-6 sm:p-3 sm:pb-6 lg:p-4">
          <ErrorBoundary resetKey={location.pathname}>
            <Outlet />
          </ErrorBoundary>
        </main>

        <footer className="flex shrink-0 items-center justify-between gap-2 border-t border-slate-200/80 bg-white px-3 py-1.5 text-[11px] text-slate-500 lg:px-4">
          <span className="shrink-0">
            <span className="font-semibold text-slate-700">Version</span> {appConfig.version}
          </span>
          <span className="truncate font-medium text-slate-700">
            <span className="hidden sm:inline">Copyright </span>&copy; {new Date().getFullYear()}{' '}
            <span className="font-semibold text-brand-600">{appConfig.companyName}.</span>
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
