import { useState } from 'react'
import { useListFormMode } from '../../../hooks/useListFormMode'
import { StockReceiptEditPage } from './StockReceiptEditPage'
import { RowActions } from '../../../common/RowActions'
import { DataTable, Column, formatQty, sumQty } from '../../../common/DataTable'
import { AlertBanner } from '../../../common/AlertBanner'
import { LookupSelect } from '../../../common/LookupSelect'
import { DateRangeFilter } from '../../../common/DateRangeFilter'
import { useAuth } from '../../../contexts/AuthContext'
import { usePagedList } from '../../../hooks/usePagedList'
import { API_ENDPOINTS } from '../../../api/endpoints'

interface StockReceiptListRow extends Record<string, unknown> {
  docNo: number
  stockReceiptId: number
  documentNo: string
  documentDate: string
  branchName?: string
  divisionName?: string
  partyAccountName?: string
  totalQuantity?: string | number
  usedQuantity?: number
}

export function StockReceiptsPage() {
  const formMode = useListFormMode()
  const { hasPermission, getFormId } = useAuth()
  const [categoryFilter, setCategoryFilter] = useState('0')
  const [divisionFilter, setDivisionFilter] = useState('0')
  const [partyFilter, setPartyFilter] = useState('0')

  const list = usePagedList<StockReceiptListRow>({
    endpoint: API_ENDPOINTS.STOCK_RECEIPTS,
    defaultSortColumn: 'DocumentDate',
    defaultSortDirection: 'DESC',
    loadErrorMessage: 'Failed to load stock receipts.',
    withDateRange: true,
    extraParams: {
      categoryMasterId: categoryFilter,
      divisionMasterId: divisionFilter,
      partyAccountMasterId: partyFilter,
    },
  })

  const handleDelete = (row: StockReceiptListRow) =>
    list.deleteRow({
      id: row.stockReceiptId,
      title: 'Delete Stock Receipt',
      message: `Are you sure you want to delete Stock Receipt #${row.documentNo}?`,
      successFallback: 'Stock receipt deleted.',
      errorFallback: 'Unable to delete stock receipt.',
      catchMessage: 'Unable to delete stock receipt. Please try again.',
    })

  const columns: Column<StockReceiptListRow>[] = [
    { key: 'documentNo', header: 'Document No', sortable: true, sortKey: 'DocumentNo' },
    { key: 'documentDate', header: 'Document Date', sortable: true, sortKey: 'DocumentDate' },
    { key: 'branchName', header: 'Branch Name', sortable: true, sortKey: 'BranchName' },
    { key: 'divisionName', header: 'Division Name', sortable: true, sortKey: 'DivisionName' },
    { key: 'partyAccountName', header: 'Party Name', sortable: true, sortKey: 'PartyAccountName' },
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
          controller="StockReceipt"
          title="Stock Receipt"
          compactErp
          {...list.tableProps}
          columns={columns}
          exportFileName="stock-receipts"
          onAdd={hasPermission('StockReceipt', 'add') ? () => formMode.openAdd() : undefined}
          addLabel="Create New"
          filterBar={
            <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-5">
              <DateRangeFilter
                fromDate={list.fromDate}
                toDate={list.toDate}
                onFromDateChange={(v) => { list.setFromDate(v); list.setPageNumber(1) }}
                onToDateChange={(v) => { list.setToDate(v); list.setPageNumber(1) }}
              />
              <LookupSelect label="Category" value={categoryFilter} apiType="CategoryMaster" formId={getFormId('StockReceipt')} onChange={(v) => { setCategoryFilter(v); list.setPageNumber(1) }} />
              <LookupSelect label="Division" value={divisionFilter} apiType="DivisionMaster" formId={getFormId('StockReceipt')} onChange={(v) => { setDivisionFilter(v); list.setPageNumber(1) }} />
              <LookupSelect label="Party" value={partyFilter} apiType="PartyAccountMaster" formId={getFormId('StockReceipt')} onChange={(v) => { setPartyFilter(v); list.setPageNumber(1) }} />
            </div>
          }
          onRowClick={(row) => formMode.openView(row.stockReceiptId)}
          actions={(row) => (
            <RowActions
              onEdit={hasPermission('StockReceipt', 'edit') ? () => formMode.openEdit(row.stockReceiptId) : undefined}
              onDelete={hasPermission('StockReceipt', 'delete') ? () => handleDelete(row) : undefined}
              deleteDisabled={Number(row.usedQuantity || 0) !== 0}
            />
          )}
        />
      </div>

      {formMode.isFormOpen && (
        <StockReceiptEditPage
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
