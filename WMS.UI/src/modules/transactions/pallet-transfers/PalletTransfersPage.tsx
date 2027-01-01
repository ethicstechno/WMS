import { useState } from 'react'
import { useListFormMode } from '../../../hooks/useListFormMode'
import { PalletTransferEditPage } from './PalletTransferEditPage'
import { RowActions } from '../../../common/RowActions'
import { DataTable, Column, formatQty, sumQty } from '../../../common/DataTable'
import { AlertBanner } from '../../../common/AlertBanner'
import { AsyncLookupInput } from '../../../common/AsyncLookupInput'
import { QrScannerModal } from '../../../common/QrScannerModal'
import {
  fetchActivePallets,
  fetchLocationsPaged,
  fetchPalletsPaged,
  lookupLocationByCode,
  lookupPalletByCode,
} from '../../../common/lookupFetchers'
import { LocationRaw, PalletRaw } from '../../../types/lookups'
import { DateRangeFilter } from '../../../common/DateRangeFilter'
import { useAuth } from '../../../contexts/AuthContext'
import { usePagedList } from '../../../hooks/usePagedList'
import { API_ENDPOINTS } from '../../../api/endpoints'

interface PalletTransferRow extends Record<string, unknown> {
  palletTransferId: number
  documentNo: string
  documentDate: string
  fromPalletName: string
  toPalletName: string
  fromLocationName: string
  toLocationName: string
  itemName: string
  totalQuantity: string | number
  usedQuantity?: number
}

