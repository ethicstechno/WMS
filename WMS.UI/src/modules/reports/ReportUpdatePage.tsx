import { FormEvent, useEffect, useRef, useState } from 'react'
import { useNavigate, useParams } from 'react-router-dom'
import { EditPageHeader } from '../../common/EditPageHeader'
import { api } from '../../api/client'
import { API_ENDPOINTS } from '../../api/endpoints'
import { DropDownKeyValue } from '../../api/types'
import { AlertBanner } from '../../common/AlertBanner'
import { FormSkeleton } from '../../common/WmsSkeleton'
import { DataTable, Column } from '../../common/DataTable'
import { CollapsibleCard } from '../../common/CollapsibleCard'
import { ReportParameterFields } from './ReportParameterFields'
import {
  ReportParameterDef,
  buildReportCriteria,
  getDefaultReportParams,
} from './reportUtils'

interface ReportUpdateConfig {
  report: { reportName: string; reportSPName: string }
  parameters: ReportParameterDef[]
  lookups: Record<string, DropDownKeyValue[]>
  pagedLookups?: string[]
  view: { columns: string[]; rows: Array<Record<string, unknown>> }
}

export function ReportUpdatePage() {
  const { type = '', table = '', id = '' } = useParams()
  const navigate = useNavigate()
  const [config, setConfig] = useState<ReportUpdateConfig | null>(null)
  const [values, setValues] = useState<Record<string, string>>({})
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)
  const [alert, setAlert] = useState<{ type: 'success' | 'error'; message: string } | null>(null)

  useEffect(() => {
    let active = true
    setConfig(null)
    setValues({})
    setAlert(null)
    setLoading(true)
    api
      .get<ReportUpdateConfig>(API_ENDPOINTS.REPORTS_UPDATE(type, table, id))
      .then((res) => {
        if (!active) return
        if (res.code === 200 && res.data) {
          setConfig(res.data)
          setValues(getDefaultReportParams(res.data.parameters || []))
        } else {
          setAlert({ type: 'error', message: res.message || 'Unable to load report update form.' })
        }
      })
      .catch(() => {
        if (active) setAlert({ type: 'error', message: 'Unable to load report update form.' })
      })
      .finally(() => {
        if (active) setLoading(false)
      })
    return () => {
      active = false
    }
  }, [type, table, id])

  const mountedRef = useRef(true)
  useEffect(() => {
    mountedRef.current = true
    return () => {
      mountedRef.current = false
    }
  }, [])

  const handleSave = async (e: FormEvent) => {
    e.preventDefault()
    if (!config?.report?.reportSPName) return
    setSaving(true)
    try {
      const criteria = buildReportCriteria(config.parameters || [], values, config.lookups, config.pagedLookups)
      const res = await api.post(API_ENDPOINTS.REPORTS_EDIT, {
        spName: config.report.reportSPName,
        tableName: table,
        id,
        criteria,
      })
      if (!mountedRef.current) return
      if (res.code === 200) {
        navigate(-1)
      } else {
        setAlert({ type: 'error', message: res.message || 'Failed to update.' })
      }
    } catch {
      if (mountedRef.current) setAlert({ type: 'error', message: 'Unable to update report record. Please try again.' })
    } finally {
      if (mountedRef.current) setSaving(false)
    }
  }

  const previewCols: Column<Record<string, unknown>>[] = (config?.view?.columns || []).map((col) => ({
    key: col,
    header: col,
  }))

  return (
    <form onSubmit={handleSave} noValidate className="space-y-3">
      {alert && <AlertBanner type={alert.type} message={alert.message} onClose={() => setAlert(null)} />}

      <EditPageHeader
        controller="Report"
        fallbackTitle={config?.report?.reportName || `Update ${type}`}
        isEdit
        documentNo={id}
        saving={saving}
        disabled={loading}
        submitLabel="Update"
        savingLabel="Updating..."
        onCancel={() => navigate(-1)}
      />

      {loading ? (
        <FormSkeleton fields={4} showTable tableColumns={5} tableRows={6} />
      ) : (
        <>
          <CollapsibleCard
            title={config?.report?.reportName || `Update ${type}`}
            collapsedSummary={`Record: ${table} #${id}`}
            headerCenter={
              <span className="text-xs text-slate-500 dark:text-slate-400">
                <span className="mr-2 text-slate-300 dark:text-slate-600">|</span>
                Record: <span className="font-semibold text-slate-800 dark:text-slate-100">{table} #{id}</span>
              </span>
            }
          >
            <div className="grid grid-cols-1 gap-x-3 gap-y-2 sm:grid-cols-2 lg:grid-cols-3">
              <ReportParameterFields
                parameters={config?.parameters || []}
                lookups={config?.lookups}
                pagedLookups={config?.pagedLookups}
                reportType={type}
                isUpdate
                values={values}
                onChange={(key, value) => setValues((prev) => ({ ...prev, [key]: value }))}
              />
            </div>
          </CollapsibleCard>

          {previewCols.length > 0 && (
            <DataTable
              title="Record Details"
              compactErp
              rows={config?.view?.rows || []}
              columns={previewCols}
              loading={false}
            />
          )}
        </>
      )}
    </form>
  )
}
