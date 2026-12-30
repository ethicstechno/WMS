import React, { createContext, useCallback, useContext, useEffect, useRef, useState } from 'react'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faCircleInfo, faTrash, faTriangleExclamation, faXmark } from '@fortawesome/free-solid-svg-icons'
import { isTopDialog, pushDialog } from './dialogStack'

export type ConfirmVariant = 'danger' | 'warning' | 'info'

export interface ConfirmOptions {
  title?: string
  message: string
  confirmText?: string
  cancelText?: string
  variant?: ConfirmVariant
}

type ConfirmFn = (options: ConfirmOptions | string) => Promise<boolean>

const ConfirmContext = createContext<ConfirmFn | null>(null)

const VARIANT_STYLES: Record<
  ConfirmVariant,
  { icon: typeof faTrash; badge: string; button: string }
> = {
  danger: {
    icon: faTrash,
    badge: 'bg-rose-50 text-rose-600 border-rose-200 dark:bg-rose-950/60 dark:text-rose-400 dark:border-rose-800/70',
    button: 'bg-rose-600 hover:bg-rose-700 focus:ring-rose-500/30 text-white',
  },
  warning: {
    icon: faTriangleExclamation,
    badge: 'bg-amber-50 text-amber-600 border-amber-200 dark:bg-amber-950/60 dark:text-amber-400 dark:border-amber-800/70',
    button: 'bg-amber-600 hover:bg-amber-700 focus:ring-amber-500/30 text-white',
  },
  info: {
    icon: faCircleInfo,
    badge: 'bg-brand-50 text-brand-600 border-brand-200 dark:bg-brand-950/60 dark:text-brand-400 dark:border-brand-800/70',
    button: 'bg-brand-600 hover:bg-brand-700 focus:ring-brand-500/30 text-white',
  },
}

export function ConfirmProvider({ children }: { children: React.ReactNode }) {
  const [state, setState] = useState<ConfirmOptions | null>(null)
  const resolverRef = useRef<((value: boolean) => void) | null>(null)
  const confirmBtnRef = useRef<HTMLButtonElement>(null)

  const closeWith = useCallback((result: boolean) => {
    const resolve = resolverRef.current
    resolverRef.current = null
    setState(null)
    resolve?.(result)
  }, [])

  const confirm = useCallback<ConfirmFn>((options) => {
    if (resolverRef.current) {
      resolverRef.current(false)
    }
    const normalized: ConfirmOptions =
      typeof options === 'string' ? { message: options } : options
    setState({
      title: normalized.title ?? 'Confirm Delete',
      message: normalized.message,
      confirmText: normalized.confirmText ?? 'Delete',
      cancelText: normalized.cancelText ?? 'Cancel',
      variant: normalized.variant ?? 'danger',
    })
    return new Promise<boolean>((resolve) => {
      resolverRef.current = resolve
    })
  }, [])

  useEffect(() => {
    return () => {
      resolverRef.current?.(false)
      resolverRef.current = null
    }
  }, [])

  useEffect(() => {
    if (!state) return
    const dialogId = Symbol('ConfirmDialog')
    const popDialog = pushDialog(dialogId)
    const timer = window.setTimeout(() => confirmBtnRef.current?.focus(), 0)
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape' && isTopDialog(dialogId)) {
        e.preventDefault()
        closeWith(false)
      }
    }
    window.addEventListener('keydown', onKeyDown)
    return () => {
      window.clearTimeout(timer)
      window.removeEventListener('keydown', onKeyDown)
      popDialog()
    }
  }, [state, closeWith])

  const variant = state?.variant ?? 'danger'
  const style = VARIANT_STYLES[variant]

  return (
    <ConfirmContext.Provider value={confirm}>
      {children}
      {state && (
        <div
          className="fixed inset-0 z-[100] flex items-center justify-center p-4"
          role="dialog"
          aria-modal="true"
          aria-labelledby="wms-confirm-title"
        >
          <div
            className="fixed inset-0 bg-slate-900/45 backdrop-blur-[2px] transition-opacity dark:bg-black/65"
            onClick={() => closeWith(false)}
          />
          <div className="relative z-10 w-full max-w-md overflow-hidden rounded-lg border border-slate-200 bg-white shadow-2xl dark:border-slate-700 dark:bg-slate-900">
            <div className="flex items-start gap-3.5 p-5">
              <div
                className={`flex h-10 w-10 shrink-0 items-center justify-center rounded-md border ${style.badge}`}
              >
                <FontAwesomeIcon icon={style.icon} className="text-sm" />
              </div>
              <div className="min-w-0 flex-1 pt-0.5">
                <h3
                  id="wms-confirm-title"
                  className="text-sm font-bold text-slate-900 dark:text-slate-100"
                >
                  {state.title}
                </h3>
                <p className="mt-1.5 text-[13px] leading-relaxed text-slate-600 dark:text-slate-300">
                  {state.message}
                </p>
              </div>
              <button
                type="button"
                aria-label="Close"
                onClick={() => closeWith(false)}
                className="flex h-7 w-7 shrink-0 items-center justify-center rounded-md text-slate-400 transition-colors hover:bg-slate-100 hover:text-slate-700 dark:hover:bg-slate-800 dark:hover:text-slate-200"
              >
                <FontAwesomeIcon icon={faXmark} className="text-xs" />
              </button>
            </div>

            <div className="flex items-center justify-end gap-2 border-t border-slate-100 bg-slate-50/80 px-5 py-3 dark:border-slate-800 dark:bg-slate-800/60">
              <button
                type="button"
                onClick={() => closeWith(false)}
                className="wms-btn-secondary"
              >
                {state.cancelText}
              </button>
              <button
                ref={confirmBtnRef}
                type="button"
                onClick={() => closeWith(true)}
                className={`inline-flex items-center justify-center gap-1.5 rounded-md px-4 py-2 text-xs font-semibold shadow-sm transition-colors focus:outline-none focus:ring-2 ${style.button}`}
              >
                {variant === 'danger' && <FontAwesomeIcon icon={faTrash} className="text-[11px]" />}
                {state.confirmText}
              </button>
            </div>
          </div>
        </div>
      )}
    </ConfirmContext.Provider>
  )
}

export function useConfirm(): ConfirmFn {
  const ctx = useContext(ConfirmContext)
  if (!ctx) {
    throw new Error('useConfirm must be used inside <ConfirmProvider>')
  }
  return ctx
}
