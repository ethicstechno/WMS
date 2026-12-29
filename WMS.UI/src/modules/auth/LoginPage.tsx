import { FormEvent, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { appConfig } from '../../common/appConfig'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faArrowRight, faEye, faEyeSlash, faLock, faUser } from '@fortawesome/free-solid-svg-icons'
import { useAuth } from '../../contexts/AuthContext'

export function LoginPage() {
  const { login } = useAuth()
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
    <div className="relative flex min-h-[100dvh] w-full items-center justify-center overflow-y-auto px-4 py-6">
      {/* Blurred Background Image matching old _LoginLayout.cshtml */}
      <div
        className="fixed inset-0 scale-105 bg-cover bg-center"
        style={{
          backgroundImage: "url('/img/background.jpg')",
          filter: 'blur(6px) brightness(0.75)',
        }}
      />
      <div
        className="fixed inset-0"
        style={{
          background:
            'radial-gradient(circle at 30% 20%, rgba(37, 99, 235, 0.25), rgba(15, 23, 42, 0.65))',
        }}
      />

      {/* Glassmorphic Card */}
      <div
        className="relative z-10 w-[400px] max-w-[92vw] rounded-[20px] px-6 pb-7 pt-9 text-white sm:px-8"
        style={{
          background: 'rgba(255, 255, 255, 0.16)',
          backdropFilter: 'blur(20px) saturate(160%)',
          WebkitBackdropFilter: 'blur(20px) saturate(160%)',
          border: '1px solid rgba(255, 255, 255, 0.35)',
          boxShadow:
            '0 25px 50px -12px rgba(15, 23, 42, 0.5), inset 0 1px 0 rgba(255, 255, 255, 0.35)',
        }}
      >
        {/* Header Logo & Subtitle */}
        <div className="mb-6 text-center">
          <img
            src={appConfig.logoUrl}
            alt={appConfig.companyName}
            className="mx-auto mb-2.5 h-10 object-contain"
            style={{ filter: 'drop-shadow(0 2px 6px rgba(0, 0, 0, 0.25))' }}
          />
          <p className="text-[13px] font-medium tracking-[0.03em] text-white/85">
            {appConfig.appName}
          </p>
        </div>

        <form onSubmit={handleSubmit} autoComplete="off" className="space-y-4">
          {/* Username */}
          <div className="relative">
            <FontAwesomeIcon
              icon={faUser}
              className="pointer-events-none absolute left-3.5 top-1/2 z-10 -translate-y-1/2 text-[15px] text-slate-600"
            />
            <input
              type="text"
              required
              autoFocus
              value={username}
              onChange={(e) => setUsername(e.target.value)}
              placeholder="Username"
              className="h-[46px] w-full rounded-[10px] border border-white/45 bg-white/90 pl-[42px] pr-4 text-[14.5px] font-medium text-slate-900 placeholder-slate-500 shadow-[0_4px_12px_rgba(15,23,42,0.12)] outline-none transition focus:border-blue-400 focus:bg-white focus:ring-[3px] focus:ring-blue-500/35"
            />
          </div>

          {/* Password with Show/Hide Toggle */}
          <div className="relative">
            <FontAwesomeIcon
              icon={faLock}
              className="pointer-events-none absolute left-3.5 top-1/2 z-10 -translate-y-1/2 text-[15px] text-slate-600"
            />
            <input
              type={showPassword ? 'text' : 'password'}
              required
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              placeholder="Password"
              className="h-[46px] w-full rounded-[10px] border border-white/45 bg-white/90 pl-[42px] pr-10 text-[14.5px] font-medium text-slate-900 placeholder-slate-500 shadow-[0_4px_12px_rgba(15,23,42,0.12)] outline-none transition focus:border-blue-400 focus:bg-white focus:ring-[3px] focus:ring-blue-500/35"
            />
            <button
              type="button"
              tabIndex={-1}
              onClick={() => setShowPassword((s) => !s)}
              title="Show/Hide Password"
              className="absolute right-3 top-1/2 z-10 -translate-y-1/2 p-1 text-slate-500 transition hover:text-slate-800"
            >
              <FontAwesomeIcon icon={showPassword ? faEyeSlash : faEye} className="text-sm" />
            </button>
          </div>

          {/* Submit Button */}
          <button
            type="submit"
            disabled={submitting}
            className="mt-1.5 flex h-[46px] w-full items-center justify-center gap-2 rounded-[10px] text-[15px] font-semibold tracking-[0.02em] text-white transition hover:-translate-y-0.5 disabled:opacity-60"
            style={{
              background: 'linear-gradient(135deg, #2563eb 0%, #1d4ed8 100%)',
              boxShadow: '0 8px 20px rgba(37, 99, 235, 0.4)',
            }}
          >
            {submitting ? 'Signing In...' : (
              <>
                <span>Sign In</span>
                <FontAwesomeIcon icon={faArrowRight} className="text-xs" />
              </>
            )}
          </button>

          {error && (
            <div className="mt-3 rounded-lg bg-red-500/90 px-3 py-2.5 text-center text-[13px] font-medium text-white">
              {error}
            </div>
          )}
        </form>
      </div>
    </div>
  )
}
