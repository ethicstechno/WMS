import { useListFormMode } from '../../../hooks/useListFormMode'
import { UserEditPage } from './UserEditPage'
import { DataTable, Column } from '../../../common/DataTable'
import { AlertBanner } from '../../../common/AlertBanner'
import { RowActions } from '../../../common/RowActions'
import { StatusBadge } from '../../../common/StatusBadge'
import { useAuth } from '../../../contexts/AuthContext'
import { usePagedList } from '../../../hooks/usePagedList'
import { API_ENDPOINTS } from '../../../api/endpoints'

interface UserRow extends Record<string, unknown> {
  userMasterId: number
  userName: string
  employeeName?: string
  userRoleName?: string
  companyName?: string
  branchGodownName?: string
  godownName?: string
  deActivated?: boolean
}

export function UsersPage() {
  const formMode = useListFormMode()
  const { hasPermission } = useAuth()

  const list = usePagedList<UserRow>({
    endpoint: API_ENDPOINTS.USERS,
    defaultSortColumn: 'UserName',
    defaultSortDirection: 'ASC',
    loadErrorMessage: 'Failed to load users.',
  })

  const handleDelete = (row: UserRow) =>
    list.deleteRow({
      id: row.userMasterId,
      title: 'Delete User',
      message: `Are you sure you want to delete user "${row.userName}"?`,
      successFallback: 'User deleted.',
      errorFallback: 'Unable to delete user.',
      catchMessage: 'Unable to delete user. Please try again.',
    })

  const columns: Column<UserRow>[] = [
    { key: 'userName', header: 'User Name', sortable: true, sortKey: 'UserName' },
    { key: 'userRoleName', header: 'User Role', sortable: true, sortKey: 'UserRoleName' },
    {
      key: 'deActivated',
      header: 'Active',
      sortable: true,
      sortKey: 'DeActivated',
      render: (r) => <StatusBadge active={!r.deActivated} />,
      exportValue: (r) => (r.deActivated ? 'No' : 'Yes'),
    },
  ]

  return (
    <>
    <div className={formMode.isFormOpen ? 'hidden' : 'space-y-4'}>
      {list.alert && <AlertBanner type={list.alert.type} message={list.alert.message} onClose={() => list.setAlert(null)} />}

      <DataTable
        controller="User"
        title="User Master"
        compactErp
        {...list.tableProps}
        columns={columns}
        exportFileName="users"
        onAdd={hasPermission('User', 'add') ? () => formMode.openAdd() : undefined}
        addLabel="Create New"
        onRowClick={(row) => formMode.openView(row.userMasterId)}
        actions={(row) => (
          <RowActions
            onEdit={hasPermission('User', 'edit') ? () => formMode.openEdit(row.userMasterId) : undefined}
            onDelete={hasPermission('User', 'delete') ? () => handleDelete(row) : undefined}
          />
        )}
      />
    </div>
    {formMode.isFormOpen && (
      <UserEditPage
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
