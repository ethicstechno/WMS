import { FormEvent, useCallback, useEffect, useMemo, useRef, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { useRouteId } from '../../../hooks/useRouteId'
import { useTableSort, compareValues, useRowIndexLookup } from '../../../hooks/useTableSort'
import { useDocumentNo } from '../../../hooks/useDocumentNo'
import { useFieldErrors } from '../../../hooks/useFieldErrors'
import { useRemoveDetailRow } from '../../../hooks/useRemoveDetailRow'
import { RowActions } from '../../../common/RowActions'
import { EditPageHeader } from '../../../common/EditPageHeader'
import { AuditHistoryModal } from '../../../common/AuditHistoryModal'
import { ResponsiveDetailTable } from '../../../common/ResponsiveDetailTable'
import { WmsButton } from '../../../common/WmsButton'
import { TransactionHeaderCard } from '../../../common/TransactionHeaderCard'
import { ItemRaw, LocationRaw, PalletRaw } from '../../../types/lookups'
import { findToPalletLocationConflict, round3 } from '../shared/palletRules'
import { validateTransactionHeader } from '../shared/transactionValidation'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faQrcode, faSearch } from '@fortawesome/free-solid-svg-icons'
import { api } from '../../../api/client'
import { AlertBanner } from '../../../common/AlertBanner'
import { FormSkeleton } from '../../../common/WmsSkeleton'
import { AsyncLookupInput } from '../../../common/AsyncLookupInput'
import {
  fetchItemsPaged,
  fetchLocationsPaged,
  fetchPalletsPaged,
  lookupItemByCode,
  lookupPalletByCode,
} from '../../../common/lookupFetchers'
import { CollapsibleCard } from '../../../common/CollapsibleCard'
import { WmsInput } from '../../../common/WmsInput'
import { QrScannerModal } from '../../../common/QrScannerModal'
import { parseItemQr } from '../../../common/qrUtils'
import { getFinancialYearBounds, todayDdMmYyyy } from '../../../common/dateUtils'
import { useAuth } from '../../../contexts/AuthContext'

interface GlobalDetailRow {
  itemConvertDetailsId?: number
  itemMasterId?: number
  itemName?: string
  toItemMasterId?: number
  toItemName?: string
  batchNo?: string
  inwardBatchNo?: string
  quantity?: number
  preQuantity?: number
  preDocumentPendingQuantity?: number
  usedQuantity?: number
  inwardQuantity?: number
  pendingQuantity?: number
  unit?: string
  inwardUnit?: string
  palletMasterId?: number
  palletName?: string
  locationMasterId?: number
  locationName?: string
  toPalletMasterId?: number
  toPalletName?: string
  toLocationMasterId?: number
  toLocationName?: string
  toLocationLocked?: boolean
  divisionMasterId?: number
  divisionName?: string
  remarks?: string
}

interface ItemConvertForm {
  itemConvertId: number
  documentNo: number
  documentDate: string
  itemMasterIdHeader: number
  itemNameHeader: string
  batchNoHeader: string
  toItemMasterIdHeader: number
  toItemNameHeader: string
  toItemUnitHeader: string
  fromPalletMasterId: number
  fromPalletName: string
  fromLocationMasterId: number
  fromLocationName: string
  prevLocationName?: string
  toPalletMasterId: number
  toPalletName: string
  toLocationMasterId: number
  toLocationName: string
  godownMasterId: number
  godownName: string
  yearId?: number
  usedQuantity?: number
  itemTransferDetails: GlobalDetailRow[]
}

const disabledInputCls = 'disabled:cursor-not-allowed disabled:bg-slate-100 disabled:text-slate-500'

