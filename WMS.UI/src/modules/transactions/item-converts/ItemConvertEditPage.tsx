import { FormEvent, useCallback, useEffect, useMemo, useRef, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { useRouteId } from '../../../hooks/useRouteId'
import { InlineFormProps } from '../../../hooks/useListFormMode'
import { useTableSort, compareValues, useRowIndexLookup } from '../../../hooks/useTableSort'
import { useDocumentNo } from '../../../hooks/useDocumentNo'
import { useDataLock } from '../../../hooks/useDataLock'
import { useFieldErrors } from '../../../hooks/useFieldErrors'
import { RowActions } from '../../../common/RowActions'
import { EditPageHeader } from '../../../common/EditPageHeader'
import { AuditHistoryModal } from '../../../common/AuditHistoryModal'
import { ResponsiveDetailTable } from '../../../common/ResponsiveDetailTable'
import { buildItemConvertDetailColumns } from '../../../common/DynamicDetailColumns'
import { WmsButton } from '../../../common/WmsButton'
import { TransactionHeaderCard } from '../../../common/TransactionHeaderCard'
import { ItemRaw, LocationRaw, PalletRaw } from '../../../types/lookups'
import { findToPalletLocationConflict, round3 } from '../shared/palletRules'
import { validateTransactionHeader } from '../shared/transactionValidation'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faQrcode, faSearch } from '@fortawesome/free-solid-svg-icons'
import { api } from '../../../api/client'
import { commonService } from '../../../api/commonService'
import { applyViewOnlyBanner } from '../../../common/viewOnly'
import { API_ENDPOINTS } from '../../../api/endpoints'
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
  isDeleted?: boolean
}

