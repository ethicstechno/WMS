import type { ReactNode } from 'react'
import { AsyncLookupInput, type LookupOption, type LookupPagedResult } from './AsyncLookupInput'
import { CollapsibleCard } from './CollapsibleCard'
import { LookupSelect } from './LookupSelect'
import { WmsInput } from './WmsInput'
import { fromInputDate, toInputDate } from './dateUtils'
import { type FormMode } from './controlSettings/types'
import { sortByOrder, useControlSetting } from '../hooks/useControlSetting'
import type { ItemRaw, LocationRaw, PalletRaw, PartyRaw } from '../types/lookups'

export interface HeaderTextField {
  label?: string
  value: string
  placeholder?: string
  required?: boolean
  disabled?: boolean
  error?: string
  onChange: (value: string) => void
}

export interface HeaderSelectField {
  label?: string
  value: string | number
  initialLabel?: string
  apiType: string
  formId: number
  required?: boolean
  disabled?: boolean
  error?: string
  onChange: (value: string) => void
}

export interface HeaderLookupField<T> {
  label?: string
  value: string
  placeholder?: string
  required?: boolean
  disabled?: boolean
  minChars?: number
  error?: string
  fetchPaged: (query: string, pageNumber: number, pageSize: number, signal?: AbortSignal) => Promise<LookupPagedResult<T>>
  onSelect: (opt: LookupOption<T>) => void
  onClear: () => void
  qrTitle?: string
  qrDisabled?: boolean
  onQrClick?: () => void
  /** Optional caption shown below the input (e.g. Prev Location on Material Loading) */
  captionLabel?: string
  captionValue?: string
}

export interface HeaderReadonlyLocationField {
  label?: string
  value: string
  prevValue?: string
  error?: string
}

export interface HeaderDateRangeField {
  label?: string
  fromDate: string
  toDate: string
  required?: boolean
  disabled?: boolean
  fromError?: string
  toError?: string
  onFromChange: (date: string) => void
  onToChange: (date: string) => void
}

export interface TransactionHeaderCardProps {
  /** Optional controller name to enable UI-only field overrides from controlSettings/*.json */
  controller?: string
  /** Optional form mode ('add' | 'edit' | 'view') for mode-aware UI overrides */
  mode?: FormMode
  title?: string
  collapsedSummary?: ReactNode

  // Always-visible fields: Row 1 (Company | Document No), Row 2 (Branch | Document Date)
  companyName?: string
  branchName?: string
  documentNo: string | number
  documentDate: string
  documentDateRequired?: boolean
  documentDateDisabled?: boolean
  documentDateMin?: string
  documentDateMax?: string
  documentDateError?: string
  onDocumentDateChange: (nextDate: string) => void

  // Optional fields — pass prop to show, omit to hide (each form controls its own disabled state)
  adviceNo?: HeaderTextField
  partyLookup?: HeaderLookupField<PartyRaw>
  fromItem?: HeaderLookupField<ItemRaw>
  item?: HeaderLookupField<ItemRaw>
  fromPallet?: HeaderLookupField<PalletRaw>
  pallet?: HeaderLookupField<PalletRaw>
  location?: HeaderLookupField<LocationRaw>
  fromLocation?: HeaderReadonlyLocationField
  division?: HeaderSelectField
  toItem?: HeaderLookupField<ItemRaw>
  batchNo?: HeaderTextField
  toPallet?: HeaderLookupField<PalletRaw>
  toLocation?: HeaderLookupField<LocationRaw>
  category?: HeaderSelectField
  dateRange?: HeaderDateRangeField
  godownName?: string
  party?: HeaderSelectField
  children?: ReactNode
}

