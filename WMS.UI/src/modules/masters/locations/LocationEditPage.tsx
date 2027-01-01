import { FormEvent, useEffect, useState } from 'react'
import { useAuth } from '../../../contexts/AuthContext'
import { useNavigate } from 'react-router-dom'
import { useRouteId } from '../../../hooks/useRouteId'
import { InlineFormProps } from '../../../hooks/useListFormMode'
import { useFieldErrors } from '../../../hooks/useFieldErrors'
import { useControlSetting } from '../../../hooks/useControlSetting'
import { EditPageHeader } from '../../../common/EditPageHeader'
import { AuditHistoryModal } from '../../../common/AuditHistoryModal'
import { commonService } from '../../../api/commonService'
import { applyViewOnlyBanner } from '../../../common/viewOnly'
import { API_ENDPOINTS } from '../../../api/endpoints'
import { AlertBanner } from '../../../common/AlertBanner'
import { CollapsibleCard } from '../../../common/CollapsibleCard'
import { DynamicFormFields } from '../../../common/DynamicFormFields'
import { FormSkeleton } from '../../../common/WmsSkeleton'

interface LocationForm {
  locationMasterId: number
  locationCode: string
  locationName: string
  godownMasterId: number
  godownName?: string
  deActivated: boolean
  allowDelete?: boolean
}

const emptyForm: LocationForm = {
  locationMasterId: 0,
  locationCode: '',
  locationName: '',
  godownMasterId: 0,
  godownName: '',
  deActivated: false,
}

export function LocationEditPage({ onClose, onSaved }: InlineFormProps = {}) {
  const { getFormId } = useAuth()
  const { numericId, isEdit, isViewMode, exitViewMode } = useRouteId()
  const navigate = useNavigate()

  const [form, setForm] = useState<LocationForm>(emptyForm)
  const [codeReadOnly, setCodeReadOnly] = useState(false)
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)
  const [historyOpen, setHistoryOpen] = useState(false)
  const [serverViewOnly, setIsViewOnly] = useState(false)
  const isViewOnly = serverViewOnly || isViewMode
  const formMode = isViewOnly ? 'view' : isEdit ? 'edit' : 'add'
  const { getField } = useControlSetting('Location', formMode)
  const sectionTitle = getField('locationCode').sectionName ?? 'Details'
  const [alert, setAlert] = useState<{ type: 'success' | 'error' | 'warning'; message: string } | null>(null)
  const { fieldErrors, setFieldErrors, clearFieldError, scrollToFirstError } = useFieldErrors()

  useEffect(() => {
    let active = true
    setForm(emptyForm)
    setAlert(null)
    setIsViewOnly(false)
    setFieldErrors({})
    setLoading(true)
    commonService
      .getById<LocationForm>(API_ENDPOINTS.LOCATIONS, numericId)
      .then((locRes) => {
        if (!active) return
        if (locRes.code === 200 && locRes.data) {
          applyViewOnlyBanner(locRes, setIsViewOnly, setAlert)
          const loadedCode = locRes.data.locationCode ?? ''
          setCodeReadOnly(loadedCode.trim() !== '')
          setForm({
            ...emptyForm,
            ...locRes.data,
            locationCode: loadedCode,
            locationName: locRes.data.locationName ?? '',
            godownName: locRes.data.godownName ?? '',
          })
        }
      })
      .catch(() => {
        if (active) setAlert({ type: 'error', message: 'Failed to load location.' })
      })
      .finally(() => {
        if (active) setLoading(false)
      })
    return () => {
      active = false
    }
  }, [numericId])

  const handleSave = async (e: FormEvent) => {
    e.preventDefault()
    if (isViewOnly) return
    const errs: Record<string, string> = {}
    if (!String(form.locationCode ?? '').trim()) errs.locationCode = 'Required'
    if (!String(form.locationName ?? '').trim()) errs.locationName = 'Required'
    if (!form.godownMasterId || form.godownMasterId <= 0) errs.godownMasterId = 'Required'
    if (Object.keys(errs).length > 0) {
      setFieldErrors(errs)
      scrollToFirstError()
      return
    }
    setFieldErrors({})
    setSaving(true)
    try {
      const res = await commonService.save(API_ENDPOINTS.LOCATIONS, form)
      if (res.code === 200) {
        if (onSaved) onSaved()
        else navigate('/masters/locations', { replace: true })
      } else if (res.code === 302) {
        setAlert({ type: 'warning', message: 'Location already exists.' })
      } else {
        setAlert({ type: 'error', message: res.message || 'Failed to save location.' })
      }
    } catch {
      setAlert({ type: 'error', message: 'Unable to save location. Please try again.' })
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
            controller="Location"
            fallbackTitle="Location Master"
            isEdit={isEdit}
            isViewOnly={isViewOnly}
            onEditClick={!serverViewOnly ? exitViewMode : undefined}
            saving={saving}
            onCancel={() => (onClose ? onClose() : navigate('/masters/locations'))}
            onHistoryClick={() => setHistoryOpen(true)}
          />
          <fieldset disabled={isViewOnly} className="space-y-3">
            <CollapsibleCard title={sectionTitle}>
              <div className="grid grid-cols-1 gap-x-3 gap-y-2 sm:grid-cols-2 lg:grid-cols-4">
                <DynamicFormFields
                  controller="Location"
                  mode={formMode}
                  form={form as unknown as Record<string, unknown>}
                  formId={getFormId('Location')}
                  errors={fieldErrors}
                  lookupLabels={{ godownMasterId: form.godownName || '' }}
                  readOnlyFields={isEdit || codeReadOnly ? { locationCode: true } : undefined}
                  disabledFields={{ godownMasterId: Boolean(form.allowDelete) }}
                  defaultMaxLength={{ locationCode: 10, locationName: 50 }}
                  onChange={(field, value) => {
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
        formId={getFormId('Location')}
        recordId={numericId}
        title="Location"
        onClose={() => setHistoryOpen(false)}
      />
    </form>
  )
}
