import { useListFormMode } from '../../../hooks/useListFormMode'
import { UserRoleEditPage } from './UserRoleEditPage'
import { DataTable, Column } from '../../../common/DataTable'
import { AlertBanner } from '../../../common/AlertBanner'
import { RowActions } from '../../../common/RowActions'
import { StatusBadge } from '../../../common/StatusBadge'
import { useAuth } from '../../../contexts/AuthContext'
import { usePagedList } from '../../../hooks/usePagedList'
import { API_ENDPOINTS } from '../../../api/endpoints'

interface UserRoleRow extends Record<string, unknown> {
  userRoleId: number
  userRoleName: string
  deActivated?: boolean
}

export function UserRolesPage() {
  const formMode = useListFormMode()
  const { hasPermission } = useAuth()

  const list = usePagedList<UserRoleRow>({
    endpoint: API_ENDPOINTS.USER_ROLES,
    defaultSortColumn: 'UserRoleName',
    defaultSortDirection: 'ASC',
    loadErrorMessage: 'Failed to load user roles.',
  })

  const handleDelete = (row: UserRoleRow) =>
    list.deleteRow({
      id: row.userRoleId,
      title: 'Delete User Role',
      message: `Are you sure you want to delete role "${row.userRoleName}"?`,
      successFallback: 'Role deleted.',
      errorFallback: 'Unable to delete role.',
      catchMessage: 'Unable to delete role. Please try again.',
    })

  const columns: Column<UserRoleRow>[] = [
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
        controller="UserRole"
        title="User Role Master"
        compactErp
        {...list.tableProps}
        columns={columns}
        exportFileName="user-roles"
        onAdd={hasPermission('UserRole', 'add') ? () => formMode.openAdd() : undefined}
        addLabel="Create New"
        onRowClick={(row) => formMode.openView(row.userRoleId)}
        actions={(row) => (
          <RowActions
            onEdit={hasPermission('UserRole', 'edit') ? () => formMode.openEdit(row.userRoleId) : undefined}
            onDelete={hasPermission('UserRole', 'delete') ? () => handleDelete(row) : undefined}
          />
        )}
      />
    </div>
    {formMode.isFormOpen && (
      <UserRoleEditPage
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
