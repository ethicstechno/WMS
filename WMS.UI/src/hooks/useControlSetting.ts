import { useMemo } from 'react'
import {
  getControlSettingJson,
  getControlSettings,
  LOCKED_VISIBLE_FIELDS,
  type ControlSettingHeaderMeta,
  type ControlSettingPage,
  type FormMode,
} from '../common/controlSettings'

export interface FieldUiConfig {
  label?: string
  placeholder?: string
  visible?: boolean
  required?: boolean
  disabled?: boolean
  disabledOnAdd?: boolean
  disabledOnEdit?: boolean
  colSpan?: 1 | 2
  order?: number
  maxLength?: number
  sectionName?: string
}

export interface ListColumnUiConfig {
  label?: string
  visible?: boolean
  order?: number
  sortable?: boolean
  frozen?: boolean
  searchable?: boolean
  width?: number
}

export interface ListUiConfig {
  searchPlaceholder?: string
  showExport?: boolean
  exportLabel?: string
  addLabel?: string
  columns?: Record<string, ListColumnUiConfig>
}

export type HeaderUiConfig = ControlSettingHeaderMeta

export interface ReportParamUiConfig {
  label?: string
  placeholder?: string
  visible?: boolean
  order?: number
}

export interface FieldDefaults {
  label?: string
  placeholder?: string
  visible?: boolean
  required?: boolean
  disabled?: boolean
  colSpan?: 1 | 2
  order?: number
  maxLength?: number
  sectionName?: string
}

export interface ResolvedFieldUi {
  label: string | undefined
  placeholder: string | undefined
  visible: boolean
  required: boolean | undefined
  disabled: boolean | undefined
  colSpan: 1 | 2 | undefined
  order: number | undefined
  maxLength: number | undefined
  sectionName: string | undefined
}

/**
 * Stable sort helper: items with an explicit numeric `order` appear first (ascending),
 * while items without `order` keep their original relative order.
 */
export function sortByOrder<T>(items: T[], getOrder: (item: T) => number | undefined): T[] {
  let hasAnyOrder = false
  for (let i = 0; i < items.length; i++) {
    if (typeof getOrder(items[i]) === 'number') {
      hasAnyOrder = true
      break
    }
  }
  if (!hasAnyOrder) return items
  return items
    .map((item, idx) => ({ item, idx, order: getOrder(item) }))
    .sort((a, b) => {
      const ao = typeof a.order === 'number' ? a.order : Number.MAX_SAFE_INTEGER
      const bo = typeof b.order === 'number' ? b.order : Number.MAX_SAFE_INTEGER
      return ao !== bo ? ao - bo : a.idx - b.idx
    })
    .map((x) => x.item)
}

/**
 * Pure, synchronous, read-only hook for EthicsConnect-style ControlSettings
 * loaded from `src/common/controlSettings/*.json`.
 * - Zero API calls, zero side effects, zero state mutation.
 * - Future DB switch: update only `src/common/controlSettings/index.ts`.
 * - In `view` mode, `disabled` is always `true`.
 * - Critical fields in `LOCKED_VISIBLE_FIELDS` always remain `visible: true`.
 */
export function useControlSetting(controller?: string, mode?: FormMode) {
  const isAllocation = controller === 'MaterialLoadingPalletAllocation'
  const effectiveController = isAllocation ? 'MaterialLoading' : controller
  const jsonConfig = useMemo(() => getControlSettingJson(effectiveController), [effectiveController])

  const formMap = useMemo<Record<string, FieldUiConfig>>(() => {
    if (!jsonConfig) return {}
    const pageName: ControlSettingPage =
      mode === 'view' ? 'VIEW' : mode === 'edit' ? 'EDIT' : 'ADD'
    const items = getControlSettings(effectiveController, pageName)
    const mapped: Record<string, FieldUiConfig> = {}
    items.forEach((it) => {
      mapped[it.controlName] = {
        label: it.fieldCaption,
        placeholder: it.placeholder,
        visible: it.isVisible,
        required: it.isMandatory,
        // Only force disabled when explicitly set non-editable so page dynamic rules remain intact.
        disabled: !it.isEditable ? true : undefined,
        colSpan: it.columnWidth === 2 ? 2 : it.columnWidth === 1 ? 1 : undefined,
        order: it.displayOrder,
        maxLength: it.maxLength,
        sectionName: it.sectionName,
      }
    })
    return mapped
  }, [jsonConfig, effectiveController, mode])

  const listConfig = useMemo<ListUiConfig>(() => {
    if (!jsonConfig) return {}
    const listItems = getControlSettings(effectiveController, 'LIST')
    const columns: Record<string, ListColumnUiConfig> = {}
    listItems.forEach((it) => {
      columns[it.controlName] = {
        label: it.fieldCaption,
        visible: it.isVisible,
        order: it.displayOrder,
        sortable: it.isSortable,
        frozen: it.isFrozen,
        searchable: it.isSearchable,
        width: it.columnWidth,
      }
    })
    return {
      searchPlaceholder: jsonConfig.list?.searchPlaceholder,
      showExport: jsonConfig.list?.showExport,
      exportLabel: jsonConfig.list?.exportLabel,
      addLabel: jsonConfig.list?.addLabel,
      columns,
    }
  }, [jsonConfig, effectiveController])

  const headerConfig = useMemo<HeaderUiConfig>(
    () => jsonConfig?.header ?? {},
    [jsonConfig]
  )

  const detailColumns = useMemo<Record<string, ListColumnUiConfig>>(() => {
    if (!jsonConfig) return {}
    const pageName: ControlSettingPage = isAllocation ? 'ALLOCATION' : 'DETAIL'
    const items = getControlSettings(effectiveController, pageName)
    const cols: Record<string, ListColumnUiConfig> = {}
    items.forEach((it) => {
      cols[it.controlName] = {
        label: it.fieldCaption,
        visible: it.isVisible,
        order: it.displayOrder,
        frozen: it.isFrozen,
        width: it.columnWidth,
      }
    })
    return cols
  }, [jsonConfig, effectiveController, isAllocation])

  const reportFields = useMemo<Record<string, ReportParamUiConfig>>(() => ({}), [])

  return useMemo(() => {
    const getField = (fieldKey: string, defaults: FieldDefaults = {}): ResolvedFieldUi => {
      const ov = formMap[fieldKey]
      const isLocked = LOCKED_VISIBLE_FIELDS.has(fieldKey)

      const visible = isLocked
        ? true
        : ov?.visible !== undefined
          ? ov.visible
          : (defaults.visible ?? true)

      const modeDisabled =
        mode === 'view'
          ? true
          : mode === 'add' && ov?.disabledOnAdd
            ? true
            : mode === 'edit' && ov?.disabledOnEdit
              ? true
              : false

      const disabled =
        modeDisabled ||
        ov?.disabled === true ||
        (ov?.disabled === undefined ? defaults.disabled : false)

      return {
        label: ov?.label ?? defaults.label,
        placeholder: ov?.placeholder ?? defaults.placeholder,
        visible,
        required: ov?.required ?? defaults.required,
        disabled,
        colSpan: ov?.colSpan ?? defaults.colSpan,
        order: ov?.order ?? defaults.order,
        maxLength: ov?.maxLength ?? defaults.maxLength,
        sectionName: ov?.sectionName ?? defaults.sectionName,
      }
    }

    return { getField, listConfig, headerConfig, detailColumns, reportFields }
  }, [formMap, listConfig, headerConfig, detailColumns, reportFields, mode])
}
