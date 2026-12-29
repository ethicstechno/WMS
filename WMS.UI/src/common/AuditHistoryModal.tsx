import { useCallback, useEffect, useMemo, useState } from 'react'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import {
  faChevronDown,
  faChevronRight,
  faClockRotateLeft,
  faRotateRight,
} from '@fortawesome/free-solid-svg-icons'
import { api } from '../api/client'
import { Modal } from './Modal'

interface AuditChangeItem {
  field: string
  oldValue: string
  newValue: string
}

interface AuditTimelineRow {
  actionType: string
  subject: string
  eventDateTime: string | null
  performedByUserName: string
  actionReason: string | null
  changesJson: string
}

interface AuditHistoryResponse {
  totalCount: number
  items: AuditTimelineRow[]
}

interface AuditHistoryModalProps {
  open: boolean
  formId: number
  recordId: number
  title?: string
  onClose: () => void
}

function parseChanges(json: string | null | undefined): AuditChangeItem[] {
  if (!json) return []
  try {
    const parsed = JSON.parse(json)
    return Array.isArray(parsed) ? parsed : []
  } catch {
    return []
  }
}

function formatDateTime(value: string | null): string {
  if (!value) return ''
  const date = new Date(value)
  if (Number.isNaN(date.getTime())) return value
  return date.toLocaleString('en-GB', {
    day: '2-digit',
    month: 'short',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
    hour12: true,
  })
}

function getBadgeClasses(actionType: string): string {
  const upper = (actionType || '').toUpperCase()
  if (upper.includes('DELETE')) return 'bg-rose-50 text-rose-700 border-rose-200'
  if (upper.includes('CREATE') || upper.includes('INSERT')) return 'bg-sky-50 text-sky-700 border-sky-200'
  return 'bg-amber-50 text-amber-700 border-amber-200'
}

