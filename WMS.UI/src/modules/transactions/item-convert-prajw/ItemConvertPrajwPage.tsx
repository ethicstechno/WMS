import { useState } from 'react'
import { useListFormMode } from '../../../hooks/useListFormMode'
import { ItemConvertPrajwEditPage } from './ItemConvertPrajwEditPage'
import { RowActions } from '../../../common/RowActions'
import { DataTable, Column, formatQty, sumQty } from '../../../common/DataTable'
import { AlertBanner } from '../../../common/AlertBanner'
import { AsyncLookupInput } from '../../../common/AsyncLookupInput'
import { QrScannerModal } from '../../../common/QrScannerModal'
import { fetchActivePallets, lookupPalletByCode } from '../../../common/lookupFetchers'
import { PalletRaw } from '../../../types/lookups'
import { DateRangeFilter } from '../../../common/DateRangeFilter'
import { useAuth } from '../../../contexts/AuthContext'
import { usePagedList } from '../../../hooks/usePagedList'
import { API_ENDPOINTS } from '../../../api/endpoints'

interface PrajwRow extends Record<string, unknown> {
  itemConvertProdRecAtJobWorkerId: number
  documentNo: string
  documentDate: string
  branchName?: string
  totalOWQuantity?: number
  totalIWQuantity?: number
  usedQuantity?: number
}

export function ItemConvertPrajwPage() {
  const formMode = useListFormMode()
  const { hasPermission } = useAuth()
  const [fromPalletFilterId, setFromPalletFilterId] = useState(0)
  const [fromPalletFilterName, setFromPalletFilterName] = useState('')
  const [toPalletFilterId, setToPalletFilterId] = useState(0)
  const [toPalletFilterName, setToPalletFilterName] = useState('')
  const [scanTarget, setScanTarget] = useState<'fromPallet' | 'toPallet' | null>(null)

  const handleQrScan = async (text: string) => {
    const target = scanTarget
    setScanTarget(null)
    if (!target || !text.trim()) return
    const pallet = await lookupPalletByCode(text.trim())
    if (!pallet) {
      list.setAlert({ type: 'error', message: `No pallet found for QR: ${text.trim()}` })
      return
    }
    if (target === 'fromPallet') {
      setFromPalletFilterId(pallet.palletMasterId)
      setFromPalletFilterName(pallet.palletName)
    } else {
      setToPalletFilterId(pallet.palletMasterId)
      setToPalletFilterName(pallet.palletName)
    }
    list.setPageNumber(1)
  }

  const list = usePagedList<PrajwRow>({
    endpoint: API_ENDPOINTS.ITEM_CONVERT_PRAJW,
    defaultSortColumn: 'DocumentDate',
    defaultSortDirection: 'DESC',
    loadErrorMessage: 'Failed to load PRAJW item converts.',
    withDateRange: true,
    extraParams: {
      fromPalletMasterId: fromPalletFilterId || 0,
      toPalletMasterId: toPalletFilterId || 0,
    },
  })

  const handleDelete = (row: PrajwRow) =>
    list.deleteRow({
      id: row.itemConvertProdRecAtJobWorkerId,
      title: 'Delete PRAJW Convert',
      message: `Are you sure you want to delete PRAJW Convert #${row.documentNo}?`,
      successFallback: 'Deleted successfully.',
      errorFallback: 'Unable to delete.',
      catchMessage: 'Unable to delete. Please try again.',
    })

  const columns: Column<PrajwRow>[] = [
    { key: 'documentNo', header: 'IC NO', sortable: true, sortKey: 'DocumentNo' },
    { key: 'documentDate', header: 'IC Date', sortable: true, sortKey: 'DocumentDate' },
    { key: 'branchName', header: 'Branch Name', sortable: true, sortKey: 'BranchName' },
    {
      key: 'totalOWQuantity',
      header: 'Total OW Qty',
      sortable: true,
      sortKey: 'TotalOWQuantity',
      className: 'text-right',
      render: (r) => formatQty(r.totalOWQuantity),
      exportValue: (r) => formatQty(r.totalOWQuantity),
      footer: (all) => list.totals?.totalOWQuantity !== undefined ? formatQty(list.totals.totalOWQuantity) : sumQty(all, 'totalOWQuantity'),
    },
    {
      key: 'totalIWQuantity',
      header: 'Total IW Qty',
      sortable: true,
      sortKey: 'TotalIWQuantity',
      className: 'text-right',
      render: (r) => formatQty(r.totalIWQuantity),
      exportValue: (r) => formatQty(r.totalIWQuantity),
      footer: (all) => list.totals?.totalIWQuantity !== undefined ? formatQty(list.totals.totalIWQuantity) : sumQty(all, 'totalIWQuantity'),
    },
  ]

  return (
    <>
    <div className={formMode.isFormOpen ? 'hidden' : 'space-y-4'}>
      {list.alert && <AlertBanner type={list.alert.type} message={list.alert.message} onClose={() => list.setAlert(null)} />}

      <DataTable
        controller="ItemConvertProdRecAtJobWorker"
        title="Item Convert (PRAJW)"
        compactErp
        {...list.tableProps}
        columns={columns}
        exportFileName="item-convert-prajw"
        onAdd={hasPermission('ItemConvertProdRecAtJobWorker', 'add') ? () => formMode.openAdd() : undefined}
        addLabel="Create New"
        filterBar={
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-4">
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
              fetchPaged={fetchActivePallets}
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
          </div>
        }
        onRowClick={(row) => formMode.openView(row.itemConvertProdRecAtJobWorkerId)}
        actions={(row) => (
          <RowActions
            onEdit={hasPermission('ItemConvertProdRecAtJobWorker', 'edit') ? () => formMode.openEdit(row.itemConvertProdRecAtJobWorkerId) : undefined}
            onDelete={hasPermission('ItemConvertProdRecAtJobWorker', 'delete') ? () => handleDelete(row) : undefined}
            deleteDisabled={Number(row.usedQuantity || 0) !== 0}
          />
        )}
      />

      <QrScannerModal
        open={scanTarget !== null}
        title={scanTarget === 'fromPallet' ? 'Scan From Pallet QR' : 'Scan To Pallet QR'}
        onClose={() => setScanTarget(null)}
        onScan={handleQrScan}
      />
    </div>
    {formMode.isFormOpen && (
      <ItemConvertPrajwEditPage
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
