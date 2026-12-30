import React, { createContext, useCallback, useContext, useEffect, useRef, useState } from 'react'
import { createPortal } from 'react-dom'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import {
  faCircleCheck,
  faCircleInfo,
  faCircleXmark,
  faTriangleExclamation,
  faXmark,
} from '@fortawesome/free-solid-svg-icons'

export type ToastType = 'success' | 'error' | 'warning' | 'info'

export interface ToastItem {
  id: number
  type: ToastType
  message: string
  duration: number
}

interface ToastApi {
  show: (type: ToastType, message: string, durationMs?: number) => void
  success: (message: string, durationMs?: number) => void
  error: (message: string, durationMs?: number) => void
  warning: (message: string, durationMs?: number) => void
  info: (message: string, durationMs?: number) => void
}

const ToastContext = createContext<ToastApi | null>(null)

const TOAST_STYLES: Record<
  ToastType,
  {
    label: string
    card: string
    iconWrap: string
    icon: typeof faCircleCheck
    close: string
    progress: string
  }
> = {
  success: {
    label: 'Success',
    card: 'bg-emerald-600 text-white shadow-emerald-900/25 border-emerald-700',
    iconWrap: 'bg-white/20 text-white',
    icon: faCircleCheck,
    close: 'text-white/75 hover:bg-white/15 hover:text-white',
    progress: 'bg-white/60',
  },
  error: {
    label: 'Error',
    card: 'bg-rose-600 text-white shadow-rose-900/25 border-rose-700',
    iconWrap: 'bg-white/20 text-white',
    icon: faCircleXmark,
    close: 'text-white/75 hover:bg-white/15 hover:text-white',
    progress: 'bg-white/60',
  },
  warning: {
    label: 'Warning',
    card: 'bg-amber-800 text-white shadow-amber-950/45 border-amber-900',
    iconWrap: 'bg-white/20 text-white',
    icon: faTriangleExclamation,
    close: 'text-white/80 hover:bg-white/15 hover:text-white',
    progress: 'bg-white/60',
  },
  info: {
    label: 'Info',
    card: 'bg-navy-800 text-white shadow-navy-900/25 border-navy-900',
    iconWrap: 'bg-white/15 text-white',
    icon: faCircleInfo,
    close: 'text-white/75 hover:bg-white/15 hover:text-white',
    progress: 'bg-brand-300',
  },
}

const DEFAULT_DURATION: Record<ToastType, number> = {
  success: 3500,
  info: 3500,
  warning: 4500,
  error: 5500,
}

const MAX_TOASTS = 5

function ToastCard({
  item,
  onDismiss,
}: {
  item: ToastItem
  onDismiss: (id: number) => void
}) {
  useEffect(() => {
    if (item.duration <= 0) return
    const timer = window.setTimeout(() => onDismiss(item.id), item.duration)
    return () => window.clearTimeout(timer)
  }, [item.id, item.duration, onDismiss])

  const style = TOAST_STYLES[item.type]

  return (
    <div
      role="status"
      aria-live={item.type === 'error' ? 'assertive' : 'polite'}
      className={`wms-toast-enter pointer-events-auto w-full overflow-hidden rounded-lg border shadow-xl ${style.card}`}
    >
      <div className="flex items-start gap-3 px-3.5 py-2.5">
        <span
          className={`mt-0.5 flex h-7 w-7 shrink-0 items-center justify-center rounded-md ${style.iconWrap}`}
        >
          <FontAwesomeIcon icon={style.icon} className="text-sm" />
        </span>
        <div className="min-w-0 flex-1">
          <p className="text-[11px] font-bold uppercase tracking-wider leading-none text-white/85">
            {style.label}
          </p>
          <p className="mt-1 text-[13px] font-medium leading-snug text-white">
            {item.message}
          </p>
        </div>
        <button
          type="button"
          aria-label="Close"
          onClick={() => onDismiss(item.id)}
          className={`-mr-1 -mt-0.5 flex h-6 w-6 shrink-0 items-center justify-center rounded transition-colors ${style.close}`}
        >
          <FontAwesomeIcon icon={faXmark} className="text-xs" />
        </button>
      </div>
      {item.duration > 0 && (
        <div className="h-[3px] w-full bg-black/15">
          <div
            className={`wms-toast-progress h-full w-full ${style.progress}`}
            style={{ animationDuration: `${item.duration}ms` }}
          />
        </div>
      )}
    </div>
  )
}

export function ToastProvider({ children }: { children: React.ReactNode }) {
  const [toasts, setToasts] = useState<ToastItem[]>([])
  const nextIdRef = useRef(1)

  const dismiss = useCallback((id: number) => {
    setToasts((prev) => prev.filter((t) => t.id !== id))
  }, [])

  const show = useCallback((type: ToastType, message: string, durationMs?: number) => {
    const text = message.trim()
    if (!text) return
    const id = nextIdRef.current++
    const duration = durationMs ?? DEFAULT_DURATION[type]
    setToasts((prev) => {
      const next = [...prev, { id, type, message: text, duration }]
      return next.length > MAX_TOASTS ? next.slice(next.length - MAX_TOASTS) : next
    })
  }, [])

  const api: ToastApi = {
    show,
    success: useCallback((msg, ms) => show('success', msg, ms), [show]),
    error: useCallback((msg, ms) => show('error', msg, ms), [show]),
    warning: useCallback((msg, ms) => show('warning', msg, ms), [show]),
    info: useCallback((msg, ms) => show('info', msg, ms), [show]),
  }

  return (
    <ToastContext.Provider value={api}>
      {children}
      {toasts.length > 0 &&
        createPortal(
          <div
            aria-label="Notifications"
            className="pointer-events-none fixed bottom-12 right-4 z-[120] flex w-[calc(100vw-2rem)] max-w-sm flex-col gap-2"
          >
            {toasts.map((item) => (
              <ToastCard key={item.id} item={item} onDismiss={dismiss} />
            ))}
          </div>,
          document.body
        )}
    </ToastContext.Provider>
  )
}

export function useToast(): ToastApi {
  const ctx = useContext(ToastContext)
  if (!ctx) {
    throw new Error('useToast must be used within a ToastProvider')
  }
  return ctx
}