export function AuditHistoryModal({
  open,
  formId,
  recordId,
  title,
  onClose,
}: AuditHistoryModalProps) {
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [items, setItems] = useState<AuditTimelineRow[]>([])
  const [collapsed, setCollapsed] = useState<Set<number>>(new Set())

  const loadHistory = useCallback(async () => {
    if (!formId || formId <= 0 || !recordId || recordId <= 0) return
    setLoading(true)
    setError(null)
    try {
      const res = await api.get<AuditHistoryResponse>(`/common/audit-history/${formId}/${recordId}`)
      if (res.code === 200 && res.data) {
        setItems(res.data.items ?? [])
        setCollapsed(new Set())
      } else {
        setError(res.message || 'Unable to load audit history.')
      }
    } catch {
      setError('Unable to load audit history. Please try again.')
    } finally {
      setLoading(false)
    }
  }, [formId, recordId])

  useEffect(() => {
    if (open) void loadHistory()
  }, [open, loadHistory])

  const parsedEntries = useMemo(
    () => items.map((row) => ({ ...row, changes: parseChanges(row.changesJson) })),
    [items]
  )

  const totalChanges = useMemo(
    () => parsedEntries.reduce((sum, e) => sum + e.changes.length, 0),
    [parsedEntries]
  )

  const toggle = (idx: number) => {
    setCollapsed((prev) => {
      const next = new Set(prev)
      if (next.has(idx)) next.delete(idx)
      else next.add(idx)
      return next
    })
  }

  return (
    <Modal
      open={open}
      title={title ? `Audit History — ${title}` : 'Audit History'}
      onClose={onClose}
      maxWidth="max-w-4xl"
      headerExtra={
        <button
          type="button"
          onClick={() => void loadHistory()}
          disabled={loading}
          title="Refresh history"
          className="inline-flex h-7 w-7 items-center justify-center rounded-md border border-slate-200 bg-white text-slate-500 transition hover:bg-slate-50 hover:text-slate-800 disabled:opacity-50"
        >
          <FontAwesomeIcon icon={faRotateRight} className={loading ? 'animate-spin text-xs' : 'text-xs'} />
        </button>
      }
    >
      {loading && parsedEntries.length === 0 ? (
        <div className="space-y-3 py-4">
          <div className="h-24 animate-pulse rounded-lg bg-slate-100" />
          <div className="h-24 animate-pulse rounded-lg bg-slate-100" />
        </div>
      ) : error ? (
        <div className="rounded-lg border border-rose-200 bg-rose-50 px-4 py-6 text-center text-sm text-rose-700">
          {error}
        </div>
      ) : parsedEntries.length === 0 ? (
        <div className="flex flex-col items-center justify-center gap-2 py-12 text-center">
          <div className="flex h-11 w-11 items-center justify-center rounded-full bg-slate-100 text-slate-400">
            <FontAwesomeIcon icon={faClockRotateLeft} className="text-lg" />
          </div>
          <p className="text-sm font-semibold text-slate-700">No audit history found</p>
        </div>
      ) : (
        <div className="space-y-3">
          <div className="flex flex-wrap items-center justify-between gap-2 pb-1">
            <div className="flex items-center gap-1.5 text-sm font-semibold text-slate-800">
              <FontAwesomeIcon icon={faClockRotateLeft} className="text-xs text-slate-400" />
              <span>Audit History</span>
            </div>
            <span className="text-xs text-slate-500">
              {totalChanges} change{totalChanges === 1 ? '' : 's'} across {parsedEntries.length} update{parsedEntries.length === 1 ? '' : 's'}
            </span>
          </div>

          <div className="space-y-3">
            {parsedEntries.map((entry, idx) => {
              const isCollapsed = collapsed.has(idx)
              const dateLabel = formatDateTime(entry.eventDateTime)

              return (
                <div key={idx} className="overflow-hidden rounded-lg border border-slate-200 bg-white shadow-sm">
                  <button
                    type="button"
                    onClick={() => toggle(idx)}
                    className="flex w-full flex-wrap items-center justify-between gap-x-3 gap-y-1 px-3.5 py-2.5 text-left transition hover:bg-slate-50/70"
                  >
                    <div className="flex min-w-0 flex-wrap items-center gap-2">
                      <FontAwesomeIcon
                        icon={isCollapsed ? faChevronRight : faChevronDown}
                        className="shrink-0 text-[10px] text-slate-400"
                      />
                      <span className={`inline-flex items-center rounded border px-1.5 py-0.5 text-[10px] font-bold uppercase tracking-wide ${getBadgeClasses(entry.actionType)}`}>
                        {entry.actionType}
                      </span>
                      <span className="text-xs font-semibold text-slate-800">{entry.subject}</span>
                      {entry.changes.length > 0 ? (
                        <span className="text-[11px] text-slate-500">
                          • {entry.changes.length} field{entry.changes.length === 1 ? '' : 's'} changed
                        </span>
                      ) : null}
                    </div>

                    {(entry.performedByUserName || dateLabel) ? (
                      <div className="flex shrink-0 flex-wrap items-center gap-1.5 pl-4 text-[11px] text-slate-500 sm:pl-0">
                        {entry.performedByUserName ? (
                          <span className="text-slate-700">{entry.performedByUserName}</span>
                        ) : null}
                        {entry.performedByUserName && dateLabel ? <span className="text-slate-300">•</span> : null}
                        {dateLabel ? <span>{dateLabel}</span> : null}
                      </div>
                    ) : null}
                  </button>
                  {entry.actionReason ? (
                    <div className="px-8 pb-2 -mt-1 text-[11px] italic text-slate-600">
                      Reason: {entry.actionReason}
                    </div>
                  ) : null}

                  {!isCollapsed && entry.changes.length > 0 ? (
                    <div className="overflow-x-auto border-t border-slate-100">
                      <table className="w-full min-w-[460px] border-collapse text-left text-xs">
                        <thead>
                          <tr className="border-b border-slate-100 bg-slate-50/80 text-[11px] font-semibold text-slate-500">
                            <th className="w-[30%] px-3.5 py-2">Field Changed</th>
                            <th className="w-[35%] px-3.5 py-2">Old Value</th>
                            <th className="w-[35%] px-3.5 py-2">New Value</th>
                          </tr>
                        </thead>
                        <tbody className="divide-y divide-slate-100">
                          {entry.changes.map((chg, cIdx) => (
                            <tr key={cIdx} className="hover:bg-slate-50/50">
                              <td className="px-3.5 py-2 align-top font-medium text-slate-700">{chg.field}</td>
                              <td className="px-3.5 py-2 align-top">
                                <span className="inline-block break-words rounded bg-rose-50 px-2 py-0.5 text-[11px] text-rose-700">
                                  {chg.oldValue}
                                </span>
                              </td>
                              <td className="px-3.5 py-2 align-top">
                                <span className="inline-block break-words rounded bg-emerald-50 px-2 py-0.5 text-[11px] font-medium text-emerald-700">
                                  {chg.newValue}
                                </span>
                              </td>
                            </tr>
                          ))}
                        </tbody>
                      </table>
                    </div>
                  ) : null}
                </div>
              )
            })}
          </div>

          <div className="pb-0.5 pt-1 text-center text-[11px] text-slate-400">
            — End of audit history —
          </div>
        </div>
      )}
    </Modal>
  )
}
