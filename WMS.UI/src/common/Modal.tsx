import React, { useEffect, useRef, useState } from 'react'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faXmark } from '@fortawesome/free-solid-svg-icons'
import { isTopDialog, pushDialog } from './dialogStack'

export function Modal({
  open,
  title,
  onClose,
  children,
  maxWidth = 'max-w-2xl',
  headerExtra,
}: {
  open: boolean
  title: string
  onClose: () => void
  children: React.ReactNode
  maxWidth?: string
  headerExtra?: React.ReactNode
}) {
  const panelRef = useRef<HTMLDivElement>(null)
  const onCloseRef = useRef(onClose)
  onCloseRef.current = onClose

  const [rendered, setRendered] = useState(open)
  const [closing, setClosing] = useState(false)

  useEffect(() => {
    if (open) {
      setRendered(true)
      setClosing(false)
      return
    }
    if (!rendered) return
    setClosing(true)
    const timer = window.setTimeout(() => {
      setRendered(false)
      setClosing(false)
    }, 150)
    return () => window.clearTimeout(timer)
  }, [open, rendered])

  useEffect(() => {
    if (!open) return
    const dialogId = Symbol('Modal')
    const popDialog = pushDialog(dialogId)
    const timer = window.setTimeout(() => {
      const first = panelRef.current?.querySelector<HTMLElement>(
        'input:not([disabled]), select:not([disabled]), textarea:not([disabled]), button:not([disabled])'
      )
      first?.focus()
    }, 0)
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape' && isTopDialog(dialogId)) {
        e.preventDefault()
        onCloseRef.current()
      }
    }
    window.addEventListener('keydown', onKeyDown)
    return () => {
      window.clearTimeout(timer)
      window.removeEventListener('keydown', onKeyDown)
      popDialog()
    }
  }, [open])

  if (!rendered) return null

  return (
    <div className="fixed inset-0 z-50 flex items-end justify-center sm:items-center sm:p-4" role="dialog" aria-modal="true">
      <div
        className={`fixed inset-0 bg-slate-900/50 backdrop-blur-sm dark:bg-black/65 ${closing ? 'wms-backdrop-exit' : 'wms-backdrop-enter'}`}
        onClick={onClose}
      />
      <div
        ref={panelRef}
        className={`relative z-10 w-full ${maxWidth} max-h-[92vh] sm:max-h-[90vh] flex flex-col overflow-hidden rounded-t-2xl sm:rounded-xl bg-white shadow-xl border border-slate-200/90 border-t-2 border-t-brand-600 dark:border-slate-800 dark:border-t-brand-500 dark:bg-slate-900 ${closing ? 'wms-modal-exit' : 'wms-modal-enter'}`}
      >
        <div className="flex flex-wrap items-center justify-between gap-2 border-b border-slate-200 bg-slate-50/70 px-4 py-3 sm:px-5 shrink-0 dark:border-slate-800 dark:bg-slate-800/70">
          <h2 className="min-w-0 flex-1 truncate text-base font-bold text-slate-900 dark:text-slate-100">{title}</h2>
          <div className="flex w-full items-center gap-2 sm:w-auto">
            {headerExtra}
            <button
              type="button"
              onClick={onClose}
              className="flex h-7 w-7 shrink-0 items-center justify-center rounded-md border border-transparent text-slate-400 outline-none transition-all duration-150 hover:scale-105 hover:border-slate-200 hover:bg-white hover:text-slate-700 active:scale-95 focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-500/40 dark:text-slate-400 dark:hover:border-slate-600 dark:hover:bg-slate-700 dark:hover:text-slate-100"
            >
              <FontAwesomeIcon icon={faXmark} />
            </button>
          </div>
        </div>
        <div className="overflow-y-auto px-4 py-4 sm:px-5">{children}</div>
      </div>
    </div>
  )
}
