import { useEffect, useState } from 'react'
import { isValidFilterDate } from '../common/dateUtils'
import { getConfig } from '../common/appConfig'

/**
 * Debounces a DD/MM/YYYY date filter string and ignores incomplete/invalid
 * intermediate values typed into <input type="date"> (e.g. 0002, 0020, 0202).
 */
export function useDebouncedDate(value: string, delayMs = getConfig().debounceTime): string {
  const [debounced, setDebounced] = useState(value)

  useEffect(() => {
    if (!isValidFilterDate(value)) return
    const timer = window.setTimeout(() => {
      setDebounced(value)
    }, delayMs)
    return () => window.clearTimeout(timer)
  }, [value, delayMs])

  return debounced
}
