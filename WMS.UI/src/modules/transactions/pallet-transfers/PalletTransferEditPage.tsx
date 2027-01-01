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
import { TransactionHeaderCard } from '../../../common/TransactionHeaderCard'
import { ItemRaw, LocationRaw, PalletRaw } from '../../../types/lookups'
import { round3 } from '../shared/palletRules'
import { validateTransactionHeader } from '../shared/transactionValidation'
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
  select?: boolean
  palletTransferDetailsId?: number
  itemMasterId?: number
  itemName?: string
  batchNo?: string
  quantity?: number
  preQuantity?: number
  preDocumentPendingQuantity?: number
  pendingQuantity?: number
  usedQuantity?: number
  unit?: string
  divisionName?: string
  remarks?: string
  isDeleted?: boolean
}

interface PalletTransferForm {
  palletTransferId: number
  companyMasterId: number
  companyName: string
  branchGodownMasterId: number
  branchGodownName: string
  documentNo: number
  documentDate: string
  itemMasterIdHeader: number
  itemNameHeader: string
  batchNoHeader: string
  fromPalletMasterId: number
  fromPalletName: string
  toPalletMasterId: number
  toPalletName: string
  fromLocationMasterId: number
  fromLocationName: string
  prevLocationName?: string
  toLocationMasterId: number
  toLocationName: string
  godownMasterId: number
  godownName: string
  yearId?: number
  usedQuantity?: number
  itemTransferDetails: GlobalDetailRow[]
}

