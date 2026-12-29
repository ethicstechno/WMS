import { FormEvent, useCallback, useEffect, useState } from 'react'
import { useAuth } from '../../../contexts/AuthContext'
import { useNavigate } from 'react-router-dom'
import { useRouteId } from '../../../hooks/useRouteId'
import { useFieldErrors } from '../../../hooks/useFieldErrors'
import { EditPageHeader } from '../../../common/EditPageHeader'
import { AuditHistoryModal } from '../../../common/AuditHistoryModal'
import { MultiSelectDropdown } from '../../../common/MultiSelectDropdown'
import { api } from '../../../api/client'
import { DropDownKeyValue } from '../../../api/types'
import { AlertBanner } from '../../../common/AlertBanner'
import { FormSkeleton } from '../../../common/WmsSkeleton'
import { LookupSelect } from '../../../common/LookupSelect'
import { CollapsibleCard } from '../../../common/CollapsibleCard'
import { WmsInput } from '../../../common/WmsInput'

interface UserForm {
  userMasterId: number
  userName: string
  password: string
  accountMasterId: number
  employeeName?: string
  userRoleId: number
  userRoleName?: string
  companyMasterId: number
  companyName?: string
  branchGodownMasterId: number
  branchGodownName?: string
  godownMasterId: number
  godownName?: string
  divisionMasterId: number[]
  profilePic?: string
  deActivated: boolean
}

interface UserLookups {
  divisionMasters: DropDownKeyValue[]
}

const emptyForm: UserForm = {
  userMasterId: 0,
  userName: '',
  password: '',
  accountMasterId: 0,
  userRoleId: 0,
  companyMasterId: 0,
  branchGodownMasterId: 0,
  godownMasterId: 0,
  divisionMasterId: [],
  deActivated: false,
}

const emptyLookups: UserLookups = {
  divisionMasters: [],
}

