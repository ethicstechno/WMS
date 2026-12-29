import { useEffect } from 'react'

/**
 * Keyboard-first data entry shortcuts for Edit forms:
 * - Ctrl/Cmd+S submits active `main form[novalidate]`
 * - Disables ArrowUp/ArrowDown and mouse-wheel changes on number inputs
 * - Prevents accidental Enter submit inside `form[novalidate]`
 */
export function useFormKeyboardShortcuts() {
  useEffect(() => {
    const onKeyDown = (e: KeyboardEvent) => {
      if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 's') {
        const form = document.querySelector<HTMLFormElement>('main form[novalidate]')
        if (form) {
          e.preventDefault()
          const submitBtn = form.querySelector<HTMLButtonElement>('button[type="submit"]')
          if (!submitBtn?.disabled) {
            form.requestSubmit()
          }
        }
        return
      }
      if (e.key === 'ArrowUp' || e.key === 'ArrowDown') {
        const target = e.target as HTMLElement | null
        if (target?.tagName === 'INPUT' && (target as HTMLInputElement).type.toLowerCase() === 'number') {
          e.preventDefault()
          return
        }
      }
      if (e.key === 'Enter' && !e.defaultPrevented && !e.ctrlKey && !e.metaKey && !e.altKey) {
        const target = e.target as HTMLElement | null
        if (!target || target.tagName !== 'INPUT') return
        const input = target as HTMLInputElement
        const type = (input.type || 'text').toLowerCase()
        if (type === 'submit' || type === 'button' || type === 'reset' || type === 'checkbox' || type === 'radio') return
        const form = input.closest('form[novalidate]')
        if (form) {
          e.preventDefault()
        }
      }
    }
    const onWheel = (e: WheelEvent) => {
      const active = document.activeElement as HTMLElement | null
      if (
        active?.tagName === 'INPUT' &&
        (active as HTMLInputElement).type.toLowerCase() === 'number' &&
        e.target === active
      ) {
        active.blur()
      }
    }
    window.addEventListener('keydown', onKeyDown)
    window.addEventListener('wheel', onWheel, { passive: true })
    return () => {
      window.removeEventListener('keydown', onKeyDown)
      window.removeEventListener('wheel', onWheel)
    }
  }, [])
}
