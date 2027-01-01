import { FormEvent, useEffect, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { useRouteId } from '../../../hooks/useRouteId'
import { InlineFormProps } from '../../../hooks/useListFormMode'
import { useFieldErrors } from '../../../hooks/useFieldErrors'
import { useControlSetting } from '../../../hooks/useControlSetting'
import { EditPageHeader } from '../../../common/EditPageHeader'
import { AuditHistoryModal } from '../../../common/AuditHistoryModal'
import { useAuth } from '../../../contexts/AuthContext'
import { commonService } from '../../../api/commonService'
import { applyViewOnlyBanner } from '../../../common/viewOnly'
import { API_ENDPOINTS } from '../../../api/endpoints'
import { AlertBanner } from '../../../common/AlertBanner'
import { CollapsibleCard } from '../../../common/CollapsibleCard'
import { DynamicFormFields } from '../../../common/DynamicFormFields'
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

export function PalletEditPage({ onClose, onSaved }: InlineFormProps = {}) {
  const { numericId, isEdit, isViewMode, exitViewMode } = useRouteId()
  const navigate = useNavigate()

  const [form, setForm] = useState<PalletForm>(emptyForm)
  const [codeReadOnly, setCodeReadOnly] = useState(false)
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)
  const [historyOpen, setHistoryOpen] = useState(false)
  const { getFormId } = useAuth()
  const [serverViewOnly, setIsViewOnly] = useState(false)
  const isViewOnly = serverViewOnly || isViewMode
  const formMode = isViewOnly ? 'view' : isEdit ? 'edit' : 'add'
  const { getField } = useControlSetting('Pallet', formMode)
  const sectionTitle = getField('palletCode').sectionName ?? 'Details'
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
      .getById<PalletForm>(API_ENDPOINTS.PALLETS, numericId)
      .then((res) => {
        if (!active) return
        if (res.code === 200 && res.data) {
          applyViewOnlyBanner(res, setIsViewOnly, setAlert)
          const loadedCode = res.data.palletCode ?? ''
          setCodeReadOnly(loadedCode.trim() !== '')
          setForm({
            ...emptyForm,
            ...res.data,
            palletCode: loadedCode,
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
      const res = await commonService.save(API_ENDPOINTS.PALLETS, form)
      if (res.code === 200) {
        if (onSaved) onSaved()
        else navigate('/masters/pallets', { replace: true })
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
            onEditClick={!serverViewOnly ? exitViewMode : undefined}
            saving={saving}
            onCancel={() => (onClose ? onClose() : navigate('/masters/pallets'))}
            onHistoryClick={() => setHistoryOpen(true)}
          />
          <fieldset disabled={isViewOnly} className="space-y-3">
            <CollapsibleCard title={sectionTitle}>
              <div className="grid grid-cols-1 gap-x-3 gap-y-2 sm:grid-cols-2 lg:grid-cols-3">
                <DynamicFormFields
                  controller="Pallet"
                  mode={formMode}
                  form={form as unknown as Record<string, unknown>}
                  formId={getFormId('Pallet')}
                  errors={fieldErrors}
                  readOnlyFields={isEdit || codeReadOnly ? { palletCode: true } : undefined}
                  defaultMaxLength={{ palletCode: 10, palletName: 50 }}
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
        formId={getFormId('Pallet')}
        recordId={numericId}
        title="Pallet"
        onClose={() => setHistoryOpen(false)}
      />
    </form>
  )
}
