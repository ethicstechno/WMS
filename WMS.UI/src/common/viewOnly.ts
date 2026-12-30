export const VIEW_ONLY_DEFAULT_MESSAGE = 'This record is opened in view-only mode.'

/**
 * Applies the backend view-only flag and shows the standard warning banner.
 */
export function applyViewOnlyBanner(
  res: { isViewOnly?: boolean; message?: string | null },
  setIsViewOnly: (value: boolean) => void,
  setAlert: (alert: { type: 'warning'; message: string }) => void
): boolean {
  if (!res.isViewOnly) return false
  setIsViewOnly(true)
  setAlert({ type: 'warning', message: res.message || VIEW_ONLY_DEFAULT_MESSAGE })
  return true
}