export function PalletTransferEditPage({ onClose, onSaved }: InlineFormProps = {}) {
  const { numericId, isEdit, isViewMode, exitViewMode } = useRouteId()
  const navigate = useNavigate()
  const { user, getFormId } = useAuth()

  const godownMasterId = user?.godownMasterId || 0
  const godownName = user?.godownName || ''
  const createEmptyForm = useCallback((): PalletTransferForm => ({
    palletTransferId: 0,
    companyMasterId: user?.companyMasterId || 0,
    companyName: user?.companyName || '',
    branchGodownMasterId: user?.branchGodownMasterId || 0,
    branchGodownName: user?.branchGodownName || '',
    documentNo: 0,
    documentDate: todayDdMmYyyy(),
    itemMasterIdHeader: 0,
    itemNameHeader: '',
    batchNoHeader: '',
    fromPalletMasterId: 0,
    fromPalletName: '',
    toPalletMasterId: 0,
    toPalletName: '',
    fromLocationMasterId: 0,
    fromLocationName: '',
    prevLocationName: '',
    toLocationMasterId: 0,
    toLocationName: '',
    godownMasterId,
    godownName,
    itemTransferDetails: [],
  }), [godownMasterId, godownName, user])

  const [form, setForm] = useState<PalletTransferForm>(createEmptyForm)
  const [loading, setLoading] = useState(isEdit)
  const [loadingDetails, setLoadingDetails] = useState(false)
  const [detailsLoaded, setDetailsLoaded] = useState(false)
  const [toLocationLockedByPallet, setToLocationLockedByPallet] = useState(false)
  const [saving, setSaving] = useState(false)
  const [historyOpen, setHistoryOpen] = useState(false)
  const [serverViewOnly, setIsViewOnly] = useState(false)
  const isViewOnly = serverViewOnly || isViewMode
  const [alert, setAlert] = useState<{ type: 'success' | 'error' | 'warning'; message: string } | null>(null)
  const { fieldErrors, setFieldErrors, clearFieldError, scrollToFirstError } = useFieldErrors()
  const [itemNameMain, setItemNameMain] = useState('')
  const { handleSort, renderSortIcon, sortRows } = useTableSort<GlobalDetailRow>()

  const activeDetails = useMemo(
    () => form.itemTransferDetails.filter((d) => !d.isDeleted),
    [form.itemTransferDetails]
  )

  const sortedDetails = useMemo(
    () =>
      sortRows(activeDetails, (a, b, col) => {
        if (col === 'pendingQuantity' || col === 'quantity') return compareValues(a[col], b[col], 'number')
        return compareValues(a[col as keyof GlobalDetailRow], b[col as keyof GlobalDetailRow], 'string')
      }),
    [activeDetails, sortRows]
  )
  const getOrigIdx = useRowIndexLookup(form.itemTransferDetails)
  const [scanTarget, setScanTarget] = useState<'fromPallet' | 'toPallet' | 'itemHeader' | 'itemMain' | null>(null)

  const autoCheckMatchingRows = (itemMasterId: number, batchNo?: string) => {
    const cleanBatch = (batchNo ?? '').trim().toLowerCase()
    const matched = form.itemTransferDetails.some(
      (r) =>
        Number(r.itemMasterId || 0) === itemMasterId &&
        (!cleanBatch || (r.batchNo || '').trim().toLowerCase() === cleanBatch)
    )
    if (!matched) {
      setAlert({ type: 'warning', message: 'No matching row found for this item.' })
      return
    }
    setForm((prev) => ({
      ...prev,
      itemTransferDetails: prev.itemTransferDetails.map((r) => {
        const sameItem = Number(r.itemMasterId || 0) === itemMasterId
        const sameBatch = !cleanBatch || (r.batchNo || '').trim().toLowerCase() === cleanBatch
        if (sameItem && sameBatch) {
          return { ...r, select: true, quantity: Number(r.quantity || 0) > 0 ? r.quantity : Number(r.pendingQuantity ?? 0) }
        }
        return r
      }),
    }))
  }

  const fetchDocNoBase = useDocumentNo('PalletTransfer', isEdit, (docNo) => {
    setForm((prev) => ({ ...prev, documentNo: docNo }))
  })
  const fetchDocNo = useCallback((docDate: string) => fetchDocNoBase(0, docDate), [fetchDocNoBase])
  const { checkDateLock } = useDataLock(getFormId('PalletTransfer'), !isViewOnly)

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
    setItemNameMain('')
    setAlert(null)
    setIsViewOnly(false)
    setFieldErrors({})
    setScanTarget(null)
    if (!isEdit) {
      const empty = createEmptyForm()
      setForm(empty)
      fetchDocNo(empty.documentDate)
      setLoading(false)
      return
    }
    setLoading(true)
    commonService
      .getById<PalletTransferForm>(API_ENDPOINTS.PALLET_TRANSFERS, numericId)
      .then((res) => {
        if (!active) return
        if (res.code === 200 && res.data) {
          applyViewOnlyBanner(res, setIsViewOnly, setAlert)
          const rows = (res.data.itemTransferDetails || []).map((r) => ({ ...r, select: true }))
          setForm({
            ...createEmptyForm(),
            ...res.data,
            companyMasterId: Number(res.data.companyMasterId || 0),
            companyName: res.data.companyName || '',
            branchGodownMasterId: Number(res.data.branchGodownMasterId || 0),
            branchGodownName: res.data.branchGodownName || '',
            godownMasterId: Number(res.data.godownMasterId || 0),
            godownName: res.data.godownName || '',
            itemTransferDetails: rows,
          })
        } else {
          setAlert({ type: 'error', message: res.message || 'Pallet transfer not found.' })
        }
      })
      .catch(() => {
        if (active) setAlert({ type: 'error', message: 'Failed to load pallet transfer.' })
      })
      .finally(() => {
        if (active) setLoading(false)
      })
    return () => {
      active = false
    }
  }, [isEdit, numericId, createEmptyForm, fetchDocNo])

  const fetchItems = (query: string, pageNumber: number, pageSize: number, signal?: AbortSignal) =>
    fetchItemsPaged(query, pageNumber, pageSize, 1, signal)

  const fetchFromPallets = (query: string, pageNumber: number, pageSize: number, signal?: AbortSignal) =>
    fetchPalletsPaged(
      query,
      pageNumber,
      pageSize,
      { type: 1, dataFlag: 1, unallocated: 1, itemMasterId: form.itemMasterIdHeader || 0, batchNo: form.batchNoHeader || '' },
      signal
    )

  const fetchToPallets = (query: string, pageNumber: number, pageSize: number, signal?: AbortSignal) =>
    fetchPalletsPaged(query, pageNumber, pageSize, { type: 1, dataFlag: 0 }, signal)

  const fetchLocations = (query: string, pageNumber: number, pageSize: number, signal?: AbortSignal) =>
    fetchLocationsPaged(query, pageNumber, pageSize, { type: 1 }, signal)

  const palletReqRef = useRef(0)
  const fetchPalletDetails = async (palletMasterId: number, itemName = form.itemNameHeader, batchNo = form.batchNoHeader) => {
    if (!palletMasterId) return
    const reqId = ++palletReqRef.current
    setLoadingDetails(true)
    try {
      const qs = new URLSearchParams({ palletMasterId: String(palletMasterId), itemName, batchNo }).toString()
      const res = await api.get<GlobalDetailRow[]>(`${API_ENDPOINTS.PALLET_TRANSFERS}/item-details?${qs}`)
      if (reqId !== palletReqRef.current) return
      const raw = res.code === 200 && Array.isArray(res.data) ? res.data : []
      // New mode: default unchecked with qty = 0 (WMS.Web parity)
      const hydrated = raw.map((r) => ({
        ...r,
        select: false,
        quantity: 0,
        pendingQuantity: Number(r.pendingQuantity ?? r.quantity ?? 0),
        remarks: r.remarks || '',
      }))
      setForm((prev) => ({
        ...prev,
        itemTransferDetails: hydrated,
      }))
      if (hydrated.length > 0 && !isEdit) {
        setDetailsLoaded(true)
      }
    } catch {
      if (reqId === palletReqRef.current) {
        setAlert({ type: 'error', message: 'Failed to load pallet details.' })
      }
    } finally {
      if (reqId === palletReqRef.current) setLoadingDetails(false)
    }
  }

  const toggleRowSelect = (idx: number, checked: boolean) => {
    setForm((prev) => ({
      ...prev,
      itemTransferDetails: prev.itemTransferDetails.map((r, i) => {
        if (i !== idx) return r
        return {
          ...r,
          select: checked,
          quantity: checked ? Number(r.pendingQuantity ?? 0) : 0,
        }
      }),
    }))
  }

  const toggleSelectAll = (checked: boolean) => {
    setForm((prev) => ({
      ...prev,
      itemTransferDetails: prev.itemTransferDetails.map((r) => ({
        ...r,
        select: checked,
        quantity: checked ? Number(r.pendingQuantity ?? 0) : 0,
      })),
    }))
  }

  const handleQrScan = async (code: string) => {
    const clean = code.trim()
    if (!clean) return
    if (scanTarget === 'itemHeader' || scanTarget === 'itemMain') {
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
      if (scanTarget === 'itemHeader') {
        setForm((prev) => ({
          ...prev,
          itemMasterIdHeader: match.itemMasterId,
          itemNameHeader: match.itemName,
          batchNoHeader: parsed.itemBatch || prev.batchNoHeader,
        }))
      } else {
        setItemNameMain(match.itemName)
        autoCheckMatchingRows(match.itemMasterId, parsed.itemBatch)
      }
      return
    }

    const match = await lookupPalletByCode<PalletRaw>(
      clean,
      scanTarget === 'fromPallet'
        ? {
          type: 1,
          dataFlag: 1,
          unallocated: 1,
          itemMasterId: form.itemMasterIdHeader || 0,
          batchNo: form.batchNoHeader || '',
          topRecord: 20,
        }
        : { type: 1, dataFlag: 0, topRecord: 20 }
    )
    if (!match) {
      setAlert({ type: 'warning', message: 'Pallet not found.' })
      return
    }
    if (scanTarget === 'fromPallet') {
      setForm((prev) => ({
        ...prev,
        fromPalletMasterId: match.palletMasterId,
        fromPalletName: match.palletName,
        fromLocationMasterId: match.locationMasterId || 0,
        fromLocationName: match.locationName || '',
        prevLocationName: match.prevLocationName || '',
        godownMasterId: match.godownMasterId || 0,
        godownName: match.godownName || '',
      }))
      clearFieldError('fromPallet')
      if (match.locationMasterId) clearFieldError('fromLocation')
      fetchPalletDetails(match.palletMasterId)
    } else if (scanTarget === 'toPallet') {
      const hasLoc = Boolean(match.locationMasterId && match.locationMasterId > 0)
      setToLocationLockedByPallet(hasLoc)
      setForm((prev) => ({
        ...prev,
        toPalletMasterId: match.palletMasterId,
        toPalletName: match.palletName,
        toLocationMasterId: match.locationMasterId || 0,
        toLocationName: match.locationName || '',
      }))
      clearFieldError('toPallet')
      if (hasLoc) clearFieldError('toLocation')
    }
  }

  const isLocked = isEdit && Number(form.usedQuantity || 0) > 0
  const sourceLocked = isEdit || detailsLoaded
  const fyBounds = isEdit ? getFinancialYearBounds(form.yearId) : {}

  const allSelected =
    activeDetails.length > 0 && activeDetails.every((d) => Boolean(d.select))

  const removeDetail = (idx: number, detail: GlobalDetailRow) => {
    setFieldErrors((prev) => {
      const next: Record<string, string> = {}
      for (const [k, v] of Object.entries(prev)) {
        if (!k.startsWith('row_')) next[k] = v
      }
      return next
    })
    if (Number(detail.palletTransferDetailsId || 0) > 0) {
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

  const totalQty = useMemo(
    () => round3(activeDetails.reduce((sum, d) => sum + (d.select ? Number(d.quantity || 0) : 0), 0)),
    [activeDetails]
  )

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

    const errs: Record<string, string> = {}
    if (!form.documentDate?.trim()) errs.documentDate = 'Required'
    if (!form.fromPalletMasterId) errs.fromPallet = 'Required'
    if (!form.fromLocationMasterId) errs.fromLocation = 'Required'
    if (!form.toPalletMasterId) errs.toPallet = 'Required'
    else if (form.fromPalletMasterId > 0 && form.fromPalletMasterId === form.toPalletMasterId) {
      errs.toPallet = 'Choose a different pallet'
    }
    if (!form.toLocationMasterId) errs.toLocation = 'Required'

    const selectedRows = isEdit
      ? activeDetails
      : activeDetails.filter((r) => Boolean(r.select))

    let qtySum = 0
    let firstBusinessError: string | null = null
    for (let i = 0; i < form.itemTransferDetails.length; i++) {
      const row = form.itemTransferDetails[i]
      if (row.isDeleted) continue
      if (!isEdit && !row.select) continue
      const rowNo = i + 1
      const detailsId = Number(row.palletTransferDetailsId || 0)
      const qty = Number(row.quantity ?? 0)
      const pendingQty = Number(row.pendingQuantity ?? 0)
      const preQty = Number(row.preQuantity ?? 0)
      const preDocPending = Number(row.preDocumentPendingQuantity ?? 0)
      const usedQty = Number(row.usedQuantity ?? 0)
      qtySum += qty

      if (qty <= 0 && detailsId === 0) {
        errs[`row_${i}_quantity`] = 'Must be > 0'
      } else if (!firstBusinessError && detailsId > 0 && round3(usedQty) > round3(qty) + 1e-6) {
        firstBusinessError = `Please enter a quantity greater than used quantity At Row ${rowNo}.`
      } else if (!firstBusinessError && qty > 0) {
        const maxEditQty = round3(preQty + preDocPending)
        if (detailsId === 0 && qty > round3(pendingQty) + 1e-6) {
          firstBusinessError = `Please enter a quantity less than or equal to pending quantity At Row ${rowNo}.`
        } else if (detailsId > 0 && qty > maxEditQty + 1e-6) {
          firstBusinessError = `Please enter a quantity less than or equal to available quantity (${maxEditQty}) At Row ${rowNo}.`
        }
      }
    }

    if (Object.keys(errs).length > 0) {
      setFieldErrors(errs)
      scrollToFirstError()
      return
    }
    setFieldErrors({})
    if (selectedRows.length === 0) {
      setAlert({ type: 'error', message: 'Please Select Atleast one Item.' })
      return
    }
    if (firstBusinessError) {
      setAlert({ type: 'error', message: firstBusinessError })
      return
    }
    if (qtySum <= 0) {
      setAlert({ type: 'error', message: 'Please Select Atleast one Item having quantity greater than 0.' })
      return
    }

    const { itemTransferDetails, ...header } = form
    const saveDetails = isEdit
      ? itemTransferDetails
      : itemTransferDetails.filter((r) => Boolean(r.select) || Boolean(r.isDeleted))
    const payload = {
      ...header,
      itemTransferDetailsJson: JSON.stringify(
        saveDetails.map((d) => ({ ...d, isDeleted: Boolean(d.isDeleted) }))
      ),
    }
    setSaving(true)
    try {
      const res = await commonService.save(API_ENDPOINTS.PALLET_TRANSFERS, payload)
      if (res.code === 200) {
        if (onSaved) onSaved()
        else navigate('/transactions/pallet-transfers', { replace: true })
      } else {
        setAlert({ type: 'error', message: res.message || 'Failed to save transfer.' })
      }
    } catch {
      setAlert({ type: 'error', message: 'Unable to save transfer. Please try again.' })
    } finally {
      setSaving(false)
    }
  }

  return (
    <form onSubmit={handleSave} noValidate className="space-y-3">
      {alert && <AlertBanner type={alert.type} message={alert.message} onClose={() => setAlert(null)} />}

      {loading ? (
        <FormSkeleton fields={6} showTable tableColumns={9} tableRows={6} />
      ) : (
        <>
          <EditPageHeader
            controller="PalletTransfer"
            fallbackTitle="Pallet Transfer"
            isEdit={isEdit}
            isViewOnly={isViewOnly}
            onEditClick={!serverViewOnly ? exitViewMode : undefined}
            documentNo={form.documentNo || (isEdit ? numericId : null)}
            saving={saving}
            onCancel={() => (onClose ? onClose() : navigate('/transactions/pallet-transfers'))}
            onHistoryClick={() => setHistoryOpen(true)}
          />
          <fieldset disabled={isViewOnly} className="min-w-0 space-y-3">
            <TransactionHeaderCard
              controller="PalletTransfer"
              mode={isViewOnly ? 'view' : isEdit ? 'edit' : 'add'}
              companyName={form.companyName}
              branchName={form.branchGodownName}
              documentNo={form.documentNo}
              documentDate={form.documentDate}
              documentDateDisabled
              documentDateMin={fyBounds.min}
              documentDateMax={fyBounds.max}
              onDocumentDateChange={(d) => {
                const lock = checkDateLock(d)
                if (lock.locked) {
                  setAlert({ type: 'warning', message: lock.message! })
                  return
                }
                setForm((p) => ({ ...p, documentDate: d }))
                fetchDocNo(d)
              }}
              collapsedSummary={
                [
                  form.documentNo ? `#${form.documentNo}` : '',
                  form.documentDate,
                  form.fromPalletName && form.toPalletName ? `${form.fromPalletName} → ${form.toPalletName}` : form.fromPalletName,
                ]
                  .filter(Boolean)
                  .join(' • ')
              }
              item={{
                label: 'Item Name',
                value: form.itemNameHeader || '',
                disabled: sourceLocked,
                fetchPaged: fetchItems,
                onSelect: (opt) => setForm((p) => ({ ...p, itemMasterIdHeader: opt.raw.itemMasterId, itemNameHeader: opt.raw.itemName })),
                onClear: () => setForm((p) => ({ ...p, itemMasterIdHeader: 0, itemNameHeader: '' })),
                onQrClick: () => setScanTarget('itemHeader'),
              }}
              fromPallet={{
                value: form.fromPalletName,
                disabled: sourceLocked,
                required: true,
                error: fieldErrors.fromPallet,
                fetchPaged: fetchFromPallets,
                onSelect: (opt) => {
                  setForm((prev) => ({
                    ...prev,
                    fromPalletMasterId: opt.raw.palletMasterId,
                    fromPalletName: opt.raw.palletName,
                    fromLocationMasterId: opt.raw.locationMasterId || 0,
                    fromLocationName: opt.raw.locationName || '',
                    prevLocationName: opt.raw.prevLocationName || '',
                    godownMasterId: opt.raw.godownMasterId || 0,
                    godownName: opt.raw.godownName || '',
                  }))
                  clearFieldError('fromPallet')
                  if (opt.raw.locationMasterId) clearFieldError('fromLocation')
                  fetchPalletDetails(opt.raw.palletMasterId)
                },
                onClear: () => {
                  palletReqRef.current++
                  setLoadingDetails(false)
                  setDetailsLoaded(false)
                  setForm((prev) => ({ ...prev, fromPalletMasterId: 0, fromPalletName: '', fromLocationMasterId: 0, fromLocationName: '', prevLocationName: '', itemTransferDetails: [] }))
                },
                onQrClick: () => setScanTarget('fromPallet'),
              }}
              fromLocation={{ value: form.fromLocationName || '', prevValue: form.prevLocationName, error: fieldErrors.fromLocation }}
              batchNo={{
                value: form.batchNoHeader || '',
                placeholder: 'Optional batch no',
                disabled: sourceLocked,
                onChange: (val) => setForm({ ...form, batchNoHeader: val }),
              }}
              toPallet={{
                value: form.toPalletName,
                disabled: isLocked,
                required: true,
                error: fieldErrors.toPallet,
                fetchPaged: fetchToPallets,
                onSelect: (opt) => {
                  const hasLoc = Boolean(opt.raw.locationMasterId && opt.raw.locationMasterId > 0)
                  setToLocationLockedByPallet(hasLoc)
                  setForm((prev) => ({ ...prev, toPalletMasterId: opt.raw.palletMasterId, toPalletName: opt.raw.palletName, toLocationMasterId: opt.raw.locationMasterId || 0, toLocationName: opt.raw.locationName || '' }))
                  clearFieldError('toPallet')
                  if (hasLoc) clearFieldError('toLocation')
                },
                onClear: () => {
                  setToLocationLockedByPallet(false)
                  setForm((prev) => ({ ...prev, toPalletMasterId: 0, toPalletName: '', toLocationMasterId: 0, toLocationName: '' }))
                },
                onQrClick: () => setScanTarget('toPallet'),
              }}
              toLocation={{
                value: form.toLocationName,
                disabled: isLocked || toLocationLockedByPallet,
                error: fieldErrors.toLocation,
                fetchPaged: fetchLocations,
                onSelect: (opt) => {
                  setForm((prev) => ({ ...prev, toLocationMasterId: opt.raw.locationMasterId, toLocationName: opt.raw.locationName }))
                  clearFieldError('toLocation')
                },
                onClear: () => setForm((prev) => ({ ...prev, toLocationMasterId: 0, toLocationName: '' })),
              }}
            />

            <CollapsibleCard
              title="Product Details"
              bodyClassName=""
              collapsedSummary={`${activeDetails.filter((d) => d.select).length} selected • Total: ${totalQty.toFixed(3)}`}
              headerCenter={
                !isEdit ? (
                  <div className="flex flex-1 max-w-md items-center">
                    <AsyncLookupInput<ItemRaw>
                      label=""
                      value={itemNameMain}
                      placeholder="Find & select item to auto-check..."
                      disabled={isLocked || activeDetails.length === 0}
                      minChars={1}
                      fetchPaged={fetchItems}
                      onSelect={(opt) => {
                        setItemNameMain(opt.raw.itemName)
                        autoCheckMatchingRows(opt.raw.itemMasterId)
                      }}
                      onClear={() => setItemNameMain('')}
                      onQrClick={() => setScanTarget('itemMain')}
                      qrTitle="Scan Item QR to auto-check row"
                    />
                  </div>
                ) : undefined
              }
            >
              <ResponsiveDetailTable
                controller="PalletTransfer"
                rows={sortedDetails}
                rowKey={(d) => {
                  const id = Number(d.palletTransferDetailsId || 0)
                  return id > 0 ? `id-${id}` : `idx-${getOrigIdx(d)}`
                }}
                loading={loadingDetails}
                tableClassName="min-w-[960px]"
                onSort={handleSort}
                renderSortIcon={renderSortIcon}
                emptyTitle="No items loaded"
                emptyHint="Select a source pallet above to load its stock items."
                mobileSummaryLeft={`Total Items (${activeDetails.length})`}
                mobileSummaryRight={`Qty: ${totalQty.toFixed(3)}`}
                showSrNo
                srNoWidth={20}
                columns={[
                  {
                    key: 'select',
                    header: 'Select',
                    align: 'center',
                    headerClassName: 'w-10',
                    headerNode: (
                      <input
                        type="checkbox"
                        checked={allSelected}
                        disabled={isEdit || isLocked || activeDetails.length === 0}
                        onChange={(e) => toggleSelectAll(e.target.checked)}
                        className="wms-checkbox"
                      />
                    ),
                    render: (d) => {
                      const origIdx = getOrigIdx(d)
                      return (
                        <input
                          type="checkbox"
                          checked={Boolean(d.select)}
                          disabled={isEdit || isLocked}
                          onChange={(e) => toggleRowSelect(origIdx, e.target.checked)}
                          className="wms-checkbox"
                        />
                      )
                    },
                  },
                  {
                    key: 'itemName',
                    header: 'Item Name',
                    sortKey: 'itemName',
                    mobile: 'primary',
                    headerClassName: 'min-w-[260px]',
                    cellClassName: 'font-medium text-slate-800 dark:text-slate-100',
                    footer: () => 'Total',
                    render: (d) => d.itemName,
                  },
                  {
                    key: 'batchNo',
                    header: 'Batch No',
                    sortKey: 'batchNo',
                    headerClassName: 'min-w-[110px]',
                    cellClassName: 'text-slate-600 dark:text-slate-300',
                    render: (d) => d.batchNo || '—',
                  },
                  {
                    key: 'pendingQuantity',
                    header: 'Available Qty',
                    sortKey: 'pendingQuantity',
                    align: 'right',
                    headerClassName: 'min-w-[110px]',
                    cellClassName: 'tabular-nums text-slate-600 dark:text-slate-300',
                    render: (d) => Number(d.pendingQuantity ?? 0).toFixed(3),
                  },
                  {
                    key: 'quantity',
                    header: 'Transfer Qty',
                    sortKey: 'quantity',
                    align: 'right',
                    headerClassName: 'min-w-[125px]',
                    footerClassName: 'tabular-nums',
                    footer: () => totalQty.toFixed(3),
                    mobileLabel: (d) => (d.unit ? `Transfer Qty (${d.unit})` : 'Transfer Qty'),
                    render: (d) => {
                      const origIdx = getOrigIdx(d)
                      return (
                        <WmsInput
                          type="number"
                          step="any"
                          value={Number(d.quantity ?? 0)}
                          disabled={isLocked || (!isEdit && !d.select)}
                          error={fieldErrors[`row_${origIdx}_quantity`]}
                          onChange={(e) => {
                            const qty = Number(e.target.value)
                            setForm((prev) => ({
                              ...prev,
                              itemTransferDetails: prev.itemTransferDetails.map((r, i) => (i === origIdx ? { ...r, quantity: qty } : r)),
                            }))
                            clearFieldError(`row_${origIdx}_quantity`)
                          }}
                        />
                      )
                    },
                  },
                  {
                    key: 'unit',
                    header: 'Unit',
                    sortKey: 'unit',
                    mobile: 'hide',
                    headerClassName: 'min-w-[70px]',
                    cellClassName: 'text-slate-500 dark:text-slate-400',
                    render: (d) => d.unit,
                  },
                  {
                    key: 'divisionName',
                    header: 'Division Name',
                    sortKey: 'divisionName',
                    headerClassName: 'min-w-[120px]',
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
                          onChange={(e) => {
                            const remarks = e.target.value
                            setForm((prev) => ({
                              ...prev,
                              itemTransferDetails: prev.itemTransferDetails.map((r, i) => (i === origIdx ? { ...r, remarks } : r)),
                            }))
                          }}
                          className="w-full"
                        />
                      )
                    },
                  },
                  {
                    key: 'action',
                    header: 'Action',
                    align: 'center',
                    mobile: 'action',
                    render: (d) => {
                      if (Number(d.palletTransferDetailsId || 0) <= 0 || Number(d.usedQuantity || 0) !== 0) return null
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
              : scanTarget === 'itemHeader' || scanTarget === 'itemMain'
                ? 'Scan Item QR'
                : 'Scan QR Code'
        }
        onClose={() => setScanTarget(null)}
        onScan={handleQrScan}
      />
      <AuditHistoryModal
        open={historyOpen}
        formId={getFormId('PalletTransfer')}
        recordId={numericId}
        title={`Pallet Transfer${form.documentNo ? ` #${form.documentNo}` : ''}`}
        onClose={() => setHistoryOpen(false)}
      />
    </form>
  )
}
