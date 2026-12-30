import { AsyncLookupInput, type LookupPagedResult } from './AsyncLookupInput'
import { type DetailColumn } from './ResponsiveDetailTable'
import { RowActions } from './RowActions'
import { WmsInput } from './WmsInput'
import type { ItemRaw, LocationRaw, PalletRaw } from '../types/lookups'
import type { DropDownKeyValue } from '../api/types'

export interface ReceiptDetailRowBase {
  itemMasterId?: number
  itemName?: string
  batchNo?: string
  quantity: number
  unit?: string
  palletMasterId?: number
  palletName?: string
  locationMasterId?: number
  locationName?: string
  locationLocked?: boolean
  batchStatus?: string
  remarks?: string
  usedQuantity?: number
}

export interface ReceiptItemOption {
  itemMasterId: number
  itemCode?: string
  itemName: string
  unit?: string
}

export interface ReceiptDetailColumnsParams<TRow extends ReceiptDetailRowBase> {
  getOrigIdx: (row: TRow) => number
  totalQty: number
  fieldErrors: Record<string, string>
  clearFieldError: (key: string) => void
  updateDetail: (idx: number, patch: Partial<TRow>) => void
  cloneDetail?: (idx: number, row: TRow) => void
  addRowAfter?: (idx: number) => void
  removeDetail: (idx: number, row: TRow) => void
  batchStatuses: DropDownKeyValue[]
  fetchItems: (q: string, pn: number, ps: number, sig?: AbortSignal) => Promise<LookupPagedResult<ReceiptItemOption>>
  fetchPallets: (q: string, pn: number, ps: number, sig?: AbortSignal) => Promise<LookupPagedResult<PalletRaw>>
  fetchLocations: (row: TRow, q: string, pn: number, ps: number, sig?: AbortSignal) => Promise<LookupPagedResult<LocationRaw>>
  handleRowItemSelect: (idx: number, item: ReceiptItemOption) => void
  applyRowPallet: (idx: number, pallet: PalletRaw) => void
  applyRowLocation: (idx: number, loc: LocationRaw) => void
  onScanPallet: (idx: number) => void
  onScanLocation: (idx: number) => void
}

/**
 * Shared dynamic column builder for Transaction Detail Grids (`ResponsiveDetailTable`).
 * Column caption, visibility, sequence, width, and freeze are automatically controlled
 * by `src/common/controlSettings/*.json` via `ResponsiveDetailTable`'s `controller` prop.
 */