interface ItemConvertForm {
  itemConvertId: number
  companyMasterId: number
  companyName: string
  branchGodownMasterId: number
  branchGodownName: string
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

const disabledInputCls = 'disabled:cursor-not-allowed disabled:bg-slate-100 disabled:text-slate-500 dark:disabled:bg-slate-800/60 dark:disabled:text-slate-400'

export function ItemConvertEditPage({ onClose, onSaved }: InlineFormProps = {}) {
  const { numericId, isEdit, isViewMode, exitViewMode } = useRouteId()
  const navigate = useNavigate()
  const { user, getFormId } = useAuth()

  const createEmptyForm = useCallback((): ItemConvertForm => ({
    itemConvertId: 0,
    companyMasterId: user?.companyMasterId || 0,
    companyName: user?.companyName || '',
    branchGodownMasterId: user?.branchGodownMasterId || 0,
    branchGodownName: user?.branchGodownName || '',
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
  const [serverViewOnly, setIsViewOnly] = useState(false)
  const isViewOnly = serverViewOnly || isViewMode
  const [detailsLoaded, setDetailsLoaded] = useState(false)
  const [toLocationLockedByPallet, setToLocationLockedByPallet] = useState(false)
  const { handleSort, renderSortIcon, sortRows } = useTableSort<GlobalDetailRow>()

  const activeDetails = useMemo(
    () => form.itemTransferDetails.filter((d) => !d.isDeleted),
    [form.itemTransferDetails]
  )

  const sortedDetails = useMemo(
    () =>
      sortRows(activeDetails, (a, b, col) => {
        if (col === 'pendingQuantity' || col === 'quantity' || col === 'inwardQuantity') return compareValues(a[col], b[col], 'number')
        if (col === 'palletName') return compareValues(a.palletName || form.fromPalletName, b.palletName || form.fromPalletName, 'string')
        if (col === 'locationName') return compareValues(a.locationName || form.fromLocationName, b.locationName || form.fromLocationName, 'string')
        return compareValues(a[col as keyof GlobalDetailRow], b[col as keyof GlobalDetailRow], 'string')
      }),
    [activeDetails, form.fromPalletName, form.fromLocationName, sortRows]
  )
  const getOrigIdx = useRowIndexLookup(form.itemTransferDetails)
  const [alert, setAlert] = useState<{ type: 'success' | 'error' | 'warning'; message: string } | null>(null)
  const { fieldErrors, setFieldErrors, clearFieldError, scrollToFirstError } = useFieldErrors()
  const [scanTarget, setScanTarget] = useState<'fromPallet' | 'toPallet' | 'fromItem' | 'toItem' | { rowIdx: number } | null>(null)

  const handleDocNo = useCallback((docNo: number) => {
    setForm((prev) => ({ ...prev, documentNo: docNo }))
  }, [])
  const fetchDocNo = useDocumentNo('ItemConvert', isEdit, handleDocNo)
  const { checkDateLock } = useDataLock(getFormId('ItemConvert'), !isViewOnly)

  useEffect(() => {
    if (loading || serverViewOnly) return
    const lock = checkDateLock(form.documentDate)
    if (lock.locked) {
      if (isEdit) setIsViewOnly(true)
      setAlert({ type: 'warning', message: lock.message! })
    }
  }, [isEdit, loading, serverViewOnly, form.documentDate, checkDateLock])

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
    commonService
      .getById<ItemConvertForm>(API_ENDPOINTS.ITEM_CONVERTS, numericId)
      .then((res) => {
        if (!active) return
        if (res.code === 200 && res.data) {
          applyViewOnlyBanner(res, setIsViewOnly, setAlert)
          setForm({
            ...createEmptyForm(),
            ...res.data,
            companyMasterId: Number(res.data.companyMasterId || 0),
            companyName: res.data.companyName || '',
            branchGodownMasterId: Number(res.data.branchGodownMasterId || 0),
            branchGodownName: res.data.branchGodownName || '',
            godownMasterId: Number(res.data.godownMasterId || 0),
            godownName: res.data.godownName || '',
            itemTransferDetails: res.data.itemTransferDetails || [],
          })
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
      const res = await api.get<GlobalDetailRow[]>(`${API_ENDPOINTS.ITEM_CONVERTS}/item-details?${qs}`)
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

  const removeDetail = (idx: number, detail: GlobalDetailRow) => {
    setFieldErrors((prev) => {
      const next: Record<string, string> = {}
      for (const [k, v] of Object.entries(prev)) {
        if (!k.startsWith('row.')) next[k] = v
      }
      return next
    })
    if (Number(detail.itemConvertDetailsId || 0) > 0) {
      setForm((prev) => ({
        ...prev,
        itemTransferDetails: prev.itemTransferDetails.map((d, i) =>
          i === idx ? { ...d, isDeleted: true } : d
        ),
      }))
    } else {
      setForm((prev) => ({
        ...prev,
        itemTransferDetails: prev.itemTransferDetails.filter((_, i) => i !== idx),
      }))
    }
  }

  const { totalOWQty, totalIWQty } = useMemo(() => {
    let ow = 0
    let iw = 0
    for (const d of activeDetails) {
      const iwQty = Number(d.inwardQuantity || 0)
      if (iwQty > 0) {
        ow += Number(d.quantity || 0)
        iw += iwQty
      }
    }
    return { totalOWQty: round3(ow), totalIWQty: round3(iw) }
  }, [activeDetails])

  const handleSave = async (e: FormEvent) => {
    e.preventDefault()
    if (isViewOnly) return
    if (saving) return
    const dateLock = checkDateLock(form.documentDate)
    if (dateLock.locked) {
      setAlert({ type: 'warning', message: dateLock.message! })
      return
    }
    const headerError = validateTransactionHeader(form.companyMasterId, form.branchGodownMasterId, form.documentNo)
    if (headerError) {
      setAlert({ type: 'error', message: headerError })
      return
    }
    const errors: Record<string, string> = {}
    if (!form.documentDate?.trim()) {
      errors.documentDate = 'Required'
    }

    const activeRows = activeDetails.filter(
      (r) => Number(r.inwardQuantity || 0) > 0
    )
    if (activeRows.length === 0) {
      setFieldErrors(errors)
      setAlert({ type: 'error', message: 'Please Enter Atleast one Item with IW Qty greater than 0.' })
      return
    }

    for (let i = 0; i < form.itemTransferDetails.length; i++) {
      const row = form.itemTransferDetails[i]
      if (row.isDeleted) continue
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
      } else if (row.itemConvertDetailsId && row.itemConvertDetailsId > 0 && round3(iwQty) + 1e-6 < round3(usedQty)) {
        errors[`row.${i}.inwardQuantity`] = `Min ${round3(usedQty)}`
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

    const { itemTransferDetails, ...header } = form
    const saveDetails = itemTransferDetails.filter(
      (r) => Boolean(r.isDeleted) || Number(r.inwardQuantity || 0) > 0
    )
    const payload = {
      ...header,
      itemTransferDetailsJson: JSON.stringify(
        saveDetails.map((d) => ({ ...d, isDeleted: Boolean(d.isDeleted) }))
      ),
    }
    setSaving(true)
    try {
      const res = await commonService.save(API_ENDPOINTS.ITEM_CONVERTS, payload)
      if (res.code === 200) {
        if (onSaved) onSaved()
        else navigate('/transactions/item-converts', { replace: true })
      }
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
            onEditClick={!serverViewOnly ? exitViewMode : undefined}
            documentNo={form.documentNo || (isEdit ? numericId : null)}
            saving={saving}
            onCancel={() => (onClose ? onClose() : navigate('/transactions/item-converts'))}
            onHistoryClick={() => setHistoryOpen(true)}
          />
          <fieldset disabled={isViewOnly} className="min-w-0 space-y-3">
            <TransactionHeaderCard
              controller="ItemConvert"
              mode={isViewOnly ? 'view' : isEdit ? 'edit' : 'add'}
              companyName={form.companyName}
              branchName={form.branchGodownName}
              documentNo={form.documentNo}
              documentDate={form.documentDate}
              documentDateDisabled={isEdit}
              documentDateMin={fyBounds.min}
              documentDateMax={fyBounds.max}
              documentDateError={fieldErrors.documentDate}
              onDocumentDateChange={(d) => {
                const lock = checkDateLock(d)
                if (lock.locked) {
                  setAlert({ type: 'warning', message: lock.message! })
                  return
                }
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
              title="Product Details"
              bodyClassName=""
              collapsedSummary={`${activeDetails.length} item${activeDetails.length === 1 ? '' : 's'} • OW: ${totalOWQty.toFixed(3)} • IW: ${totalIWQty.toFixed(3)}`}
              headerCenter={
                <WmsButton variant="dark" icon={faSearch} disabled={isEdit} onClick={() => loadDetailsGrid()} className="px-4">
                  Get Data
                </WmsButton>
              }
            >
              <ResponsiveDetailTable
                controller="ItemConvert"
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
                mobileSummaryLeft={`Total Items (${activeDetails.length})`}
                mobileSummaryRight={`OW: ${totalOWQty.toFixed(3)} | IW: ${totalIWQty.toFixed(3)}`}
                showSrNo
                srNoWidth={20}
                columns={buildItemConvertDetailColumns({
                  getOrigIdx,
                  isSavedRow: (d) => Number(d.itemConvertDetailsId || 0) > 0,
                  errorKey: (idx, field) => `row.${idx}.${field}`,
                  totalOWQty,
                  totalIWQty,
                  fromPalletName: form.fromPalletName,
                  fromLocationName: form.fromLocationName,
                  fieldErrors,
                  clearFieldError,
                  updateRow,
                  removeDetail,
                  fetchItems,
                  fetchToPallets,
                  fetchToLocations: (d, q, pn, ps, sig) =>
                    fetchLocationsPaged(q, pn, ps, { type: 1, palletMasterId: d.toPalletMasterId || 0 }, sig),
                  onToPalletSelect: (origIdx, raw) => {
                    const hasLoc = Boolean(raw.locationMasterId && raw.locationMasterId > 0)
                    const conflict = hasLoc
                      ? findToPalletLocationConflict(
                        form.itemTransferDetails,
                        origIdx,
                        raw.palletMasterId,
                        Number(raw.locationMasterId)
                      )
                      : null
                    if (conflict) {
                      setAlert({ type: 'error', message: `Please Select Location Name as ${conflict.toLocationName}` })
                      return false
                    }
                    updateRow(origIdx, {
                      toPalletMasterId: raw.palletMasterId,
                      toPalletName: raw.palletName,
                      toLocationMasterId: raw.locationMasterId || 0,
                      toLocationName: raw.locationName || '',
                      toLocationLocked: hasLoc,
                    })
                    return true
                  },
                  onToLocationSelect: handleRowToLocationSelect,
                  onScanToItem: (rowIdx) => setScanTarget({ rowIdx }),
                })}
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
