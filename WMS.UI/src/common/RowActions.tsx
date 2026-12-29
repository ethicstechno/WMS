import { memo } from 'react'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faPen, faQrcode, faTrash } from '@fortawesome/free-solid-svg-icons'

interface RowActionsProps {
  onQr?: () => void
  onEdit?: () => void
  onDelete?: () => void
  deleteDisabled?: boolean
}

export const RowActions = memo(function RowActions({ onQr, onEdit, onDelete, deleteDisabled = false }: RowActionsProps) {
  return (
    <div className="inline-flex items-center gap-1.5">
      {onQr && (
        <button
          type="button"
          onClick={onQr}
          title="Preview QR"
          aria-label="Preview QR"
          className="wms-icon-btn wms-icon-qr"
        >
          <FontAwesomeIcon icon={faQrcode} />
        </button>
      )}
      {onEdit && (
        <button
          type="button"
          onClick={onEdit}
          title="Edit"
          aria-label="Edit"
          className="wms-icon-btn wms-icon-edit"
        >
          <FontAwesomeIcon icon={faPen} />
        </button>
      )}
      {onDelete && (
        <button
          type="button"
          onClick={onDelete}
          disabled={deleteDisabled}
          title={deleteDisabled ? 'Cannot delete: quantity already used' : 'Delete'}
          aria-label="Delete"
          className="wms-icon-btn wms-icon-delete disabled:cursor-not-allowed disabled:opacity-40 disabled:hover:bg-transparent"
        >
          <FontAwesomeIcon icon={faTrash} />
        </button>
      )}
    </div>
  )
})
