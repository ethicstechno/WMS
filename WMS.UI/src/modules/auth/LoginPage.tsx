import { FormEvent, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import {
  faArrowRight,
  faEye,
  faEyeSlash,
  faLock,
  faMoon,
  faSun,
  faUser,
} from '@fortawesome/free-solid-svg-icons'
import { getConfig } from '../../common/appConfig'
import { useAuth } from '../../contexts/AuthContext'
import { useTheme } from '../../contexts/ThemeContext'

export function LoginPage() {
  const { login } = useAuth()
  const { isDark, toggleTheme } = useTheme()
  const navigate = useNavigate()
  const [username, setUsername] = useState('')
  const [password, setPassword] = useState('')
  const [showPassword, setShowPassword] = useState(false)
  const [error, setError] = useState('')
  const [submitting, setSubmitting] = useState(false)

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault()
    setError('')
    setSubmitting(true)
    const res = await login(username.trim(), password)
    setSubmitting(false)
    if (res.ok) {
      navigate('/', { replace: true })
    } else {
      setError(res.message || 'Invalid credentials')
    }
  }

  return (
    <div className="relative flex min-h-[100dvh] w-full items-center justify-center overflow-y-auto bg-[linear-gradient(166.24deg,#E8F0EF_0.28%,#DFDFED_99.72%)] px-4 py-5 transition-colors duration-200 dark:bg-none dark:bg-[#060a12] sm:px-6">
      {/* Subtle decorative glow */}
      <div className="pointer-events-none fixed inset-0 overflow-hidden">
        <div className="absolute -left-24 -top-24 h-80 w-80 rounded-full bg-brand-400/15 blur-3xl dark:bg-brand-600/10" />
        <div className="absolute -bottom-24 -right-24 h-96 w-96 rounded-full bg-sky-400/15 blur-3xl dark:bg-indigo-600/10" />
      </div>

      {/* Main Split Card — Dynamic viewport-scaled proportions */}
      <div className="relative z-10 flex w-full max-w-[440px] flex-col overflow-hidden rounded-[24px] border border-slate-200/80 bg-white shadow-[0_24px_60px_-15px_rgba(15,23,42,0.18)] transition-colors duration-200 dark:border-slate-800 dark:bg-[#111827] dark:shadow-[0_24px_60px_-15px_rgba(0,0,0,0.65)] lg:h-[85dvh] lg:min-h-[620px] lg:max-h-[860px] lg:w-[88vw] lg:max-w-[1380px] lg:flex-row">
        {/* Left Form Panel */}
        <div className="relative z-10 flex w-full flex-col justify-between bg-white px-6 py-8 transition-colors duration-200 dark:bg-[#111827] sm:px-10 sm:py-10 lg:w-[39%] xl:w-[37%] lg:shrink-0 lg:rounded-r-[28px] lg:px-11 lg:py-10 lg:shadow-[10px_0_30px_-10px_rgba(15,23,42,0.12)] dark:lg:shadow-[10px_0_30px_-10px_rgba(0,0,0,0.45)]">
          {/* Top Brand Row */}
          <div className="flex items-center">
            <img
              src={getConfig().logoUrl}
              alt={getConfig().companyName}
              className="h-9 w-auto max-w-[165px] object-contain dark:rounded-md dark:bg-white/95 dark:px-2.5 dark:py-1"
            />
          </div>

          {/* Center Form */}
          <div className="my-10 w-full">
            <div className="mb-6">
              <h1 className="text-xl font-bold tracking-tight text-slate-900 dark:text-white sm:text-[22px]">
                Welcome to{' '}
                <span className="text-brand-600 dark:text-brand-400">
                  {getConfig().companyShortName}
                </span>
              </h1>
              <p className="mt-1 text-[13px] text-slate-500 dark:text-slate-400">
                Please enter your credentials to continue
              </p>
            </div>

            <form onSubmit={handleSubmit} autoComplete="off" className="space-y-4">
              {/* Username */}
              <div>
                <label
                  htmlFor="wms-login-username"
                  className="mb-1.5 flex items-center gap-1.5 text-xs font-semibold text-slate-700 dark:text-slate-200"
                >
                  <FontAwesomeIcon icon={faUser} className="text-[11px] text-slate-500 dark:text-slate-400" />
                  <span>Username</span>
                </label>
                <input
                  id="wms-login-username"
                  type="text"
                  required
                  autoFocus
                  value={username}
                  onChange={(e) => setUsername(e.target.value)}
                  placeholder="Enter your username"
                  className="h-11 w-full rounded-lg border border-slate-200 bg-slate-50 px-3.5 text-sm font-medium text-slate-900 placeholder:text-slate-400 outline-none transition focus:border-brand-500 focus:bg-white focus:ring-2 focus:ring-brand-500/20 dark:border-slate-700 dark:bg-slate-900/70 dark:text-slate-100 dark:placeholder:text-slate-500 dark:focus:border-brand-400 dark:focus:bg-slate-900"
                />
              </div>

              {/* Password */}
              <div>
                <label
                  htmlFor="wms-login-password"
                  className="mb-1.5 flex items-center gap-1.5 text-xs font-semibold text-slate-700 dark:text-slate-200"
                >
                  <FontAwesomeIcon icon={faLock} className="text-[11px] text-slate-500 dark:text-slate-400" />
                  <span>Password</span>
                </label>
                <div className="relative">
                  <input
                    id="wms-login-password"
                    type={showPassword ? 'text' : 'password'}
                    required
                    value={password}
                    onChange={(e) => setPassword(e.target.value)}
                    placeholder="Enter your password"
                    className="h-11 w-full rounded-lg border border-slate-200 bg-slate-50 pl-3.5 pr-10 text-sm font-medium text-slate-900 placeholder:text-slate-400 outline-none transition focus:border-brand-500 focus:bg-white focus:ring-2 focus:ring-brand-500/20 dark:border-slate-700 dark:bg-slate-900/70 dark:text-slate-100 dark:placeholder:text-slate-500 dark:focus:border-brand-400 dark:focus:bg-slate-900"
                  />
                  <button
                    type="button"
                    tabIndex={-1}
                    onClick={() => setShowPassword((s) => !s)}
                    title={showPassword ? 'Hide password' : 'Show password'}
                    aria-label={showPassword ? 'Hide password' : 'Show password'}
                    className="absolute right-2.5 top-1/2 -translate-y-1/2 rounded-md p-1.5 text-slate-400 transition hover:bg-slate-200/60 hover:text-slate-700 dark:hover:bg-slate-800 dark:hover:text-slate-200"
                  >
                    <FontAwesomeIcon icon={showPassword ? faEyeSlash : faEye} className="text-sm" />
                  </button>
                </div>
              </div>

              {error && (
                <div className="rounded-lg border border-rose-200 bg-rose-50 px-3.5 py-2.5 text-center text-xs font-semibold text-rose-700 dark:border-rose-800/70 dark:bg-rose-950/60 dark:text-rose-300">
                  {error}
                </div>
              )}

              {/* Submit Button */}
              <button
                type="submit"
                disabled={submitting}
                className="mt-2 flex h-11 w-full items-center justify-center gap-2 rounded-full bg-gradient-to-r from-brand-500 to-brand-700 text-sm font-semibold text-white shadow-lg shadow-brand-600/25 transition hover:-translate-y-0.5 hover:from-brand-600 hover:to-brand-800 focus:outline-none focus:ring-2 focus:ring-brand-500/40 disabled:cursor-not-allowed disabled:opacity-60 disabled:hover:translate-y-0"
              >
                {submitting ? (
                  <span>Signing In...</span>
                ) : (
                  <>
                    <span>Sign In</span>
                    <FontAwesomeIcon icon={faArrowRight} className="text-xs" />
                  </>
                )}
              </button>
            </form>
          </div>

          {/* Bottom Footer */}
          <div className="text-center text-[11px] leading-relaxed text-slate-400 dark:text-slate-500">
            <div>Version {getConfig().version}</div>
            <div>
              &copy; {new Date().getFullYear()}{' '}
              <span className="font-semibold text-brand-600 dark:text-brand-400">
                {getConfig().companyName}
              </span>
              . All rights reserved.
            </div>
          </div>
        </div>

        {/* Right Showcase Panel (Hidden on mobile, visible on lg+) */}
        <div className="relative hidden min-w-0 flex-1 overflow-hidden bg-slate-900 lg:-ml-7 lg:block">
          <img
            src={getConfig().loginBgUrl}
            alt={getConfig().companyName}
            className="h-full w-full object-cover object-center"
          />
        </div>
      </div>

      {/* Floating Theme Toggle Pill (bottom-right, matching reference) */}
      <button
        type="button"
        onClick={toggleTheme}
        title={isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode'}
        aria-label={isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode'}
        className="fixed bottom-5 right-5 z-20 inline-flex items-center gap-2 rounded-full border border-slate-200 bg-white/95 px-4 py-2 text-xs font-semibold text-slate-700 shadow-lg backdrop-blur-md transition hover:-translate-y-0.5 hover:border-brand-300 hover:text-brand-600 dark:border-slate-700 dark:bg-slate-900/95 dark:text-amber-300 dark:hover:border-amber-400/50"
      >
        <FontAwesomeIcon icon={isDark ? faSun : faMoon} className="text-sm" />
        <span>{isDark ? 'Light' : 'Dark'}</span>
      </button>
    </div>
  )
}
