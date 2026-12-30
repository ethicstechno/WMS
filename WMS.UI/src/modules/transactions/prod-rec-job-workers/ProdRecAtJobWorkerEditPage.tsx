import { FormEvent, useCallback, useEffect, useMemo, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { useRouteId } from '../../../hooks/useRouteId'
import { useTableSort, compareValues, useRowIndexLookup } from '../../../hooks/useTableSort'
import { useDocumentNo } from '../../../hooks/useDocumentNo'
import { useDataLock } from '../../../hooks/useDataLock'
import { useFieldErrors } from '../../../hooks/useFieldErrors'
import { useRemoveDetailRow } from '../../../hooks/useRemoveDetailRow'
import { useDetailRowSelection } from '../../../hooks/useDetailRowSelection'
import { RowActions } from '../../../common/RowActions'
import { EditPageHeader } from '../../../common/EditPageHeader'
import { AuditHistoryModal } from '../../../common/AuditHistoryModal'
import { ResponsiveDetailTable } from '../../../common/ResponsiveDetailTable'
import { buildReceiptDetailColumns } from '../../../common/DynamicDetailColumns'
import { TransactionHeaderCard } from '../../../common/TransactionHeaderCard'
import { LocationRaw, PalletRaw } from '../../../types/lookups'
import { findPalletLocationConflict, round3 } from '../shared/palletRules'
import { validateTransactionHeader } from '../shared/transactionValidation'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faQrcode, faTrash } from '@fortawesome/free-solid-svg-icons'
import { api } from '../../../api/client'
import { commonService } from '../../../api/commonService'
import { applyViewOnlyBanner } from '../../../common/viewOnly'
import { API_ENDPOINTS } from '../../../api/endpoints'
import { DropDownKeyValue } from '../../../api/types'
import { AlertBanner } from '../../../common/AlertBanner'
import { FormSkeleton } from '../../../common/WmsSkeleton'
import { LookupSelect } from '../../../common/LookupSelect'
import { AsyncMultiLookupInput } from '../../../common/AsyncMultiLookupInput'
import {
  fetchAndAddMultipleReceiptItems,
  mergeReceiptDetailRows,
  type ReceiptItemOptionRaw,
} from '../shared/receiptItemHelpers'
import {
  fetchItemsPaged,
  fetchLocationsPaged,
  fetchPalletsPaged,
  lookupLocationByCode,
  lookupPalletByCode,
} from '../../../common/lookupFetchers'
import { CollapsibleCard } from '../../../common/CollapsibleCard'
import { WmsInput } from '../../../common/WmsInput'
import { QrScannerModal } from '../../../common/QrScannerModal'
import { parseItemQr } from '../../../common/qrUtils'
import { fromInputDate, getFinancialYearBounds, todayDdMmYyyy, toInputDate } from '../../../common/dateUtils'
import { useAuth } from '../../../contexts/AuthContext'

interface ProdRecDetail {
  prodRecAtJobWorkerDetailsId: number
  itemMasterId: number
  itemName: string
  unit: string
  batchNo: string
  quantity: number
  palletMasterId: number
  palletName: string
  locationMasterId: number
  locationName: string
  batchStatus: string
  remarks: string
  divisionMasterId?: number
  pendingQuantity?: number
  usedQuantity?: number
  locationLocked?: boolean
}

interface ProdRecForm {
  prodRecAtJobWorkerId: number
  companyMasterId: number
  companyName: string
  branchGodownMasterId: number
  branchGodownName: string
  documentNo: number
  documentDate: string
  categoryMasterId: number
  categoryName?: string
  divisionMasterId: number
  divisionName?: string
  partyAccountMasterId: number
  partyAccountName?: string
  locationMasterId: number
  locationName: string
  palletMasterId: number
  palletName: string
  godownMasterId: number
  godownName: string
  yearId?: number
  usedQuantity?: number
  prodRecAtJobWorkerDetails: ProdRecDetail[]
}

interface Lookups {
  batchStatuses: DropDownKeyValue[]
}

const emptyLookups: Lookups = {
  batchStatuses: [],
}

