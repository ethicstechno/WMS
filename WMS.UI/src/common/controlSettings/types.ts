/**
 * Trimmed EthicsConnect-style ControlSetting schema tailored for WMS.
 * Only fields actually used by WMS UI are included (no unused DB audit columns).
 *
 * When a backend ControlSettingMaster API is added later, return the same
 * ControlSettingItem[] shape from `index.ts` — no page changes required.
 */

export type FormMode = 'add' | 'edit' | 'view'

export type ControlSettingPage = 'LIST' | 'ADD' | 'EDIT' | 'VIEW' | 'DETAIL' | 'ALLOCATION'

export type ControlType =
  | 'TextBox'
  | 'Password'
  | 'Dropdown'
  | 'Lookup'
  | 'Date'
  | 'DateTime'
  | 'Number'
  | 'CheckBox'
  | 'TextArea'
  | 'MultiSelect'
  | 'ButtonGroup'

export interface ControlSettingItem {
  controlName: string
  controlType: ControlType
  fieldName: string
  fieldCaption: string
  sectionName?: string
  placeholder?: string
  lookupSource?: string
  maxLength?: number
  displayOrder: number
  /** List view: column px width. Form view: grid span (1 or 2). */
  columnWidth?: number
  isVisible: boolean
  isEditable: boolean
  /** Optional so Transaction fields with dynamic rules keep each page's own required default. */
  isMandatory?: boolean
  isSortable?: boolean
  isFilterable?: boolean
  isSearchable?: boolean
  isFrozen?: boolean
}

export interface ControlSettingListMeta {
  searchPlaceholder?: string
  showExport?: boolean
  exportLabel?: string
  addLabel?: string
}

export interface ControlSettingHeaderMeta {
  title?: string
  showHistory?: boolean
  historyLabel?: string
  submitLabel?: string
  cancelLabel?: string
  editLabel?: string
}

export interface ControlSettingFormJson {
  formId: number
  controller: string
  header?: ControlSettingHeaderMeta
  list?: ControlSettingListMeta
  pages: Partial<Record<ControlSettingPage, ControlSettingItem[]>>
}

/**
 * Critical system fields that must remain visible to prevent accidental hiding.
 */
export const LOCKED_VISIBLE_FIELDS = new Set<string>([
  'companyName',
  'branchName',
  'documentNo',
  'documentDate',
])