export function PalletTransfersPage() {
  const formMode = useListFormMode()
  const { hasPermission } = useAuth()
  const [fromPalletFilterId, setFromPalletFilterId] = useState(0)
  const [fromPalletFilterName, setFromPalletFilterName] = useState('')
  const [toPalletFilterId, setToPalletFilterId] = useState(0)
  const [toPalletFilterName, setToPalletFilterName] = useState('')
  const [fromLocFilterId, setFromLocFilterId] = useState(0)
  const [fromLocFilterName, setFromLocFilterName] = useState('')
  const [toLocFilterId, setToLocFilterId] = useState(0)
  const [toLocFilterName, setToLocFilterName] = useState('')
  const [scanTarget, setScanTarget] = useState<'fromPallet' | 'toPallet' | 'fromLoc' | 'toLoc' | null>(null)

  const handleQrScan = async (text: string) => {
    const target = scanTarget
    setScanTarget(null)
    const code = text.trim()
    if (!target || !code) return
    if (target === 'fromPallet' || target === 'toPallet') {
      const pallet = await lookupPalletByCode(code)
      if (!pallet) {
        list.setAlert({ type: 'error', message: `No pallet found for QR: ${code}` })
        return
      }
      if (target === 'fromPallet') {
        setFromPalletFilterId(pallet.palletMasterId)
        setFromPalletFilterName(pallet.palletName)
      } else {
        setToPalletFilterId(pallet.palletMasterId)
        setToPalletFilterName(pallet.palletName)
      }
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

  const fetchFromPallets = (q: string, pn: number, ps: number, signal?: AbortSignal) =>
    fetchPalletsPaged(q, pn, ps, { type: 1, unallocated: 1 }, signal)
  const fetchLocations = (q: string, pn: number, ps: number, signal?: AbortSignal) =>
    fetchLocationsPaged(q, pn, ps, { type: 1 }, signal)

  const list = usePagedList<PalletTransferRow>({
    endpoint: API_ENDPOINTS.PALLET_TRANSFERS,
    defaultSortColumn: 'DocumentDate',
    defaultSortDirection: 'DESC',
    loadErrorMessage: 'Failed to load pallet transfers.',
    withDateRange: true,
    extraParams: {
      fromPalletMasterId: fromPalletFilterId || 0,
      toPalletMasterId: toPalletFilterId || 0,
      fromLocationMasterId: fromLocFilterId || 0,
      toLocationMasterId: toLocFilterId || 0,
    },
  })

  const handleDelete = (row: PalletTransferRow) =>
    list.deleteRow({
      id: row.palletTransferId,
      title: 'Delete Pallet Transfer',
      message: `Are you sure you want to delete Pallet Transfer #${row.documentNo}?`,
      successFallback: 'Deleted successfully.',
      errorFallback: 'Unable to delete.',
      catchMessage: 'Unable to delete. Please try again.',
    })

  const columns: Column<PalletTransferRow>[] = [
    { key: 'documentNo', header: 'PT NO', sortable: true, sortKey: 'DocumentNo' },
    { key: 'documentDate', header: 'PT Date', sortable: true, sortKey: 'DocumentDate' },
    { key: 'fromPalletName', header: 'From Pallet Name', sortable: true, sortKey: 'FromPalletName' },
    { key: 'toPalletName', header: 'To Pallet Name', sortable: true, sortKey: 'ToPalletName' },
    { key: 'fromLocationName', header: 'From Location Name', sortable: true, sortKey: 'FromLocationName' },
    { key: 'toLocationName', header: 'To Location Name', sortable: true, sortKey: 'ToLocationName' },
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
        controller="PalletTransfer"
        title="Pallet Transfer"
        compactErp
        {...list.tableProps}
        columns={columns}
        exportFileName="pallet-transfers"
        onAdd={hasPermission('PalletTransfer', 'add') ? () => formMode.openAdd() : undefined}
        addLabel="Create New"
        filterBar={
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-6">
            <DateRangeFilter
              fromDate={list.fromDate}
              toDate={list.toDate}
              onFromDateChange={(v) => { list.setFromDate(v); list.setPageNumber(1) }}
              onToDateChange={(v) => { list.setToDate(v); list.setPageNumber(1) }}
            />
            <AsyncLookupInput<PalletRaw>
              label="From Pallet"
              value={fromPalletFilterName}
              placeholder="Search pallet..."
              minChars={1}
              fetchPaged={fetchFromPallets}
              onSelect={(opt) => { setFromPalletFilterId(opt.raw.palletMasterId); setFromPalletFilterName(opt.raw.palletName); list.setPageNumber(1) }}
              onClear={() => { setFromPalletFilterId(0); setFromPalletFilterName(''); list.setPageNumber(1) }}
              onQrClick={() => setScanTarget('fromPallet')}
              qrTitle="Scan From Pallet QR"
            />
            <AsyncLookupInput<PalletRaw>
              label="To Pallet"
              value={toPalletFilterName}
              placeholder="Search pallet..."
              minChars={1}
              fetchPaged={fetchActivePallets}
              onSelect={(opt) => { setToPalletFilterId(opt.raw.palletMasterId); setToPalletFilterName(opt.raw.palletName); list.setPageNumber(1) }}
              onClear={() => { setToPalletFilterId(0); setToPalletFilterName(''); list.setPageNumber(1) }}
              onQrClick={() => setScanTarget('toPallet')}
              qrTitle="Scan To Pallet QR"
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
        onRowClick={(row) => formMode.openView(row.palletTransferId)}
        actions={(row) => (
          <RowActions
            onEdit={hasPermission('PalletTransfer', 'edit') ? () => formMode.openEdit(row.palletTransferId) : undefined}
            onDelete={hasPermission('PalletTransfer', 'delete') ? () => handleDelete(row) : undefined}
            deleteDisabled={Number(row.usedQuantity || 0) !== 0}
          />
        )}
      />

      <QrScannerModal
        open={scanTarget !== null}
        title={
          scanTarget === 'fromPallet'
            ? 'Scan From Pallet QR'
            : scanTarget === 'toPallet'
              ? 'Scan To Pallet QR'
              : scanTarget === 'fromLoc'
                ? 'Scan From Location QR'
                : 'Scan To Location QR'
        }
        onClose={() => setScanTarget(null)}
        onScan={handleQrScan}
      />
    </div>
    {formMode.isFormOpen && (
      <PalletTransferEditPage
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
