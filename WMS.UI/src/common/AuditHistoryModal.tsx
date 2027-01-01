import { Fragment, useCallback, useEffect, useMemo, useState } from 'react'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import {
  faArrowRight,
  faChevronDown,
  faChevronRight,
  faPlus,
  faTrash,
} from '@fortawesome/free-solid-svg-icons'
import { api } from '../api/client'
import { API_ENDPOINTS } from '../api/endpoints'
import { Modal } from './Modal'
import { APP_ICONS } from './appIcons'

interface AuditChangeItem {
  field: string
  oldValue: string
  newValue: string
}

interface AuditChangeGroup {
  group: string
  rows: AuditChangeItem[]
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
  /** Optional dynamic badge label for grouped fields (e.g. "Menu" for User Role, "Item" for Transactions) */
  groupLabel?: string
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

function splitFieldGroup(field: string): { label: string; group: string } {
  const match = /^(.+?)\s*\((.+)\)\s*$/.exec(field)
  if (!match) return { label: field, group: '' }
  return { label: match[1].trim(), group: match[2].trim() }
}

function groupChanges(changes: AuditChangeItem[]): AuditChangeGroup[] {
  const groups: AuditChangeGroup[] = []
  const byName = new Map<string, AuditChangeGroup>()

  for (const chg of changes) {
    const { label, group } = splitFieldGroup(chg.field)
    let bucket = byName.get(group)
    if (!bucket) {
      bucket = { group, rows: [] }
      byName.set(group, bucket)
      groups.push(bucket)
    }
    bucket.rows.push({ ...chg, field: label })
  }
  return groups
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
  if (upper.includes('DELETE')) return 'bg-rose-50 text-rose-700 border-rose-200 dark:bg-rose-950/60 dark:text-rose-300 dark:border-rose-800/70'
  if (upper.includes('CREATE') || upper.includes('INSERT')) return 'bg-sky-50 text-sky-700 border-sky-200 dark:bg-sky-950/60 dark:text-sky-300 dark:border-sky-800/70'
  return 'bg-amber-50 text-amber-700 border-amber-200 dark:bg-amber-950/60 dark:text-amber-300 dark:border-amber-800/70'
}

function renderFieldLabel(field: string) {
  const lower = field.toLowerCase()
  if (lower === 'item added') {
    return (
      <span className="inline-flex items-center gap-1.5 text-emerald-700 font-semibold dark:text-emerald-400">
        <FontAwesomeIcon icon={faPlus} className="text-[10px]" />
        <span>{field}</span>
      </span>
    )
  }
  if (lower === 'item removed') {
    return (
      <span className="inline-flex items-center gap-1.5 text-rose-700 font-semibold dark:text-rose-400">
        <FontAwesomeIcon icon={faTrash} className="text-[10px]" />
        <span>{field}</span>
      </span>
    )
  }
  if (lower === 'pallet added') {
    return (
      <span className="inline-flex items-center gap-1.5 text-emerald-700 font-semibold dark:text-emerald-400">
        <FontAwesomeIcon icon={faPlus} className="text-[10px]" />
        <span className="rounded border border-indigo-200 bg-indigo-50 px-1.5 py-0.5 text-[9px] font-bold uppercase tracking-wide text-indigo-700 dark:border-indigo-800 dark:bg-indigo-950/60 dark:text-indigo-300">
          Pallet
        </span>
        <span>Added</span>
      </span>
    )
  }
  if (lower === 'pallet removed') {
    return (
      <span className="inline-flex items-center gap-1.5 text-rose-700 font-semibold dark:text-rose-400">
        <FontAwesomeIcon icon={faTrash} className="text-[10px]" />
        <span className="rounded border border-indigo-200 bg-indigo-50 px-1.5 py-0.5 text-[9px] font-bold uppercase tracking-wide text-indigo-700 dark:border-indigo-800 dark:bg-indigo-950/60 dark:text-indigo-300">
          Pallet
        </span>
        <span>Removed</span>
      </span>
    )
  }
  if (lower.startsWith('pallet ')) {
    return (
      <span className="inline-flex items-center gap-1.5">
        <span className="rounded border border-indigo-200 bg-indigo-50 px-1.5 py-0.5 text-[9px] font-bold uppercase tracking-wide text-indigo-700 dark:border-indigo-800 dark:bg-indigo-950/60 dark:text-indigo-300">
          Pallet
        </span>
        <span>{field.replace(/^Pallet\s+/i, '')}</span>
      </span>
    )
  }
  return <span>{field}</span>
}

export function AuditHistoryModal({
  open,
  formId,
  recordId,
  title,
  groupLabel,
  onClose,
}: AuditHistoryModalProps) {
  const resolvedGroupLabel = useMemo(() => {
    if (groupLabel?.trim()) return groupLabel.trim()
    const t = (title || '').toLowerCase()
    if (t.includes('role')) return 'Menu'
    if (t.includes('user')) return 'Group'
    return 'Item'
  }, [groupLabel, title])
  const resolvedGroupIcon = resolvedGroupLabel.toLowerCase() === 'menu' ? APP_ICONS.setting : APP_ICONS.stock
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [items, setItems] = useState<AuditTimelineRow[]>([])
  const [collapsed, setCollapsed] = useState<Set<number>>(new Set())

  const loadHistory = useCallback(async () => {
    if (!formId || formId <= 0 || !recordId || recordId <= 0) return
    setLoading(true)
    setError(null)
    try {
      const res = await api.get<AuditHistoryResponse>(`${API_ENDPOINTS.AUDIT_HISTORY}/${formId}/${recordId}`)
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
    () =>
      items.map((row) => {
        const changes = parseChanges(row.changesJson)
        return { ...row, changes, groups: groupChanges(changes) }
      }),
    [items]
  )

  const totalChanges = useMemo(
    () => parsedEntries.reduce((sum, e) => sum + e.changes.length, 0),
    [parsedEntries]
  )

  const allCollapsed = parsedEntries.length > 0 && collapsed.size === parsedEntries.length

  const toggle = (idx: number) => {
    setCollapsed((prev) => {
      const next = new Set(prev)
      if (next.has(idx)) next.delete(idx)
      else next.add(idx)
      return next
    })
  }

  const toggleAll = () => {
    if (allCollapsed) {
      setCollapsed(new Set())
    } else {
      setCollapsed(new Set(parsedEntries.map((_, i) => i)))
    }
  }

  return (
    <Modal
      open={open}
      title={title ? `Audit History — ${title}` : 'Audit History'}
      onClose={onClose}
      maxWidth="max-w-5xl"
      headerExtra={
        <button
          type="button"
          onClick={() => void loadHistory()}
          disabled={loading}
          title="Refresh history"
          className="inline-flex h-7 w-7 items-center justify-center rounded-md border border-slate-200 bg-white text-slate-500 outline-none transition-all duration-150 hover:scale-105 hover:border-brand-300 hover:bg-brand-50 hover:text-brand-700 active:scale-95 focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-500/40 disabled:opacity-50 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-300 dark:hover:border-brand-500/60 dark:hover:bg-slate-700 dark:hover:text-white"
        >
          <img
            src={APP_ICONS.refresh}
            alt="Refresh"
            className={`h-3.5 w-3.5 object-contain dark:invert ${loading ? 'animate-spin' : ''}`}
          />
        </button>
      }
    >
      {loading && parsedEntries.length === 0 ? (
        <div className="space-y-3 py-4">
          <div className="h-24 animate-pulse rounded-lg bg-slate-100 dark:bg-slate-800" />
          <div className="h-24 animate-pulse rounded-lg bg-slate-100 dark:bg-slate-800" />
        </div>
      ) : error ? (
        <div className="rounded-lg border border-rose-200 bg-rose-50 px-4 py-6 text-center text-sm text-rose-700 dark:border-rose-800/70 dark:bg-rose-950/50 dark:text-rose-300">
          {error}
        </div>
      ) : parsedEntries.length === 0 ? (
        <div className="flex flex-col items-center justify-center gap-2 py-12 text-center">
          <div className="flex h-11 w-11 items-center justify-center rounded-full bg-slate-100 dark:bg-slate-800">
            <img src={APP_ICONS.activity} alt="" className="h-5 w-5 object-contain opacity-75" />
          </div>
          <p className="text-sm font-semibold text-slate-700 dark:text-slate-200">No audit history found</p>
        </div>
      ) : (
        <div className="space-y-3">
          {/* Summary bar */}
          <div className="flex flex-wrap items-center justify-between gap-2 pb-0.5">
            <div className="flex items-center gap-1.5 text-sm font-semibold text-slate-800 dark:text-slate-100">
              <img src={APP_ICONS.activity} alt="" className="h-4 w-4 object-contain" />
              <span>Audit History</span>
            </div>
            <div className="flex items-center gap-3 text-xs text-slate-500 dark:text-slate-400">
              <span>
                {totalChanges} change{totalChanges === 1 ? '' : 's'} across {parsedEntries.length} update{parsedEntries.length === 1 ? '' : 's'}
              </span>
              {parsedEntries.length > 1 ? (
                <button
                  type="button"
                  onClick={toggleAll}
                  className="font-medium text-brand-600 hover:text-brand-700 hover:underline dark:text-brand-400 dark:hover:text-brand-300"
                >
                  {allCollapsed ? 'Expand All' : 'Collapse All'}
                </button>
              ) : null}
            </div>
          </div>

          {/* Cards */}
          <div className="space-y-3">
            {parsedEntries.map((entry, idx) => {
              const isCollapsed = collapsed.has(idx)
              const dateLabel = formatDateTime(entry.eventDateTime)

              return (
                <div key={idx} className="overflow-hidden rounded-lg border border-slate-200 bg-white shadow-sm transition-all duration-200 hover:border-brand-300/80 hover:shadow-md dark:border-slate-700 dark:bg-slate-900 dark:hover:border-brand-500/50">
                  <button
                    type="button"
                    onClick={() => toggle(idx)}
                    className="flex w-full flex-wrap items-center justify-between gap-x-3 gap-y-1 px-3.5 py-2.5 text-left transition hover:bg-slate-50/70 dark:hover:bg-slate-800/70"
                  >
                    <div className="flex min-w-0 flex-wrap items-center gap-2">
                      <FontAwesomeIcon
                        icon={isCollapsed ? faChevronRight : faChevronDown}
                        className="shrink-0 text-[10px] text-slate-400 dark:text-slate-500"
                      />
                      <span className={`inline-flex items-center rounded border px-1.5 py-0.5 text-[10px] font-bold uppercase tracking-wide ${getBadgeClasses(entry.actionType)}`}>
                        {entry.actionType}
                      </span>
                      <span className="text-xs font-semibold text-slate-800 dark:text-slate-100">{entry.subject}</span>
                      {entry.changes.length > 0 ? (
                        <span className="text-[11px] text-slate-500 dark:text-slate-400">
                          • {entry.changes.length} field{entry.changes.length === 1 ? '' : 's'} changed
                        </span>
                      ) : null}
                    </div>

                    {(entry.performedByUserName || dateLabel) ? (
                      <div className="flex shrink-0 flex-wrap items-center gap-1.5 pl-4 text-[11px] text-slate-500 dark:text-slate-400 sm:pl-0">
                        {entry.performedByUserName ? (
                          <span className="font-semibold text-slate-700 dark:text-slate-200">{entry.performedByUserName}</span>
                        ) : null}
                        {entry.performedByUserName && dateLabel ? <span className="text-slate-300 dark:text-slate-600">•</span> : null}
                        {dateLabel ? <span>{dateLabel}</span> : null}
                      </div>
                    ) : null}
                  </button>

                  {entry.actionReason ? (
                    <div className="-mt-1 px-8 pb-2 text-[11px] italic text-slate-600 dark:text-slate-300">
                      Reason: {entry.actionReason}
                    </div>
                  ) : null}

                  {!isCollapsed && entry.changes.length > 0 ? (
                    <>
                      {/* Desktop / Tablet Table */}
                      <div className="hidden overflow-x-auto border-t border-slate-100 dark:border-slate-800 sm:block">
                        <table className="w-full border-collapse text-left text-xs">
                          <thead>
                            <tr className="border-b border-slate-100 bg-slate-50/80 text-[11px] font-semibold text-slate-500 dark:border-slate-800 dark:bg-slate-800/70 dark:text-slate-400">
                              <th className="w-[30%] px-3.5 py-2">Field Changed</th>
                              <th className="w-[35%] px-3.5 py-2">Old Value</th>
                              <th className="w-[35%] px-3.5 py-2">New Value</th>
                            </tr>
                          </thead>
                          <tbody className="divide-y divide-slate-100 dark:divide-slate-800">
                            {entry.groups.map((grp, gIdx) => (
                              <Fragment key={`grp-d-${gIdx}`}>
                                {grp.group ? (
                                  <tr className="border-t border-slate-200 bg-brand-50/45 dark:border-slate-700 dark:bg-brand-950/30">
                                    <td
                                      colSpan={3}
                                      className="px-3.5 py-1.5 text-[11px] font-bold text-slate-800 dark:text-slate-100"
                                    >
                                      <span className="mr-2 inline-flex items-center gap-1 rounded-full border border-brand-200/80 bg-white px-2 py-0.5 text-[9.5px] font-bold uppercase tracking-wide text-brand-700 shadow-sm dark:border-brand-800 dark:bg-slate-800 dark:text-brand-300">
                                        <img src={resolvedGroupIcon} alt="" className="h-3 w-3 object-contain" />
                                        {resolvedGroupLabel}
                                      </span>
                                      <span>{grp.group}</span>
                                    </td>
                                  </tr>
                                ) : null}
                                {grp.rows.map((chg, cIdx) => (
                                  <tr key={`row-d-${gIdx}-${cIdx}`} className="transition-all duration-150 hover:bg-brand-50/50 hover:shadow-[inset_3px_0_0_0_rgb(var(--brand-600))] dark:hover:bg-brand-950/30 dark:hover:shadow-[inset_3px_0_0_0_rgb(var(--brand-500))]">
                                    <td className={`py-2 align-top font-medium text-slate-700 dark:text-slate-200 ${grp.group ? 'pl-6 pr-3.5' : 'px-3.5'}`}>
                                      {renderFieldLabel(chg.field)}
                                    </td>
                                    <td className="px-3.5 py-2 align-top">
                                      <span className="inline-block break-words rounded bg-rose-50 px-2 py-0.5 text-[11px] text-rose-700 dark:bg-rose-950/60 dark:text-rose-300">
                                        {chg.oldValue}
                                      </span>
                                    </td>
                                    <td className="px-3.5 py-2 align-top">
                                      <span className="inline-block break-words rounded bg-emerald-50 px-2 py-0.5 text-[11px] font-medium text-emerald-700 dark:bg-emerald-950/60 dark:text-emerald-300">
                                        {chg.newValue}
                                      </span>
                                    </td>
                                  </tr>
                                ))}
                              </Fragment>
                            ))}
                          </tbody>
                        </table>
                      </div>

                      {/* Mobile Stacked View (No horizontal scroll) */}
                      <div className="divide-y divide-slate-100 border-t border-slate-100 dark:divide-slate-800 dark:border-slate-800 sm:hidden">
                        {entry.groups.map((grp, gIdx) => (
                          <div key={`grp-m-${gIdx}`}>
                            {grp.group ? (
                              <div className="bg-brand-50/45 px-3 py-1.5 text-[11px] font-bold text-slate-800 dark:bg-brand-950/30 dark:text-slate-100">
                                <span className="mr-1.5 inline-flex items-center gap-1 rounded-full border border-brand-200/80 bg-white px-2 py-0.5 text-[9px] font-bold uppercase tracking-wide text-brand-700 shadow-sm dark:border-brand-800 dark:bg-slate-800 dark:text-brand-300">
                                  <img src={resolvedGroupIcon} alt="" className="h-2.5 w-2.5 object-contain" />
                                  {resolvedGroupLabel}
                                </span>
                                <span>{grp.group}</span>
                              </div>
                            ) : null}
                            <div className="divide-y divide-slate-100 dark:divide-slate-800">
                              {grp.rows.map((chg, cIdx) => (
                                <div key={`row-m-${gIdx}-${cIdx}`} className={`space-y-1.5 py-2 text-xs ${grp.group ? 'pl-5 pr-3' : 'px-3'}`}>
                                  <div className="font-medium text-slate-700 dark:text-slate-200">{renderFieldLabel(chg.field)}</div>
                                  <div className="flex flex-wrap items-center gap-1.5">
                                    <span className="inline-block break-words rounded bg-rose-50 px-2 py-0.5 text-[11px] text-rose-700 dark:bg-rose-950/60 dark:text-rose-300">
                                      {chg.oldValue}
                                    </span>
                                    <FontAwesomeIcon icon={faArrowRight} className="text-[9px] text-slate-400 dark:text-slate-500" />
                                    <span className="inline-block break-words rounded bg-emerald-50 px-2 py-0.5 text-[11px] font-medium text-emerald-700 dark:bg-emerald-950/60 dark:text-emerald-300">
                                      {chg.newValue}
                                    </span>
                                  </div>
                                </div>
                              ))}
                            </div>
                          </div>
                        ))}
                      </div>
                    </>
                  ) : null}
                </div>
              )
            })}
          </div>

          <div className="pb-0.5 pt-1 text-center text-[11px] text-slate-400 dark:text-slate-500">
            — End of audit history —
          </div>
        </div>
      )}
    </Modal>
  )
}
