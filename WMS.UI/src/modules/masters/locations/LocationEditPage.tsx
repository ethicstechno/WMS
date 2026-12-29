import { FormEvent, useEffect, useState } from 'react'
import { useAuth } from '../../../contexts/AuthContext'
import { useNavigate } from 'react-router-dom'
import { useRouteId } from '../../../hooks/useRouteId'
import { useFieldErrors } from '../../../hooks/useFieldErrors'
import { EditPageHeader } from '../../../common/EditPageHeader'
import { AuditHistoryModal } from '../../../common/AuditHistoryModal'
import { api } from '../../../api/client'
import { AlertBanner } from '../../../common/AlertBanner'
import { LookupSelect } from '../../../common/LookupSelect'
import { CollapsibleCard } from '../../../common/CollapsibleCard'
import { WmsInput } from '../../../common/WmsInput'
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

export function LocationEditPage() {
  const { getFormId } = useAuth()
  const { numericId, isEdit } = useRouteId()
  const navigate = useNavigate()

  const [form, setForm] = useState<LocationForm>(emptyForm)
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)
  const [historyOpen, setHistoryOpen] = useState(false)
  const [isViewOnly, setIsViewOnly] = useState(false)
  const [alert, setAlert] = useState<{ type: 'success' | 'error' | 'warning'; message: string } | null>(null)
  const { fieldErrors, setFieldErrors, clearFieldError, scrollToFirstError } = useFieldErrors()

  useEffect(() => {
    let active = true
    setForm(emptyForm)
    setAlert(null)
    setIsViewOnly(false)
    setFieldErrors({})
    setLoading(true)
    api
      .get<LocationForm>(`/locations/${numericId}`)
      .then((locRes) => {
        if (!active) return
        if (locRes.code === 200 && locRes.data) {
          if (locRes.isViewOnly) { setIsViewOnly(true); setAlert({ type: 'warning', message: locRes.message || 'This record is opened in view-only mode.' }) }
          setForm({
            ...emptyForm,
            ...locRes.data,
            locationCode: locRes.data.locationCode ?? '',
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
      const res = await api.post('/locations', form)
      if (res.code === 200) {
        navigate('/masters/locations', { replace: true })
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
            saving={saving}
            onCancel={() => navigate('/masters/locations')}
            onHistoryClick={() => setHistoryOpen(true)}
          />
          <fieldset disabled={isViewOnly} className="space-y-3">
          <CollapsibleCard title="Details">
            <div className="grid grid-cols-1 gap-x-3 gap-y-2 sm:grid-cols-2 lg:grid-cols-4">
              <WmsInput
                label="Location Code"
                required
                maxLength={10}
                readOnly={isEdit}
                value={form.locationCode}
                error={fieldErrors.locationCode}
                onChange={(e) => {
                  setForm({ ...form, locationCode: e.target.value })
                  clearFieldError('locationCode')
                }}
              />

              <WmsInput
                label="Location Name"
                required
                maxLength={50}
                value={form.locationName}
                error={fieldErrors.locationName}
                onChange={(e) => {
                  setForm({ ...form, locationName: e.target.value })
                  clearFieldError('locationName')
                }}
              />

              <LookupSelect
                label="Godown"
                value={form.godownMasterId}
                initialLabel={form.godownName || ''}
                apiType="GodownMaster"
                formId={getFormId('Location')}
                disabled={Boolean(form.allowDelete)}
                onChange={(val) => {
                  setForm({ ...form, godownMasterId: Number(val) })
                  clearFieldError('godownMasterId')
                }}
                error={fieldErrors.godownMasterId}
                required
              />

              <WmsInput
                type="checkbox"
                label="DeActivated"
                checked={Boolean(form.deActivated)}
                onChange={(e) => setForm({ ...form, deActivated: (e.target as HTMLInputElement).checked })}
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