export function buildReceiptDetailColumns<TRow extends ReceiptDetailRowBase>({
  getOrigIdx,
  totalQty,
  fieldErrors,
  clearFieldError,
  updateDetail,
  cloneDetail,
  addRowAfter,
  removeDetail,
  batchStatuses,
  fetchItems,
  fetchPallets,
  fetchLocations,
  handleRowItemSelect,
  applyRowPallet,
  applyRowLocation,
  onScanPallet,
  onScanLocation,
}: ReceiptDetailColumnsParams<TRow>): DetailColumn<TRow>[] {
  return [
    {
      key: 'itemName',
      header: 'Item Name',
      required: true,
      sortKey: 'itemName',
      mobile: 'primary',
      headerClassName: 'min-w-[210px]',
      cellClassName: 'min-w-[210px]',
      footer: () => 'Total',
      render: (d) => {
        const origIdx = getOrigIdx(d)
        const rowLocked = Number(d.usedQuantity || 0) > 0
        return (
          <AsyncLookupInput<ReceiptItemOption>
            label=""
            value={d.itemName || ''}
            disabled={rowLocked}
            minChars={0}
            dropdownMode
            placeholder="Search item name or code..."
            fetchPaged={fetchItems}
            onSelect={(opt) => {
              handleRowItemSelect(origIdx, opt.raw)
              clearFieldError(`row_${origIdx}_item`)
            }}
            error={fieldErrors[`row_${origIdx}_item`]}
          />
        )
      },
    },
    {
      key: 'batchNo',
      header: 'Batch No',
      required: true,
      sortKey: 'batchNo',
      headerClassName: 'min-w-[115px]',
      render: (d) => {
        const origIdx = getOrigIdx(d)
        const rowLocked = Number(d.usedQuantity || 0) > 0
        return (
          <WmsInput
            value={d.batchNo || ''}
            disabled={rowLocked}
            error={fieldErrors[`row_${origIdx}_batchNo`]}
            onChange={(e) => {
              updateDetail(origIdx, { batchNo: e.target.value } as Partial<TRow>)
              clearFieldError(`row_${origIdx}_batchNo`)
            }}
            className="md:w-24"
          />
        )
      },
    },
    {
      key: 'quantity',
      header: 'Qty',
      required: true,
      sortKey: 'quantity',
      align: 'right',
      headerClassName: 'min-w-[82px]',
      footerClassName: 'tabular-nums',
      footer: () => totalQty.toFixed(3),
      mobileLabel: (d) => (d.unit ? `Qty (${d.unit})` : 'Qty'),
      render: (d) => {
        const origIdx = getOrigIdx(d)
        const rowLocked = Number(d.usedQuantity || 0) > 0
        return (
          <WmsInput
            type="number"
            step="any"
            value={d.quantity}
            disabled={rowLocked}
            error={fieldErrors[`row_${origIdx}_quantity`]}
            onChange={(e) => {
              updateDetail(origIdx, { quantity: Number(e.target.value) } as Partial<TRow>)
              clearFieldError(`row_${origIdx}_quantity`)
            }}
            className="md:w-20"
          />
        )
      },
    },
    {
      key: 'unit',
      header: 'Unit',
      sortKey: 'unit',
      mobile: 'hide',
      headerClassName: 'min-w-[52px]',
      cellClassName: 'text-slate-500 dark:text-slate-400',
      render: (d) => d.unit,
    },
    {
      key: 'palletName',
      header: 'Pallet',
      required: true,
      sortKey: 'palletName',
      mobile: 'full',
      headerClassName: 'min-w-[155px]',
      cellClassName: 'min-w-[155px]',
      render: (d) => {
        const origIdx = getOrigIdx(d)
        const rowLocked = Number(d.usedQuantity || 0) > 0
        return (
          <AsyncLookupInput<PalletRaw>
            label=""
            value={d.palletName || ''}
            disabled={rowLocked}
            minChars={1}
            fetchPaged={fetchPallets}
            onSelect={(opt) => {
              applyRowPallet(origIdx, opt.raw)
              clearFieldError(`row_${origIdx}_pallet`)
              if (opt.raw.locationMasterId) clearFieldError(`row_${origIdx}_location`)
            }}
            onClear={() =>
              updateDetail(origIdx, {
                palletMasterId: 0,
                palletName: '',
                locationMasterId: 0,
                locationName: '',
                locationLocked: false,
              } as Partial<TRow>)
            }
            error={fieldErrors[`row_${origIdx}_pallet`]}
            onQrClick={() => onScanPallet(origIdx)}
            qrTitle="Scan Row Pallet QR"
            hideQrWhenDisabled
          />
        )
      },
    },
    {
      key: 'locationName',
      header: 'Location',
      required: true,
      sortKey: 'locationName',
      mobile: 'full',
      headerClassName: 'min-w-[155px]',
      cellClassName: 'min-w-[155px]',
      render: (d) => {
        const origIdx = getOrigIdx(d)
        const rowLocLocked = Number(d.usedQuantity || 0) > 0 || Boolean(d.locationLocked)
        return (
          <AsyncLookupInput<LocationRaw>
            label=""
            value={d.locationName || ''}
            disabled={rowLocLocked}
            minChars={1}
            fetchPaged={(q, pn, ps, sig) => fetchLocations(d, q, pn, ps, sig)}
            onSelect={(opt) => {
              applyRowLocation(origIdx, opt.raw)
              clearFieldError(`row_${origIdx}_location`)
            }}
            onClear={() => updateDetail(origIdx, { locationMasterId: 0, locationName: '' } as Partial<TRow>)}
            error={fieldErrors[`row_${origIdx}_location`]}
            onQrClick={() => onScanLocation(origIdx)}
            qrTitle="Scan Row Location QR"
            hideQrWhenDisabled
          />
        )
      },
    },
    {
      key: 'batchStatus',
      header: 'Status',
      sortKey: 'batchStatus',
      headerClassName: 'min-w-[96px]',
      render: (d) => {
        const origIdx = getOrigIdx(d)
        return (
          <WmsInput
            type="select"
            value={d.batchStatus === 'Please Select' ? '' : d.batchStatus || ''}
            onChange={(e) => updateDetail(origIdx, { batchStatus: e.target.value } as Partial<TRow>)}
            options={batchStatuses.map((b) => ({
              value: String(b.value) === '0' ? '' : b.displayName,
              label: b.displayName,
            }))}
            className="md:min-w-[92px]"
          />
        )
      },
    },
    {
      key: 'remarks',
      header: 'Remarks',
      sortKey: 'remarks',
      headerClassName: 'min-w-[120px]',
      render: (d) => {
        const origIdx = getOrigIdx(d)
        return (
          <WmsInput
            type="textarea"
            rows={1}
            maxLength={250}
            value={d.remarks || ''}
            onChange={(e) => updateDetail(origIdx, { remarks: e.target.value } as Partial<TRow>)}
            className="md:w-28"
          />
        )
      },
    },
    {
      key: 'action',
      header: 'Action',
      align: 'right',
      sticky: 'right',
      mobile: 'action',
      headerClassName: 'w-24',
      render: (d) => {
        const rowLocked = Number(d.usedQuantity || 0) > 0
        if (rowLocked) return null
        const origIdx = getOrigIdx(d)
        return (
          <RowActions
            onClone={cloneDetail ? () => cloneDetail(origIdx, d) : undefined}
            onAdd={addRowAfter ? () => addRowAfter(origIdx) : undefined}
            onDelete={() => removeDetail(origIdx, d)}
          />
        )
      },
    },
  ]
}