function LookupWithQr<T>({
  field,
  defaultLabel,
}: {
  field: HeaderLookupField<T>
  defaultLabel: string
}) {
  return (
    <div className="col-span-2 min-w-0 md:col-span-1">
      <AsyncLookupInput<T>
        label={field.label ?? defaultLabel}
        value={field.value}
        placeholder={field.placeholder}
        required={field.required}
        disabled={field.disabled}
        minChars={field.minChars ?? 1}
        error={field.error}
        fetchPaged={field.fetchPaged}
        onSelect={field.onSelect}
        onClear={field.onClear}
        onQrClick={field.onQrClick}
        qrTitle={field.qrTitle}
        qrDisabled={field.qrDisabled}
      />
      {field.captionValue && (
        <p
          className="mt-0.5 truncate text-[11px] font-medium text-slate-500 dark:text-slate-400"
          title={`${field.captionLabel || 'Prev'}: ${field.captionValue}`}
        >
          {field.captionLabel || 'Prev'}: <span className="text-slate-700 dark:text-slate-200">{field.captionValue}</span>
        </p>
      )}
    </div>
  )
}

function ReadonlyLocation({ field }: { field: HeaderReadonlyLocationField }) {
  return (
    <WmsInput
      label={field.label ?? 'From Location'}
      readOnly
      value={field.value}
      error={field.error}
      wrapperClassName="col-span-2 md:col-span-1"
      labelRight={
        field.prevValue ? (
          <span
            className="truncate text-[10px] font-medium text-slate-500 dark:text-slate-400"
            title={`Prev Location: ${field.prevValue}`}
          >
            Prev: {field.prevValue}
          </span>
        ) : undefined
      }
    />
  )
}

/**
 * Shared Transaction Header card for all 7 Transaction Edit pages.
 * Single flat 6-column grid (no separate 2-col block):
 * Row 1: Company | Document No | up to 4 page fields
 * Row 2: Branch  | Document Date | remaining page fields
 */
