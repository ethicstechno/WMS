import { useEffect, useState } from 'react'
import { api } from '../../api/client'
import { DropDownKeyValue } from '../../api/types'
import { AsyncLookupInput, LookupPagedResult } from '../../common/AsyncLookupInput'
import { WmsInput } from '../../common/WmsInput'
import { sortByOrder, useControlSetting } from '../../hooks/useControlSetting'
import {
  ReportParameterDef,
  getLookupOptions,
  getParamLabel,
  isDateParam,
  isPagedLookup,
  sanitizeReportInput,
} from './reportUtils'

interface ReportParameterFieldsProps {
  /** Optional controller name for UI-only filter overrides (default: 'Report') */
  controller?: string
  parameters: ReportParameterDef[]
  lookups?: Record<string, DropDownKeyValue[]>
  pagedLookups?: string[]
  reportType?: string
  isUpdate?: boolean
  values: Record<string, string>
  onChange: (key: string, value: string) => void
  wrapperClassName?: string
}

/**
 * Shared dynamic report parameter fields:
 *  - Large lookups (>200 rows): paged searchable AsyncLookupInput
 *  - Small lookups (<=200 rows): select dropdown (case-insensitive key lookup)
 *  - Date / text inputs
 */
export function ReportParameterFields({
  controller = 'Report',
  parameters,
  lookups,
  pagedLookups,
  reportType,
  isUpdate = false,
  values,
  onChange,
  wrapperClassName = '',
}: ReportParameterFieldsProps) {
  const { reportFields } = useControlSetting(controller)
  const [selectedLabels, setSelectedLabels] = useState<Record<string, string>>({})

  useEffect(() => {
    setSelectedLabels({})
  }, [reportType])

  const makeFetchPaged =
    (controlName: string) =>
    async (
      query: string,
      pageNumber: number,
      pageSize: number,
      signal?: AbortSignal
    ): Promise<LookupPagedResult<DropDownKeyValue>> => {
      if (!reportType) return { items: [], total: 0 }
      const qs = new URLSearchParams({
        controlName,
        searchText: query,
        pageNumber: String(pageNumber),
        pageSize: String(pageSize),
        isUpdate: String(isUpdate),
      }).toString()
      const res = await api.get<{ total: number; items: DropDownKeyValue[] }>(
        `/reports/${encodeURIComponent(reportType)}/lookup?${qs}`,
        signal
      )
      if (res.code !== 200 || !res.data) return { items: [], total: 0 }
      const items = (res.data.items || []).map((o, idx) => ({
        id: Number(o.value) || idx + (pageNumber - 1) * pageSize + 1,
        label: o.displayName || '',
        subLabel: o.displayName1 || undefined,
        raw: o,
      }))
      return { items, total: res.data.total || 0 }
    }

  const orderedParameters = sortByOrder(parameters, (p) => reportFields[p.controlName]?.order)

  return (
    <>
      {orderedParameters.map((p) => {
        const key = p.controlName
        const ov = reportFields[key]
        if (ov?.visible === false) return null
        const label = ov?.label ?? getParamLabel(p)
        const paged = Boolean(reportType) && isPagedLookup(pagedLookups, key)
        if (paged) {
          return (
            <div key={key} className={wrapperClassName}>
              <AsyncLookupInput<DropDownKeyValue>
                label={label}
                value={values[key] && values[key] !== '0' ? selectedLabels[key] || '' : ''}
                placeholder={ov?.placeholder ?? 'Search...'}
                minChars={0}
                pageSize={30}
                dropdownMode
                fetchPaged={makeFetchPaged(key)}
                onSelect={(opt) => {
                  setSelectedLabels((prev) => ({ ...prev, [key]: opt.label }))
                  onChange(key, String(opt.raw.value ?? opt.id))
                }}
                onClear={() => {
                  setSelectedLabels((prev) => ({ ...prev, [key]: '' }))
                  onChange(key, '0')
                }}
              />
            </div>
          )
        }

        const options = getLookupOptions(lookups, key)
        return options && options.length > 0 ? (
          <WmsInput
            key={key}
            type="select"
            label={label}
            value={values[key] || '0'}
            onChange={(e) => onChange(key, e.target.value)}
            options={options.map((o) => ({ value: o.value, label: o.displayName }))}
            wrapperClassName={wrapperClassName}
          />
        ) : (
          <WmsInput
            key={key}
            type={isDateParam(p) ? 'date' : 'text'}
            label={label}
            placeholder={ov?.placeholder}
            value={values[key] || ''}
            onChange={(e) =>
              onChange(key, isDateParam(p) ? e.target.value : sanitizeReportInput(e.target.value, p.className))
            }
            wrapperClassName={wrapperClassName}
          />
        )
      })}
    </>
  )
}