export interface ItemConvertDetailRowBase {
  itemName?: string
  pendingQuantity?: number
  toItemMasterId?: number
  toItemName?: string
  quantity?: number
  unit?: string
  batchNo?: string
  inwardQuantity?: number
  inwardUnit?: string
  inwardBatchNo?: string
  palletName?: string
  locationName?: string
  toPalletMasterId?: number
  toPalletName?: string
  toLocationMasterId?: number
  toLocationName?: string
  toLocationLocked?: boolean
  divisionName?: string
  remarks?: string
  usedQuantity?: number
}

export interface ItemConvertDetailColumnsParams<TRow extends ItemConvertDetailRowBase> {
  getOrigIdx: (row: TRow) => number
  isSavedRow: (row: TRow) => boolean
  errorKey: (idx: number, field: string) => string
  totalOWQty: number
  totalIWQty: number
  fromPalletName?: string
  fromLocationName?: string
  fieldErrors: Record<string, string>
  clearFieldError: (key: string) => void
  updateRow: (idx: number, patch: Partial<TRow>) => void
  removeDetail: (idx: number, row: TRow) => void
  fetchItems: (q: string, pn: number, ps: number, sig?: AbortSignal) => Promise<LookupPagedResult<ItemRaw>>
  fetchToPallets: (q: string, pn: number, ps: number, sig?: AbortSignal) => Promise<LookupPagedResult<PalletRaw>>
  fetchToLocations: (row: TRow, q: string, pn: number, ps: number, sig?: AbortSignal) => Promise<LookupPagedResult<LocationRaw>>
  onToPalletSelect: (idx: number, pallet: PalletRaw) => boolean
  onToLocationSelect: (idx: number, loc: LocationRaw) => void
  onScanToItem: (idx: number) => void
}

/**
 * Shared dynamic column builder for Item Convert & Item Convert (PRAJW) detail grids.
 * Preserves each page's own conflict checks, saved-row locks, error key prefix, and QR scanning.
 */
