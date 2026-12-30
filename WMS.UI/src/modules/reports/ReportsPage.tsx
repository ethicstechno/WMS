import { useEffect, useMemo, useRef, useState } from 'react'
import { useNavigate, useParams } from 'react-router-dom'
import { faFilePdf } from '@fortawesome/free-solid-svg-icons'
import { api } from '../../api/client'
import { API_ENDPOINTS } from '../../api/endpoints'
import { DropDownKeyValue } from '../../api/types'
import { DataTable, Column } from '../../common/DataTable'
import { AlertBanner } from '../../common/AlertBanner'
import { WmsButton } from '../../common/WmsButton'
import { RowActions } from '../../common/RowActions'
import { ReportParameterFields } from './ReportParameterFields'
import {
  ReportParameterDef,
  buildReportCriteria,
  getDefaultReportParams,
} from './reportUtils'

interface ReportConfig {
  report: {
    reportId: number
    reportName: string
    reportSPName: string
  }
  parameters: ReportParameterDef[]
  lookups: Record<string, DropDownKeyValue[]>
  pagedLookups?: string[]
}

export function ReportsPage() {
  const { type } = useParams<{ type: string }>()
  const navigate = useNavigate()
  const reportType = decodeURIComponent(type || '')

  const [config, setConfig] = useState<ReportConfig | null>(null)
  const [params, setParams] = useState<Record<string, string>>({})
  const [columns, setColumns] = useState<string[]>([])
  const [rows, setRows] = useState<Array<Record<string, unknown>>>([])
  const [loading, setLoading] = useState(false)
  const [printing, setPrinting] = useState(false)
  const [error, setError] = useState('')
  const [info, setInfo] = useState('')
  const dataReqRef = useRef(0)
  const pdfReqRef = useRef(0)

  useEffect(() => {
    if (!reportType) return
    let active = true
    dataReqRef.current++
    pdfReqRef.current++
    setConfig(null)
    setColumns([])
    setRows([])
    setError('')
    setInfo('')
    setLoading(false)
    setPrinting(false)

    api
      .get<ReportConfig>(`${API_ENDPOINTS.REPORTS}/${encodeURIComponent(reportType)}`)
      .then((res) => {
        if (!active) return
        if (res.code === 200 && res.data) {
          setConfig(res.data)
          setParams(getDefaultReportParams(res.data.parameters || []))
        } else {
          setError(res.message || `Report "${reportType}" not found.`)
        }
      })
      .catch(() => {
        if (active) setError(`Failed to load report "${reportType}".`)
      })
    return () => {
      active = false
    }
  }, [reportType])

  const runReport = async () => {
    if (!config?.report?.reportSPName) return
    const reqId = ++dataReqRef.current
    setLoading(true)
    setError('')
    try {
      const criteria = buildReportCriteria(config.parameters || [], params, config.lookups, config.pagedLookups)
      const qs = new URLSearchParams({
        spName: config.report.reportSPName,
        criteria,
        reportName: config.report.reportName,
      }).toString()

      const res = await api.get<{ columns: string[]; rows: Array<Record<string, unknown>> }>(`${API_ENDPOINTS.REPORTS_DATA}?${qs}`)
      if (reqId !== dataReqRef.current) return
      if (res.code === 200 && res.data) {
        setColumns(res.data.columns || [])
        setRows(res.data.rows || [])
      } else {
        setError(res.message || 'Failed to load report data.')
      }
    } catch {
      if (reqId === dataReqRef.current) setError('Unable to load report data. Please try again.')
    } finally {
      if (reqId === dataReqRef.current) setLoading(false)
    }
  }

  const handleCrystalPdf = async () => {
    if (!config?.report?.reportName) return
    const reqId = ++pdfReqRef.current
    setPrinting(true)
    setError('')
    setInfo('')
    try {
      const criteria = buildReportCriteria(config.parameters || [], params, config.lookups, config.pagedLookups)
      const crystalReportName = `${config.report.reportId}_${config.report.reportName.replace(/\s+/g, '')}`
      const res = await api.post<string>(API_ENDPOINTS.REPORTS_CRYSTAL, {
        reportName: crystalReportName,
        criteria,
        exportType: 'PDF',
        parameters: params,
      })
      if (reqId !== pdfReqRef.current) return
      if (res.code === 200 && res.data) {
        if (typeof res.data === 'string' && (res.data.startsWith('http') || res.data.startsWith('data:') || res.data.startsWith('/'))) {
          window.open(res.data, '_blank', 'noopener,noreferrer')
        } else {
          setInfo(res.message || 'Crystal report generated.')
        }
      } else {
        setError(res.message || 'Crystal Report service returned no file.')
      }
    } catch {
      if (reqId === pdfReqRef.current) setError('Unable to reach Crystal Report service.')
    } finally {
      if (reqId === pdfReqRef.current) setPrinting(false)
    }
  }

  const hasEditAction = useMemo(
    () =>
      columns.some((c) => c.toLowerCase() === 'uniquekey') &&
      columns.some((c) => c.toLowerCase() === 'tablename'),
    [columns]
  )

  const visibleColumns = useMemo(
    () => columns.filter((c) => c.toLowerCase() !== 'uniquekey' && c.toLowerCase() !== 'tablename'),
    [columns]
  )

  const getRowField = (row: Record<string, unknown>, fieldLower: string) => {
    const k = Object.keys(row).find((key) => key.toLowerCase() === fieldLower)
    return k ? String(row[k] ?? '') : ''
  }

  const getRowValue = (row: Record<string, unknown>, col: string): unknown => {
    if (col in row) return row[col]
    const lower = col.toLowerCase()
    const k = Object.keys(row).find((key) => key.toLowerCase() === lower)
    return k ? row[k] : undefined
  }

  const numericTotals = useMemo(() => {
    const totals: Record<string, number> = {}
    if (rows.length === 0) return totals
    for (const col of visibleColumns) {
      if (!/qty|quantity|amount|total|weight|balance|stock|rate|price/i.test(col)) continue
      if (/id|no|code|date|year|phone|pin|batch|lot/i.test(col)) continue
      totals[col] = rows.reduce((sum, r) => sum + (Number(getRowValue(r, col)) || 0), 0)
    }
    return totals
  }, [visibleColumns, rows])

  const tableCols: Column<Record<string, unknown>>[] = visibleColumns.map((col, idx) => ({
    key: col,
    header: col,
    className: col in numericTotals ? 'text-right' : undefined,
    render: (r) => {
      const val = getRowValue(r, col)
      return val === null || val === undefined ? '' : String(val)
    },
    exportValue: (r) => {
      const val = getRowValue(r, col)
      return val === null || val === undefined ? '' : String(val)
    },
    footer: col in numericTotals ? () => numericTotals[col].toFixed(3) : idx === 0 ? () => 'Total' : undefined,
  }))

  return (
    <div className="space-y-4">
      {error && <AlertBanner type="error" message={error} onClose={() => setError('')} />}
      {info && <AlertBanner type="success" message={info} onClose={() => setInfo('')} />}

      <DataTable
        title={config?.report?.reportName || reportType || 'Reports'}
        compactErp
        rows={rows}
        columns={tableCols}
        loading={loading}
        exportFileName={(config?.report?.reportName || reportType || 'report').replace(/\s+/g, '-').toLowerCase()}
        actions={
          hasEditAction
            ? (row) => {
              const uniqueKey = getRowField(row, 'uniquekey')
              const tableName = getRowField(row, 'tablename')
              if (!uniqueKey || !tableName) return null
              return (
                <RowActions
                  onEdit={() =>
                    navigate(
                      `/reports/update/${encodeURIComponent(config?.report?.reportName || reportType)}/${encodeURIComponent(tableName)}/${encodeURIComponent(uniqueKey)}`
                    )
                  }
                />
              )
            }
            : undefined
        }
        filterBar={
          config ? (
            <div className="flex flex-wrap items-end gap-3">
              <ReportParameterFields
                parameters={config.parameters || []}
                lookups={config.lookups}
                pagedLookups={config.pagedLookups}
                reportType={reportType}
                values={params}
                onChange={(key, value) => setParams((prev) => ({ ...prev, [key]: value }))}
                wrapperClassName="min-w-[180px] flex-1 sm:flex-none"
              />
              <WmsButton
                variant="primary"
                onClick={runReport}
                disabled={loading}
                className="w-full sm:w-auto"
              >
                {loading ? 'Running...' : 'View Report'}
              </WmsButton>
              <WmsButton
                variant="secondary"
                icon={faFilePdf}
                onClick={handleCrystalPdf}
                disabled={printing}
                className="w-full border-rose-200 bg-rose-50 text-rose-700 hover:bg-rose-100 dark:border-rose-800/70 dark:bg-rose-950/60 dark:text-rose-300 dark:hover:bg-rose-900/60 sm:w-auto"
              >
                {printing ? 'Generating...' : 'Print / PDF'}
              </WmsButton>
            </div>
          ) : undefined
        }
      />
    </div>
  )
}