export function ProdRecAtJobWorkerEditPage() {
  const { numericId, isEdit, isViewMode, exitViewMode } = useRouteId()
  const navigate = useNavigate()
  const { user, getFormId } = useAuth()
  const removeDetailRow = useRemoveDetailRow()

  const createEmptyForm = useCallback((): ProdRecForm => ({
    prodRecAtJobWorkerId: 0,
    companyMasterId: user?.companyMasterId || 0,
    companyName: user?.companyName || '',
    branchGodownMasterId: user?.branchGodownMasterId || 0,
    branchGodownName: user?.branchGodownName || '',
    documentNo: 0,
    documentDate: todayDdMmYyyy(),
    categoryMasterId: 0,
    divisionMasterId: 0,
    partyAccountMasterId: 0,
    locationMasterId: 0,
    locationName: '',
    palletMasterId: 0,
    palletName: '',
    godownMasterId: user?.godownMasterId || 0,
    godownName: user?.godownName || '',
    prodRecAtJobWorkerDetails: [],
  }), [user])

  const [form, setForm] = useState<ProdRecForm>(createEmptyForm)
  const [lookups, setLookups] = useState<Lookups>(emptyLookups)
  const [loading, setLoading] = useState(isEdit)
  const [saving, setSaving] = useState(false)
  const [historyOpen, setHistoryOpen] = useState(false)
  const [serverViewOnly, setIsViewOnly] = useState(false)
  const isViewOnly = serverViewOnly || isViewMode
  const [alert, setAlert] = useState<{ type: 'success' | 'error' | 'warning'; message: string } | null>(null)
  const { fieldErrors, setFieldErrors, clearFieldError, scrollToFirstError } = useFieldErrors()
  const [itemSearch, setItemSearch] = useState('')
  const [batchNoInput, setBatchNoInput] = useState('')
  const [scanTarget, setScanTarget] = useState<
    'pallet' | 'location' | 'item' | { type: 'rowPallet' | 'rowLocation'; idx: number } | null
  >(null)
  const [locationLockedByPallet, setLocationLockedByPallet] = useState(false)
  const [swappedDeleteIds, setSwappedDeleteIds] = useState<number[]>([])
  const { handleSort, renderSortIcon, sortRows, resetSort } = useTableSort<ProdRecDetail>()

  const sortedDetails = useMemo(
    () =>
      sortRows(form.prodRecAtJobWorkerDetails, (a, b, col) => {
        if (col === 'quantity') return compareValues(a.quantity, b.quantity, 'number')
        return compareValues(a[col as keyof ProdRecDetail], b[col as keyof ProdRecDetail], 'string')
      }),
    [form.prodRecAtJobWorkerDetails, sortRows]
  )
  const getOrigIdx = useRowIndexLookup(form.prodRecAtJobWorkerDetails)

  const handleRowItemSelect = (
    idx: number,
    item: { itemMasterId: number; itemName: string; unit?: string }
  ) => {
    const row = form.prodRecAtJobWorkerDetails[idx]
    if (!row || item.itemMasterId === row.itemMasterId) return
    const rowBatch = (row.batchNo || '').trim().toLowerCase()
    const dupFound = form.prodRecAtJobWorkerDetails.some(
      (ex, i) =>
        i !== idx &&
        ex.itemMasterId === item.itemMasterId &&
        (ex.batchNo || '').trim().toLowerCase() === rowBatch
    )
    if (dupFound) {
      setAlert({ type: 'warning', message: 'This Item Already Exist,Please Select Diff. Item' })
      return
    }
    if (row.prodRecAtJobWorkerDetailsId > 0) {
      const oldId = row.prodRecAtJobWorkerDetailsId
      setSwappedDeleteIds((prev) => (prev.includes(oldId) ? prev : [...prev, oldId]))
    }
    setForm((prev) => ({
      ...prev,
      prodRecAtJobWorkerDetails: prev.prodRecAtJobWorkerDetails.map((d, i) =>
        i === idx
          ? {
            ...d,
            ...(d.prodRecAtJobWorkerDetailsId > 0
              ? {
                prodRecAtJobWorkerDetailsId: 0,
                preQuantity: 0,
                pendingQuantity: 0,
                usedQuantity: 0,
              }
              : {}),
            itemMasterId: item.itemMasterId,
            itemName: item.itemName,
            unit: item.unit || d.unit,
          }
          : d
      ),
    }))
  }

  const applyRowPallet = (idx: number, match: PalletRaw) => {
    const hasLoc = Boolean(match.locationMasterId && match.locationMasterId > 0)
    if (hasLoc) {
      const conflict = findPalletLocationConflict(
        form.prodRecAtJobWorkerDetails,
        idx,
        match.palletMasterId,
        Number(match.locationMasterId),
        form.palletMasterId,
        form.locationMasterId
      )
      if (conflict) {
        setAlert({ type: 'error', message: `Please Select Location Name as ${conflict.locationName}` })
        return
      }
    }
    updateDetail(idx, {
      palletMasterId: match.palletMasterId,
      palletName: match.palletName,
      locationMasterId: match.locationMasterId || 0,
      locationName: match.locationName || '',
      locationLocked: hasLoc,
    })
  }

  const applyRowLocation = (idx: number, match: LocationRaw) => {
    const row = form.prodRecAtJobWorkerDetails[idx]
    const palletId = Number(row?.palletMasterId || 0)
    if (!palletId) {
      setAlert({ type: 'error', message: `Please Select Pallet Name first At Row ${idx + 1}.` })
      return
    }
    const conflict = findPalletLocationConflict(
      form.prodRecAtJobWorkerDetails,
      idx,
      palletId,
      match.locationMasterId,
      form.palletMasterId,
      form.locationMasterId
    )
    if (conflict) {
      setAlert({ type: 'error', message: `Please Select Location Name as ${conflict.locationName}` })
      return
    }
    updateDetail(idx, {
      locationMasterId: match.locationMasterId,
      locationName: match.locationName,
    })
  }

  useEffect(() => {
    commonService.getLookups<Lookups>(API_ENDPOINTS.PROD_REC_JOB_WORKERS).then((res) => {
      if (res.code === 200 && res.data) setLookups(res.data)
    })
  }, [])

  const fetchDocNo = useDocumentNo('ProdRecAtJobWorker', isEdit, (docNo) => {
    setForm((prev) => ({ ...prev, documentNo: docNo }))
  })
  const { checkDateLock } = useDataLock(getFormId('ProdRecAtJobWorker'), !isViewOnly)

  useEffect(() => {
    if (!isEdit || loading || serverViewOnly) return
    const lock = checkDateLock(form.documentDate, form.categoryMasterId)
    if (lock.locked) {
      setIsViewOnly(true)
      setAlert({ type: 'warning', message: lock.message! })
    }
  }, [isEdit, loading, serverViewOnly, form.documentDate, form.categoryMasterId, checkDateLock])

  useEffect(() => {
    let active = true
    setSwappedDeleteIds([])
    setLocationLockedByPallet(false)
    setItemSearch('')
    setBatchNoInput('')
    setAlert(null)
    setIsViewOnly(false)
    setFieldErrors({})
    setScanTarget(null)
    if (!isEdit) {
      const empty = createEmptyForm()
      setForm(empty)
      fetchDocNo(empty.categoryMasterId, empty.documentDate)
      setLoading(false)
      return
    }
    setLoading(true)
    commonService
      .getById<ProdRecForm>(API_ENDPOINTS.PROD_REC_JOB_WORKERS, numericId)
      .then((res) => {
        if (!active) return
        if (res.code === 200 && res.data) {
          applyViewOnlyBanner(res, setIsViewOnly, setAlert)
          setForm({
            ...createEmptyForm(),
            ...res.data,
            prodRecAtJobWorkerDetails: res.data.prodRecAtJobWorkerDetails || [],
          })
        } else {
          setAlert({ type: 'error', message: res.message || 'Production receipt not found.' })
        }
      })
      .catch(() => {
        if (active) setAlert({ type: 'error', message: 'Failed to load production receipt.' })
      })
      .finally(() => {
        if (active) setLoading(false)
      })
    return () => {
      active = false
    }
  }, [isEdit, numericId, createEmptyForm, fetchDocNo])

  const fetchPallets = (query: string, pageNumber: number, pageSize: number, signal?: AbortSignal) =>
    fetchPalletsPaged(query, pageNumber, pageSize, { type: 1, dataFlag: 0 }, signal)

  const fetchLocations = (query: string, pageNumber: number, pageSize: number, signal?: AbortSignal) =>
    fetchLocationsPaged(query, pageNumber, pageSize, { palletMasterId: form.palletMasterId || 0, type: 1 }, signal)

  const fetchItems = (query: string, pageNumber: number, pageSize: number, signal?: AbortSignal) =>
    fetchItemsPaged(query, pageNumber, pageSize, 1, signal)

  const addItemBySearch = async (overrideItem?: string, overrideBatch?: string) => {
    const queryItem = (overrideItem ?? itemSearch).trim()
    const queryBatch = (overrideBatch ?? batchNoInput).trim()
    if (!queryItem) return
    const qs = new URLSearchParams({ itemName: queryItem, batchNo: queryBatch, type: '1' }).toString()
    const res = await api.get<ProdRecDetail[]>(`${API_ENDPOINTS.PROD_REC_JOB_WORKERS}/item-details?${qs}`)
    if (res.code === 200 && Array.isArray(res.data) && res.data.length > 0) {
      const defaultStatus = lookups.batchStatuses.find((b) => String(b.value) !== '0')?.displayName || ''
      const dupFound = res.data.some((d) =>
        form.prodRecAtJobWorkerDetails.some(
          (ex) => ex.itemMasterId === d.itemMasterId && (ex.batchNo || '').trim().toLowerCase() === (d.batchNo || queryBatch).trim().toLowerCase()
        )
      )
      if (dupFound) {
        setAlert({ type: 'warning', message: 'This Item Already Exist,Please Select Diff. Item' })
        return
      }
      setForm((prev) => {
        const alreadyInPrev = res.data!.some((d) =>
          prev.prodRecAtJobWorkerDetails.some(
            (ex) => ex.itemMasterId === d.itemMasterId && (ex.batchNo || '').trim().toLowerCase() === (d.batchNo || queryBatch).trim().toLowerCase()
          )
        )
        if (alreadyInPrev) return prev
        const headerLocConflict = prev.palletMasterId > 0 && prev.locationMasterId > 0
          ? findPalletLocationConflict(prev.prodRecAtJobWorkerDetails, -1, prev.palletMasterId, prev.locationMasterId, prev.palletMasterId, prev.locationMasterId)
          : undefined
        return {
          ...prev,
          prodRecAtJobWorkerDetails: [
            ...prev.prodRecAtJobWorkerDetails,
            ...res.data!.map((d) => ({
              ...d,
              batchNo: d.batchNo || queryBatch,
              quantity: d.quantity || 0,
              palletMasterId: prev.palletMasterId,
              palletName: prev.palletName,
              locationMasterId: headerLocConflict ? 0 : prev.locationMasterId,
              locationName: headerLocConflict ? '' : prev.locationName,
              batchStatus: d.batchStatus || defaultStatus,
              remarks: d.remarks || '',
            })),
          ],
        }
      })
      setItemSearch('')
      setBatchNoInput('')
    } else {
      setAlert({ type: 'warning', message: 'No matching items found.' })
    }
  }

  // Disable only items that already have an empty-batch row (multi-select fetches with batchNo='').
  const existingItemIds = useMemo(
    () =>
      new Set(
        form.prodRecAtJobWorkerDetails
          .filter((d) => d.itemMasterId > 0 && !(d.batchNo || '').trim())
          .map((d) => d.itemMasterId)
      ),
    [form.prodRecAtJobWorkerDetails]
  )

  const addMultipleItems = (selected: { id: number; label: string; subLabel?: string; raw: ReceiptItemOptionRaw }[]) => {
    const defaultStatus = lookups.batchStatuses.find((b) => String(b.value) !== '0')?.displayName || ''
    return fetchAndAddMultipleReceiptItems<ProdRecDetail>({
      endpoint: API_ENDPOINTS.PROD_REC_JOB_WORKERS,
      selected,
      defaultStatus,
      setAlert,
      onDone: () => {
        setItemSearch('')
        setBatchNoInput('')
      },
      onMerge: (fetched, status) => {
        let counts = { addedCount: 0, skippedDupCount: 0 }
        setForm((prev) => {
          const merged = mergeReceiptDetailRows({
            existing: prev.prodRecAtJobWorkerDetails,
            fetched,
            defaultStatus: status,
            palletMasterId: prev.palletMasterId,
            palletName: prev.palletName,
            locationMasterId: prev.locationMasterId,
            locationName: prev.locationName,
          })
          counts = { addedCount: merged.addedCount, skippedDupCount: merged.skippedDupCount }
          return merged.addedCount > 0 ? { ...prev, prodRecAtJobWorkerDetails: merged.rows } : prev
        })
        return counts
      },
    })
  }

  const handleQrScan = async (code: string) => {
    const clean = code.trim()
    if (!clean) return
    if (scanTarget === 'pallet') {
      const match = await lookupPalletByCode<PalletRaw>(clean, { type: 1, dataFlag: 0 })
      if (match) {
        setLocationLockedByPallet(Boolean(match.locationMasterId && match.locationMasterId > 0))
        setForm((prev) => ({
          ...prev,
          palletMasterId: match.palletMasterId,
          palletName: match.palletName,
          locationMasterId: match.locationMasterId || 0,
          locationName: match.locationName || '',
          godownMasterId: match.godownMasterId || 0,
          godownName: match.godownName || '',
        }))
      } else {
        setAlert({ type: 'warning', message: `No pallet found for "${clean}".` })
      }
    } else if (scanTarget === 'location') {
      const match = await lookupLocationByCode<LocationRaw>(clean, { palletMasterId: form.palletMasterId || 0, type: 1 })
      if (match) {
        setForm((prev) => ({
          ...prev,
          locationMasterId: match.locationMasterId,
          locationName: match.locationName,
          godownMasterId: match.godownMasterId || prev.godownMasterId,
          godownName: match.godownName || prev.godownName,
        }))
      } else {
        setAlert({ type: 'warning', message: `No location found for "${clean}".` })
      }
    } else if (scanTarget === 'item') {
      const parsed = parseItemQr(clean)
      if (!parsed.valid) {
        setAlert({ type: 'error', message: 'Invalid Item QR code.' })
        return
      }
      await addItemBySearch(parsed.itemCode, parsed.itemBatch)
    } else if (scanTarget && typeof scanTarget === 'object') {
      if (scanTarget.type === 'rowPallet') {
        const match = await lookupPalletByCode<PalletRaw>(clean, { type: 1, dataFlag: 0 })
        if (match) {
          applyRowPallet(scanTarget.idx, match)
          clearFieldError(`row_${scanTarget.idx}_pallet`)
          if (match.locationMasterId) clearFieldError(`row_${scanTarget.idx}_location`)
        } else setAlert({ type: 'warning', message: `No pallet found for "${clean}".` })
      } else {
        const row = form.prodRecAtJobWorkerDetails[scanTarget.idx]
        if (!row?.palletMasterId || row.palletMasterId <= 0) {
          setAlert({ type: 'error', message: 'Please Select Pallet Name' })
          return
        }
        const match = await lookupLocationByCode<LocationRaw>(clean, { palletMasterId: row.palletMasterId, type: 1 })
        if (match) {
          applyRowLocation(scanTarget.idx, match)
          clearFieldError(`row_${scanTarget.idx}_location`)
        } else setAlert({ type: 'warning', message: `No location found for "${clean}".` })
      }
    }
  }

  const clearRowErrors = useCallback(() => {
    setFieldErrors((prev) => {
      const next: Record<string, string> = {}
      for (const [k, v] of Object.entries(prev)) {
        if (!k.startsWith('row_')) next[k] = v
      }
      return next
    })
  }, [setFieldErrors])

  const cloneDetail = (idx: number, detail: ProdRecDetail) => {
    setForm((prev) => {
      const next = [...prev.prodRecAtJobWorkerDetails]
      next.splice(idx + 1, 0, {
        ...detail,
        prodRecAtJobWorkerDetailsId: 0,
        usedQuantity: 0,
        batchNo: '',
      })
      return { ...prev, prodRecAtJobWorkerDetails: next }
    })
    clearSelection()
    clearRowErrors()
    resetSort()
  }

  const addRowAfter = (idx: number) => {
    const defaultStatus = lookups.batchStatuses.find((b) => String(b.value) !== '0')?.displayName || ''
    setForm((prev) => {
      const headerLocConflict = prev.palletMasterId > 0 && prev.locationMasterId > 0
        ? findPalletLocationConflict(prev.prodRecAtJobWorkerDetails, -1, prev.palletMasterId, prev.locationMasterId, prev.palletMasterId, prev.locationMasterId)
        : undefined
      const emptyRow: ProdRecDetail = {
        prodRecAtJobWorkerDetailsId: 0,
        itemMasterId: 0,
        itemName: '',
        unit: '',
        batchNo: '',
        quantity: 0,
        palletMasterId: prev.palletMasterId,
        palletName: prev.palletName,
        locationMasterId: headerLocConflict ? 0 : prev.locationMasterId,
        locationName: headerLocConflict ? '' : prev.locationName,
        batchStatus: defaultStatus,
        remarks: '',
      }
      const next = [...prev.prodRecAtJobWorkerDetails]
      next.splice(idx + 1, 0, emptyRow)
      return { ...prev, prodRecAtJobWorkerDetails: next }
    })
    clearSelection()
    clearRowErrors()
    resetSort()
  }

  const updateDetail = (idx: number, patch: Partial<ProdRecDetail>) => {
    setForm((prev) => ({
      ...prev,
      prodRecAtJobWorkerDetails: prev.prodRecAtJobWorkerDetails.map((d, i) => (i === idx ? { ...d, ...patch } : d)),
    }))
  }

  const {
    selectedRows,
    toggleRowSelect,
    toggleSelectAllRows,
    clearSelection,
    bulkDeleteSelected,
  } = useDetailRowSelection({
    rows: form.prodRecAtJobWorkerDetails,
    endpoint: API_ENDPOINTS.details(API_ENDPOINTS.PROD_REC_JOB_WORKERS),
    getDetailId: (d) => Number(d.prodRecAtJobWorkerDetailsId || 0),
    isSelectable: (d) => Number(d.usedQuantity || 0) <= 0,
    setAlert,
    onRemoved: (removeSet) => {
      setForm((prev) => ({
        ...prev,
        prodRecAtJobWorkerDetails: prev.prodRecAtJobWorkerDetails.filter((_, i) => !removeSet.has(i)),
      }))
      clearRowErrors()
    },
  })

  const removeDetail = (idx: number, detail: ProdRecDetail) =>
    removeDetailRow({
      endpoint: API_ENDPOINTS.details(API_ENDPOINTS.PROD_REC_JOB_WORKERS),
      rowCount: form.prodRecAtJobWorkerDetails.length,
      detailId: detail.prodRecAtJobWorkerDetailsId,
      setAlert,
      onRemoved: () => {
        clearRowErrors()
        clearSelection()
        setForm((prev) => ({
          ...prev,
          prodRecAtJobWorkerDetails: prev.prodRecAtJobWorkerDetails.filter((_, i) => i !== idx),
        }))
      },
    })

  const isLocked = isEdit && Number(form.usedQuantity || 0) > 0
  const fyBounds = isEdit ? getFinancialYearBounds(form.yearId) : {}

  const totalQty = useMemo(
    () => round3(form.prodRecAtJobWorkerDetails.reduce((sum, d) => sum + Number(d.quantity || 0), 0)),
    [form.prodRecAtJobWorkerDetails]
  )

  const handleSave = async (e: FormEvent) => {
    e.preventDefault()
    if (isViewOnly) return
    if (saving) return
    const dateLock = checkDateLock(form.documentDate, form.categoryMasterId)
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
    if (!form.categoryMasterId || form.categoryMasterId <= 0) errs.category = 'Required'
    if (!form.divisionMasterId || form.divisionMasterId <= 0) errs.division = 'Required'
    if (!form.partyAccountMasterId || form.partyAccountMasterId <= 0) errs.party = 'Required'

    let firstBusinessError: string | null = null
    for (let i = 0; i < form.prodRecAtJobWorkerDetails.length; i++) {
      const row = form.prodRecAtJobWorkerDetails[i]
      const rowNo = i + 1
      if (!row.itemMasterId || row.itemMasterId <= 0) errs[`row_${i}_item`] = 'Required'
      if (!row.batchNo || row.batchNo.replace(/\s+/g, '').length === 0) errs[`row_${i}_batchNo`] = 'Required'
      if (!Number(row.quantity) || Number(row.quantity) <= 0) errs[`row_${i}_quantity`] = 'Must be > 0'
      const resolvedPalletId = row.palletMasterId || 0
      if (!resolvedPalletId || resolvedPalletId <= 0) errs[`row_${i}_pallet`] = 'Required'
      const resolvedLocationId = row.locationMasterId || 0
      if (!resolvedLocationId || resolvedLocationId <= 0) errs[`row_${i}_location`] = 'Required'

      if (!firstBusinessError) {
        if (resolvedPalletId > 0 && resolvedLocationId > 0) {
          const conflict = findPalletLocationConflict(
            form.prodRecAtJobWorkerDetails,
            i,
            resolvedPalletId,
            resolvedLocationId,
            form.palletMasterId,
            form.locationMasterId
          )
          if (conflict) {
            firstBusinessError = `Please Select Location Name as ${conflict.locationName}`
          }
        }
        if (!firstBusinessError && row.prodRecAtJobWorkerDetailsId > 0 && Number(row.usedQuantity || 0) > Number(row.quantity)) {
          firstBusinessError = `Please enter a quantity greater than used quantity At Row ${rowNo}.`
        }
      }
    }

    if (Object.keys(errs).length > 0) {
      setFieldErrors(errs)
      scrollToFirstError()
      return
    }
    setFieldErrors({})
    if (form.prodRecAtJobWorkerDetails.length === 0) {
      setAlert({ type: 'error', message: 'Please Enter Atleast one Item.' })
      return
    }
    if (firstBusinessError) {
      setAlert({ type: 'error', message: firstBusinessError })
      return
    }

    const payload: ProdRecForm = {
      ...form,
      prodRecAtJobWorkerDetails: form.prodRecAtJobWorkerDetails.map((d) => ({
        ...d,
        divisionMasterId: form.divisionMasterId,
        palletMasterId: d.palletMasterId,
        palletName: d.palletName,
        locationMasterId: d.locationMasterId,
        locationName: d.locationName,
      })),
    }

    setSaving(true)
    try {
      const res = await commonService.save(API_ENDPOINTS.PROD_REC_JOB_WORKERS, payload)
      if (res.code === 200) {
        const failedIds: number[] = []
        for (const oldId of swappedDeleteIds) {
          try {
            const delRes = await api.del(`${API_ENDPOINTS.details(API_ENDPOINTS.PROD_REC_JOB_WORKERS)}/${oldId}`)
            if (delRes.code !== 200) failedIds.push(oldId)
          } catch {
            failedIds.push(oldId)
          }
        }
        setSwappedDeleteIds(failedIds)
        if (failedIds.length > 0) {
          if (isEdit && numericId > 0) {
            try {
              const reloadRes = await commonService.getById<ProdRecForm>(API_ENDPOINTS.PROD_REC_JOB_WORKERS, numericId)
              if (reloadRes.code === 200 && reloadRes.data) {
                setForm({
                  ...createEmptyForm(),
                  ...reloadRes.data,
                  prodRecAtJobWorkerDetails: reloadRes.data.prodRecAtJobWorkerDetails || [],
                })
              }
            } catch {
              // Keep warning banner visible
            }
          }
          setAlert({
            type: 'error',
            message: `Receipt saved, but old replaced row(s) (${failedIds.join(', ')}) could not be deleted. Please remove duplicate item manually.`,
          })
          return
        }
        navigate('/transactions/prod-rec-job-workers', { replace: true })
      } else {
        setAlert({ type: 'error', message: res.message || 'Failed to save receipt.' })
      }
    } catch {
      setAlert({ type: 'error', message: 'Unable to save receipt. Please try again.' })
    } finally {
      setSaving(false)
    }
  }

  return (
    <form onSubmit={handleSave} noValidate className="space-y-3">
      {alert && <AlertBanner type={alert.type} message={alert.message} onClose={() => setAlert(null)} />}

      {loading ? (
        <FormSkeleton fields={8} showTable tableColumns={9} tableRows={6} />
      ) : (
        <>
          <EditPageHeader
            controller="ProdRecAtJobWorker"
            fallbackTitle="Prod Rec At Job Worker"
            isEdit={isEdit}
            isViewOnly={isViewOnly}
            onEditClick={!serverViewOnly ? exitViewMode : undefined}
            documentNo={form.documentNo || (isEdit ? numericId : null)}
            saving={saving}
            onCancel={() => navigate('/transactions/prod-rec-job-workers')}
            onHistoryClick={() => setHistoryOpen(true)}
          />
          <fieldset disabled={isViewOnly} className="min-w-0 space-y-3">
            <TransactionHeaderCard
              controller="ProdRecAtJobWorker"
              mode={isViewOnly ? 'view' : isEdit ? 'edit' : 'add'}
              companyName={form.companyName || user?.companyName || ''}
              branchName={form.branchGodownName || user?.branchGodownName || ''}
              documentNo={form.documentNo}
              documentDate={form.documentDate}
              documentDateDisabled={isEdit}
              documentDateMin={fyBounds.min}
              documentDateMax={fyBounds.max}
              documentDateError={fieldErrors.documentDate}
              onDocumentDateChange={(d) => {
                const lock = checkDateLock(d, form.categoryMasterId)
                if (lock.locked) {
                  setAlert({ type: 'warning', message: lock.message! })
                  return
                }
                setForm((p) => ({ ...p, documentDate: d }))
                clearFieldError('documentDate')
                fetchDocNo(form.categoryMasterId, d)
              }}
              collapsedSummary={
                [
                  form.documentNo ? `#${form.documentNo}` : '',
                  form.documentDate,
                  form.categoryName,
                  form.divisionName,
                  form.partyAccountName,
                ]
                  .filter(Boolean)
                  .join(' • ')
              }
              pallet={{
                value: form.palletName,
                placeholder: 'Search pallet...',
                disabled: isLocked,
                fetchPaged: fetchPallets,
                onSelect: (opt) => {
                  setLocationLockedByPallet(Boolean(opt.raw.locationMasterId && opt.raw.locationMasterId > 0))
                  setForm((p) => ({ ...p, palletMasterId: opt.raw.palletMasterId, palletName: opt.raw.palletName, locationMasterId: opt.raw.locationMasterId || 0, locationName: opt.raw.locationName || '', godownMasterId: opt.raw.godownMasterId || 0, godownName: opt.raw.godownName || '' }))
                },
                onClear: () => {
                  setLocationLockedByPallet(false)
                  setForm((p) => ({ ...p, palletMasterId: 0, palletName: '', locationMasterId: 0, locationName: '', godownMasterId: 0, godownName: '' }))
                },
                qrTitle: 'Scan Pallet QR',
                onQrClick: () => setScanTarget('pallet'),
              }}
              location={{
                value: form.locationName,
                placeholder: 'Search location...',
                disabled: isLocked || locationLockedByPallet,
                fetchPaged: fetchLocations,
                onSelect: (opt) => setForm((p) => ({ ...p, locationMasterId: opt.raw.locationMasterId, locationName: opt.raw.locationName, godownMasterId: opt.raw.godownMasterId || 0, godownName: opt.raw.godownName || '' })),
                onClear: () => setForm((p) => ({ ...p, locationMasterId: 0, locationName: '', godownMasterId: 0, godownName: '' })),
                qrTitle: 'Scan Location QR',
                onQrClick: () => setScanTarget('location'),
              }}
              division={{
                value: form.divisionMasterId,
                initialLabel: form.divisionName || '',
                apiType: 'DivisionMaster',
                formId: getFormId('ProdRecAtJobWorker'),
                disabled: isEdit,
                required: true,
                error: fieldErrors.division,
                onChange: (v) => {
                  setForm({ ...form, divisionMasterId: Number(v) })
                  clearFieldError('division')
                },
              }}
              category={{
                value: form.categoryMasterId,
                initialLabel: form.categoryName || '',
                apiType: 'CategoryMaster',
                formId: getFormId('ProdRecAtJobWorker'),
                disabled: isEdit,
                required: true,
                error: fieldErrors.category,
                onChange: (v) => {
                  const c = Number(v)
                  setForm((p) => ({ ...p, categoryMasterId: c }))
                  clearFieldError('category')
                  const lock = checkDateLock(form.documentDate, c)
                  if (lock.locked) {
                    setAlert({ type: 'warning', message: lock.message! })
                  }
                  fetchDocNo(c, form.documentDate)
                },
              }}
              godownName={form.godownName || ''}
              party={{
                value: form.partyAccountMasterId,
                initialLabel: form.partyAccountName || '',
                apiType: 'PartyAccountMaster',
                formId: getFormId('ProdRecAtJobWorker'),
                disabled: isEdit,
                required: true,
                error: fieldErrors.party,
                onChange: (v) => {
                  setForm({ ...form, partyAccountMasterId: Number(v) })
                  clearFieldError('party')
                },
              }}
            />

            <CollapsibleCard
              title="Job Worker Receipt Details"
              bodyClassName=""
              collapsedSummary={`${form.prodRecAtJobWorkerDetails.length} item${form.prodRecAtJobWorkerDetails.length === 1 ? '' : 's'} • Total: ${totalQty.toFixed(3)}`}
              headerCenter={
                <div className="flex flex-1 max-w-md items-center gap-2">
                  {selectedRows.size > 0 && !isLocked && (
                    <button
                      type="button"
                      onClick={bulkDeleteSelected}
                      title={`Delete ${selectedRows.size} selected row(s)`}
                      aria-label={`Delete ${selectedRows.size} selected row(s)`}
                      className="wms-icon-btn wms-icon-delete !h-[35px] !w-auto gap-1.5 px-2.5 shrink-0"
                    >
                      <FontAwesomeIcon icon={faTrash} />
                      <span className="text-xs font-semibold tabular-nums">{selectedRows.size}</span>
                    </button>
                  )}
                  <AsyncMultiLookupInput<{ itemMasterId: number; itemCode?: string; itemName: string; unit?: string }>
                    value={itemSearch}
                    disabled={isLocked}
                    minChars={1}
                    placeholder="Search item name or code..."
                    fetchPaged={fetchItems}
                    existingIds={existingItemIds}
                    onChange={setItemSearch}
                    onAddSelected={addMultipleItems}
                    onClear={() => setItemSearch('')}
                    onQrClick={() => setScanTarget('item')}
                    qrTitle="Scan Item QR"
                  />
                </div>
              }
            >
              <ResponsiveDetailTable
                controller="ProdRecAtJobWorker"
                rows={sortedDetails}
                rowKey={(d) => {
                  const id = Number(d.prodRecAtJobWorkerDetailsId || 0)
                  return id > 0 ? `id-${id}` : `idx-${getOrigIdx(d)}`
                }}
                tableClassName="min-w-[980px]"
                showSrNo
                floatingActions
                selectedIndices={!isLocked ? selectedRows : undefined}
                isRowSelectable={(d) => Number(d.usedQuantity || 0) <= 0}
                onToggleSelect={toggleRowSelect}
                onToggleSelectAll={toggleSelectAllRows}
                onSort={handleSort}
                renderSortIcon={renderSortIcon}
                emptyTitle="No line items added yet"
                emptyHint="Search an item above or scan a QR code to add rows."
                mobileSummaryLeft={`Total Items (${form.prodRecAtJobWorkerDetails.length})`}
                mobileSummaryRight={`Qty: ${totalQty.toFixed(3)}`}
                columns={buildReceiptDetailColumns({
                  getOrigIdx,
                  totalQty,
                  fieldErrors,
                  clearFieldError,
                  updateDetail,
                  cloneDetail,
                  addRowAfter,
                  removeDetail,
                  batchStatuses: lookups.batchStatuses,
                  fetchItems,
                  fetchPallets,
                  fetchLocations: async (d, q, pn, ps, sig) => {
                    if (!d.palletMasterId || d.palletMasterId <= 0) {
                      setAlert({ type: 'error', message: 'Please Select Pallet Name' })
                      return { total: 0, items: [] }
                    }
                    return fetchLocationsPaged(q, pn, ps, { palletMasterId: d.palletMasterId, type: 1 }, sig)
                  },
                  handleRowItemSelect,
                  applyRowPallet,
                  applyRowLocation,
                  onScanPallet: (idx) => setScanTarget({ type: 'rowPallet', idx }),
                  onScanLocation: (idx) => setScanTarget({ type: 'rowLocation', idx }),
                })}
              />
            </CollapsibleCard>

          </fieldset>
        </>
      )}

      <QrScannerModal
        open={scanTarget !== null}
        title={
          scanTarget === 'item'
            ? 'Scan Item QR'
            : scanTarget === 'pallet' || (scanTarget && typeof scanTarget === 'object' && scanTarget.type === 'rowPallet')
              ? 'Scan Pallet QR'
              : 'Scan Location QR'
        }
        onClose={() => setScanTarget(null)}
        onScan={handleQrScan}
      />
      <AuditHistoryModal
        open={historyOpen}
        formId={getFormId('ProdRecAtJobWorker')}
        recordId={numericId}
        title={`Prod Rec At Job Worker${form.documentNo ? ` #${form.documentNo}` : ''}`}
        onClose={() => setHistoryOpen(false)}
      />
    </form>
  )
}
