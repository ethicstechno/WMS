import { memo } from 'react'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faClone, faPen, faPlus, faQrcode, faTrash } from '@fortawesome/free-solid-svg-icons'

interface RowActionsProps {
  onQr?: () => void
  onEdit?: () => void
  onClone?: () => void
  onAdd?: () => void
  onDelete?: () => void
  deleteDisabled?: boolean
}

export const RowActions = memo(function RowActions({ onQr, onEdit, onClone, onAdd, onDelete, deleteDisabled = false }: RowActionsProps) {
  return (
    <div className="inline-flex items-center gap-1">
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
      {onClone && (
        <button
          type="button"
          onClick={onClone}
          title="Clone Row"
          aria-label="Clone Row"
          className="wms-icon-btn wms-icon-clone"
        >
          <FontAwesomeIcon icon={faClone} />
        </button>
      )}
      {onAdd && (
        <button
          type="button"
          onClick={onAdd}
          title="Add Row"
          aria-label="Add Row"
          className="wms-icon-btn wms-icon-add"
        >
          <FontAwesomeIcon icon={faPlus} />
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
