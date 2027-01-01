import { FormEvent, useEffect, useMemo, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { useRouteId } from '../../../hooks/useRouteId'
import { InlineFormProps } from '../../../hooks/useListFormMode'
import { useFieldErrors } from '../../../hooks/useFieldErrors'
import { useControlSetting } from '../../../hooks/useControlSetting'
import { EditPageHeader } from '../../../common/EditPageHeader'
import { AuditHistoryModal } from '../../../common/AuditHistoryModal'
import { useAuth } from '../../../contexts/AuthContext'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import {
  faChevronDown,
  faChevronRight,
} from '@fortawesome/free-solid-svg-icons'
import { commonService } from '../../../api/commonService'
import { applyViewOnlyBanner } from '../../../common/viewOnly'
import { API_ENDPOINTS } from '../../../api/endpoints'
import { AlertBanner } from '../../../common/AlertBanner'
import { FormSkeleton } from '../../../common/WmsSkeleton'
import { CollapsibleCard } from '../../../common/CollapsibleCard'
import { DynamicFormFields } from '../../../common/DynamicFormFields'
import { DASHBOARD_ICON_SRC, getGroupIconSrc } from '../../../common/appIcons'

interface UserRoleRow {
  userRoleId: number
  userRoleName: string
  deActivated?: boolean
}

interface RoleDetailRow {
  userRoleDetailsId: number
  userRoleId: number
  formId: number
  parentId: number
  menuText: string
  menuType: string
  displayRank: number
  allowRights: boolean
  allowView: boolean
  allowAdd: boolean
  allowEdit: boolean
  allowDelete: boolean
}

type RightField = 'allowRights' | 'allowAdd' | 'allowView' | 'allowEdit' | 'allowDelete'

const RIGHT_COLS: { key: RightField; label: string }[] = [
  { key: 'allowRights', label: 'Allow Rights' },
  { key: 'allowAdd', label: 'Allow Add' },
  { key: 'allowView', label: 'Allow View' },
  { key: 'allowEdit', label: 'Allow Edit' },
  { key: 'allowDelete', label: 'Allow Delete' },
]

const rowKey = (r: Pick<RoleDetailRow, 'menuType' | 'formId'>) =>
  `${(r.menuType || 'M').trim().toUpperCase()}:${r.formId}`

export function UserRoleEditPage({ onClose, onSaved }: InlineFormProps = {}) {
  const { numericId, isEdit, isViewMode, exitViewMode } = useRouteId()
  const navigate = useNavigate()

  const [roleName, setRoleName] = useState('')
  const [deActivated, setDeActivated] = useState(false)
  const [rights, setRights] = useState<RoleDetailRow[]>([])
  const [expanded, setExpanded] = useState<Record<string, boolean>>({})
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)
  const [historyOpen, setHistoryOpen] = useState(false)
  const { getFormId } = useAuth()
  const [serverViewOnly, setIsViewOnly] = useState(false)
  const isViewOnly = serverViewOnly || isViewMode
  const formMode = isViewOnly ? 'view' : isEdit ? 'edit' : 'add'
  const { getField } = useControlSetting('UserRole', formMode)
  const sectionTitle = getField('userRoleName').sectionName ?? 'Details'
  const [alert, setAlert] = useState<{ type: 'success' | 'error' | 'warning'; message: string } | null>(null)
  const { fieldErrors, setFieldErrors, clearFieldError, scrollToFirstError } = useFieldErrors()

  useEffect(() => {
    let active = true
    setRoleName('')
    setDeActivated(false)
    setRights([])
    setExpanded({})
    setAlert(null)
    setIsViewOnly(false)
    setFieldErrors({})
    setLoading(true)
    commonService
      .getById<{ role?: UserRoleRow; menus?: RoleDetailRow[] }>(API_ENDPOINTS.USER_ROLES, numericId)
      .then((res) => {
        if (!active) return
        if (res.code === 200 && res.data) {
          applyViewOnlyBanner(res, setIsViewOnly, setAlert)
          if (res.data.role) {
            setRoleName(res.data.role.userRoleName || '')
            setDeActivated(Boolean(res.data.role.deActivated))
          }
          const rows = Array.isArray(res.data.menus) ? res.data.menus : []
          setRights(rows)
          // Expand all top-level groups by default matching old WMS.Web
          const openMap: Record<string, boolean> = {}
          rows.forEach((r) => {
            if (r.parentId === 0 || r.parentId === 1 || r.menuType === 'G') {
              openMap[rowKey(r)] = true
            }
          })
          setExpanded(openMap)
        }
      })
      .catch(() => {
        if (active) setAlert({ type: 'error', message: 'Failed to load user role.' })
      })
      .finally(() => {
        if (active) setLoading(false)
      })
    return () => {
      active = false
    }
  }, [numericId])

  const groupedTree = useMemo(() => {
    const root = rights.find((r) => r.parentId === 0)
    const rootId = root ? root.formId : 0

    // Real top-level groups are direct children of Root/Home (Master, Transaction, Report)
    const groups = rights
      .filter((r) => {
        if (root && r.formId === root.formId) return false
        const text = (r.menuText || '').trim().toLowerCase()
        if (text === 'root' || text === 'home') return false
        return r.parentId === rootId
      })
      .sort((a, b) => (a.displayRank || 0) - (b.displayRank || 0))

    if (groups.length === 0 && rights.length > 0) {
      return [{ group: null as RoleDetailRow | null, children: rights }]
    }

    return groups.map((group) => ({
      group,
      children: rights
        .filter((c) => c.parentId === group.formId && rowKey(c) !== rowKey(group))
        .sort((a, b) => (a.displayRank || 0) - (b.displayRank || 0)),
    }))
  }, [rights])

  const updateRowRight = (targetKey: string, field: RightField, forcedValue?: boolean) => {
    setRights((prev) =>
      prev.map((item) => {
        if (rowKey(item) !== targetKey) return item
        const nextVal = forcedValue !== undefined ? forcedValue : !item[field]
        if (field === 'allowRights' && !nextVal) {
          return {
            ...item,
            allowRights: false,
            allowView: false,
            allowAdd: false,
            allowEdit: false,
            allowDelete: false,
          }
        }
        return {
          ...item,
          [field]: nextVal,
          allowRights: field === 'allowRights' ? nextVal : nextVal ? true : item.allowRights,
        }
      })
    )
  }

  const toggleGroupColumn = (group: RoleDetailRow, children: RoleDetailRow[], field: RightField) => {
    setRights((prev) => {
      const childKeys = children.map(rowKey)
      const targetKeys = new Set([rowKey(group), ...childKeys])
      const allChecked = childKeys.length > 0
        ? childKeys.every((ck) => prev.find((r) => rowKey(r) === ck)?.[field])
        : Boolean(prev.find((r) => rowKey(r) === rowKey(group))?.[field])
      const nextVal = !allChecked
      return prev.map((item) => {
        if (!targetKeys.has(rowKey(item))) return item
        if (field === 'allowRights' && !nextVal) {
          return {
            ...item,
            allowRights: false,
            allowView: false,
            allowAdd: false,
            allowEdit: false,
            allowDelete: false,
          }
        }
        return {
          ...item,
          [field]: nextVal,
          allowRights: field === 'allowRights' ? nextVal : nextVal ? true : item.allowRights,
        }
      })
    })
  }

  const handleSave = async (e: FormEvent) => {
    e.preventDefault()
    if (isViewOnly) return
    if (!roleName.trim()) {
      setFieldErrors({ userRoleName: 'Required' })
      scrollToFirstError()
      return
    }
    setFieldErrors({})
    setSaving(true)
    try {
      const res = await commonService.save(API_ENDPOINTS.USER_ROLES, {
        userRoleId: numericId,
        userRoleName: roleName.trim(),
        deActivated,
        userRoleDetails: rights,
      })
      if (res.code === 200) {
        if (onSaved) onSaved()
        else navigate('/masters/user-roles', { replace: true })
      } else {
        setAlert({ type: 'error', message: res.message || 'Failed to save user role.' })
      }
    } catch {
      setAlert({ type: 'error', message: 'Unable to save user role. Please try again.' })
    } finally {
      setSaving(false)
    }
  }

  return (
    <form onSubmit={handleSave} noValidate className="space-y-3">
      {alert && <AlertBanner type={alert.type} message={alert.message} onClose={() => setAlert(null)} />}

      {loading ? (
        <FormSkeleton fields={4} showTable tableColumns={6} tableRows={8} />
      ) : (
        <>
          <EditPageHeader
            controller="UserRole"
            fallbackTitle="User Role Master"
            isEdit={isEdit}
            isViewOnly={isViewOnly}
            onEditClick={!serverViewOnly ? exitViewMode : undefined}
            saving={saving}
            onCancel={() => (onClose ? onClose() : navigate('/masters/user-roles'))}
            onHistoryClick={() => setHistoryOpen(true)}
          />
          <fieldset disabled={isViewOnly} className="space-y-3">
            <CollapsibleCard
              title={sectionTitle}
              collapsedSummary={`${roleName || 'Untitled Role'}${deActivated ? ' • Inactive' : ''}`}
            >
              <div className="grid grid-cols-1 gap-x-3 gap-y-2 sm:grid-cols-2 lg:grid-cols-4">
                <DynamicFormFields
                  controller="UserRole"
                  mode={formMode}
                  form={{ userRoleName: roleName, deActivated }}
                  formId={getFormId('UserRole')}
                  errors={fieldErrors}
                  onChange={(field, value) => {
                    if (field === 'userRoleName') {
                      setRoleName(String(value ?? ''))
                      clearFieldError('userRoleName')
                    } else if (field === 'deActivated') {
                      setDeActivated(Boolean(value))
                    }
                  }}
                />
              </div>
            </CollapsibleCard>
          </fieldset>

          {/* 2-Panel Access Rights Layout */}
          <div className="grid grid-cols-1 gap-2.5 lg:grid-cols-12 lg:items-start">
            {/* Left Panel: Access Rights Tree */}
            <div className="overflow-hidden rounded-xl border border-slate-200/90 border-t-2 border-t-brand-600 bg-white shadow-[0_2px_10px_-4px_rgba(15,23,42,0.08)] dark:border-slate-800 dark:border-t-brand-500 dark:bg-slate-900 dark:shadow-none lg:sticky lg:top-14 lg:col-span-4 xl:col-span-3">
              <div className="flex items-center justify-between border-b border-slate-100 bg-slate-50/60 px-4 py-2 dark:border-slate-800 dark:bg-slate-800/50">
                <span className="text-xs font-bold uppercase tracking-wide text-slate-800 dark:text-slate-100">
                  Access Rights Tree
                </span>
                <span className="rounded-full bg-brand-50 px-2 py-0.5 text-[10px] font-semibold text-brand-600 dark:bg-brand-950/70 dark:text-brand-300">
                  {groupedTree.reduce((acc, g) => acc + g.children.length, 0)} menus
                </span>
              </div>
              <div className="max-h-[62vh] overflow-y-auto p-2.5 text-sm">
                <div className="flex items-center gap-2 rounded bg-slate-50 px-2 py-1 font-semibold text-slate-800 dark:bg-slate-800 dark:text-slate-100">
                  <img src={DASHBOARD_ICON_SRC} alt="" className="h-3.5 w-3.5 object-contain" />
                  <span>Home</span>
                </div>
                <div className="ml-2.5 mt-1 space-y-1 border-l border-slate-200 pl-2 dark:border-slate-700">
                  {groupedTree.map(({ group, children }) =>
                    group ? (
                      <div key={rowKey(group)} className="space-y-0.5">
                        <button
                          type="button"
                          onClick={() => {
                            const gKey = rowKey(group)
                            setExpanded((prev) => ({ ...prev, [gKey]: !prev[gKey] }))
                          }}
                          className="flex w-full items-center justify-between rounded px-1.5 py-0.5 font-semibold text-slate-700 transition hover:bg-slate-50 hover:text-brand-700 dark:text-slate-200 dark:hover:bg-slate-800 dark:hover:text-brand-300"
                        >
                          <span className="flex items-center gap-2 min-w-0">
                            <FontAwesomeIcon
                              icon={expanded[rowKey(group)] ? faChevronDown : faChevronRight}
                              className="w-3 text-xs text-slate-400 dark:text-slate-500"
                            />
                            <img src={getGroupIconSrc(group.menuText)} alt="" className="h-3.5 w-3.5 shrink-0 object-contain" />
                            <span className="truncate">{group.menuText}</span>
                          </span>
                          <span className="rounded-full bg-slate-100 px-1.5 py-0.5 text-[10px] font-medium text-slate-500 dark:bg-slate-800 dark:text-slate-400">
                            {children.filter((c) => c.allowRights).length}/{children.length}
                          </span>
                        </button>
                        {expanded[rowKey(group)] && children.length > 0 && (
                          <div className="ml-4 space-y-0.5 border-l border-slate-200 pl-2.5 dark:border-slate-700">
                            {children.map((child) => (
                              <button
                                key={rowKey(child)}
                                type="button"
                                disabled={isViewOnly}
                                onClick={() => !isViewOnly && updateRowRight(rowKey(child), 'allowRights')}
                                className={`flex w-full items-center gap-2 rounded-md px-2 py-1 text-left transition ${isViewOnly ? 'cursor-default' : ''} ${child.allowRights
                                  ? 'bg-brand-50/90 font-medium text-brand-700 dark:bg-brand-950/70 dark:text-brand-300'
                                  : 'text-slate-500 hover:bg-slate-50 hover:text-slate-800 dark:text-slate-400 dark:hover:bg-slate-800 dark:hover:text-slate-200'
                                  }`}
                              >
                                <span
                                  className={`h-1.5 w-1.5 shrink-0 rounded-full ${child.allowRights ? 'bg-brand-600 dark:bg-brand-400' : 'bg-slate-300 dark:bg-slate-600'
                                    }`}
                                />
                                <span className="truncate">{child.menuText}</span>
                              </button>
                            ))}
                          </div>
                        )}
                      </div>
                    ) : null
                  )}
                </div>
              </div>
            </div>

            {/* Right Panel: Access Rights Matrix Table */}
            <div className="overflow-hidden rounded-xl border border-slate-200/90 border-t-2 border-t-brand-600 bg-white shadow-[0_2px_10px_-4px_rgba(15,23,42,0.08)] dark:border-slate-800 dark:border-t-brand-500 dark:bg-slate-900 dark:shadow-none lg:col-span-8 xl:col-span-9">
              {/* Mobile Card View (< md) */}
              <div className="space-y-2.5 p-2.5 md:hidden">
                {groupedTree.map(({ group, children }) => {
                  const gKey = group ? rowKey(group) : 'flat'
                  const isExpanded = group ? !!expanded[gKey] : true
                  return (
                    <div key={gKey} className="overflow-hidden rounded-lg border border-slate-200 bg-white dark:border-slate-700 dark:bg-slate-900">
                      {group && (
                        <div className="border-b border-slate-100 bg-slate-50/80 px-3 py-2 dark:border-slate-700 dark:bg-slate-800/70">
                          <button
                            type="button"
                            onClick={() => setExpanded((prev) => ({ ...prev, [gKey]: !prev[gKey] }))}
                            className="flex w-full items-center gap-2 text-left text-xs font-bold text-slate-800 dark:text-slate-100"
                          >
                            <FontAwesomeIcon
                              icon={isExpanded ? faChevronDown : faChevronRight}
                              className="w-3 text-[10px] text-slate-400 dark:text-slate-500"
                            />
                            <img src={getGroupIconSrc(group.menuText)} alt="" className="h-3.5 w-3.5 shrink-0 object-contain" />
                            <span className="truncate">{group.menuText}</span>
                          </button>
                          <div className="mt-2 grid grid-cols-3 gap-x-2 gap-y-1.5">
                            {RIGHT_COLS.map((col) => {
                              const allChecked =
                                children.length > 0
                                  ? children.every((c) => Boolean(c[col.key]))
                                  : Boolean(group[col.key])
                              return (
                                <label key={col.key} className="flex items-center gap-1.5 text-[11px] text-slate-600 dark:text-slate-300">
                                  <input
                                    type="checkbox"
                                    disabled={isViewOnly}
                                    checked={allChecked}
                                    onChange={() => toggleGroupColumn(group, children, col.key)}
                                    className="wms-checkbox h-4 w-4"
                                  />
                                  <span className="truncate">{col.label.replace('Allow ', '')}</span>
                                </label>
                              )
                            })}
                          </div>
                        </div>
                      )}
                      {isExpanded && (
                        <div className="divide-y divide-slate-100 dark:divide-slate-800">
                          {children.map((child) => {
                            const cKey = rowKey(child)
                            return (
                              <div key={cKey} className="space-y-1.5 px-3 py-2.5">
                                <div className="text-sm font-medium text-slate-700 dark:text-slate-200">{child.menuText}</div>
                                <div className="grid grid-cols-3 gap-x-2 gap-y-1.5">
                                  {RIGHT_COLS.map((col) => (
                                    <label key={col.key} className="flex items-center gap-1.5 text-[11px] text-slate-600 dark:text-slate-300">
                                      <input
                                        type="checkbox"
                                        disabled={isViewOnly}
                                        checked={Boolean(child[col.key])}
                                        onChange={() => updateRowRight(cKey, col.key)}
                                        className="wms-checkbox h-4 w-4"
                                      />
                                      <span className="truncate">{col.label.replace('Allow ', '')}</span>
                                    </label>
                                  ))}
                                </div>
                              </div>
                            )
                          })}
                        </div>
                      )}
                    </div>
                  )
                })}
                {rights.length === 0 && (
                  <div className="rounded-lg border border-dashed border-slate-300 bg-slate-50/50 px-4 py-8 text-center text-xs text-slate-400 dark:border-slate-700 dark:bg-slate-900/50 dark:text-slate-500">
                    No menus found.
                  </div>
                )}
              </div>

              {/* Desktop / Tablet Matrix Table (md+) */}
              <div className="hidden overflow-x-auto md:block">
                <table className="w-full min-w-[540px] table-fixed text-left text-sm">
                  <thead className="border-b border-slate-200 bg-slate-50 text-[11px] font-semibold uppercase tracking-wider text-slate-600 dark:border-slate-700 dark:bg-slate-800/80 dark:text-slate-300">
                    <tr>
                      <th className="w-[260px] px-3 py-1.5">Menu Name</th>
                      {RIGHT_COLS.map((col) => (
                        <th key={col.key} className="px-2 py-1.5 text-center whitespace-nowrap">
                          {col.label.replace('Allow ', '')}
                        </th>
                      ))}
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-slate-100 dark:divide-slate-800">
                    {groupedTree.map(({ group, children }) => (
                      <GroupRows
                        key={group ? rowKey(group) : 'flat'}
                        group={group}
                        childrenRows={children}
                        disabled={isViewOnly}
                        isExpanded={group ? !!expanded[rowKey(group)] : true}
                        onToggleExpand={() => {
                          if (!group) return
                          const gKey = rowKey(group)
                          setExpanded((prev) => ({ ...prev, [gKey]: !prev[gKey] }))
                        }}
                        onToggleGroupCol={(field) =>
                          group && toggleGroupColumn(group, children, field)
                        }
                        onToggleChild={(targetKey, field) => updateRowRight(targetKey, field)}
                      />
                    ))}
                    {rights.length === 0 && (
                      <tr>
                        <td colSpan={6} className="px-4 py-8 text-center text-xs text-slate-400 dark:text-slate-500">
                          No menus found.
                        </td>
                      </tr>
                    )}
                  </tbody>
                </table>
              </div>
            </div>
          </div>
        </>
      )}
      <AuditHistoryModal
        open={historyOpen}
        formId={getFormId('UserRole')}
        recordId={numericId}
        title="User Role"
        groupLabel="Menu"
        onClose={() => setHistoryOpen(false)}
      />
    </form>
  )
}

