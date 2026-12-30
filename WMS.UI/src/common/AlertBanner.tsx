import { useEffect } from 'react'
import { createPortal } from 'react-dom'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import {
  faCircleCheck,
  faCircleXmark,
  faTriangleExclamation,
  faXmark,
} from '@fortawesome/free-solid-svg-icons'

const TOAST_STYLES = {
  success: {
    label: 'Success',
    card: 'bg-emerald-600 text-white shadow-emerald-900/25 border-emerald-700',
    iconWrap: 'bg-white/20 text-white',
    icon: faCircleCheck,
    close: 'text-white/75 hover:bg-white/15 hover:text-white',
    progress: 'bg-white/60',
    inline: 'border-emerald-200 bg-emerald-50 text-emerald-800 dark:border-emerald-800/70 dark:bg-emerald-950/50 dark:text-emerald-200',
    inlineIcon: 'text-emerald-500 dark:text-emerald-400',
  },
  error: {
    label: 'Error',
    card: 'bg-rose-600 text-white shadow-rose-900/25 border-rose-700',
    iconWrap: 'bg-white/20 text-white',
    icon: faCircleXmark,
    close: 'text-white/75 hover:bg-white/15 hover:text-white',
    progress: 'bg-white/60',
    inline: 'border-rose-200 bg-rose-50 text-rose-800 dark:border-rose-800/70 dark:bg-rose-950/50 dark:text-rose-200',
    inlineIcon: 'text-rose-500 dark:text-rose-400',
  },
  warning: {
    label: 'Warning',
    card: 'bg-amber-500 text-white shadow-amber-900/25 border-amber-600',
    iconWrap: 'bg-white/20 text-white',
    icon: faTriangleExclamation,
    close: 'text-white/80 hover:bg-white/15 hover:text-white',
    progress: 'bg-white/60',
    inline: 'border-amber-200 bg-amber-50 text-amber-800 dark:border-amber-800/70 dark:bg-amber-950/50 dark:text-amber-200',
    inlineIcon: 'text-amber-500 dark:text-amber-400',
  },
} as const

export function AlertBanner({
  type,
  message,
  onClose,
  autoCloseMs,
}: {
  type: 'success' | 'error' | 'warning'
  message: string
  onClose?: () => void
  autoCloseMs?: number
}) {
  const duration = autoCloseMs ?? (type === 'success' ? 3500 : 5000)

  useEffect(() => {
    if (!message || !onClose || duration <= 0) return
    const timer = window.setTimeout(onClose, duration)
    return () => window.clearTimeout(timer)
  }, [message, type, onClose, duration])

  if (!message) return null
  const style = TOAST_STYLES[type]

  // Transient feedback (with onClose) renders as a solid ERP toast above the footer
  if (onClose) {
    return createPortal(
      <div
        role="status"
        aria-live={type === 'error' ? 'assertive' : 'polite'}
        className={`wms-toast-enter fixed bottom-12 right-4 z-[110] w-[calc(100vw-2rem)] max-w-sm overflow-hidden rounded-lg border shadow-xl ${style.card}`}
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
              {message}
            </p>
          </div>
          <button
            type="button"
            aria-label="Close"
            onClick={onClose}
            className={`-mr-1 -mt-0.5 flex h-6 w-6 shrink-0 items-center justify-center rounded transition-colors ${style.close}`}
          >
            <FontAwesomeIcon icon={faXmark} className="text-xs" />
          </button>
        </div>
        {duration > 0 && (
          <div className="h-[3px] w-full bg-black/15">
            <div
              key={`${type}-${message}-${duration}`}
              className={`wms-toast-progress h-full w-full ${style.progress}`}
              style={{ animationDuration: `${duration}ms` }}
            />
          </div>
        )}
      </div>,
      document.body
    )
  }

  // Persistent notice (no onClose, e.g. locked document warning) stays inline
  return (
    <div className={`flex items-center gap-2.5 rounded-lg border px-3.5 py-2.5 text-[13px] ${style.inline}`}>
      <FontAwesomeIcon icon={style.icon} className={`shrink-0 ${style.inlineIcon}`} />
      <span>{message}</span>
    </div>
  )
}
