import { FormEvent, useCallback, useEffect, useMemo, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { useRouteId } from '../../../hooks/useRouteId'
import { InlineFormProps } from '../../../hooks/useListFormMode'
import { useTableSort, compareValues, useRowIndexLookup } from '../../../hooks/useTableSort'
import { useDocumentNo } from '../../../hooks/useDocumentNo'
import { useDataLock } from '../../../hooks/useDataLock'
import { useFieldErrors } from '../../../hooks/useFieldErrors'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faTrash } from '@fortawesome/free-solid-svg-icons'
import { RowActions } from '../../../common/RowActions'
import { EditPageHeader } from '../../../common/EditPageHeader'
import { ResponsiveDetailTable } from '../../../common/ResponsiveDetailTable'
import { buildReceiptDetailColumns } from '../../../common/DynamicDetailColumns'
import { TransactionHeaderCard } from '../../../common/TransactionHeaderCard'
import { LocationRaw, PalletRaw } from '../../../types/lookups'
import { findPalletLocationConflict, round3 } from '../shared/palletRules'
import { validateTransactionHeader } from '../shared/transactionValidation'
import { api } from '../../../api/client'
import { commonService } from '../../../api/commonService'
import { applyViewOnlyBanner } from '../../../common/viewOnly'
import { API_ENDPOINTS } from '../../../api/endpoints'
import { DropDownKeyValue, PagedResult } from '../../../api/types'
import { AlertBanner } from '../../../common/AlertBanner'
import { FormSkeleton } from '../../../common/WmsSkeleton'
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
import { AuditHistoryModal } from '../../../common/AuditHistoryModal'
import { parseItemQr } from '../../../common/qrUtils'
import { getFinancialYearBounds, todayDdMmYyyy } from '../../../common/dateUtils'
import { useAuth } from '../../../contexts/AuthContext'

interface StockReceiptDetail {
  stockReceiptDetailsId: number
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
  isDeleted?: boolean
}

interface StockReceiptForm {
  stockReceiptId: number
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
  stockReceiptDetails: StockReceiptDetail[]
}

interface Lookups {
  batchStatuses: DropDownKeyValue[]
}

const emptyLookups: Lookups = {
  batchStatuses: [],
}

