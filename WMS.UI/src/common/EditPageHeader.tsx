import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faChevronLeft, faClockRotateLeft, faFloppyDisk } from '@fortawesome/free-solid-svg-icons'
import { useAuth } from '../contexts/AuthContext'
import { CardCompanyBranch } from './CollapsibleCard'
import { WmsButton } from './WmsButton'

interface EditPageHeaderProps {
  /** MenuMaster.Controller name used to resolve dynamic form title */
  controller: string
  /** Optional fallback title if menu entry is not yet loaded */
  fallbackTitle?: string
  isEdit: boolean
  isViewOnly?: boolean
  documentNo?: string | number | null
  companyName?: string
  branchName?: string
  saving?: boolean
  disabled?: boolean
  submitLabel?: string
  savingLabel?: string
  cancelLabel?: string
  onCancel: () => void
  onHistoryClick?: () => void
}

/**
 * Reusable dynamic top header bar for Edit pages:
 * Title (from MenuMaster) + (New | Edit | View) badge + Company/Branch + Cancel/Submit buttons.
 */
export function EditPageHeader({
  controller,
  fallbackTitle,
  isEdit,
  isViewOnly = false,
  documentNo,
  companyName,
  branchName,
  saving = false,
  disabled = false,
  submitLabel = 'Submit',
  savingLabel = 'Saving...',
  cancelLabel = 'Cancel',
  onCancel,
  onHistoryClick,
}: EditPageHeaderProps) {
  const { menus } = useAuth()
  const key = controller.trim().toLowerCase()
  const menuEntry = menus.find((m) => (m.controller || '').trim().toLowerCase() === key)
  const formTitle = (menuEntry?.menuText || fallbackTitle || controller).toUpperCase()
  const modeLabel = isViewOnly ? 'VIEW' : isEdit ? 'UPDATE' : 'CREATE'

  return (
    <div className="sticky top-0 z-20 flex flex-nowrap items-center justify-between gap-2 rounded-md border border-slate-300 border-t-2 border-t-brand-600 bg-slate-50 px-2.5 py-1.5 shadow-sm sm:px-3.5">
      <div className="flex min-w-0 flex-1 items-center gap-1.5">
        <button
          type="button"
          onClick={onCancel}
          title="Back"
          aria-label="Back"
          className="inline-flex h-7 w-7 shrink-0 items-center justify-center rounded border border-transparent text-slate-500 transition hover:border-slate-200 hover:bg-white hover:text-slate-900"
        >
          <FontAwesomeIcon icon={faChevronLeft} className="text-[11px]" />
        </button>
        <div className="flex min-w-0 flex-wrap items-center gap-x-1.5">
          <h2 className="truncate text-xs font-bold uppercase tracking-wide text-slate-700">
            {modeLabel} {formTitle}
          </h2>
          {isEdit && documentNo ? (
            <span className="shrink-0 text-xs font-semibold text-slate-500">#{documentNo}</span>
          ) : null}
          {(companyName || branchName) && (
            <div className="hidden lg:block">
              <CardCompanyBranch companyName={companyName} branchName={branchName} />
            </div>
          )}
        </div>
      </div>

      <div className="flex shrink-0 items-center gap-1.5">
        {isEdit && onHistoryClick ? (
          <WmsButton
            variant="secondary"
            icon={faClockRotateLeft}
            onClick={onHistoryClick}
            title="Audit Trail / History"
            aria-label="Audit Trail / History"
            className="px-2.5 sm:px-3"
          >
            <span className="hidden sm:inline">History</span>
          </WmsButton>
        ) : null}
        <WmsButton variant="secondary" onClick={onCancel} className="px-2.5 sm:px-3.5">
          {isViewOnly ? 'Back' : cancelLabel}
        </WmsButton>
        {!isViewOnly && (
          <WmsButton
            type="submit"
            variant="primary"
            icon={faFloppyDisk}
            disabled={saving || disabled}
            title="Save"
            className="px-2.5 sm:px-3.5"
          >
            <span>{saving ? savingLabel : submitLabel}</span>
            {/* {!saving && (
              <kbd className="ml-0.5 hidden rounded border border-white/25 bg-white/15 px-1 py-0.5 font-sans text-[9px] font-medium leading-none text-white/90 sm:inline">
                Ctrl+S
              </kbd>
            )} */}
          </WmsButton>
        )}
      </div>
    </div>
  )
}
