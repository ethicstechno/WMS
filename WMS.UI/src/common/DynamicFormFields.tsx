import { useMemo } from 'react'
import { DropDownKeyValue } from '../api/types'
import {
  getControlSettings,
  LOCKED_VISIBLE_FIELDS,
  type ControlSettingItem,
  type ControlSettingPage,
  type FormMode,
} from './controlSettings'
import { LookupSelect } from './LookupSelect'
import { MultiSelectDropdown } from './MultiSelectDropdown'
import { WmsInput } from './WmsInput'

export interface DynamicFormFieldsProps<T extends Record<string, unknown>> {
  controller: string
  mode: FormMode
  form: T
  formId: number
  errors?: Record<string, string>
  onChange: (fieldName: string, value: unknown) => void
  /** Initial display labels for LookupSelect fields (e.g. { godownMasterId: form.godownName }) */
  lookupLabels?: Record<string, string | undefined>
  /** Dynamic searchCriteria for cascading LookupSelect fields */
  lookupCriteria?: Record<string, string | undefined>
  /** Options for MultiSelectDropdown fields */
  multiSelectOptions?: Record<string, DropDownKeyValue[] | undefined>
  /** Toggle handler for MultiSelectDropdown fields */
  onMultiSelectToggle?: (fieldName: string, id: number) => void
  /** Page-level readOnly rules (e.g. code fields locked on Edit) */
  readOnlyFields?: Record<string, boolean | undefined>
  /** Page-level disabled rules (e.g. godownMasterId locked when allowDelete) */
  disabledFields?: Record<string, boolean | undefined>
  /** Optional responsive wrapper class override per field */
  fieldClassNames?: Record<string, string | undefined>
  /** Optional fallback maxLength per field */
  defaultMaxLength?: Record<string, number | undefined>
}

/**
 * Full JSON-driven form field renderer (EthicsConnect-style) for Master Edit pages.
 * Renders fields directly from `src/common/controlSettings/*.json` ordered by `displayOrder`.
 * Adding a new simple field in JSON automatically renders it without editing the page TSX.
 */
export function DynamicFormFields<T extends Record<string, unknown>>({
  controller,
  mode,
  form,
  formId,
  errors,
  onChange,
  lookupLabels,
  lookupCriteria,
  multiSelectOptions,
  onMultiSelectToggle,
  readOnlyFields,
  disabledFields,
  fieldClassNames,
  defaultMaxLength,
}: DynamicFormFieldsProps<T>) {
  const fields = useMemo<ControlSettingItem[]>(() => {
    const pageName: ControlSettingPage =
      mode === 'view' ? 'VIEW' : mode === 'edit' ? 'EDIT' : 'ADD'
    return getControlSettings(controller, pageName).filter(
      (item) => item.isVisible || LOCKED_VISIBLE_FIELDS.has(item.controlName)
    )
  }, [controller, mode])

  return (
    <>
      {fields.map((item) => {
        const key = item.fieldName || item.controlName
        const isDisabled =
          mode === 'view' ||
          !item.isEditable ||
          Boolean(disabledFields?.[key])
        const isReadOnly = Boolean(readOnlyFields?.[key])
        const spanCls =
          item.columnWidth === 2
            ? 'sm:col-span-2'
            : fieldClassNames?.[key]
        const error = errors?.[key] ?? errors?.[item.controlName]
        const rawVal = form[key]
        const maxLength = item.maxLength ?? defaultMaxLength?.[key]

        const renderControl = () => {
          switch (item.controlType) {
            case 'CheckBox':
              return (
                <WmsInput
                  type="checkbox"
                  label={item.fieldCaption}
                  disabled={isDisabled}
                  checked={Boolean(rawVal)}
                  onChange={(e) => onChange(key, (e.target as HTMLInputElement).checked)}
                />
              )

            case 'Lookup':
            case 'Dropdown':
              return (
                <LookupSelect
                  label={item.fieldCaption}
                  value={Number(rawVal || 0)}
                  initialLabel={lookupLabels?.[key] || ''}
                  apiType={item.lookupSource || key}
                  searchCriteria={lookupCriteria?.[key]}
                  formId={formId}
                  disabled={isDisabled}
                  required={item.isMandatory}
                  error={error}
                  onChange={(val) => onChange(key, Number(val))}
                />
              )

            case 'MultiSelect':
              return (
                <MultiSelectDropdown
                  label={item.fieldCaption}
                  options={multiSelectOptions?.[key] ?? []}
                  selectedIds={Array.isArray(rawVal) ? (rawVal as number[]) : []}
                  onToggle={(id) => onMultiSelectToggle?.(key, id)}
                  searchPlaceholder={item.placeholder ?? 'Search...'}
                  disabled={isDisabled}
                />
              )

            case 'Password':
              return (
                <WmsInput
                  type="password"
                  label={item.fieldCaption}
                  placeholder={item.placeholder}
                  required={item.isMandatory}
                  disabled={isDisabled}
                  readOnly={isReadOnly}
                  maxLength={maxLength}
                  value={String(rawVal ?? '')}
                  error={error}
                  onChange={(e) => onChange(key, e.target.value)}
                />
              )

            case 'Number':
              return (
                <WmsInput
                  type="number"
                  label={item.fieldCaption}
                  placeholder={item.placeholder}
                  required={item.isMandatory}
                  disabled={isDisabled}
                  readOnly={isReadOnly}
                  value={rawVal === undefined || rawVal === null ? '' : String(rawVal)}
                  error={error}
                  onChange={(e) => onChange(key, e.target.value)}
                />
              )

            case 'Date':
              return (
                <WmsInput
                  type="date"
                  label={item.fieldCaption}
                  placeholder={item.placeholder}
                  required={item.isMandatory}
                  disabled={isDisabled}
                  readOnly={isReadOnly}
                  value={String(rawVal ?? '')}
                  error={error}
                  onChange={(e) => onChange(key, e.target.value)}
                />
              )

            default:
              return (
                <WmsInput
                  label={item.fieldCaption}
                  placeholder={item.placeholder}
                  required={item.isMandatory}
                  disabled={isDisabled}
                  readOnly={isReadOnly}
                  maxLength={maxLength}
                  value={String(rawVal ?? '')}
                  error={error}
                  onChange={(e) => onChange(key, e.target.value)}
                />
              )
          }
        }

        return (
          <div key={item.controlName} className={spanCls}>
            {renderControl()}
          </div>
        )
      })}
    </>
  )
}