export function TransactionHeaderCard({
  controller,
  mode,
  title = 'Header Details',
  collapsedSummary,
  companyName = '',
  branchName = '',
  documentNo,
  documentDate,
  documentDateRequired = true,
  documentDateDisabled = false,
  documentDateMin,
  documentDateMax,
  documentDateError,
  onDocumentDateChange,
  adviceNo,
  partyLookup,
  fromItem,
  item,
  fromPallet,
  pallet,
  location,
  fromLocation,
  division,
  toItem,
  batchNo,
  toPallet,
  toLocation,
  category,
  dateRange,
  godownName,
  party,
  children,
}: TransactionHeaderCardProps) {
  const { getField } = useControlSetting(controller, mode)
  const companyCfg = getField('companyName', { label: 'Company', visible: true, disabled: true })
  const docNoCfg = getField('documentNo', { label: 'Document No', visible: true, disabled: true })
  const branchCfg = getField('branchName', { label: 'Branch', visible: true, disabled: true })
  const docDateCfg = getField('documentDate', {
    label: 'Document Date',
    visible: true,
    required: documentDateRequired,
    disabled: documentDateDisabled,
  })

  type OrderedNode = { order?: number; node: ReactNode }
  const row1Entries: OrderedNode[] = []
  const row2Entries: OrderedNode[] = []

  const pushLookup = <T,>(
    target: OrderedNode[],
    fieldKey: string,
    defaultLabel: string,
    field?: HeaderLookupField<T>,
    reactKey = fieldKey
  ) => {
    if (!field) return
    const cfg = getField(fieldKey, {
      label: field.label ?? defaultLabel,
      placeholder: field.placeholder,
      required: field.required,
      disabled: field.disabled,
    })
    if (!cfg.visible) return
    target.push({
      order: cfg.order,
      node: (
        <LookupWithQr
          key={reactKey}
          field={{ ...field, label: cfg.label, placeholder: cfg.placeholder, required: cfg.required, disabled: cfg.disabled }}
          defaultLabel={defaultLabel}
        />
      ),
    })
  }

  const pushSelect = (
    target: OrderedNode[],
    fieldKey: string,
    defaultLabel: string,
    field?: HeaderSelectField
  ) => {
    if (!field) return
    const cfg = getField(fieldKey, {
      label: field.label ?? defaultLabel,
      required: field.required,
      disabled: field.disabled,
    })
    if (!cfg.visible) return
    target.push({
      order: cfg.order,
      node: (
        <div key={fieldKey} className="col-span-2 min-w-0 md:col-span-1">
          <LookupSelect
            label={cfg.label ?? defaultLabel}
            value={field.value}
            initialLabel={field.initialLabel}
            apiType={field.apiType}
            formId={field.formId}
            required={cfg.required}
            disabled={cfg.disabled}
            error={field.error}
            onChange={field.onChange}
          />
        </div>
      ),
    })
  }

  const pushText = (
    target: OrderedNode[],
    fieldKey: string,
    defaultLabel: string,
    field?: HeaderTextField
  ) => {
    if (!field) return
    const cfg = getField(fieldKey, {
      label: field.label ?? defaultLabel,
      placeholder: field.placeholder,
      required: field.required,
      disabled: field.disabled,
    })
    if (!cfg.visible) return
    target.push({
      order: cfg.order,
      node: (
        <WmsInput
          key={fieldKey}
          label={cfg.label}
          value={field.value}
          placeholder={cfg.placeholder}
          required={cfg.required}
          disabled={cfg.disabled}
          error={field.error}
          wrapperClassName="col-span-2 md:col-span-1"
          onChange={(e) => field.onChange(e.target.value)}
        />
      ),
    })
  }

  const pushGodown = (target: OrderedNode[], reactKey: string) => {
    const cfg = getField('godownName', { label: 'Godown', disabled: true })
    if (!cfg.visible) return
    target.push({
      order: cfg.order,
      node: <WmsInput key={reactKey} label={cfg.label} readOnly disabled value={godownName ?? ''} wrapperClassName="col-span-2 md:col-span-1" />,
    })
  }

  // Col 3–6 pairings so vertical pairs stay directly aligned:
  // - Division above Category (SR/PRAJW)
  // - From Item/Pallet/Location above To Item/Pallet/Location (LT/PT/IC/ICP)
  // - Advice No above Advice Category (ML)

  pushText(row1Entries, 'adviceNo', 'Advice No', adviceNo)
  pushLookup(row1Entries, 'partyLookup', 'Party Name', partyLookup)
  pushSelect(row1Entries, 'division', 'Division', division)
  pushLookup(row1Entries, 'fromItem', 'From Item', fromItem)
  pushLookup(row1Entries, 'fromPallet', 'From Pallet', fromPallet)
  if (fromLocation) {
    const cfg = getField('fromLocation', { label: fromLocation.label ?? 'From Location' })
    if (cfg.visible) row1Entries.push({ order: cfg.order, node: <ReadonlyLocation key="fromLocation" field={{ ...fromLocation, label: cfg.label }} /> })
  }
  if (!partyLookup) pushLookup(row1Entries, 'pallet', 'Pallet', pallet)
  pushLookup(row1Entries, 'location', 'Location', location)
  pushLookup(row1Entries, 'item', 'Item', item)
  if (partyLookup) pushLookup(row1Entries, 'pallet', 'Pallet', pallet, 'pallet-ml')
  if (!item) pushText(row1Entries, 'batchNo', 'Batch No', batchNo)
  pushSelect(row1Entries, 'party', 'Party', party)
  const placeGodownInRow2 = godownName !== undefined && (Boolean(division) || Boolean(fromLocation && toLocation))
  if (godownName !== undefined && !placeGodownInRow2) pushGodown(row1Entries, 'godown-r1')

  // Row 2 paired directly under Row 1
  pushSelect(row2Entries, 'category', 'Category', category)
  if (placeGodownInRow2) pushGodown(row2Entries, 'godown-r2')
  if (item) pushText(row2Entries, 'batchNo', 'Batch No', batchNo)
  pushLookup(row2Entries, 'toItem', 'To Item', toItem)
  pushLookup(row2Entries, 'toPallet', 'To Pallet', toPallet)
  pushLookup(row2Entries, 'toLocation', 'To Location', toLocation)
  if (dateRange) {
    const cfg = getField('dateRange', { required: dateRange.required !== false, disabled: dateRange.disabled })
    if (cfg.visible) {
      row2Entries.push({
        order: cfg.order,
        node: (
          <div key="dateRange" className="col-span-2 grid w-full min-w-0 grid-cols-2 gap-2 md:col-span-1">
            <WmsInput
              type="date"
              label="From Date"
              required={cfg.required}
              disabled={cfg.disabled}
              value={toInputDate(dateRange.fromDate)}
              error={dateRange.fromError}
              onChange={(e) => dateRange.onFromChange(fromInputDate(e.target.value))}
              className="px-1.5 sm:px-3"
            />
            <WmsInput
              type="date"
              label="To Date"
              required={cfg.required}
              disabled={cfg.disabled}
              value={toInputDate(dateRange.toDate)}
              error={dateRange.toError}
              onChange={(e) => dateRange.onToChange(fromInputDate(e.target.value))}
              className="px-1.5 sm:px-3"
            />
          </div>
        ),
      })
    }
  }

  const row1Fields = sortByOrder(row1Entries, (e) => e.order).map((e) => e.node)
  const row2Fields = sortByOrder(row2Entries, (e) => e.order).map((e) => e.node)

  // Balance Row 1 & Row 2 evenly (8 fields -> 4-4, 10 -> 5-5, 11 -> 6-5, 12 -> 6-6)
  // while keeping paired columns (Division/Category, From/To, Advice No/Advice Category) locked together.
  const totalExtras = row1Fields.length + row2Fields.length
  const extrasPerRow = Math.min(4, Math.max(2, Math.ceil(totalExtras / 2)))
  const balancedRow1 = row1Fields.slice(0, extrasPerRow)
  const overflowToRow2 = row1Fields.slice(extrasPerRow)
  const balancedRow2 = [...row2Fields, ...overflowToRow2]
  const totalCols = Math.min(6, 2 + Math.max(extrasPerRow, balancedRow1.length))
  const row1Padding = Math.max(0, totalCols - 2 - balancedRow1.length)
  const xlGridColsClass =
    totalCols <= 4
      ? 'xl:grid-cols-4'
      : totalCols === 5
        ? 'xl:grid-cols-5'
        : 'xl:grid-cols-6'

  return (
    <CollapsibleCard
      title={title}
      bodyClassName="px-3 py-2.5 sm:px-3.5 sm:py-3"
      collapsedSummary={collapsedSummary}
    >
      <div className={`grid grid-cols-2 gap-x-2 gap-y-2 sm:gap-x-3 sm:gap-y-2.5 md:grid-cols-3 lg:grid-cols-4 ${xlGridColsClass}`}>
        {/* Row 1 (xl): Company | Document No | balanced extras. Mobile/Tablet/Laptop: Company, Branch, Doc No | Doc Date, then extras */}
        <WmsInput label={companyCfg.label} readOnly disabled value={companyName} wrapperClassName="order-[-4] col-span-2 md:col-span-1 xl:order-none" />
        <WmsInput
          type="number"
          label={docNoCfg.label}
          readOnly
          disabled
          value={documentNo}
          wrapperClassName="order-[-2] xl:order-none"
          className="text-left"
        />
        {balancedRow1}
        {Array.from({ length: row1Padding }).map((_, i) => (
          <div key={`pad-${i}`} className="hidden xl:block" />
        ))}

        {/* Row 2 (xl): Branch | Document Date | balanced extras */}
        <WmsInput label={branchCfg.label} readOnly disabled value={branchName} wrapperClassName="order-[-3] col-span-2 md:col-span-1 xl:order-none" />
        <WmsInput
          type="date"
          label={docDateCfg.label}
          required={docDateCfg.required}
          disabled={docDateCfg.disabled}
          min={documentDateMin}
          max={documentDateMax}
          value={toInputDate(documentDate)}
          error={documentDateError}
          wrapperClassName="order-[-1] xl:order-none"
          onChange={(e) => onDocumentDateChange(fromInputDate(e.target.value))}
        />
        {balancedRow2}
        {children}
      </div>
    </CollapsibleCard>
  )
}