export function buildItemConvertDetailColumns<TRow extends ItemConvertDetailRowBase>({
  getOrigIdx,
  isSavedRow,
  errorKey,
  totalOWQty,
  totalIWQty,
  fromPalletName,
  fromLocationName,
  fieldErrors,
  clearFieldError,
  updateRow,
  removeDetail,
  fetchItems,
  fetchToPallets,
  fetchToLocations,
  onToPalletSelect,
  onToLocationSelect,
  onScanToItem,
}: ItemConvertDetailColumnsParams<TRow>): DetailColumn<TRow>[] {
  return [
    {
      key: 'itemName',
      header: 'Item Name',
      required: true,
      sortKey: 'itemName',
      sticky: 'left',
      mobile: 'primary',
      headerClassName: 'min-w-[260px]',
      cellClassName: 'font-medium text-slate-800 dark:text-slate-100',
      footer: () => 'Total',
      render: (d) => d.itemName,
    },
    {
      key: 'pendingQuantity',
      header: 'Stock Qty',
      sortKey: 'pendingQuantity',
      align: 'right',
      headerClassName: 'min-w-[90px]',
      cellClassName: 'tabular-nums text-slate-600 dark:text-slate-300',
      render: (d) => Number(d.pendingQuantity || 0).toFixed(3),
    },
    {
      key: 'toItemName',
      header: 'To Item',
      sortKey: 'toItemName',
      mobile: 'full',
      headerClassName: 'min-w-[260px]',
      render: (d) => {
        const origIdx = getOrigIdx(d)
        const rowUsed = Number(d.usedQuantity || 0) > 0
        const ek = errorKey(origIdx, 'toItem')
        return (
          <AsyncLookupInput<ItemRaw>
            label=""
            value={d.toItemName || ''}
            disabled={rowUsed || isSavedRow(d)}
            minChars={1}
            error={fieldErrors[ek]}
            fetchPaged={fetchItems}
            onSelect={(opt) => {
              clearFieldError(ek)
              updateRow(origIdx, {
                toItemMasterId: opt.raw.itemMasterId,
                toItemName: opt.raw.itemName,
                inwardUnit: opt.raw.unit || '',
              } as Partial<TRow>)
            }}
            onClear={() =>
              updateRow(origIdx, { toItemMasterId: 0, toItemName: '', inwardUnit: '' } as Partial<TRow>)
            }
            onQrClick={() => onScanToItem(origIdx)}
            qrTitle="Scan To Item QR"
            hideQrWhenDisabled
          />
        )
      },
    },
    {
      key: 'quantity',
      header: 'OW Qty',
      sortKey: 'quantity',
      align: 'right',
      headerClassName: 'min-w-[100px]',
      footerClassName: 'tabular-nums',
      footer: () => totalOWQty.toFixed(3),
      mobileLabel: (d) => (d.unit ? `OW Qty (${d.unit})` : 'OW Qty'),
      render: (d) => {
        const origIdx = getOrigIdx(d)
        const ek = errorKey(origIdx, 'quantity')
        return (
          <WmsInput
            type="number"
            step="any"
            value={Number(d.quantity ?? 0)}
            disabled={Number(d.usedQuantity || 0) > 0}
            error={fieldErrors[ek]}
            onChange={(e) => {
              clearFieldError(ek)
              updateRow(origIdx, { quantity: Number(e.target.value) } as Partial<TRow>)
            }}
          />
        )
      },
    },
    {
      key: 'unit',
      header: 'OW Unit',
      sortKey: 'unit',
      mobile: 'hide',
      headerClassName: 'min-w-[75px]',
      cellClassName: 'text-slate-500 dark:text-slate-400',
      render: (d) => d.unit,
    },
    {
      key: 'batchNo',
      header: 'OW BatchNo',
      sortKey: 'batchNo',
      headerClassName: 'min-w-[100px]',
      cellClassName: 'text-slate-600 dark:text-slate-300',
      render: (d) => d.batchNo || '—',
    },
    {
      key: 'inwardQuantity',
      header: 'IW Qty',
      sortKey: 'inwardQuantity',
      align: 'right',
      headerClassName: 'min-w-[100px]',
      footerClassName: 'tabular-nums',
      footer: () => totalIWQty.toFixed(3),
      mobileLabel: (d) => (d.inwardUnit ? `IW Qty (${d.inwardUnit})` : 'IW Qty'),
      render: (d) => {
        const origIdx = getOrigIdx(d)
        const ek = errorKey(origIdx, 'inwardQuantity')
        return (
          <WmsInput
            type="number"
            step="any"
            value={Number(d.inwardQuantity ?? 0)}
            disabled={Number(d.usedQuantity || 0) > 0}
            error={fieldErrors[ek]}
            onChange={(e) => {
              clearFieldError(ek)
              updateRow(origIdx, { inwardQuantity: Number(e.target.value) } as Partial<TRow>)
            }}
          />
        )
      },
    },
    {
      key: 'inwardUnit',
      header: 'IW Unit',
      sortKey: 'inwardUnit',
      mobile: 'hide',
      headerClassName: 'min-w-[75px]',
      cellClassName: 'text-slate-500 dark:text-slate-400',
      render: (d) => d.inwardUnit || '',
    },
    {
      key: 'inwardBatchNo',
      header: 'IW BatchNo',
      sortKey: 'inwardBatchNo',
      headerClassName: 'min-w-[120px]',
      render: (d) => {
        const origIdx = getOrigIdx(d)
        const ek = errorKey(origIdx, 'inwardBatchNo')
        return (
          <div>
            <input
              type="text"
              value={d.inwardBatchNo || ''}
              disabled={Number(d.usedQuantity || 0) > 0}
              onChange={(e) => {
                clearFieldError(ek)
                updateRow(origIdx, { inwardBatchNo: e.target.value } as Partial<TRow>)
              }}
              className={`wms-input${fieldErrors[ek] ? ' wms-input-error' : ''}`}
            />
            {fieldErrors[ek] && <p className="wms-field-error">{fieldErrors[ek]}</p>}
          </div>
        )
      },
    },
    {
      key: 'palletName',
      header: 'From Pallet',
      sortKey: 'palletName',
      headerClassName: 'min-w-[110px]',
      cellClassName: 'text-slate-600 dark:text-slate-300',
      render: (d) => d.palletName || fromPalletName || '—',
    },
    {
      key: 'locationName',
      header: 'From Location',
      sortKey: 'locationName',
      headerClassName: 'min-w-[130px]',
      cellClassName: 'text-slate-600 dark:text-slate-300',
      render: (d) => d.locationName || fromLocationName || '—',
    },
    {
      key: 'toPalletName',
      header: 'To Pallet',
      sortKey: 'toPalletName',
      mobile: 'full',
      headerClassName: 'min-w-[155px]',
      render: (d) => {
        const origIdx = getOrigIdx(d)
        const ek = errorKey(origIdx, 'toPallet')
        const locEk = errorKey(origIdx, 'toLocation')
        return (
          <AsyncLookupInput<PalletRaw>
            label=""
            value={d.toPalletName || ''}
            disabled={Number(d.usedQuantity || 0) > 0}
            minChars={1}
            error={fieldErrors[ek]}
            fetchPaged={fetchToPallets}
            onSelect={(opt) => {
              if (!onToPalletSelect(origIdx, opt.raw)) return
              clearFieldError(ek)
              if (opt.raw.locationMasterId && opt.raw.locationMasterId > 0) clearFieldError(locEk)
            }}
            onClear={() =>
              updateRow(origIdx, {
                toPalletMasterId: 0,
                toPalletName: '',
                toLocationMasterId: 0,
                toLocationName: '',
                toLocationLocked: false,
              } as Partial<TRow>)
            }
          />
        )
      },
    },
    {
      key: 'toLocationName',
      header: 'To Location',
      sortKey: 'toLocationName',
      mobile: 'full',
      headerClassName: 'min-w-[155px]',
      render: (d) => {
        const origIdx = getOrigIdx(d)
        const ek = errorKey(origIdx, 'toLocation')
        return (
          <AsyncLookupInput<LocationRaw>
            label=""
            value={d.toLocationName || ''}
            disabled={Number(d.usedQuantity || 0) > 0 || !d.toPalletMasterId || Boolean(d.toLocationLocked)}
            minChars={1}
            error={fieldErrors[ek]}
            fetchPaged={(q, pn, ps, sig) => fetchToLocations(d, q, pn, ps, sig)}
            onSelect={(opt) => {
              clearFieldError(ek)
              onToLocationSelect(origIdx, opt.raw)
            }}
            onClear={() => updateRow(origIdx, { toLocationMasterId: 0, toLocationName: '' } as Partial<TRow>)}
          />
        )
      },
    },
    {
      key: 'divisionName',
      header: 'Division',
      sortKey: 'divisionName',
      headerClassName: 'min-w-[90px]',
      cellClassName: 'text-slate-600 dark:text-slate-300',
      render: (d) => d.divisionName || '—',
    },
    {
      key: 'remarks',
      header: 'Remarks',
      sortKey: 'remarks',
      mobile: 'full',
      headerClassName: 'min-w-[170px]',
      render: (d) => {
        const origIdx = getOrigIdx(d)
        return (
          <WmsInput
            type="textarea"
            rows={1}
            maxLength={250}
            value={d.remarks || ''}
            onChange={(e) => updateRow(origIdx, { remarks: e.target.value } as Partial<TRow>)}
            className="md:min-w-[140px]"
          />
        )
      },
    },
    {
      key: 'action',
      header: 'Action',
      align: 'right',
      sticky: 'right',
      mobile: 'action',
      headerClassName: 'w-14',
      render: (d) => {
        const rowUsed = Number(d.usedQuantity || 0) > 0
        if (!isSavedRow(d) || rowUsed) return null
        const origIdx = getOrigIdx(d)
        return <RowActions onDelete={() => removeDetail(origIdx, d)} />
      },
    },
  ]
}