export function UserEditPage() {
  const { getFormId } = useAuth()
  const { numericId, isEdit } = useRouteId()
  const navigate = useNavigate()

  const [form, setForm] = useState<UserForm>(emptyForm)
  const [lookups, setLookups] = useState<UserLookups>(emptyLookups)
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)
  const [historyOpen, setHistoryOpen] = useState(false)
  const [isViewOnly, setIsViewOnly] = useState(false)
  const [alert, setAlert] = useState<{ type: 'success' | 'error' | 'warning'; message: string } | null>(null)
  const { fieldErrors, setFieldErrors, clearFieldError, scrollToFirstError } = useFieldErrors()

  const loadLookups = useCallback(async (branchId = 0) => {
    const res = await api.get<UserLookups>(`/users/lookups?branchGodownMasterId=${branchId}`)
    if (res.code === 200 && res.data) setLookups(res.data)
  }, [])

  useEffect(() => {
    let active = true
    setForm(emptyForm)
    setAlert(null)
    setIsViewOnly(false)
    setFieldErrors({})
    setLoading(true)
    api
      .get<UserForm>(`/users/${numericId}`)
      .then((res) => {
        if (!active) return
        if (res.code === 200 && res.data) {
          if (res.isViewOnly) { setIsViewOnly(true); setAlert({ type: 'warning', message: res.message || 'This record is opened in view-only mode.' }) }
          setForm({
            ...emptyForm,
            ...res.data,
            userName: res.data.userName ?? '',
            password: res.data.password ?? '',
            divisionMasterId: Array.isArray(res.data.divisionMasterId) ? res.data.divisionMasterId : [],
          })
          return loadLookups(res.data.branchGodownMasterId || 0)
        }
        return loadLookups(0)
      })
      .catch(() => {
        if (active) setAlert({ type: 'error', message: 'Failed to load user.' })
      })
      .finally(() => {
        if (active) setLoading(false)
      })
    return () => {
      active = false
    }
  }, [numericId, loadLookups])

  const toggleDivision = (divId: number) => {
    setForm((prev) => {
      const exists = prev.divisionMasterId.includes(divId)
      return {
        ...prev,
        divisionMasterId: exists
          ? prev.divisionMasterId.filter((x) => x !== divId)
          : [...prev.divisionMasterId, divId],
      }
    })
  }

  const handleSave = async (e: FormEvent) => {
    e.preventDefault()
    if (isViewOnly) return
    const errs: Record<string, string> = {}
    if (!String(form.userName ?? '').trim()) errs.userName = 'Required'
    if (!String(form.password ?? '').trim()) errs.password = 'Required'
    if (!form.userRoleId || form.userRoleId <= 0) errs.userRoleId = 'Required'
    if (!form.accountMasterId || form.accountMasterId <= 0) errs.accountMasterId = 'Required'
    if (!form.companyMasterId || form.companyMasterId <= 0) errs.companyMasterId = 'Required'
    if (!form.branchGodownMasterId || form.branchGodownMasterId <= 0) errs.branchGodownMasterId = 'Required'
    if (Object.keys(errs).length > 0) {
      setFieldErrors(errs)
      scrollToFirstError()
      return
    }
    setFieldErrors({})
    setSaving(true)
    try {
      const res = await api.post('/users', form)
      if (res.code === 200) {
        navigate('/masters/users', { replace: true })
      } else if (res.code === 302) {
        setAlert({ type: 'warning', message: 'User already exists.' })
      } else {
        setAlert({ type: 'error', message: res.message || 'Failed to save user.' })
      }
    } catch {
      setAlert({ type: 'error', message: 'Unable to save user. Please try again.' })
    } finally {
      setSaving(false)
    }
  }

  return (
    <form onSubmit={handleSave} noValidate className="space-y-3">
      {alert && <AlertBanner type={alert.type} message={alert.message} onClose={() => setAlert(null)} />}

      {loading ? (
        <FormSkeleton fields={8} />
      ) : (
        <>
          <EditPageHeader
            controller="User"
            fallbackTitle="User Master"
            isEdit={isEdit}
            isViewOnly={isViewOnly}
            saving={saving}
            onCancel={() => navigate('/masters/users')}
            onHistoryClick={() => setHistoryOpen(true)}
          />
          <fieldset disabled={isViewOnly} className="space-y-3">
          <CollapsibleCard title="Details">
            <div className="grid grid-cols-1 gap-x-3 gap-y-2 sm:grid-cols-2 lg:grid-cols-4">
              <WmsInput
                label="User Name"
                required
                maxLength={50}
                value={form.userName}
                error={fieldErrors.userName}
                onChange={(e) => {
                  setForm({ ...form, userName: e.target.value })
                  clearFieldError('userName')
                }}
              />

              <WmsInput
                type="password"
                label="Password"
                required
                maxLength={50}
                value={form.password || ''}
                error={fieldErrors.password}
                onChange={(e) => {
                  setForm({ ...form, password: e.target.value })
                  clearFieldError('password')
                }}
              />

              <LookupSelect
                label="User Role"
                value={form.userRoleId}
                initialLabel={form.userRoleName}
                apiType="UserRole"
                formId={getFormId('User')}
                onChange={(val) => {
                  setForm({ ...form, userRoleId: Number(val) })
                  clearFieldError('userRoleId')
                }}
                error={fieldErrors.userRoleId}
                required
              />

              <LookupSelect
                label="Employee Name"
                value={form.accountMasterId}
                initialLabel={form.employeeName}
                apiType="AccountMaster"
                formId={getFormId('User')}
                onChange={(val) => {
                  setForm({ ...form, accountMasterId: Number(val) })
                  clearFieldError('accountMasterId')
                }}
                error={fieldErrors.accountMasterId}
                required
              />

              <LookupSelect
                label="Company Name"
                value={form.companyMasterId}
                initialLabel={form.companyName}
                apiType="CompanyMaster"
                formId={getFormId('User')}
                onChange={(val) => {
                  setForm({ ...form, companyMasterId: Number(val) })
                  clearFieldError('companyMasterId')
                }}
                error={fieldErrors.companyMasterId}
                required
              />

              <LookupSelect
                label="Branch Name"
                value={form.branchGodownMasterId}
                initialLabel={form.branchGodownName}
                apiType="BranchGodownMaster"
                formId={getFormId('User')}
                onChange={(val) => {
                  const branchId = Number(val)
                  setForm({ ...form, branchGodownMasterId: branchId, godownMasterId: 0, godownName: '' })
                  clearFieldError('branchGodownMasterId')
                  loadLookups(branchId)
                }}
                error={fieldErrors.branchGodownMasterId}
                required
              />

              <LookupSelect
                label="Godown Name"
                value={form.godownMasterId}
                initialLabel={form.godownName}
                apiType="GodownMaster"
                searchCriteria={`And BranchGodownMasterId =${form.branchGodownMasterId || 0}`}
                formId={getFormId('User')}
                onChange={(val) => setForm({ ...form, godownMasterId: Number(val) })}
              />

              <WmsInput
                type="checkbox"
                label="DeActivated"
                checked={Boolean(form.deActivated)}
                onChange={(e) => setForm({ ...form, deActivated: (e.target as HTMLInputElement).checked })}
              />

              <MultiSelectDropdown
                label="Division Name"
                options={lookups.divisionMasters}
                selectedIds={form.divisionMasterId}
                onToggle={toggleDivision}
                searchPlaceholder="Search division..."
                className="sm:col-span-2 lg:col-span-1"
              />
            </div>
          </CollapsibleCard>

          </fieldset>
        </>
      )}
      <AuditHistoryModal
        open={historyOpen}
        formId={getFormId('User')}
        recordId={numericId}
        title="User"
        onClose={() => setHistoryOpen(false)}
      />
    </form>
  )
}
