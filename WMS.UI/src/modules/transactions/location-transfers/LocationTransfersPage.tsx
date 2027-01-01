import { useState } from 'react'
import { useListFormMode } from '../../../hooks/useListFormMode'
import { LocationTransferEditPage } from './LocationTransferEditPage'
import { RowActions } from '../../../common/RowActions'
import { DataTable, Column, formatQty, sumQty } from '../../../common/DataTable'
import { AlertBanner } from '../../../common/AlertBanner'
import { AsyncLookupInput } from '../../../common/AsyncLookupInput'
import { QrScannerModal } from '../../../common/QrScannerModal'
import {
  fetchActivePallets,
  fetchLocationsPaged,
  lookupLocationByCode,
  lookupPalletByCode,
} from '../../../common/lookupFetchers'
import { LocationRaw, PalletRaw } from '../../../types/lookups'
import { DateRangeFilter } from '../../../common/DateRangeFilter'
import { useAuth } from '../../../contexts/AuthContext'
import { usePagedList } from '../../../hooks/usePagedList'
import { API_ENDPOINTS } from '../../../api/endpoints'

interface LocationTransferRow extends Record<string, unknown> {
  locationTransferId: number
  documentNo: string
  documentDate: string
  fromLocationName: string
  toLocationName: string
  palletName: string
  itemName: string
  totalQuantity: string | number
  usedQuantity?: number
}