function GroupRows({
  group,
  childrenRows,
  disabled,
  isExpanded,
  onToggleExpand,
  onToggleGroupCol,
  onToggleChild,
}: {
  group: RoleDetailRow | null
  childrenRows: RoleDetailRow[]
  disabled: boolean
  isExpanded: boolean
  onToggleExpand: () => void
  onToggleGroupCol: (field: RightField) => void
  onToggleChild: (targetKey: string, field: RightField) => void
}) {
  return (
    <>
      {group && (
        <tr className="bg-slate-50/70 font-semibold text-slate-800 dark:bg-slate-800/60 dark:text-slate-100">
          <td className="px-4 py-2">
            <button
              type="button"
              onClick={onToggleExpand}
              className="inline-flex items-center gap-2 hover:text-brand-600 dark:hover:text-brand-400"
            >
              <FontAwesomeIcon
                icon={isExpanded ? faChevronDown : faChevronRight}
                className="w-3 text-[10px] text-slate-400 dark:text-slate-500"
              />
              <img src={getGroupIconSrc(group.menuText)} alt="" className="h-3.5 w-3.5 shrink-0 object-contain" />
              <span>{group.menuText}</span>
            </button>
          </td>
          {RIGHT_COLS.map((col) => {
            const allChecked =
              childrenRows.length > 0
                ? childrenRows.every((c) => Boolean(c[col.key]))
                : Boolean(group[col.key])
            return (
              <td key={col.key} className="px-3 py-2 text-center">
                <input
                  type="checkbox"
                  disabled={disabled}
                  checked={allChecked}
                  onChange={() => onToggleGroupCol(col.key)}
                  className="wms-checkbox"
                />
              </td>
            )
          })}
        </tr>
      )}

      {isExpanded &&
        childrenRows.map((child) => {
          const cKey = rowKey(child)
          return (
            <tr key={cKey} className="hover:bg-brand-50/30 dark:hover:bg-slate-800/50">
              <td className="px-4 py-2 pl-10 text-slate-700 dark:text-slate-200">{child.menuText}</td>
              {RIGHT_COLS.map((col) => (
                <td key={col.key} className="px-3 py-2 text-center">
                  <input
                    type="checkbox"
                    disabled={disabled}
                    checked={Boolean(child[col.key])}
                    onChange={() => onToggleChild(cKey, col.key)}
                    className="wms-checkbox"
                  />
                </td>
              ))}
            </tr>
          )
        })}
    </>
  )
}
