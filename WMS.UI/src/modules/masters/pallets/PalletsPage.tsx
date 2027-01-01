import { useListFormMode } from '../../../hooks/useListFormMode'
import { PalletEditPage } from './PalletEditPage'
import { DataTable, Column } from '../../../common/DataTable'
import { AlertBanner } from '../../../common/AlertBanner'
import { RowActions } from '../../../common/RowActions'
import { StatusBadge } from '../../../common/StatusBadge'
import { useAuth } from '../../../contexts/AuthContext'
import { usePagedList } from '../../../hooks/usePagedList'
import { API_ENDPOINTS } from '../../../api/endpoints'
import { QrPreviewModal, useQrPreview } from '../../../common/QrPreviewModal'

interface PalletRow extends Record<string, unknown> {
  palletMasterId: number
  palletName: string
  palletCode: string
  locationName?: string
  godownName?: string
  deActivated?: boolean
}

export function PalletsPage() {
  const formMode = useListFormMode()
  const { hasPermission } = useAuth()

  const list = usePagedList<PalletRow>({
    endpoint: API_ENDPOINTS.PALLETS,
    defaultSortColumn: 'palletCode',
    defaultSortDirection: 'ASC',
    loadErrorMessage: 'Failed to load pallets.',
  })

  const { qrPreview, openQrPreview, closeQrPreview } = useQrPreview(list.setAlert)

  const handleDelete = (row: PalletRow) =>
    list.deleteRow({
      id: row.palletMasterId,
      title: 'Delete Pallet',
      message: `Are you sure you want to delete pallet "${row.palletName}"?`,
      successFallback: 'Pallet deleted.',
      errorFallback: 'Unable to delete pallet.',
      catchMessage: 'Unable to delete pallet. Please try again.',
    })

  const handleQr = (row: PalletRow) =>
    openQrPreview({
      data: row.palletCode || row.palletName,
      name: row.palletName,
      folderName: 'PalletMaster',
      title: `${row.palletName} (${row.palletCode})`,
    })

  const columns: Column<PalletRow>[] = [
    { key: 'palletCode', header: 'Pallet Code', sortable: true },
    { key: 'palletName', header: 'Pallet Name', sortable: true },
    {
      key: 'deActivated',
      header: 'Active',
      sortable: true,
      render: (r) => <StatusBadge active={!r.deActivated} />,
      exportValue: (r) => (r.deActivated ? 'No' : 'Yes'),
    },
  ]

  return (
    <>
    <div className={formMode.isFormOpen ? 'hidden' : 'space-y-4'}>
      {list.alert && <AlertBanner type={list.alert.type} message={list.alert.message} onClose={() => list.setAlert(null)} />}

      <DataTable
        controller="Pallet"
        title="Pallet Master"
        compactErp
        {...list.tableProps}
        columns={columns}
        exportFileName="pallets"
        onAdd={hasPermission('Pallet', 'add') ? () => formMode.openAdd() : undefined}
        addLabel="Create New"
        onRowClick={(row) => formMode.openView(row.palletMasterId)}
        actions={(row) => (
          <RowActions
            onQr={() => handleQr(row)}
            onEdit={hasPermission('Pallet', 'edit') ? () => formMode.openEdit(row.palletMasterId) : undefined}
            onDelete={hasPermission('Pallet', 'delete') ? () => handleDelete(row) : undefined}
          />
        )}
      />

      <QrPreviewModal preview={qrPreview} onClose={closeQrPreview} />
    </div>
    {formMode.isFormOpen && (
      <PalletEditPage
        onClose={formMode.closeForm}
        onSaved={() => {
          formMode.closeForm()
          list.loadData()
        }}
      />
    )}
    </>
  )
}