export function ItemConvertEditPage() {
  const { numericId, isEdit } = useRouteId()
  const navigate = useNavigate()
  const { user, getFormId } = useAuth()
  const removeDetailRow = useRemoveDetailRow()

  const createEmptyForm = useCallback((): ItemConvertForm => ({
    itemConvertId: 0,
    documentNo: 0,
    documentDate: todayDdMmYyyy(),
    itemMasterIdHeader: 0,
    itemNameHeader: '',
    batchNoHeader: '',
    toItemMasterIdHeader: 0,
    toItemNameHeader: '',
    toItemUnitHeader: '',
    fromPalletMasterId: 0,
    fromPalletName: '',
    fromLocationMasterId: 0,
    fromLocationName: '',
    prevLocationName: '',
    toPalletMasterId: 0,
    toPalletName: '',
    toLocationMasterId: 0,
    toLocationName: '',
    godownMasterId: user?.godownMasterId || 0,
    godownName: user?.godownName || '',
    itemTransferDetails: [],
  }), [user])

  const [form, setForm] = useState<ItemConvertForm>(createEmptyForm)
  const [loading, setLoading] = useState(isEdit)
  const [loadingDetails, setLoadingDetails] = useState(false)
  const [saving, setSaving] = useState(false)
  const [historyOpen, setHistoryOpen] = useState(false)
  const [isViewOnly, setIsViewOnly] = useState(false)
  const [detailsLoaded, setDetailsLoaded] = useState(false)
  const [toLocationLockedByPallet, setToLocationLockedByPallet] = useState(false)
  const { handleSort, renderSortIcon, sortRows } = useTableSort<GlobalDetailRow>()

  const sortedDetails = useMemo(
    () =>
      sortRows(form.itemTransferDetails, (a, b, col) => {
        if (col === 'pendingQuantity' || col === 'quantity' || col === 'inwardQuantity') return compareValues(a[col], b[col], 'number')
        if (col === 'palletName') return compareValues(a.palletName || form.fromPalletName, b.palletName || form.fromPalletName, 'string')
        if (col === 'locationName') return compareValues(a.locationName || form.fromLocationName, b.locationName || form.fromLocationName, 'string')
        return compareValues(a[col as keyof GlobalDetailRow], b[col as keyof GlobalDetailRow], 'string')
      }),
    [form.itemTransferDetails, form.fromPalletName, form.fromLocationName, sortRows]
  )
  const getOrigIdx = useRowIndexLookup(form.itemTransferDetails)
  const [alert, setAlert] = useState<{ type: 'success' | 'error' | 'warning'; message: string } | null>(null)
  const { fieldErrors, setFieldErrors, clearFieldError, scrollToFirstError } = useFieldErrors()
  const [scanTarget, setScanTarget] = useState<'fromPallet' | 'toPallet' | 'fromItem' | 'toItem' | { rowIdx: number } | null>(null)

  const handleDocNo = useCallback((docNo: number) => {
    setForm((prev) => ({ ...prev, documentNo: docNo }))
  }, [])
  const fetchDocNo = useDocumentNo('ItemConvert', isEdit, handleDocNo)

  useEffect(() => {
    let active = true
    setDetailsLoaded(false)
    setToLocationLockedByPallet(false)
    setAlert(null)
    setIsViewOnly(false)
    setFieldErrors({})
    setScanTarget(null)
    if (!isEdit) {
      const empty = createEmptyForm()
      setForm(empty)
      fetchDocNo(0, empty.documentDate)
      setLoading(false)
      return
    }
    setLoading(true)
    api
      .get<ItemConvertForm>(`/item-converts/${numericId}`)
      .then((res) => {
        if (!active) return
        if (res.code === 200 && res.data) {
          if (res.isViewOnly) { setIsViewOnly(true); setAlert({ type: 'warning', message: res.message || 'This record is opened in view-only mode.' }) }
          setForm({ ...createEmptyForm(), ...res.data, itemTransferDetails: res.data.itemTransferDetails || [] })
        } else {
          setAlert({ type: 'error', message: res.message || 'Item convert not found.' })
        }
      })
      .catch(() => {
        if (active) setAlert({ type: 'error', message: 'Failed to load item convert.' })
      })
      .finally(() => {
        if (active) setLoading(false)
      })
    return () => {
      active = false
    }
  }, [isEdit, numericId, createEmptyForm, fetchDocNo])

  const fetchFromPallets = (query: string, pageNumber: number, pageSize: number, signal?: AbortSignal) =>
    fetchPalletsPaged(query, pageNumber, pageSize, { type: 1, dataFlag: 1, itemMasterId: form.itemMasterIdHeader || 0, batchNo: form.batchNoHeader || '' }, signal)

  const fetchToPallets = (query: string, pageNumber: number, pageSize: number, signal?: AbortSignal) =>
    fetchPalletsPaged(query, pageNumber, pageSize, { type: 1, dataFlag: 0 }, signal)

  const fetchLocations = (query: string, pageNumber: number, pageSize: number, signal?: AbortSignal) =>
    fetchLocationsPaged(query, pageNumber, pageSize, { type: 1 }, signal)

  const fetchItems = (query: string, pageNumber: number, pageSize: number, signal?: AbortSignal) =>
    fetchItemsPaged(query, pageNumber, pageSize, 1, signal)

  const loadReqRef = useRef(0)
  const loadDetailsGrid = async (opts?: {
    palletMasterId?: number
    palletName?: string
    fromLocationMasterId?: number
    fromLocationName?: string
    itemName?: string
    batchNo?: string
    documentDate?: string
    itemMasterId?: number
  }) => {
    const palletId = opts?.palletMasterId ?? form.fromPalletMasterId
    const fallbackPalletName = opts?.palletName ?? form.fromPalletName
    const fallbackLocId = opts?.fromLocationMasterId ?? form.fromLocationMasterId
    const fallbackLocName = opts?.fromLocationName ?? form.fromLocationName
    const itemName = opts?.itemName ?? form.itemNameHeader
    const itemMasterId = opts?.itemMasterId ?? form.itemMasterIdHeader
    const batchNo = opts?.batchNo ?? form.batchNoHeader
    const docDate = opts?.documentDate ?? form.documentDate

    if (!itemMasterId && !palletId) {
      setFieldErrors((prev) => ({
        ...prev,
        fromItemHeader: 'Required (or From Pallet)',
        fromPalletHeader: 'Required (or From Item)',
      }))
      requestAnimationFrame(() => {
        document.querySelector('.wms-input-error')?.scrollIntoView({ behavior: 'smooth', block: 'center' })
      })
      return
    }
    clearFieldError('fromItemHeader')
    clearFieldError('fromPalletHeader')
    const reqId = ++loadReqRef.current
    setLoadingDetails(true)
    try {
      const qs = new URLSearchParams({
        palletMasterId: String(palletId || 0),
        itemName: itemName || '',
        fromDate: docDate || '',
        batchNo: batchNo || '',
      }).toString()
      const res = await api.get<GlobalDetailRow[]>(`/item-converts/item-details?${qs}`)
      if (reqId !== loadReqRef.current) return
      const rawRows = res.code === 200 && Array.isArray(res.data) ? res.data : []
      // autosetvalue(): copy header To Item / To Pallet / To Location into each loaded row
      const hydrated = rawRows.map((r) => ({
        ...r,
        toItemMasterId: form.toItemMasterIdHeader || r.toItemMasterId || 0,
        toItemName: form.toItemNameHeader || r.toItemName || '',
        inwardUnit: form.toItemUnitHeader || r.inwardUnit || r.unit || '',
        toPalletMasterId: form.toPalletMasterId || r.toPalletMasterId || 0,
        toPalletName: form.toPalletName || r.toPalletName || '',
        toLocationMasterId: form.toLocationMasterId || r.toLocationMasterId || 0,
        toLocationName: form.toLocationName || r.toLocationName || '',
        palletMasterId: r.palletMasterId || palletId || 0,
        palletName: r.palletName || fallbackPalletName || '',
        locationMasterId: r.locationMasterId || fallbackLocId || 0,
        locationName: r.locationName || fallbackLocName || '',
        inwardQuantity: Number(r.inwardQuantity ?? 0),
        quantity: Number(r.quantity ?? r.pendingQuantity ?? 0),
        inwardBatchNo: r.inwardBatchNo || '',
        remarks: r.remarks || '',
      }))
      setForm((prev) => ({ ...prev, itemTransferDetails: hydrated }))
      if (hydrated.length > 0 && !isEdit) {
        setDetailsLoaded(true)
      }
    } catch {
      if (reqId === loadReqRef.current) {
        setAlert({ type: 'error', message: 'Failed to load item convert details.' })
      }
    } finally {
      if (reqId === loadReqRef.current) setLoadingDetails(false)
    }
  }

  const updateRow = (idx: number, patch: Partial<GlobalDetailRow>) => {
    setForm((prev) => ({
      ...prev,
      itemTransferDetails: prev.itemTransferDetails.map((r, i) => (i === idx ? { ...r, ...patch } : r)),
    }))
  }

  const handleRowToLocationSelect = (idx: number, loc: LocationRaw) => {
    const row = form.itemTransferDetails[idx]
    if (!row.toPalletMasterId || row.toPalletMasterId <= 0) {
      setAlert({ type: 'error', message: `Please Select To Pallet first At Row ${idx + 1}.` })
      return
    }
    const conflict = findToPalletLocationConflict(form.itemTransferDetails, idx, row.toPalletMasterId, loc.locationMasterId)
    if (conflict) {
      setAlert({ type: 'error', message: `Please Select Location Name as ${conflict.toLocationName}` })
      return
    }
    updateRow(idx, { toLocationMasterId: loc.locationMasterId, toLocationName: loc.locationName })
  }

  const handleQrScan = async (code: string) => {
    const clean = code.trim()
    if (!clean) return
    if (scanTarget === 'fromPallet' || scanTarget === 'toPallet') {
      const match = await lookupPalletByCode<PalletRaw>(
        clean,
        scanTarget === 'fromPallet'
          ? { type: 1, dataFlag: 1, itemMasterId: form.itemMasterIdHeader || 0, batchNo: form.batchNoHeader || '' }
          : { type: 1, dataFlag: 0 }
      )
      if (!match) {
        setAlert({ type: 'warning', message: 'Pallet not found.' })
        return
      }
      if (scanTarget === 'fromPallet') {
        setForm((p) => ({
          ...p,
          fromPalletMasterId: match.palletMasterId,
          fromPalletName: match.palletName,
          fromLocationMasterId: match.locationMasterId || 0,
          fromLocationName: match.locationName || '',
          prevLocationName: match.prevLocationName || '',
        }))
        clearFieldError('fromPallet')
        if (match.locationMasterId) clearFieldError('fromLocation')
        await loadDetailsGrid({
          palletMasterId: match.palletMasterId,
          palletName: match.palletName,
          fromLocationMasterId: match.locationMasterId || 0,
          fromLocationName: match.locationName || '',
          itemMasterId: form.itemMasterIdHeader,
          itemName: form.itemNameHeader,
          batchNo: form.batchNoHeader,
        })
      } else {
        const hasLoc = Boolean(match.locationMasterId && match.locationMasterId > 0)
        setToLocationLockedByPallet(hasLoc)
        setForm((p) => ({
          ...p,
          toPalletMasterId: match.palletMasterId,
          toPalletName: match.palletName,
          toLocationMasterId: match.locationMasterId || 0,
          toLocationName: match.locationName || '',
        }))
        clearFieldError('toPallet')
        if (hasLoc) clearFieldError('toLocation')
      }
    } else if (scanTarget === 'fromItem' || scanTarget === 'toItem' || (scanTarget && typeof scanTarget === 'object')) {
      const parsed = parseItemQr(clean)
      if (!parsed.valid) {
        setAlert({ type: 'error', message: 'Invalid Item QR code.' })
        return
      }
      const match = await lookupItemByCode<ItemRaw>(parsed.itemCode, 1)
      if (!match) {
        setAlert({ type: 'warning', message: 'Item not found.' })
        return
      }
      if (scanTarget === 'fromItem') {
        setForm((p) => ({ ...p, itemMasterIdHeader: match.itemMasterId, itemNameHeader: match.itemName, batchNoHeader: parsed.itemBatch || p.batchNoHeader }))
      } else if (scanTarget === 'toItem') {
        setForm((p) => ({ ...p, toItemMasterIdHeader: match.itemMasterId, toItemNameHeader: match.itemName, toItemUnitHeader: match.unit || '' }))
      } else {
        clearFieldError(`row.${scanTarget.rowIdx}.toItem`)
        updateRow(scanTarget.rowIdx, { toItemMasterId: match.itemMasterId, toItemName: match.itemName, inwardUnit: match.unit || '' })
      }
    }
  }

  const sourceLocked = isEdit || detailsLoaded
  const fyBounds = isEdit ? getFinancialYearBounds(form.yearId) : {}

  const removeDetail = (idx: number, detail: GlobalDetailRow) =>
    removeDetailRow({
      endpoint: '/item-converts/details',
      rowCount: form.itemTransferDetails.length,
      detailId: detail.itemConvertDetailsId,
      setAlert,
      onRemoved: () => {
        setFieldErrors((prev) => {
          const next: Record<string, string> = {}
          for (const [k, v] of Object.entries(prev)) {
            if (!k.startsWith('row.')) next[k] = v
          }
          return next
        })
        setForm((prev) => ({
          ...prev,
          itemTransferDetails: prev.itemTransferDetails.filter((_, i) => i !== idx),
        }))
      },
    })

  const { totalOWQty, totalIWQty } = useMemo(() => {
    let ow = 0
    let iw = 0
    for (const d of form.itemTransferDetails) {
      const iwQty = Number(d.inwardQuantity || 0)
      if (iwQty > 0) {
        ow += Number(d.quantity || 0)
        iw += iwQty
      }
    }
    return { totalOWQty: round3(ow), totalIWQty: round3(iw) }
  }, [form.itemTransferDetails])

  const handleSave = async (e: FormEvent) => {
    e.preventDefault()
    if (isViewOnly) return
    if (saving) return
    const headerError = validateTransactionHeader(user?.companyMasterId, user?.branchGodownMasterId, form.documentNo)
    if (headerError) {
      setAlert({ type: 'error', message: headerError })
      return
    }
    const errors: Record<string, string> = {}
    if (!form.documentDate?.trim()) {
      errors.documentDate = 'Required'
    }

    const activeRows = form.itemTransferDetails.filter(
      (r) => Number(r.inwardQuantity || 0) > 0
    )
    if (activeRows.length === 0) {
      setFieldErrors(errors)
      setAlert({ type: 'error', message: 'Please Enter Atleast one Item with IW Qty greater than 0.' })
      return
    }

    for (let i = 0; i < form.itemTransferDetails.length; i++) {
      const row = form.itemTransferDetails[i]
      if (Number(row.inwardQuantity || 0) <= 0) continue
      const qty = Number(row.quantity || 0)
      const iwQty = Number(row.inwardQuantity || 0)
      const pendingQty = Number(row.pendingQuantity || 0)
      const preQty = Number(row.preQuantity || 0)
      const preDocPending = Number(row.preDocumentPendingQuantity || 0)
      const usedQty = Number(row.usedQuantity || 0)

      if (qty <= 0) {
        errors[`row.${i}.quantity`] = 'Must be > 0'
      } else if (row.itemConvertDetailsId && row.itemConvertDetailsId > 0) {
        const maxQty = round3(preQty + preDocPending)
        if (qty > maxQty + 1e-6) {
          errors[`row.${i}.quantity`] = `Max ${maxQty}`
        }
      } else if (qty > round3(pendingQty) + 1e-6) {
        errors[`row.${i}.quantity`] = `Max ${round3(pendingQty)}`
      }
      if (!row.toItemMasterId || row.toItemMasterId <= 0) {
        errors[`row.${i}.toItem`] = 'Required'
      }
      if (iwQty <= 0) {
        errors[`row.${i}.inwardQuantity`] = 'Must be > 0'
      } else if (row.itemConvertDetailsId && row.itemConvertDetailsId > 0 && iwQty < usedQty) {
        errors[`row.${i}.inwardQuantity`] = `Min ${usedQty}`
      }
      if (!String(row.inwardBatchNo ?? '').trim()) {
        errors[`row.${i}.inwardBatchNo`] = 'Required'
      }
      if (!row.toPalletMasterId || row.toPalletMasterId <= 0) {
        errors[`row.${i}.toPallet`] = 'Required'
      }
      if (!row.toLocationMasterId || row.toLocationMasterId <= 0) {
        errors[`row.${i}.toLocation`] = 'Required'
      }
    }

    if (Object.keys(errors).length > 0) {
      setFieldErrors(errors)
      setAlert(null)
      setIsViewOnly(false)
      scrollToFirstError()
      return
    }
    setFieldErrors({})

    setSaving(true)
    try {
      const res = await api.post('/item-converts', { ...form, itemTransferDetails: activeRows })
      if (res.code === 200) navigate('/transactions/item-converts', { replace: true })
      else setAlert({ type: 'error', message: res.message || 'Failed to save item convert.' })
    } catch {
      setAlert({ type: 'error', message: 'Unable to save item convert. Please try again.' })
    } finally {
      setSaving(false)
    }
  }

  return (
    <form onSubmit={handleSave} noValidate className="space-y-3">
      {alert && <AlertBanner type={alert.type} message={alert.message} onClose={() => setAlert(null)} />}

      {loading ? (
        <FormSkeleton fields={8} showTable tableColumns={16} tableRows={6} />
      ) : (
        <>
          <EditPageHeader
            controller="ItemConvert"
            fallbackTitle="Item Convert"
            isEdit={isEdit}
            isViewOnly={isViewOnly}
            documentNo={form.documentNo || (isEdit ? numericId : null)}
            saving={saving}
            onCancel={() => navigate('/transactions/item-converts')}
            onHistoryClick={() => setHistoryOpen(true)}
          />
          <fieldset disabled={isViewOnly} className="min-w-0 space-y-3">
            <TransactionHeaderCard
              companyName={user?.companyName || ''}
              branchName={user?.branchGodownName || ''}
              documentNo={form.documentNo}
              documentDate={form.documentDate}
              documentDateDisabled={isEdit}
              documentDateMin={fyBounds.min}
              documentDateMax={fyBounds.max}
              documentDateError={fieldErrors.documentDate}
              onDocumentDateChange={(d) => {
                clearFieldError('documentDate')
                setForm((p) => ({ ...p, documentDate: d }))
                fetchDocNo(0, d)
                if (!isEdit && (form.fromPalletMasterId > 0 || form.itemMasterIdHeader > 0)) {
                  loadDetailsGrid({ documentDate: d })
                }
              }}
              collapsedSummary={
                [
                  form.documentNo ? `#${form.documentNo}` : '',
                  form.documentDate,
                  form.fromPalletName,
                  form.toPalletName ? `→ ${form.toPalletName}` : '',
                ]
                  .filter(Boolean)
                  .join(' • ')
              }
              fromItem={{
                value: form.itemNameHeader,
                disabled: sourceLocked,
                error: fieldErrors.fromItemHeader,
                fetchPaged: fetchItems,
                onSelect: (opt) => {
                  setForm((p) => ({ ...p, itemMasterIdHeader: opt.raw.itemMasterId, itemNameHeader: opt.raw.itemName }))
                  clearFieldError('fromItemHeader')
                  clearFieldError('fromPalletHeader')
                },
                onClear: () => setForm((p) => ({ ...p, itemMasterIdHeader: 0, itemNameHeader: '' })),
                onQrClick: () => setScanTarget('fromItem'),
              }}
              fromPallet={{
                value: form.fromPalletName,
                disabled: sourceLocked,
                error: fieldErrors.fromPalletHeader,
                fetchPaged: fetchFromPallets,
                onSelect: (opt) => {
                  setForm((p) => ({ ...p, fromPalletMasterId: opt.raw.palletMasterId, fromPalletName: opt.raw.palletName, fromLocationMasterId: opt.raw.locationMasterId || 0, fromLocationName: opt.raw.locationName || '', prevLocationName: opt.raw.prevLocationName || '', itemTransferDetails: [] }))
                  clearFieldError('fromItemHeader')
                  clearFieldError('fromPalletHeader')
                },
                onClear: () => {
                  loadReqRef.current++
                  setLoadingDetails(false)
                  setForm((p) => ({ ...p, fromPalletMasterId: 0, fromPalletName: '', fromLocationMasterId: 0, fromLocationName: '', prevLocationName: '', itemTransferDetails: [] }))
                },
                onQrClick: () => setScanTarget('fromPallet'),
              }}
              fromLocation={{ value: form.fromLocationName, prevValue: form.prevLocationName }}
              toItem={{
                value: form.toItemNameHeader,
                disabled: isEdit,
                fetchPaged: fetchItems,
                onSelect: (opt) => setForm((p) => ({ ...p, toItemMasterIdHeader: opt.raw.itemMasterId, toItemNameHeader: opt.raw.itemName, toItemUnitHeader: opt.raw.unit || '' })),
                onClear: () => setForm((p) => ({ ...p, toItemMasterIdHeader: 0, toItemNameHeader: '', toItemUnitHeader: '' })),
                onQrClick: () => setScanTarget('toItem'),
              }}
              toPallet={{
                value: form.toPalletName,
                disabled: isEdit,
                fetchPaged: fetchToPallets,
                onSelect: (opt) => {
                  const hasLoc = Boolean(opt.raw.locationMasterId && opt.raw.locationMasterId > 0)
                  setToLocationLockedByPallet(hasLoc)
                  setForm((p) => ({ ...p, toPalletMasterId: opt.raw.palletMasterId, toPalletName: opt.raw.palletName, toLocationMasterId: opt.raw.locationMasterId || 0, toLocationName: opt.raw.locationName || '' }))
                },
                onClear: () => {
                  setToLocationLockedByPallet(false)
                  setForm((p) => ({ ...p, toPalletMasterId: 0, toPalletName: '', toLocationMasterId: 0, toLocationName: '' }))
                },
                onQrClick: () => setScanTarget('toPallet'),
              }}
              toLocation={{
                value: form.toLocationName,
                disabled: isEdit || toLocationLockedByPallet,
                fetchPaged: fetchLocations,
                onSelect: (opt) => setForm((p) => ({ ...p, toLocationMasterId: opt.raw.locationMasterId, toLocationName: opt.raw.locationName })),
                onClear: () => setForm((p) => ({ ...p, toLocationMasterId: 0, toLocationName: '' })),
              }}
              batchNo={{
                value: form.batchNoHeader,
                disabled: sourceLocked,
                onChange: (val) => setForm({ ...form, batchNoHeader: val }),
              }}
            />

            <CollapsibleCard
              title="Item Convert Details"
              bodyClassName=""
              collapsedSummary={`${form.itemTransferDetails.length} item${form.itemTransferDetails.length === 1 ? '' : 's'} • OW: ${totalOWQty.toFixed(3)} • IW: ${totalIWQty.toFixed(3)}`}
              headerCenter={
                <WmsButton variant="dark" icon={faSearch} disabled={isEdit} onClick={() => loadDetailsGrid()} className="px-4">
                  Get Data
                </WmsButton>
              }
            >
              <ResponsiveDetailTable
                rows={sortedDetails}
                rowKey={(d) => {
                  const id = Number(d.itemConvertDetailsId || 0)
                  return id > 0 ? `id-${id}` : `idx-${getOrigIdx(d)}`
                }}
                loading={loadingDetails}
                tableClassName="min-w-[1820px]"
                onSort={handleSort}
                renderSortIcon={renderSortIcon}
                emptyTitle="No stock items loaded"
                emptyHint='Click "Get Data" to load available stock items.'
                mobileSummaryLeft={`Total Items (${form.itemTransferDetails.length})`}
                mobileSummaryRight={`OW: ${totalOWQty.toFixed(3)} | IW: ${totalIWQty.toFixed(3)}`}
                columns={[
                  {
                    key: 'itemName',
                    header: 'Item Name',
                    sortKey: 'itemName',
                    sticky: 'left',
                    mobile: 'primary',
                    headerClassName: 'min-w-[260px]',
                    cellClassName: 'font-medium text-slate-800',
                    footer: () => 'Total',
                    render: (d) => d.itemName,
                  },
                  {
                    key: 'pendingQuantity',
                    header: 'Stock Qty',
                    sortKey: 'pendingQuantity',
                    align: 'right',
                    headerClassName: 'min-w-[90px]',
                    cellClassName: 'tabular-nums text-slate-600',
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
                      const isSavedRow = Number(d.itemConvertDetailsId || 0) > 0
                      return (
                        <AsyncLookupInput<ItemRaw>
                          label=""
                          value={d.toItemName || ''}
                          disabled={rowUsed || isSavedRow}
                          minChars={1}
                          error={fieldErrors[`row.${origIdx}.toItem`]}
                          fetchPaged={fetchItems}
                          onSelect={(opt) => {
                            clearFieldError(`row.${origIdx}.toItem`)
                            updateRow(origIdx, { toItemMasterId: opt.raw.itemMasterId, toItemName: opt.raw.itemName, inwardUnit: opt.raw.unit || '' })
                          }}
                          onClear={() => updateRow(origIdx, { toItemMasterId: 0, toItemName: '', inwardUnit: '' })}
                          onQrClick={() => setScanTarget({ rowIdx: origIdx })}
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
                      return (
                        <WmsInput
                          type="number"
                          step="any"
                          value={Number(d.quantity ?? 0)}
                          disabled={Number(d.usedQuantity || 0) > 0}
                          error={fieldErrors[`row.${origIdx}.quantity`]}
                          onChange={(e) => {
                            clearFieldError(`row.${origIdx}.quantity`)
                            updateRow(origIdx, { quantity: Number(e.target.value) })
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
                    cellClassName: 'text-slate-500',
                    render: (d) => d.unit,
                  },
                  {
                    key: 'batchNo',
                    header: 'OW BatchNo',
                    sortKey: 'batchNo',
                    headerClassName: 'min-w-[100px]',
                    cellClassName: 'text-slate-600',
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
                      return (
                        <WmsInput
                          type="number"
                          step="any"
                          value={Number(d.inwardQuantity ?? 0)}
                          disabled={Number(d.usedQuantity || 0) > 0}
                          error={fieldErrors[`row.${origIdx}.inwardQuantity`]}
                          onChange={(e) => {
                            clearFieldError(`row.${origIdx}.inwardQuantity`)
                            updateRow(origIdx, { inwardQuantity: Number(e.target.value) })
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
                    cellClassName: 'text-slate-500',
                    render: (d) => d.inwardUnit || '',
                  },
                  {
                    key: 'inwardBatchNo',
                    header: 'IW BatchNo',
                    sortKey: 'inwardBatchNo',
                    headerClassName: 'min-w-[120px]',
                    render: (d) => {
                      const origIdx = getOrigIdx(d)
                      return (
                        <div>
                          <input
                            type="text"
                            value={d.inwardBatchNo || ''}
                            disabled={Number(d.usedQuantity || 0) > 0}
                            onChange={(e) => {
                              clearFieldError(`row.${origIdx}.inwardBatchNo`)
                              updateRow(origIdx, { inwardBatchNo: e.target.value })
                            }}
                            className={`wms-input ${fieldErrors[`row.${origIdx}.inwardBatchNo`] ? 'wms-input-error' : ''}`}
                          />
                          {fieldErrors[`row.${origIdx}.inwardBatchNo`] && <span className="wms-field-error">{fieldErrors[`row.${origIdx}.inwardBatchNo`]}</span>}
                        </div>
                      )
                    },
                  },
                  {
                    key: 'palletName',
                    header: 'From Pallet',
                    sortKey: 'palletName',
                    headerClassName: 'min-w-[110px]',
                    cellClassName: 'text-slate-600',
                    render: (d) => d.palletName || form.fromPalletName || '—',
                  },
                  {
                    key: 'locationName',
                    header: 'From Location',
                    sortKey: 'locationName',
                    headerClassName: 'min-w-[130px]',
                    cellClassName: 'text-slate-600',
                    render: (d) => d.locationName || form.fromLocationName || '—',
                  },
                  {
                    key: 'toPalletName',
                    header: 'To Pallet',
                    sortKey: 'toPalletName',
                    mobile: 'full',
                    headerClassName: 'min-w-[155px]',
                    render: (d) => {
                      const origIdx = getOrigIdx(d)
                      return (
                        <AsyncLookupInput<PalletRaw>
                          label=""
                          value={d.toPalletName || ''}
                          disabled={Number(d.usedQuantity || 0) > 0}
                          minChars={1}
                          error={fieldErrors[`row.${origIdx}.toPallet`]}
                          fetchPaged={fetchToPallets}
                          onSelect={(opt) => {
                            const hasLoc = Boolean(opt.raw.locationMasterId && opt.raw.locationMasterId > 0)
                            const conflict = hasLoc
                              ? findToPalletLocationConflict(
                                form.itemTransferDetails,
                                origIdx,
                                opt.raw.palletMasterId,
                                Number(opt.raw.locationMasterId)
                              )
                              : null
                            if (conflict) {
                              setAlert({ type: 'error', message: `Please Select Location Name as ${conflict.toLocationName}` })
                              return
                            }
                            clearFieldError(`row.${origIdx}.toPallet`)
                            if (hasLoc) clearFieldError(`row.${origIdx}.toLocation`)
                            updateRow(origIdx, {
                              toPalletMasterId: opt.raw.palletMasterId,
                              toPalletName: opt.raw.palletName,
                              toLocationMasterId: opt.raw.locationMasterId || 0,
                              toLocationName: opt.raw.locationName || '',
                              toLocationLocked: hasLoc,
                            })
                          }}
                          onClear={() =>
                            updateRow(origIdx, {
                              toPalletMasterId: 0,
                              toPalletName: '',
                              toLocationMasterId: 0,
                              toLocationName: '',
                              toLocationLocked: false,
                            })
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
                      return (
                        <AsyncLookupInput<LocationRaw>
                          label=""
                          value={d.toLocationName || ''}
                          disabled={Number(d.usedQuantity || 0) > 0 || !d.toPalletMasterId || Boolean(d.toLocationLocked)}
                          minChars={1}
                          error={fieldErrors[`row.${origIdx}.toLocation`]}
                          fetchPaged={(q, pn, ps, sig) => fetchLocationsPaged(q, pn, ps, { type: 1, palletMasterId: d.toPalletMasterId || 0 }, sig)}
                          onSelect={(opt) => {
                            clearFieldError(`row.${origIdx}.toLocation`)
                            handleRowToLocationSelect(origIdx, opt.raw)
                          }}
                          onClear={() => updateRow(origIdx, { toLocationMasterId: 0, toLocationName: '' })}
                        />
                      )
                    },
                  },
                  {
                    key: 'divisionName',
                    header: 'Division',
                    sortKey: 'divisionName',
                    headerClassName: 'min-w-[90px]',
                    cellClassName: 'text-slate-600',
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
                          onChange={(e) => updateRow(origIdx, { remarks: e.target.value })}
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
                      const isSavedRow = Number(d.itemConvertDetailsId || 0) > 0
                      if (!isSavedRow || rowUsed) return null
                      const origIdx = getOrigIdx(d)
                      return <RowActions onDelete={() => removeDetail(origIdx, d)} />
                    },
                  },
                ]}
              />
            </CollapsibleCard>

          </fieldset>
        </>
      )}

      <QrScannerModal
        open={scanTarget !== null}
        title={
          scanTarget === 'fromPallet'
            ? 'Scan From Pallet QR'
            : scanTarget === 'toPallet'
              ? 'Scan To Pallet QR'
              : scanTarget === 'fromItem'
                ? 'Scan From Item QR'
                : scanTarget === 'toItem' || (scanTarget && typeof scanTarget === 'object')
                  ? 'Scan To Item QR'
                  : 'Scan QR Code'
        }
        onClose={() => setScanTarget(null)}
        onScan={handleQrScan}
      />
      <AuditHistoryModal
        open={historyOpen}
        formId={getFormId('ItemConvert')}
        recordId={numericId}
        title={`Item Convert${form.documentNo ? ` #${form.documentNo}` : ''}`}
        onClose={() => setHistoryOpen(false)}
      />
    </form>
  )
}
