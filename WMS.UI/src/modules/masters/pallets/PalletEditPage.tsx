import { FormEvent, useEffect, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { useRouteId } from '../../../hooks/useRouteId'
import { useFieldErrors } from '../../../hooks/useFieldErrors'
import { EditPageHeader } from '../../../common/EditPageHeader'
import { AuditHistoryModal } from '../../../common/AuditHistoryModal'
import { useAuth } from '../../../contexts/AuthContext'
import { api } from '../../../api/client'
import { AlertBanner } from '../../../common/AlertBanner'
import { CollapsibleCard } from '../../../common/CollapsibleCard'
import { WmsInput } from '../../../common/WmsInput'
import { FormSkeleton } from '../../../common/WmsSkeleton'

interface PalletForm {
  palletMasterId: number
  palletCode: string
  palletName: string
  locationName?: string
  godownName?: string
  deActivated: boolean
}

const emptyForm: PalletForm = {
  palletMasterId: 0,
  palletCode: '',
  palletName: '',
  deActivated: false,
}

export function PalletEditPage() {
  const { numericId, isEdit } = useRouteId()
  const navigate = useNavigate()

  const [form, setForm] = useState<PalletForm>(emptyForm)
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)
  const [historyOpen, setHistoryOpen] = useState(false)
  const { getFormId } = useAuth()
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
      .get<PalletForm>(`/pallets/${numericId}`)
      .then((res) => {
        if (!active) return
        if (res.code === 200 && res.data) {
          if (res.isViewOnly) { setIsViewOnly(true); setAlert({ type: 'warning', message: res.message || 'This record is opened in view-only mode.' }) }
          setForm({
            ...emptyForm,
            ...res.data,
            palletCode: res.data.palletCode ?? '',
            palletName: res.data.palletName ?? '',
          })
        }
      })
      .catch(() => {
        if (active) setAlert({ type: 'error', message: 'Failed to load pallet.' })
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
    if (!String(form.palletCode ?? '').trim()) errs.palletCode = 'Required'
    if (!String(form.palletName ?? '').trim()) errs.palletName = 'Required'
    if (Object.keys(errs).length > 0) {
      setFieldErrors(errs)
      scrollToFirstError()
      return
    }
    setFieldErrors({})
    setSaving(true)
    try {
      const res = await api.post('/pallets', form)
      if (res.code === 200) {
        navigate('/masters/pallets', { replace: true })
      } else if (res.code === 302) {
        setAlert({ type: 'warning', message: 'Pallet already exists.' })
      } else {
        setAlert({ type: 'error', message: res.message || 'Failed to save pallet.' })
      }
    } catch {
      setAlert({ type: 'error', message: 'Unable to save pallet. Please try again.' })
    } finally {
      setSaving(false)
    }
  }

  return (
    <form onSubmit={handleSave} noValidate className="space-y-3">
      {alert && <AlertBanner type={alert.type} message={alert.message} onClose={() => setAlert(null)} />}

      {loading ? (
        <FormSkeleton fields={6} />
      ) : (
        <>
          <EditPageHeader
            controller="Pallet"
            fallbackTitle="Pallet Master"
            isEdit={isEdit}
            isViewOnly={isViewOnly}
            saving={saving}
            onCancel={() => navigate('/masters/pallets')}
            onHistoryClick={() => setHistoryOpen(true)}
          />
          <fieldset disabled={isViewOnly} className="space-y-3">
            <CollapsibleCard title="Details">
              <div className="grid grid-cols-1 gap-x-3 gap-y-2 sm:grid-cols-2 lg:grid-cols-3">
                <WmsInput
                  label="Pallet Code"
                  required
                  maxLength={10}
                  readOnly={isEdit}
                  value={form.palletCode}
                  error={fieldErrors.palletCode}
                  onChange={(e) => {
                    setForm({ ...form, palletCode: e.target.value })
                    clearFieldError('palletCode')
                  }}
                />

                <WmsInput
                  label="Pallet Name"
                  required
                  maxLength={50}
                  value={form.palletName}
                  error={fieldErrors.palletName}
                  onChange={(e) => {
                    setForm({ ...form, palletName: e.target.value })
                    clearFieldError('palletName')
                  }}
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
        formId={getFormId('Pallet')}
        recordId={numericId}
        title="Pallet"
        onClose={() => setHistoryOpen(false)}
      />
    </form>
  )
}