export function LocationTransfersPage() {
  const formMode = useListFormMode()
  const { hasPermission } = useAuth()
  const [palletFilterId, setPalletFilterId] = useState(0)
  const [palletFilterName, setPalletFilterName] = useState('')
  const [fromLocFilterId, setFromLocFilterId] = useState(0)
  const [fromLocFilterName, setFromLocFilterName] = useState('')
  const [toLocFilterId, setToLocFilterId] = useState(0)
  const [toLocFilterName, setToLocFilterName] = useState('')
  const [scanTarget, setScanTarget] = useState<'pallet' | 'fromLoc' | 'toLoc' | null>(null)

  const handleQrScan = async (text: string) => {
    const target = scanTarget
    setScanTarget(null)
    const code = text.trim()
    if (!target || !code) return
    if (target === 'pallet') {
      const pallet = await lookupPalletByCode(code)
      if (!pallet) {
        list.setAlert({ type: 'error', message: `No pallet found for QR: ${code}` })
        return
      }
      setPalletFilterId(pallet.palletMasterId)
      setPalletFilterName(pallet.palletName)
    } else {
      const loc = await lookupLocationByCode(code)
      if (!loc) {
        list.setAlert({ type: 'error', message: `No location found for QR: ${code}` })
        return
      }
      if (target === 'fromLoc') {
        setFromLocFilterId(loc.locationMasterId)
        setFromLocFilterName(loc.locationName)
      } else {
        setToLocFilterId(loc.locationMasterId)
        setToLocFilterName(loc.locationName)
      }
    }
    list.setPageNumber(1)
  }

  const fetchLocations = (q: string, pn: number, ps: number, signal?: AbortSignal) =>
    fetchLocationsPaged(q, pn, ps, { type: 1 }, signal)

  const list = usePagedList<LocationTransferRow>({
    endpoint: API_ENDPOINTS.LOCATION_TRANSFERS,
    defaultSortColumn: 'DocumentDate',
    defaultSortDirection: 'DESC',
    loadErrorMessage: 'Failed to load location transfers.',
    withDateRange: true,
    extraParams: {
      palletMasterId: palletFilterId || 0,
      currentLocationMasterId: fromLocFilterId || 0,
      toLocationMasterId: toLocFilterId || 0,
    },
  })

  const handleDelete = (row: LocationTransferRow) =>
    list.deleteRow({
      id: row.locationTransferId,
      title: 'Delete Location Transfer',
      message: `Are you sure you want to delete Location Transfer #${row.documentNo}?`,
      successFallback: 'Deleted successfully.',
      errorFallback: 'Unable to delete.',
      catchMessage: 'Unable to delete. Please try again.',
    })

  const columns: Column<LocationTransferRow>[] = [
    { key: 'documentNo', header: 'LT NO', sortable: true, sortKey: 'DocumentNo' },
    { key: 'documentDate', header: 'LT Date', sortable: true, sortKey: 'DocumentDate' },
    { key: 'fromLocationName', header: 'From Location', sortable: true, sortKey: 'FromLocationName' },
    { key: 'toLocationName', header: 'To Location', sortable: true, sortKey: 'ToLocationName' },
    { key: 'palletName', header: 'Pallet', sortable: true, sortKey: 'PalletName' },
    {
      key: 'totalQuantity',
      header: 'Total Quantity',
      sortable: true,
      sortKey: 'TotalQuantity',
      className: 'text-right',
      render: (r) => formatQty(r.totalQuantity),
      exportValue: (r) => formatQty(r.totalQuantity),
      footer: (all) => list.totals?.totalQuantity !== undefined ? formatQty(list.totals.totalQuantity) : sumQty(all, 'totalQuantity'),
    },
  ]

  return (
    <>
    <div className={formMode.isFormOpen ? 'hidden' : 'space-y-4'}>
      {list.alert && <AlertBanner type={list.alert.type} message={list.alert.message} onClose={() => list.setAlert(null)} />}

      <DataTable
        controller="LocationTransfer"
        title="Location Transfer"
        compactErp
        {...list.tableProps}
        columns={columns}
        exportFileName="location-transfers"
        onAdd={hasPermission('LocationTransfer', 'add') ? () => formMode.openAdd() : undefined}
        addLabel="Create New"
        filterBar={
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-5">
            <DateRangeFilter
              fromDate={list.fromDate}
              toDate={list.toDate}
              onFromDateChange={(v) => { list.setFromDate(v); list.setPageNumber(1) }}
              onToDateChange={(v) => { list.setToDate(v); list.setPageNumber(1) }}
            />
            <AsyncLookupInput<PalletRaw>
              label="Pallet"
              value={palletFilterName}
              placeholder="Search pallet..."
              minChars={1}
              fetchPaged={fetchActivePallets}
              onSelect={(opt) => { setPalletFilterId(opt.raw.palletMasterId); setPalletFilterName(opt.raw.palletName); list.setPageNumber(1) }}
              onClear={() => { setPalletFilterId(0); setPalletFilterName(''); list.setPageNumber(1) }}
              onQrClick={() => setScanTarget('pallet')}
              qrTitle="Scan Pallet QR"
            />
            <AsyncLookupInput<LocationRaw>
              label="From Location"
              value={fromLocFilterName}
              placeholder="Search location..."
              minChars={1}
              fetchPaged={fetchLocations}
              onSelect={(opt) => { setFromLocFilterId(opt.raw.locationMasterId); setFromLocFilterName(opt.raw.locationName); list.setPageNumber(1) }}
              onClear={() => { setFromLocFilterId(0); setFromLocFilterName(''); list.setPageNumber(1) }}
              onQrClick={() => setScanTarget('fromLoc')}
              qrTitle="Scan From Location QR"
            />
            <AsyncLookupInput<LocationRaw>
              label="To Location"
              value={toLocFilterName}
              placeholder="Search location..."
              minChars={1}
              fetchPaged={fetchLocations}
              onSelect={(opt) => { setToLocFilterId(opt.raw.locationMasterId); setToLocFilterName(opt.raw.locationName); list.setPageNumber(1) }}
              onClear={() => { setToLocFilterId(0); setToLocFilterName(''); list.setPageNumber(1) }}
              onQrClick={() => setScanTarget('toLoc')}
              qrTitle="Scan To Location QR"
            />
          </div>
        }
        onRowClick={(row) => formMode.openView(row.locationTransferId)}
        actions={(row) => (
          <RowActions
            onEdit={hasPermission('LocationTransfer', 'edit') ? () => formMode.openEdit(row.locationTransferId) : undefined}
            onDelete={hasPermission('LocationTransfer', 'delete') ? () => handleDelete(row) : undefined}
            deleteDisabled={Number(row.usedQuantity || 0) !== 0}
          />
        )}
      />

      <QrScannerModal
        open={scanTarget !== null}
        title={
          scanTarget === 'pallet'
            ? 'Scan Pallet QR'
            : scanTarget === 'fromLoc'
              ? 'Scan From Location QR'
              : 'Scan To Location QR'
        }
        onClose={() => setScanTarget(null)}
        onScan={handleQrScan}
      />
    </div>
    {formMode.isFormOpen && (
      <LocationTransferEditPage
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
