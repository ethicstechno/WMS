import type { ReactNode } from 'react'
import { AsyncLookupInput, type LookupOption, type LookupPagedResult } from './AsyncLookupInput'
import { CollapsibleCard } from './CollapsibleCard'
import { LookupSelect } from './LookupSelect'
import { WmsInput } from './WmsInput'
import { fromInputDate, toInputDate } from './dateUtils'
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
          className="mt-0.5 truncate text-[11px] font-medium text-slate-500"
          title={`${field.captionLabel || 'Prev'}: ${field.captionValue}`}
        >
          {field.captionLabel || 'Prev'}: <span className="text-slate-700">{field.captionValue}</span>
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
            className="truncate text-[10px] font-medium text-slate-500"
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
  const row1Fields: ReactNode[] = []
  const row2Fields: ReactNode[] = []

  // Col 3–6 pairings so vertical pairs stay directly aligned:
  // - Division above Category (SR/PRAJW)
  // - From Item/Pallet/Location above To Item/Pallet/Location (LT/PT/IC/ICP)
  // - Advice No above Advice Category (ML)

  if (adviceNo) {
    row1Fields.push(
      <WmsInput
        key="adviceNo"
        label={adviceNo.label ?? 'Advice No'}
        value={adviceNo.value}
        placeholder={adviceNo.placeholder}
        required={adviceNo.required}
        disabled={adviceNo.disabled}
        error={adviceNo.error}
        wrapperClassName="col-span-2 md:col-span-1"
        onChange={(e) => adviceNo.onChange(e.target.value)}
      />
    )
  }
  if (partyLookup) row1Fields.push(<LookupWithQr key="partyLookup" field={partyLookup} defaultLabel="Party Name" />)

  if (division) {
    row1Fields.push(
      <div key="division" className="col-span-2 min-w-0 md:col-span-1">
        <LookupSelect
          label={division.label ?? 'Division'}
          value={division.value}
          initialLabel={division.initialLabel}
          apiType={division.apiType}
          formId={division.formId}
          required={division.required}
          disabled={division.disabled}
          error={division.error}
          onChange={division.onChange}
        />
      </div>
    )
  }

  if (fromItem) row1Fields.push(<LookupWithQr key="fromItem" field={fromItem} defaultLabel="From Item" />)
  if (fromPallet) row1Fields.push(<LookupWithQr key="fromPallet" field={fromPallet} defaultLabel="From Pallet" />)
  if (fromLocation) row1Fields.push(<ReadonlyLocation key="fromLocation" field={fromLocation} />)
  if (pallet && !partyLookup) row1Fields.push(<LookupWithQr key="pallet" field={pallet} defaultLabel="Pallet" />)
  if (location) row1Fields.push(<LookupWithQr key="location" field={location} defaultLabel="Location" />)
  if (item) row1Fields.push(<LookupWithQr key="item" field={item} defaultLabel="Item" />)
  if (pallet && partyLookup) row1Fields.push(<LookupWithQr key="pallet-ml" field={pallet} defaultLabel="Pallet" />)
  if (batchNo) {
    row1Fields.push(
      <WmsInput
        key="batchNo"
        label={batchNo.label ?? 'Batch No'}
        value={batchNo.value}
        placeholder={batchNo.placeholder}
        required={batchNo.required}
        disabled={batchNo.disabled}
        error={batchNo.error}
        wrapperClassName="col-span-2 md:col-span-1"
        onChange={(e) => batchNo.onChange(e.target.value)}
      />
    )
  }
  if (party) {
    row1Fields.push(
      <div key="party" className="col-span-2 min-w-0 md:col-span-1">
        <LookupSelect
          label={party.label ?? 'Party'}
          value={party.value}
          initialLabel={party.initialLabel}
          apiType={party.apiType}
          formId={party.formId}
          required={party.required}
          disabled={party.disabled}
          error={party.error}
          onChange={party.onChange}
        />
      </div>
    )
  }
  if (godownName !== undefined && !division) {
    row1Fields.push(<WmsInput key="godown-r1" label="Godown" readOnly disabled value={godownName} wrapperClassName="col-span-2 md:col-span-1" />)
  }

  // Row 2 paired directly under Row 1
  if (category) {
    row2Fields.push(
      <div key="category" className="col-span-2 min-w-0 md:col-span-1">
        <LookupSelect
          label={category.label ?? 'Category'}
          value={category.value}
          initialLabel={category.initialLabel}
          apiType={category.apiType}
          formId={category.formId}
          required={category.required}
          disabled={category.disabled}
          error={category.error}
          onChange={category.onChange}
        />
      </div>
    )
  }
  if (godownName !== undefined && division) {
    row2Fields.push(<WmsInput key="godown-r2" label="Godown" readOnly disabled value={godownName} wrapperClassName="col-span-2 md:col-span-1" />)
  }
  if (toItem) row2Fields.push(<LookupWithQr key="toItem" field={toItem} defaultLabel="To Item" />)
  if (toPallet) row2Fields.push(<LookupWithQr key="toPallet" field={toPallet} defaultLabel="To Pallet" />)
  if (toLocation) row2Fields.push(<LookupWithQr key="toLocation" field={toLocation} defaultLabel="To Location" />)
  if (dateRange) {
    row2Fields.push(
      <div key="dateRange" className="col-span-2 grid w-full min-w-0 grid-cols-2 gap-2 md:col-span-1">
        <WmsInput
          type="date"
          label="From Date"
          required={dateRange.required !== false}
          disabled={dateRange.disabled}
          value={toInputDate(dateRange.fromDate)}
          error={dateRange.fromError}
          onChange={(e) => dateRange.onFromChange(fromInputDate(e.target.value))}
          className="px-1.5 sm:px-3"
        />
        <WmsInput
          type="date"
          label="To Date"
          required={dateRange.required !== false}
          disabled={dateRange.disabled}
          value={toInputDate(dateRange.toDate)}
          error={dateRange.toError}
          onChange={(e) => dateRange.onToChange(fromInputDate(e.target.value))}
          className="px-1.5 sm:px-3"
        />
      </div>
    )
  }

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
        <WmsInput label="Company" readOnly disabled value={companyName} wrapperClassName="order-[-4] col-span-2 md:col-span-1 xl:order-none" />
        <WmsInput
          type="number"
          label="Document No"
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
        <WmsInput label="Branch" readOnly disabled value={branchName} wrapperClassName="order-[-3] col-span-2 md:col-span-1 xl:order-none" />
        <WmsInput
          type="date"
          label="Document Date"
          required={documentDateRequired}
          disabled={documentDateDisabled}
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