export function StockReceiptEditPage({ onClose, onSaved }: InlineFormProps = {}) {
  const { numericId, isEdit, isViewMode, exitViewMode } = useRouteId()
  const navigate = useNavigate()
  const { user, getFormId } = useAuth()

  const createEmptyForm = useCallback((): StockReceiptForm => ({
    stockReceiptId: 0,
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
    stockReceiptDetails: [],
  }), [user])

  const [form, setForm] = useState<StockReceiptForm>(createEmptyForm)
  const [lookups, setLookups] = useState<Lookups>(emptyLookups)
  const [loading, setLoading] = useState(isEdit)
  const [saving, setSaving] = useState(false)
  const [serverViewOnly, setIsViewOnly] = useState(false)
  const isViewOnly = serverViewOnly || isViewMode
  const [historyOpen, setHistoryOpen] = useState(false)
  const [alert, setAlert] = useState<{ type: 'success' | 'error' | 'warning'; message: string } | null>(null)
  const { fieldErrors, setFieldErrors, clearFieldError, scrollToFirstError } = useFieldErrors()
  const [itemSearch, setItemSearch] = useState('')
  const [batchNoInput, setBatchNoInput] = useState('')
  const [scanTarget, setScanTarget] = useState<
    'pallet' | 'location' | 'item' | { type: 'rowPallet' | 'rowLocation'; idx: number } | null
  >(null)
  const [locationLockedByPallet, setLocationLockedByPallet] = useState(false)
  const [selectedRows, setSelectedRows] = useState<Set<number>>(() => new Set())
  const { handleSort, renderSortIcon, sortRows, resetSort } = useTableSort<StockReceiptDetail>()

  const activeDetails = useMemo(
    () => form.stockReceiptDetails.filter((d) => !d.isDeleted),
    [form.stockReceiptDetails]
  )

  const sortedDetails = useMemo(
    () =>
      sortRows(activeDetails, (a, b, col) => {
        if (col === 'quantity') return compareValues(a.quantity, b.quantity, 'number')
        return compareValues(a[col as keyof StockReceiptDetail], b[col as keyof StockReceiptDetail], 'string')
      }),
    [activeDetails, sortRows]
  )
  const getOrigIdx = useRowIndexLookup(form.stockReceiptDetails)

  const handleRowItemSelect = (
    idx: number,
    item: { itemMasterId: number; itemName: string; unit?: string }
  ) => {
    const row = form.stockReceiptDetails[idx]
    if (!row || item.itemMasterId === row.itemMasterId) return
    const rowBatch = (row.batchNo || '').trim().toLowerCase()
    const dupFound = form.stockReceiptDetails.some(
      (ex, i) =>
        !ex.isDeleted &&
        i !== idx &&
        ex.itemMasterId === item.itemMasterId &&
        (ex.batchNo || '').trim().toLowerCase() === rowBatch
    )
    if (dupFound) {
      setAlert({ type: 'warning', message: 'This Item Already Exist,Please Select Diff. Item' })
      return
    }
    setForm((prev) => {
      const nextDetails = prev.stockReceiptDetails.map((d, i) =>
        i === idx
          ? {
            ...d,
            ...(d.stockReceiptDetailsId > 0
              ? {
                stockReceiptDetailsId: 0,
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
      )
      if (row.stockReceiptDetailsId > 0) {
        nextDetails.push({ ...row, isDeleted: true })
      }
      return {
        ...prev,
        stockReceiptDetails: nextDetails,
      }
    })
  }

  const applyRowPallet = (idx: number, match: PalletRaw) => {
    const hasLoc = Boolean(match.locationMasterId && match.locationMasterId > 0)
    if (hasLoc) {
      const conflict = findPalletLocationConflict(
        form.stockReceiptDetails,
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
    const row = form.stockReceiptDetails[idx]
    const palletId = Number(row?.palletMasterId || 0)
    if (!palletId) {
      setAlert({ type: 'error', message: `Please Select Pallet Name first At Row ${idx + 1}.` })
      return
    }
    const conflict = findPalletLocationConflict(
      form.stockReceiptDetails,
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
        const row = form.stockReceiptDetails[scanTarget.idx]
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

  useEffect(() => {
    commonService.getLookups<Lookups>(API_ENDPOINTS.STOCK_RECEIPTS).then((res) => {
      if (res.code === 200 && res.data) setLookups(res.data)
    })
  }, [])

  const fetchDocNo = useDocumentNo('StockReceipt', isEdit, (docNo) => {
    setForm((prev) => ({ ...prev, documentNo: docNo }))
  })
  const { checkDateLock } = useDataLock(getFormId('StockReceipt'), !isViewOnly)

  useEffect(() => {
    if (loading || serverViewOnly) return
    const lock = checkDateLock(form.documentDate, form.categoryMasterId)
    if (lock.locked) {
      if (isEdit) setIsViewOnly(true)
      setAlert({ type: 'warning', message: lock.message! })
    }
  }, [isEdit, loading, serverViewOnly, form.documentDate, form.categoryMasterId, checkDateLock])

  useEffect(() => {
    let active = true
    setSelectedRows(new Set())
    setLocationLockedByPallet(false)
    setItemSearch('')
    setBatchNoInput('')
    setAlert(null)
    setIsViewOnly(false)
    setFieldErrors({})
    setScanTarget(null)
    if (!isEdit) {
      let active = true
      const empty = createEmptyForm()
      setForm(empty)
      setLoading(false)
      Promise.all([
        api.get<PagedResult<{ id: string; name: string }>>(
          `/common/dropdown/CategoryMaster/paged?searchText=&searchCriteria=&formId=${getFormId('StockReceipt')}&pageNumber=1&pageSize=1`
        ),
        api.get<PagedResult<{ id: string; name: string }>>(
          `/common/dropdown/PartyAccountMaster/paged?searchText=&searchCriteria=&formId=${getFormId('StockReceipt')}&pageNumber=1&pageSize=1`
        ),
      ]).then(([catRes, partyRes]) => {
        if (!active) return
        const firstCat = catRes.code === 200 ? catRes.data?.data?.[0] : undefined
        const firstParty = partyRes.code === 200 ? partyRes.data?.data?.[0] : undefined
        const catId = firstCat ? Number(firstCat.id) : 0
        const partyId = firstParty ? Number(firstParty.id) : 0
        setForm((prev) => ({
          ...prev,
          categoryMasterId: catId,
          categoryName: firstCat?.name || '',
          partyAccountMasterId: partyId,
          partyAccountName: firstParty?.name || '',
        }))
        fetchDocNo(catId, empty.documentDate)
      })
      return () => {
        active = false
      }
    }
    setLoading(true)
    commonService
      .getById<StockReceiptForm>(API_ENDPOINTS.STOCK_RECEIPTS, numericId)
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
            stockReceiptDetails: res.data.stockReceiptDetails || [],
          })
        } else {
          setAlert({ type: 'error', message: res.message || 'Stock receipt not found.' })
        }
      })
      .catch(() => {
        if (active) setAlert({ type: 'error', message: 'Failed to load stock receipt.' })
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
    const res = await api.get<StockReceiptDetail[]>(`${API_ENDPOINTS.STOCK_RECEIPTS}/item-details?${qs}`)
    if (res.code === 200 && Array.isArray(res.data) && res.data.length > 0) {
      const defaultStatus = lookups.batchStatuses.find((b) => String(b.value) !== '0')?.displayName || ''
      const dupFound = res.data.some((d) =>
        form.stockReceiptDetails.some(
          (ex) => !ex.isDeleted && ex.itemMasterId === d.itemMasterId && (ex.batchNo || '').trim().toLowerCase() === (d.batchNo || queryBatch).trim().toLowerCase()
        )
      )
      if (dupFound) {
        setAlert({ type: 'warning', message: 'This Item Already Exist,Please Select Diff. Item' })
        return
      }
      setForm((prev) => {
        const alreadyInPrev = res.data!.some((d) =>
          prev.stockReceiptDetails.some(
            (ex) => !ex.isDeleted && ex.itemMasterId === d.itemMasterId && (ex.batchNo || '').trim().toLowerCase() === (d.batchNo || queryBatch).trim().toLowerCase()
          )
        )
        if (alreadyInPrev) return prev
        const headerLocConflict = prev.palletMasterId > 0 && prev.locationMasterId > 0
          ? findPalletLocationConflict(prev.stockReceiptDetails.filter((ex) => !ex.isDeleted), -1, prev.palletMasterId, prev.locationMasterId, prev.palletMasterId, prev.locationMasterId)
          : undefined
        return {
          ...prev,
          stockReceiptDetails: [
            ...prev.stockReceiptDetails,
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
        activeDetails
          .filter((d) => d.itemMasterId > 0 && !(d.batchNo || '').trim())
          .map((d) => d.itemMasterId)
      ),
    [activeDetails]
  )

  const addMultipleItems = (selected: { id: number; label: string; subLabel?: string; raw: ReceiptItemOptionRaw }[]) => {
    const defaultStatus = lookups.batchStatuses.find((b) => String(b.value) !== '0')?.displayName || ''
    return fetchAndAddMultipleReceiptItems<StockReceiptDetail>({
      endpoint: API_ENDPOINTS.STOCK_RECEIPTS,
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
            existing: prev.stockReceiptDetails,
            fetched,
            defaultStatus: status,
            palletMasterId: prev.palletMasterId,
            palletName: prev.palletName,
            locationMasterId: prev.locationMasterId,
            locationName: prev.locationName,
          })
          counts = { addedCount: merged.addedCount, skippedDupCount: merged.skippedDupCount }
          return merged.addedCount > 0 ? { ...prev, stockReceiptDetails: merged.rows } : prev
        })
        return counts
      },
    })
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

  const cloneDetail = (idx: number, detail: StockReceiptDetail) => {
    setForm((prev) => {
      const next = [...prev.stockReceiptDetails]
      next.splice(idx + 1, 0, {
        ...detail,
        stockReceiptDetailsId: 0,
        usedQuantity: 0,
        batchNo: '',
      })
      return { ...prev, stockReceiptDetails: next }
    })
    clearSelection()
    clearRowErrors()
    resetSort()
  }

  const addRowAfter = (idx: number) => {
    const defaultStatus = lookups.batchStatuses.find((b) => String(b.value) !== '0')?.displayName || ''
    setForm((prev) => {
      const headerLocConflict = prev.palletMasterId > 0 && prev.locationMasterId > 0
        ? findPalletLocationConflict(prev.stockReceiptDetails, -1, prev.palletMasterId, prev.locationMasterId, prev.palletMasterId, prev.locationMasterId)
        : undefined
      const emptyRow: StockReceiptDetail = {
        stockReceiptDetailsId: 0,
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
      const next = [...prev.stockReceiptDetails]
      next.splice(idx + 1, 0, emptyRow)
      return { ...prev, stockReceiptDetails: next }
    })
    clearSelection()
    clearRowErrors()
    resetSort()
  }

  const updateDetail = (idx: number, patch: Partial<StockReceiptDetail>) => {
    setForm((prev) => ({
      ...prev,
      stockReceiptDetails: prev.stockReceiptDetails.map((d, i) => (i === idx ? { ...d, ...patch } : d)),
    }))
  }

  const clearSelection = useCallback(() => {
    setSelectedRows(new Set())
  }, [])

  const toggleRowSelect = useCallback((idx: number) => {
    setSelectedRows((prev) => {
      const next = new Set(prev)
      if (next.has(idx)) next.delete(idx)
      else next.add(idx)
      return next
    })
  }, [])

  const toggleSelectAllRows = useCallback(
    (checked: boolean) => {
      if (!checked) {
        setSelectedRows(new Set())
        return
      }
      const next = new Set<number>()
      form.stockReceiptDetails.forEach((row, idx) => {
        if (!row.isDeleted && Number(row.usedQuantity || 0) <= 0) next.add(idx)
      })
      setSelectedRows(next)
    },
    [form.stockReceiptDetails]
  )

  const bulkDeleteSelected = () => {
    const indices = Array.from(selectedRows).filter(
      (idx) =>
        idx >= 0 &&
        idx < form.stockReceiptDetails.length &&
        !form.stockReceiptDetails[idx].isDeleted &&
        Number(form.stockReceiptDetails[idx].usedQuantity || 0) <= 0
    )
    if (indices.length === 0) return
    const removeSet = new Set(indices)
    clearRowErrors()
    clearSelection()
    setForm((prev) => ({
      ...prev,
      stockReceiptDetails: prev.stockReceiptDetails
        .map((d, i) => (removeSet.has(i) ? (d.stockReceiptDetailsId > 0 ? { ...d, isDeleted: true } : null) : d))
        .filter((d): d is StockReceiptDetail => d !== null),
    }))
  }

  const removeDetail = (idx: number, detail: StockReceiptDetail) => {
    clearRowErrors()
    clearSelection()
    if (detail.stockReceiptDetailsId > 0) {
      setForm((prev) => ({
        ...prev,
        stockReceiptDetails: prev.stockReceiptDetails.map((d, i) =>
          i === idx ? { ...d, isDeleted: true } : d
        ),
      }))
    } else {
      setForm((prev) => ({
        ...prev,
        stockReceiptDetails: prev.stockReceiptDetails.filter((_, i) => i !== idx),
      }))
    }
  }

  const isLocked = isEdit && Number(form.usedQuantity || 0) > 0
  const fyBounds = isEdit ? getFinancialYearBounds(form.yearId) : {}

  const totalQty = useMemo(
    () => round3(activeDetails.reduce((sum, d) => sum + Number(d.quantity || 0), 0)),
    [activeDetails]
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
    for (let i = 0; i < form.stockReceiptDetails.length; i++) {
      const row = form.stockReceiptDetails[i]
      if (row.isDeleted) continue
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
            activeDetails,
            activeDetails.indexOf(row),
            resolvedPalletId,
            resolvedLocationId,
            form.palletMasterId,
            form.locationMasterId
          )
          if (conflict) {
            firstBusinessError = `Please Select Location Name as ${conflict.locationName}`
          }
        }
        if (!firstBusinessError && row.stockReceiptDetailsId > 0 && Number(row.usedQuantity || 0) > Number(row.quantity)) {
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
    if (activeDetails.length === 0) {
      setAlert({ type: 'error', message: 'Please Enter Atleast one Item.' })
      return
    }
    if (firstBusinessError) {
      setAlert({ type: 'error', message: firstBusinessError })
      return
    }

    const { stockReceiptDetails, ...header } = form
    const payload = {
      ...header,
      stockReceiptDetailsJson: JSON.stringify(
        stockReceiptDetails.map((d) => ({
          ...d,
          divisionMasterId: form.divisionMasterId,
          isDeleted: Boolean(d.isDeleted),
        }))
      ),
    }

    setSaving(true)
    try {
      const res = await commonService.save(API_ENDPOINTS.STOCK_RECEIPTS, payload)
      if (res.code === 200) {
        if (onSaved) onSaved()
        else navigate('/transactions/stock-receipts', { replace: true })
      } else {
        setAlert({ type: 'error', message: res.message || 'Failed to save stock receipt.' })
      }
    } catch {
      setAlert({ type: 'error', message: 'Unable to save stock receipt. Please try again.' })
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
          {/* Header Card Compact collapsible ERP box with Company/Branch in header line */}
          <EditPageHeader
            controller="StockReceipt"
            fallbackTitle="Stock Receipt"
            isEdit={isEdit}
            isViewOnly={isViewOnly}
            onEditClick={!serverViewOnly ? exitViewMode : undefined}
            documentNo={form.documentNo || (isEdit ? numericId : null)}
            saving={saving}
            onCancel={() => (onClose ? onClose() : navigate('/transactions/stock-receipts'))}
            onHistoryClick={() => setHistoryOpen(true)}
          />
          <fieldset disabled={isViewOnly} className="min-w-0 space-y-3">
            <TransactionHeaderCard
              controller="StockReceipt"
              mode={isViewOnly ? 'view' : isEdit ? 'edit' : 'add'}
              companyName={form.companyName}
              branchName={form.branchGodownName}
              documentNo={form.documentNo}
              documentDate={form.documentDate}
              documentDateDisabled={isEdit}
              documentDateMin={fyBounds.min}
              documentDateMax={fyBounds.max}
              documentDateError={fieldErrors.documentDate}
              onDocumentDateChange={(nextDate) => {
                const lock = checkDateLock(nextDate, form.categoryMasterId)
                if (lock.locked) {
                  setAlert({ type: 'warning', message: lock.message! })
                  return
                }
                setForm((prev) => ({ ...prev, documentDate: nextDate }))
                clearFieldError('documentDate')
                fetchDocNo(form.categoryMasterId, nextDate)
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
                  setForm((prev) => ({
                    ...prev,
                    palletMasterId: opt.raw.palletMasterId,
                    palletName: opt.raw.palletName,
                    locationMasterId: opt.raw.locationMasterId || 0,
                    locationName: opt.raw.locationName || '',
                    godownMasterId: opt.raw.godownMasterId || 0,
                    godownName: opt.raw.godownName || '',
                  }))
                },
                onClear: () => {
                  setLocationLockedByPallet(false)
                  setForm((prev) => ({ ...prev, palletMasterId: 0, palletName: '', locationMasterId: 0, locationName: '', godownMasterId: 0, godownName: '' }))
                },
                qrTitle: 'Scan Pallet QR',
                onQrClick: () => setScanTarget('pallet'),
              }}
              location={{
                value: form.locationName,
                placeholder: 'Search location...',
                disabled: isLocked || locationLockedByPallet,
                fetchPaged: fetchLocations,
                onSelect: (opt) => {
                  setForm((prev) => ({
                    ...prev,
                    locationMasterId: opt.raw.locationMasterId,
                    locationName: opt.raw.locationName,
                    godownMasterId: opt.raw.godownMasterId || 0,
                    godownName: opt.raw.godownName || '',
                  }))
                },
                onClear: () => setForm((prev) => ({ ...prev, locationMasterId: 0, locationName: '', godownMasterId: 0, godownName: '' })),
                qrTitle: 'Scan Location QR',
                onQrClick: () => setScanTarget('location'),
              }}
              division={{
                value: form.divisionMasterId,
                initialLabel: form.divisionName || '',
                apiType: 'DivisionMaster',
                formId: getFormId('StockReceipt'),
                disabled: isEdit,
                required: true,
                error: fieldErrors.division,
                onChange: (val) => {
                  setForm({ ...form, divisionMasterId: Number(val) })
                  clearFieldError('division')
                },
              }}
              category={{
                value: form.categoryMasterId,
                initialLabel: form.categoryName || '',
                apiType: 'CategoryMaster',
                formId: getFormId('StockReceipt'),
                disabled: isEdit,
                required: true,
                error: fieldErrors.category,
                onChange: (val) => {
                  const catId = Number(val)
                  setForm((prev) => ({ ...prev, categoryMasterId: catId }))
                  clearFieldError('category')
                  const lock = checkDateLock(form.documentDate, catId)
                  if (lock.locked) {
                    setAlert({ type: 'warning', message: lock.message! })
                  }
                  fetchDocNo(catId, form.documentDate)
                },
              }}
              godownName={form.godownName || ''}
              party={{
                value: form.partyAccountMasterId,
                initialLabel: form.partyAccountName || '',
                apiType: 'PartyAccountMaster',
                formId: getFormId('StockReceipt'),
                disabled: isEdit,
                required: true,
                error: fieldErrors.party,
                onChange: (val) => {
                  setForm({ ...form, partyAccountMasterId: Number(val) })
                  clearFieldError('party')
                },
              }}
            />

            {/* Details Card Collapsible ERP box with inline search + QR */}
            <CollapsibleCard
              title="Product Details"
              bodyClassName=""
              collapsedSummary={`${activeDetails.length} item${activeDetails.length === 1 ? '' : 's'} • Total: ${totalQty.toFixed(3)}`}
              headerCenter={
                <div className="flex flex-1 max-w-md items-center gap-2">
                  {selectedRows.size > 0 && !isLocked && (
                    <button
                      type="button"
                      onClick={bulkDeleteSelected}
                      title={`Delete ${selectedRows.size} selected row(s)`}
                      aria-label={`Delete ${selectedRows.size} selected row(s)`}
                      className="wms-icon-btn wms-icon-delete !h-[var(--wms-control-h)] !w-auto gap-1.5 px-2.5 shrink-0"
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
                controller="StockReceipt"
                rows={sortedDetails}
                rowKey={(d) => {
                  const id = Number(d.stockReceiptDetailsId || 0)
                  return id > 0 ? `id-${id}` : `idx-${getOrigIdx(d)}`
                }}
                tableClassName="min-w-[920px]"
                showSrNo
                compact
                selectedIndices={!isLocked ? selectedRows : undefined}
                isRowSelectable={(d) => Number(d.usedQuantity || 0) <= 0}
                onToggleSelect={toggleRowSelect}
                onToggleSelectAll={toggleSelectAllRows}
                onSort={handleSort}
                renderSortIcon={renderSortIcon}
                mobileSummaryLeft={`Total Items (${activeDetails.length})`}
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
        formId={getFormId('StockReceipt')}
        recordId={numericId}
        title={`Stock Receipt${form.documentNo ? ` #${form.documentNo}` : ''}`}
        onClose={() => setHistoryOpen(false)}
      />
    </form>
  )
}
