import { FormEvent, useCallback, useEffect, useState } from 'react'
import { useAuth } from '../../../contexts/AuthContext'
import { useNavigate } from 'react-router-dom'
import { useRouteId } from '../../../hooks/useRouteId'
import { InlineFormProps } from '../../../hooks/useListFormMode'
import { useFieldErrors } from '../../../hooks/useFieldErrors'
import { useControlSetting } from '../../../hooks/useControlSetting'
import { commonService } from '../../../api/commonService'
import { applyViewOnlyBanner } from '../../../common/viewOnly'
import { API_ENDPOINTS } from '../../../api/endpoints'
import { DropDownKeyValue } from '../../../api/types'
import { EditPageHeader } from '../../../common/EditPageHeader'
import { AuditHistoryModal } from '../../../common/AuditHistoryModal'
import { AlertBanner } from '../../../common/AlertBanner'
import { FormSkeleton } from '../../../common/WmsSkeleton'
import { CollapsibleCard } from '../../../common/CollapsibleCard'
import { DynamicFormFields } from '../../../common/DynamicFormFields'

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

export function UserEditPage({ onClose, onSaved }: InlineFormProps = {}) {
  const { getFormId } = useAuth()
  const { numericId, isEdit, isViewMode, exitViewMode } = useRouteId()
  const navigate = useNavigate()

  const [form, setForm] = useState<UserForm>(emptyForm)
  const [lookups, setLookups] = useState<UserLookups>(emptyLookups)
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)
  const [historyOpen, setHistoryOpen] = useState(false)
  const [serverViewOnly, setIsViewOnly] = useState(false)
  const isViewOnly = serverViewOnly || isViewMode
  const formMode = isViewOnly ? 'view' : isEdit ? 'edit' : 'add'
  const { getField } = useControlSetting('User', formMode)
  const sectionTitle = getField('userName').sectionName ?? 'Details'
  const [alert, setAlert] = useState<{ type: 'success' | 'error' | 'warning'; message: string } | null>(null)
  const { fieldErrors, setFieldErrors, clearFieldError, scrollToFirstError } = useFieldErrors()

  const loadLookups = useCallback(async (branchId = 0) => {
    const res = await commonService.getLookups<UserLookups>(API_ENDPOINTS.USERS, `branchGodownMasterId=${branchId}`)
    if (res.code === 200 && res.data) setLookups(res.data)
  }, [])

  useEffect(() => {
    let active = true
    setForm(emptyForm)
    setAlert(null)
    setIsViewOnly(false)
    setFieldErrors({})
    setLoading(true)
    commonService
      .getById<UserForm>(API_ENDPOINTS.USERS, numericId)
      .then((res) => {
        if (!active) return
        if (res.code === 200 && res.data) {
          applyViewOnlyBanner(res, setIsViewOnly, setAlert)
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
      const res = await commonService.save(API_ENDPOINTS.USERS, form)
      if (res.code === 200) {
        if (onSaved) onSaved()
        else navigate('/masters/users', { replace: true })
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
            onEditClick={!serverViewOnly ? exitViewMode : undefined}
            saving={saving}
            onCancel={() => (onClose ? onClose() : navigate('/masters/users'))}
            onHistoryClick={() => setHistoryOpen(true)}
          />
          <fieldset disabled={isViewOnly} className="space-y-3">
            <CollapsibleCard title={sectionTitle}>
              <div className="grid grid-cols-1 gap-x-3 gap-y-2 sm:grid-cols-2 lg:grid-cols-4">
                <DynamicFormFields
                  controller="User"
                  mode={formMode}
                  form={form as unknown as Record<string, unknown>}
                  formId={getFormId('User')}
                  errors={fieldErrors}
                  lookupLabels={{
                    userRoleId: form.userRoleName,
                    accountMasterId: form.employeeName,
                    companyMasterId: form.companyName,
                    branchGodownMasterId: form.branchGodownName,
                    godownMasterId: form.godownName,
                  }}
                  lookupCriteria={{
                    godownMasterId: `And BranchGodownMasterId =${form.branchGodownMasterId || 0}`,
                  }}
                  multiSelectOptions={{ divisionMasterId: lookups.divisionMasters }}
                  onMultiSelectToggle={(field, id) => {
                    if (field === 'divisionMasterId') toggleDivision(id)
                  }}
                  fieldClassNames={{ divisionMasterId: 'sm:col-span-2 lg:col-span-1' }}
                  defaultMaxLength={{ userName: 50, password: 50 }}
                  onChange={(field, value) => {
                    if (field === 'branchGodownMasterId') {
                      const branchId = Number(value)
                      setForm((prev) => ({
                        ...prev,
                        branchGodownMasterId: branchId,
                        godownMasterId: 0,
                        godownName: '',
                      }))
                      clearFieldError('branchGodownMasterId')
                      loadLookups(branchId)
                      return
                    }
                    setForm((prev) => ({ ...prev, [field]: value }))
                    clearFieldError(field)
                  }}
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
