import { useState } from 'react'
import { useListFormMode } from '../../../hooks/useListFormMode'
import { MaterialLoadingEditPage } from './MaterialLoadingEditPage'
import { RowActions } from '../../../common/RowActions'
import { DataTable, Column, formatQty, sumQty } from '../../../common/DataTable'
import { AlertBanner } from '../../../common/AlertBanner'
import { LookupSelect } from '../../../common/LookupSelect'
import { DateRangeFilter } from '../../../common/DateRangeFilter'
import { useAuth } from '../../../contexts/AuthContext'
import { usePagedList } from '../../../hooks/usePagedList'
import { API_ENDPOINTS } from '../../../api/endpoints'

interface MaterialLoadingRow extends Record<string, unknown> {
  materialLoadingId: number
  documentNo: string
  documentDate: string
  adviceNo?: string
  adviceDate?: string
  branchName?: string
  divisionName?: string
  accountName?: string
  totalAdviceQty?: number
  totalLodingQty?: number
  totalBreakageQty?: number
  usedQuantity?: number
}

export function MaterialLoadingsPage() {
  const formMode = useListFormMode()
  const { hasPermission, getFormId } = useAuth()
  const [partyFilter, setPartyFilter] = useState('0')

  const list = usePagedList<MaterialLoadingRow>({
    endpoint: API_ENDPOINTS.MATERIAL_LOADINGS,
    defaultSortColumn: 'DocumentNo',
    defaultSortDirection: 'DESC',
    loadErrorMessage: 'Failed to load material loadings.',
    withDateRange: true,
    extraParams: {
      partyAccountMasterId: partyFilter || '0',
    },
  })

  const handleDelete = (row: MaterialLoadingRow) =>
    list.deleteRow({
      id: row.materialLoadingId,
      title: 'Delete Material Loading',
      message: `Are you sure you want to delete Material Loading #${row.documentNo}?`,
      successFallback: 'Deleted successfully.',
      errorFallback: 'Unable to delete.',
      catchMessage: 'Unable to delete. Please try again.',
    })

  const columns: Column<MaterialLoadingRow>[] = [
    { key: 'documentNo', header: 'ML NO', sortable: true, sortKey: 'DocumentNo' },
    { key: 'documentDate', header: 'ML Date', sortable: true, sortKey: 'DocumentDate' },
    { key: 'adviceNo', header: 'Advice No', sortable: true, sortKey: 'AdviceNo' },
    { key: 'adviceDate', header: 'Advice Date', sortable: true, sortKey: 'AdviceDate' },
    { key: 'branchName', header: 'Branch Name', sortable: true, sortKey: 'BranchName' },
    { key: 'divisionName', header: 'Division Name', sortable: true, sortKey: 'DivisionName' },
    { key: 'accountName', header: 'Party Name', sortable: true, sortKey: 'AccountName' },
    {
      key: 'totalAdviceQty',
      header: 'Total Advice Qty',
      sortable: true,
      sortKey: 'TotalAdviceQty',
      className: 'text-right',
      render: (r) => formatQty(r.totalAdviceQty),
      exportValue: (r) => formatQty(r.totalAdviceQty),
      footer: (all) => list.totals?.totalAdviceQty !== undefined ? formatQty(list.totals.totalAdviceQty) : sumQty(all, 'totalAdviceQty'),
    },
    {
      key: 'totalLodingQty',
      header: 'Total Loading Qty',
      sortable: true,
      sortKey: 'TotalLodingQty',
      className: 'text-right',
      render: (r) => formatQty(r.totalLodingQty),
      exportValue: (r) => formatQty(r.totalLodingQty),
      footer: (all) => list.totals?.totalLodingQty !== undefined ? formatQty(list.totals.totalLodingQty) : sumQty(all, 'totalLodingQty'),
    },
    {
      key: 'totalBreakageQty',
      header: 'Total Breakage Qty',
      sortable: true,
      sortKey: 'TotalBreakageQty',
      className: 'text-right',
      render: (r) => formatQty(r.totalBreakageQty),
      exportValue: (r) => formatQty(r.totalBreakageQty),
      footer: (all) => list.totals?.totalBreakageQty !== undefined ? formatQty(list.totals.totalBreakageQty) : sumQty(all, 'totalBreakageQty'),
    },
  ]

  return (
    <>
    <div className={formMode.isFormOpen ? 'hidden' : 'space-y-4'}>
      {list.alert && <AlertBanner type={list.alert.type} message={list.alert.message} onClose={() => list.setAlert(null)} />}

      <DataTable
        controller="MaterialLoading"
        title="Material Loading"
        compactErp
        {...list.tableProps}
        columns={columns}
        exportFileName="material-loadings"
        onAdd={hasPermission('MaterialLoading', 'add') ? () => formMode.openAdd() : undefined}
        addLabel="Create New"
        filterBar={
          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-3">
            <DateRangeFilter
              fromDate={list.fromDate}
              toDate={list.toDate}
              onFromDateChange={(v) => { list.setFromDate(v); list.setPageNumber(1) }}
              onToDateChange={(v) => { list.setToDate(v); list.setPageNumber(1) }}
            />
            <LookupSelect
              label="Party"
              value={partyFilter}
              apiType="AccountMaster"
              formId={getFormId('MaterialLoading')}
              onChange={(v) => { setPartyFilter(v); list.setPageNumber(1) }}
            />
          </div>
        }
        onRowClick={(row) => formMode.openView(row.materialLoadingId)}
        actions={(row) => (
          <RowActions
            onEdit={hasPermission('MaterialLoading', 'edit') ? () => formMode.openEdit(row.materialLoadingId) : undefined}
            onDelete={hasPermission('MaterialLoading', 'delete') ? () => handleDelete(row) : undefined}
            deleteDisabled={Number(row.usedQuantity || 0) !== 0}
          />
        )}
      />
    </div>
    {formMode.isFormOpen && (
      <MaterialLoadingEditPage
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
