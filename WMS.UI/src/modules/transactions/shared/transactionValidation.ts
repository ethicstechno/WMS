/**
 * Shared pre-save header guard for Transaction Edit pages.
 * Returns an error message string if invalid, or null if valid.
 */
export function validateTransactionHeader(
  companyMasterId: number | undefined | null,
  branchGodownMasterId: number | undefined | null,
  documentNo: number | undefined | null
): string | null {
  if (!companyMasterId || companyMasterId <= 0) {
    return 'Company Name not found. Please reload the form and try again.'
  }
  if (!branchGodownMasterId || branchGodownMasterId <= 0) {
    return 'Branch Name not found. Please reload the form and try again.'
  }
  if (!documentNo || Number(documentNo) <= 0) {
    return 'Please Enter Document No.'
  }
  return null
}
