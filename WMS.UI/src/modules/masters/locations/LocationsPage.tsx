import { useNavigate } from 'react-router-dom'
import { DataTable, Column } from '../../../common/DataTable'
import { AlertBanner } from '../../../common/AlertBanner'
import { RowActions } from '../../../common/RowActions'
import { StatusBadge } from '../../../common/StatusBadge'
import { useAuth } from '../../../contexts/AuthContext'
import { usePagedList } from '../../../hooks/usePagedList'
import { API_ENDPOINTS } from '../../../api/endpoints'
import { QrPreviewModal, useQrPreview } from '../../../common/QrPreviewModal'

interface LocationRow extends Record<string, unknown> {
  locationMasterId: number
  locationName: string
  locationCode: string
  godownMasterId: number
  godownName: string
  deActivated?: boolean
}

export function LocationsPage() {
  const navigate = useNavigate()
  const { hasPermission } = useAuth()

  const list = usePagedList<LocationRow>({
    endpoint: API_ENDPOINTS.LOCATIONS,
    defaultSortColumn: 'locationCode',
    defaultSortDirection: 'ASC',
    loadErrorMessage: 'Failed to load locations.',
  })

  const { qrPreview, openQrPreview, closeQrPreview } = useQrPreview(list.setAlert)

  const handleDelete = (row: LocationRow) =>
    list.deleteRow({
      id: row.locationMasterId,
      title: 'Delete Location',
      message: `Are you sure you want to delete location "${row.locationName}"?`,
      successFallback: 'Location deleted.',
      errorFallback: 'Unable to delete location.',
      catchMessage: 'Unable to delete location. Please try again.',
    })

  const handleQr = (row: LocationRow) =>
    openQrPreview({
      data: row.locationCode || row.locationName,
      name: row.locationName,
      folderName: 'LocationMaster',
      title: `${row.locationName} (${row.locationCode})`,
    })

  const columns: Column<LocationRow>[] = [
    { key: 'locationCode', header: 'Location Code', sortable: true },
    { key: 'locationName', header: 'Location Name', sortable: true },
    { key: 'godownName', header: 'Godown Name', sortable: true },
    {
      key: 'deActivated',
      header: 'Active',
      sortable: true,
      render: (r) => <StatusBadge active={!r.deActivated} />,
      exportValue: (r) => (r.deActivated ? 'No' : 'Yes'),
    },
  ]

  return (
    <div className="space-y-4">
      {list.alert && <AlertBanner type={list.alert.type} message={list.alert.message} onClose={() => list.setAlert(null)} />}

      <DataTable
        controller="Location"
        title="Location Master"
        compactErp
        {...list.tableProps}
        columns={columns}
        exportFileName="locations"
        onAdd={hasPermission('Location', 'add') ? () => navigate('/masters/locations/new') : undefined}
        addLabel="Create New"
        onRowClick={(row) => navigate(`/masters/locations/${row.locationMasterId}?mode=view`)}
        actions={(row) => (
          <RowActions
            onQr={() => handleQr(row)}
            onEdit={hasPermission('Location', 'edit') ? () => navigate(`/masters/locations/${row.locationMasterId}`) : undefined}
            onDelete={hasPermission('Location', 'delete') ? () => handleDelete(row) : undefined}
          />
        )}
      />

      <QrPreviewModal preview={qrPreview} onClose={closeQrPreview} />
    </div>
  )
}
