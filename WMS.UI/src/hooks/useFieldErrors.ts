import { useCallback, useState } from 'react'

/**
 * Shared field-level validation error state, clearing, and scroll-to-first-error helper.
 */
export function useFieldErrors() {
  const [fieldErrors, setFieldErrors] = useState<Record<string, string>>({})

  const clearFieldError = useCallback((key: string) => {
    setFieldErrors((prev) => {
      if (!(key in prev)) return prev
      const next = { ...prev }
      delete next[key]
      return next
    })
  }, [])

  const resetFieldErrors = useCallback(() => {
    setFieldErrors({})
  }, [])

  const scrollToFirstError = useCallback(() => {
    requestAnimationFrame(() => {
      document.querySelector('.wms-input-error')?.scrollIntoView({
        behavior: 'smooth',
        block: 'center',
      })
    })
  }, [])

  return {
    fieldErrors,
    setFieldErrors,
    clearFieldError,
    resetFieldErrors,
    scrollToFirstError,
  }
}
