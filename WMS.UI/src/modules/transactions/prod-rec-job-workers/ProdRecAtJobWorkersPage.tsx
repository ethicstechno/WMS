import { useState } from 'react'
import { useListFormMode } from '../../../hooks/useListFormMode'
import { ProdRecAtJobWorkerEditPage } from './ProdRecAtJobWorkerEditPage'
import { RowActions } from '../../../common/RowActions'
import { DataTable, Column, formatQty, sumQty } from '../../../common/DataTable'
import { AlertBanner } from '../../../common/AlertBanner'
import { LookupSelect } from '../../../common/LookupSelect'
import { DateRangeFilter } from '../../../common/DateRangeFilter'
import { useAuth } from '../../../contexts/AuthContext'
import { usePagedList } from '../../../hooks/usePagedList'
import { API_ENDPOINTS } from '../../../api/endpoints'

interface ProdRecRow extends Record<string, unknown> {
  docNo: number
  prodRecAtJobWorkerId: number
  documentNo: string
  documentDate: string
  branchName?: string
  divisionName?: string
  partyAccountName?: string
  totalQuantity?: string | number
  usedQuantity?: number
}

export function ProdRecAtJobWorkersPage() {
  const formMode = useListFormMode()
  const { hasPermission, getFormId } = useAuth()
  const [categoryFilter, setCategoryFilter] = useState('0')
  const [divisionFilter, setDivisionFilter] = useState('0')
  const [partyFilter, setPartyFilter] = useState('0')

  const list = usePagedList<ProdRecRow>({
    endpoint: API_ENDPOINTS.PROD_REC_JOB_WORKERS,
    defaultSortColumn: 'DocumentDate',
    defaultSortDirection: 'DESC',
    loadErrorMessage: 'Failed to load job worker receipts.',
    withDateRange: true,
    extraParams: {
      categoryMasterId: categoryFilter,
      divisionMasterId: divisionFilter,
      partyAccountMasterId: partyFilter,
    },
  })

  const handleDelete = (row: ProdRecRow) =>
    list.deleteRow({
      id: row.prodRecAtJobWorkerId,
      title: 'Delete Receipt',
      message: `Are you sure you want to delete Receipt #${row.documentNo}?`,
      successFallback: 'Deleted successfully.',
      errorFallback: 'Unable to delete.',
      catchMessage: 'Unable to delete. Please try again.',
    })

  const columns: Column<ProdRecRow>[] = [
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
        controller="ProdRecAtJobWorker"
        title="Prod Rec At Job Worker"
        compactErp
        {...list.tableProps}
        columns={columns}
        exportFileName="prod-rec-job-workers"
        onAdd={hasPermission('ProdRecAtJobWorker', 'add') ? () => formMode.openAdd() : undefined}
        addLabel="Create New"
        filterBar={
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-5">
            <DateRangeFilter
              fromDate={list.fromDate}
              toDate={list.toDate}
              onFromDateChange={(v) => { list.setFromDate(v); list.setPageNumber(1) }}
              onToDateChange={(v) => { list.setToDate(v); list.setPageNumber(1) }}
            />
            <LookupSelect label="Category" value={categoryFilter} apiType="CategoryMaster" formId={getFormId('ProdRecAtJobWorker')} onChange={(v) => { setCategoryFilter(v); list.setPageNumber(1) }} />
            <LookupSelect label="Division" value={divisionFilter} apiType="DivisionMaster" formId={getFormId('ProdRecAtJobWorker')} onChange={(v) => { setDivisionFilter(v); list.setPageNumber(1) }} />
            <LookupSelect label="Party" value={partyFilter} apiType="PartyAccountMaster" formId={getFormId('ProdRecAtJobWorker')} onChange={(v) => { setPartyFilter(v); list.setPageNumber(1) }} />
          </div>
        }
        onRowClick={(row) => formMode.openView(row.prodRecAtJobWorkerId)}
        actions={(row) => (
          <RowActions
            onEdit={hasPermission('ProdRecAtJobWorker', 'edit') ? () => formMode.openEdit(row.prodRecAtJobWorkerId) : undefined}
            onDelete={hasPermission('ProdRecAtJobWorker', 'delete') ? () => handleDelete(row) : undefined}
            deleteDisabled={Number(row.usedQuantity || 0) !== 0}
          />
        )}
      />
    </div>
    {formMode.isFormOpen && (
      <ProdRecAtJobWorkerEditPage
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
