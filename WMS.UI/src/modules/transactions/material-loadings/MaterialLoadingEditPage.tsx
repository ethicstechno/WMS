import { FormEvent, useCallback, useEffect, useMemo, useRef, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { useRouteId } from '../../../hooks/useRouteId'
import { InlineFormProps } from '../../../hooks/useListFormMode'
import { useDocumentNo } from '../../../hooks/useDocumentNo'
import { useDataLock } from '../../../hooks/useDataLock'
import { useFieldErrors } from '../../../hooks/useFieldErrors'
import { useTableSort, compareValues } from '../../../hooks/useTableSort'
import { EditPageHeader } from '../../../common/EditPageHeader'
import { AuditHistoryModal } from '../../../common/AuditHistoryModal'
import { ResponsiveDetailTable } from '../../../common/ResponsiveDetailTable'
import { WmsButton } from '../../../common/WmsButton'
import { TransactionHeaderCard } from '../../../common/TransactionHeaderCard'
import { ItemRaw, PalletRaw, PartyRaw } from '../../../types/lookups'
import { round3 } from '../shared/palletRules'
import { validateTransactionHeader } from '../shared/transactionValidation'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faQrcode, faSearch, faXmark } from '@fortawesome/free-solid-svg-icons'
import { APP_ICONS } from '../../../common/appIcons'
import { api } from '../../../api/client'
import { commonService } from '../../../api/commonService'
import { applyViewOnlyBanner } from '../../../common/viewOnly'
import { API_ENDPOINTS } from '../../../api/endpoints'
import { AlertBanner } from '../../../common/AlertBanner'
import { LookupSelect } from '../../../common/LookupSelect'
import { AsyncLookupInput } from '../../../common/AsyncLookupInput'
import {
  fetchItemsPaged,
  fetchPalletsPaged,
  fetchPartiesPaged,
  lookupPalletByCode,
} from '../../../common/lookupFetchers'
import { CollapsibleCard, CardCompanyBranch } from '../../../common/CollapsibleCard'
import { WmsInput } from '../../../common/WmsInput'
import { FormSkeleton } from '../../../common/WmsSkeleton'
import { Modal } from '../../../common/Modal'
import { QrScannerModal } from '../../../common/QrScannerModal'
import { parseItemQr } from '../../../common/qrUtils'
import { fromInputDate, getFinancialYearBounds, startOfMonthDdMmYyyy, todayDdMmYyyy, toInputDate } from '../../../common/dateUtils'
import { useAuth } from '../../../contexts/AuthContext'

interface AdviceDetailRow {
  materialLoadingDetailsId?: number
  materialLoadingDetailsPalletLinkId?: number
  salesAdviceId?: number
  salesAdviceDetailsCalculationId?: number
  documentNo?: string
  docNo?: string
  adviceNo?: string
  documentDate?: string
  adviceDate?: string
  partyAccountName?: string
  itemMasterId?: number
  itemName?: string
  batchNo?: string
  unit?: string
  adviceQty?: number
  pendingQty?: number
  allotedQty?: number
  shortClose?: boolean
  shortCloseQty?: number
  quantity?: number
  preQuantity?: number
  lodingQty?: number
  breakageQty?: number
  preBreakageQty?: number
  referanceBatchDetailsStockId?: number
  referanceType?: string
  palletMasterId?: number
  palletName?: string
  locationMasterId?: number
  locationName?: string
  documentDetailsId?: number
  documentType?: string
  select?: boolean
  materialLoadingDetailsPalletLink?: AdviceDetailRow[]
  [key: string]: unknown
}

interface MaterialLoadingForm {
  materialLoadingId: number
  companyMasterId: number
  companyName: string
  branchGodownMasterId: number
  branchGodownName: string
  salesAdviceId: number
  documentNo: number
  documentDate: string
  fromDate: string
  toDate: string
  docNo: string
  categoryMasterId: number
  categoryName?: string
  partyAccountMasterId: number
  partyAccountName: string
  palletMasterId: number
  palletName: string
  locationMasterId: number
  locationName: string
  prevLocationName?: string
  itemMasterId: number
  itemName: string
  yearId?: number
  usedQuantity?: number
  itemTransferDetails: AdviceDetailRow[]
}

const linkKey = (r: AdviceDetailRow, fallbackCalcId = 0) =>
  `${r.documentDetailsId || 0}|${r.documentType || ''}|${r.referanceBatchDetailsStockId || 0}|${r.referanceType || ''}|${r.palletMasterId || 0}|${r.locationMasterId || 0}|${r.salesAdviceDetailsCalculationId || fallbackCalcId || 0}`

export function MaterialLoadingEditPage({ onClose, onSaved }: InlineFormProps = {}) {
  const { numericId, isEdit, isViewMode, exitViewMode } = useRouteId()
  const navigate = useNavigate()
  const { user, getFormId } = useAuth()

  const createEmptyForm = useCallback((): MaterialLoadingForm => ({
    materialLoadingId: 0,
    companyMasterId: user?.companyMasterId || 0,
    companyName: user?.companyName || '',
    branchGodownMasterId: user?.branchGodownMasterId || 0,
    branchGodownName: user?.branchGodownName || '',
    salesAdviceId: 0,
    documentNo: 0,
    documentDate: todayDdMmYyyy(),
    fromDate: startOfMonthDdMmYyyy(),
    toDate: todayDdMmYyyy(),
    docNo: '',
    categoryMasterId: 0,
    partyAccountMasterId: 0,
    partyAccountName: '',
    palletMasterId: 0,
    palletName: '',
    locationMasterId: 0,
    locationName: '',
    prevLocationName: '',
    itemMasterId: 0,
    itemName: '',
    itemTransferDetails: [],
  }), [user])

  const [form, setForm] = useState<MaterialLoadingForm>(createEmptyForm)
  const [loading, setLoading] = useState(isEdit)
  const [loadingDetails, setLoadingDetails] = useState(false)
  const [detailsLoaded, setDetailsLoaded] = useState(false)
  const [saving, setSaving] = useState(false)
  const [historyOpen, setHistoryOpen] = useState(false)
  const [serverViewOnly, setIsViewOnly] = useState(false)
  const isViewOnly = serverViewOnly || isViewMode
  const [alert, setAlert] = useState<{ type: 'success' | 'error' | 'warning'; message: string } | null>(null)
  const { fieldErrors, setFieldErrors, clearFieldError, scrollToFirstError } = useFieldErrors()
  const [scanTarget, setScanTarget] = useState<'pallet' | 'item' | null>(null)

  const [adviceModalOpen, setAdviceModalOpen] = useState(false)
  const [activeAdviceRowIndex, setActiveAdviceRowIndex] = useState<number | null>(null)
  const [adviceRows, setAdviceRows] = useState<AdviceDetailRow[]>([])
  const [adviceSearch, setAdviceSearch] = useState('')
  const [adviceLoading, setAdviceLoading] = useState(false)
  const { handleSort, renderSortIcon, sortRows } = useTableSort<AdviceDetailRow>()

  const sortedDetails = useMemo(
    () =>
      sortRows(form.itemTransferDetails, (ra, rb, col) => {
        switch (col) {
          case 'adviceQty':
          case 'lodingQty':
          case 'breakageQty':
          case 'shortCloseQty':
            return compareValues(ra[col], rb[col], 'number')
          case 'shortClose':
            return compareValues(ra.shortClose, rb.shortClose, 'boolean')
          case 'adviceDate':
            return compareValues(ra.adviceDate ?? ra.documentDate, rb.adviceDate ?? rb.documentDate, 'date')
          case 'adviceNo':
            return compareValues(ra.docNo ?? ra.adviceNo ?? ra.documentNo, rb.docNo ?? rb.adviceNo ?? rb.documentNo, 'string')
          case 'party':
            return compareValues(ra.partyAccountName, rb.partyAccountName, 'string')
          case 'itemName':
          case 'batchNo':
          case 'unit':
            return compareValues(ra[col], rb[col], 'string')
          default:
            return 0
        }
      }),
    [form.itemTransferDetails, sortRows]
  )

  const handleDocNo = useCallback((docNo: number) => {
    setForm((prev) => ({ ...prev, documentNo: docNo }))
  }, [])
  const fetchDocNo = useDocumentNo('MaterialLoading', isEdit, handleDocNo)
  const { checkDateLock } = useDataLock(getFormId('MaterialLoading'), !isViewOnly)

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
    setDetailsLoaded(false)
    setAdviceModalOpen(false)
    setActiveAdviceRowIndex(null)
    setAdviceRows([])
    setAdviceSearch('')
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
      .getById<MaterialLoadingForm>(API_ENDPOINTS.MATERIAL_LOADINGS, numericId)
      .then((res) => {
        if (!active) return
        if (res.code === 200 && res.data) {
          applyViewOnlyBanner(res, setIsViewOnly, setAlert)
          const d = res.data
          const rows = (d.itemTransferDetails || []).map((r) => ({
            ...r,
            shortClose: Boolean(r.shortClose) || Number(r.shortCloseQty ?? 0) > 0,
            preBreakageQty: Number(r.breakageQty ?? 0),
            materialLoadingDetailsPalletLink: (r.materialLoadingDetailsPalletLink || []).map((lnk) => {
              const savedQty = Number(lnk.materialLoadingDetailsPalletLinkId || 0) > 0
                ? round3(Number(lnk.lodingQty ?? 0) + Number(lnk.breakageQty ?? 0))
                : 0
              return {
                ...lnk,
                salesAdviceDetailsCalculationId: Number(lnk.salesAdviceDetailsCalculationId || r.salesAdviceDetailsCalculationId || 0),
                salesAdviceId: Number(lnk.salesAdviceId || r.salesAdviceId || 0),
                preQuantity: Number(lnk.preQuantity || 0) > 0 ? Number(lnk.preQuantity) : savedQty,
                quantity: savedQty,
              }
            }),
          }))
          setForm({
            ...createEmptyForm(),
            ...d,
            companyMasterId: Number(d.companyMasterId || 0),
            companyName: d.companyName ?? '',
            branchGodownMasterId: Number(d.branchGodownMasterId || 0),
            branchGodownName: d.branchGodownName ?? '',
            documentDate: d.documentDate ?? '',
            fromDate: d.fromDate ?? startOfMonthDdMmYyyy(),
            toDate: d.toDate ?? todayDdMmYyyy(),
            docNo: d.docNo ?? '',
            categoryName: d.categoryName ?? '',
            partyAccountName: d.partyAccountName ?? '',
            palletName: d.palletName ?? '',
            locationName: d.locationName ?? '',
            prevLocationName: d.prevLocationName ?? '',
            itemName: d.itemName ?? '',
            itemTransferDetails: rows,
          })
        } else {
          setAlert({ type: 'error', message: res.message || 'Material loading not found.' })
        }
      })
      .catch(() => {
        if (active) setAlert({ type: 'error', message: 'Failed to load material loading.' })
      })
      .finally(() => {
        if (active) setLoading(false)
      })
    return () => {
      active = false
    }
  }, [isEdit, numericId, createEmptyForm, fetchDocNo])

  const fetchParties = (query: string, pageNumber: number, pageSize: number, signal?: AbortSignal) =>
    fetchPartiesPaged(query, pageNumber, pageSize, 1, signal)

  const fetchPallets = (query: string, pageNumber: number, pageSize: number, signal?: AbortSignal) =>
    fetchPalletsPaged(query, pageNumber, pageSize, { type: 1, dataFlag: 1 }, signal)

  const fetchItems = (query: string, pageNumber: number, pageSize: number, signal?: AbortSignal) =>
    fetchItemsPaged(query, pageNumber, pageSize, 1, signal)

  const hasValidFilter = () =>
    Boolean(form.partyAccountMasterId > 0 || (form.categoryMasterId > 0 && String(form.docNo ?? '').trim() !== ''))

  const addFilterErrors = (errs: Record<string, string>) => {
    const hasCat = form.categoryMasterId > 0
    const hasDoc = String(form.docNo ?? '').trim() !== ''
    if (hasCat && !hasDoc) {
      errs.docNo = 'Required with Category'
    } else if (!hasCat && hasDoc) {
      errs.categoryMasterId = 'Required with Doc No'
    } else {
      errs.party = 'Required (or Cat + Doc No)'
      errs.categoryMasterId = 'Required with Doc No'
      errs.docNo = 'Required with Category'
    }
  }

  const clearFilterErrors = () => {
    setFieldErrors((prev) => {
      if (!prev.party && !prev.categoryMasterId && !prev.docNo) return prev
      const next = { ...prev }
      delete next.party
      delete next.categoryMasterId
      delete next.docNo
      return next
    })
  }

  const getDataReqRef = useRef(0)
  const handleGetData = async () => {
    const errs: Record<string, string> = {}
    if (!form.fromDate?.trim()) errs.fromDate = 'Required'
    if (!form.toDate?.trim()) errs.toDate = 'Required'
    if (!hasValidFilter()) addFilterErrors(errs)
    if (Object.keys(errs).length > 0) {
      setFieldErrors(errs)
      scrollToFirstError()
      return
    }
    setFieldErrors({})
    const reqId = ++getDataReqRef.current
    setLoadingDetails(true)
    try {
      const qs = new URLSearchParams({
        accountMasterId: String(form.partyAccountMasterId || 0),
        docNo: form.docNo || '',
        fromDate: form.fromDate || '',
        toDate: form.toDate || '',
        categoryMasterId: String(form.categoryMasterId || 0),
      }).toString()
      const res = await api.get<AdviceDetailRow[]>(`${API_ENDPOINTS.MATERIAL_LOADINGS}/item-details?${qs}`)
      if (reqId !== getDataReqRef.current) return
      const rows = res.code === 200 && Array.isArray(res.data) ? res.data : []
      setForm((prev) => ({
        ...prev,
        itemTransferDetails: rows.map((r) => ({ ...r, preBreakageQty: Number(r.breakageQty ?? 0) })),
      }))
      if (rows.length > 0 && !isEdit) {
        setDetailsLoaded(true)
      }
    } catch {
      if (reqId === getDataReqRef.current) {
        setAlert({ type: 'error', message: 'Failed to load sales advice items.' })
      }
    } finally {
      if (reqId === getDataReqRef.current) setLoadingDetails(false)
    }
  }

  const adviceReqRef = useRef(0)
  const openAdviceAllocation = async (row: AdviceDetailRow, rowIndex: number) => {
    const reqId = ++adviceReqRef.current
    setActiveAdviceRowIndex(rowIndex)
    setAdviceModalOpen(true)
    setAdviceRows([])
    setAdviceSearch('')
    setAdviceLoading(true)
    try {
      const qs = new URLSearchParams({
        salesAdviceDetailsCalculationId: String(row.salesAdviceDetailsCalculationId || 0),
        materialLoadingId: String(form.materialLoadingId || 0),
        salesAdviceId: String(row.salesAdviceId || 0),
        shortCloseQty: String(row.shortCloseQty || 0),
      }).toString()
      const existingLinks = (row.materialLoadingDetailsPalletLink || []).map((lnk) => ({
        ...lnk,
        salesAdviceDetailsCalculationId: Number(lnk.salesAdviceDetailsCalculationId || row.salesAdviceDetailsCalculationId || 0),
        salesAdviceId: Number(lnk.salesAdviceId || row.salesAdviceId || 0),
      }))
      const res = await api.post<AdviceDetailRow[]>(`${API_ENDPOINTS.MATERIAL_LOADINGS}/advice-details?${qs}`, {
        materialLoadingDetailsId: row.materialLoadingDetailsId || 0,
        partyAccountMasterId: form.partyAccountMasterId || 0,
        docNo: form.docNo || '',
        fromDate: form.fromDate || '',
        toDate: form.toDate || '',
        palletMasterId: form.palletMasterId || 0,
        batchNo: row.batchNo || '',
        itemMasterId: row.itemMasterId || 0,
        itemName: row.itemName || '',
        referanceBatchDetailsStockId: row.referanceBatchDetailsStockId || 0,
        referanceType: row.referanceType || '',
        categoryMasterId: form.categoryMasterId || 0,
        materialAdviceLoadingList: existingLinks,
      })
      const fetched = res.code === 200 && Array.isArray(res.data) ? res.data : []
      // Compute cross-row allotedQty from other advice rows sharing the same stock lot
      const otherLinks: AdviceDetailRow[] = []
      form.itemTransferDetails.forEach((parentRow, pIdx) => {
        if (pIdx === rowIndex) return
        for (const lnk of parentRow.materialLoadingDetailsPalletLink || []) {
          otherLinks.push(lnk)
        }
      })
      const hydrated = fetched.map((a) => {
        const matchedExisting = existingLinks.find(
          (o) =>
            Number(o.documentDetailsId || 0) === Number(a.documentDetailsId || 0) &&
            String(o.documentType || '') === String(a.documentType || '') &&
            Number(o.referanceBatchDetailsStockId || 0) === Number(a.referanceBatchDetailsStockId || 0) &&
            String(o.referanceType || '') === String(a.referanceType || '') &&
            Number(o.palletMasterId || 0) === Number(a.palletMasterId || 0) &&
            Number(o.locationMasterId || 0) === Number(a.locationMasterId || 0)
        )
        const crossAlloted = otherLinks
          .filter(
            (o) =>
              Number(o.documentDetailsId || 0) === Number(a.documentDetailsId || 0) &&
              String(o.documentType || '') === String(a.documentType || '') &&
              Number(o.referanceBatchDetailsStockId || 0) === Number(a.referanceBatchDetailsStockId || 0) &&
              String(o.referanceType || '') === String(a.referanceType || '') &&
              Number(o.palletMasterId || 0) === Number(a.palletMasterId || 0) &&
              Number(o.locationMasterId || 0) === Number(a.locationMasterId || 0)
          )
          .reduce((s, o) => s + Number(o.lodingQty || 0) + Number(o.breakageQty || 0), 0)
        const preSelected = Number(a.materialLoadingDetailsPalletLinkId || 0) > 0 || Number(a.lodingQty || 0) + Number(a.breakageQty || 0) > 0
        const savedPreQty = Number(matchedExisting?.preQuantity || 0) > 0
          ? Number(matchedExisting?.preQuantity)
          : Number(a.materialLoadingDetailsPalletLinkId || 0) > 0
            ? round3(Number(a.lodingQty || 0) + Number(a.breakageQty || 0))
            : 0
        return {
          ...a,
          preQuantity: savedPreQty,
          allotedQty: Number(a.allotedQty || 0) + crossAlloted,
          select: preSelected,
        }
      })
      // WMS.Web firstTimePopup parity: insert mode only, auto-check & fill first row when nothing allocated yet
      if (
        Number(row.materialLoadingDetailsId || 0) === 0 &&
        existingLinks.length === 0 &&
        hydrated.length > 0 &&
        !hydrated.some((h) => h.select)
      ) {
        const first = hydrated[0]
        const availRemaining = Math.max(0, Number(first.pendingQty || 0) - Number(first.allotedQty || 0))
        const adviceRemaining = Math.max(0, Number(first.adviceQty || 0))
        const autoQty = round3(adviceRemaining > 0 ? Math.min(adviceRemaining, availRemaining) : availRemaining)
        if (autoQty > 0) {
          hydrated[0] = { ...first, select: true, lodingQty: autoQty }
        }
      }
      if (reqId !== adviceReqRef.current) return
      setAdviceRows(hydrated)
    } catch {
      if (reqId === adviceReqRef.current) {
        setAlert({ type: 'error', message: 'Failed to load advice pallet details.' })
      }
    } finally {
      if (reqId === adviceReqRef.current) setAdviceLoading(false)
    }
  }

  const getPreservedLinks = (rows: AdviceDetailRow[]) => {
    if (activeAdviceRowIndex === null) return [] as AdviceDetailRow[]
    const activeParent = form.itemTransferDetails[activeAdviceRowIndex]
    const parentCalcId = Number(activeParent?.salesAdviceDetailsCalculationId || 0)
    const modalKeys = new Set(rows.map((a) => linkKey(a, parentCalcId)))
    return (activeParent?.materialLoadingDetailsPalletLink || []).filter(
      (lnk) => !modalKeys.has(linkKey(lnk, parentCalcId))
    )
  }

  const toggleAdviceSelect = (idx: number, checked: boolean) => {
    const isInsertRow =
      activeAdviceRowIndex !== null &&
      Number(form.itemTransferDetails[activeAdviceRowIndex]?.materialLoadingDetailsId || 0) === 0
    if (checked && isInsertRow) {
      const target = adviceRows[idx]
      if (!target) return
      const preservedLoaded = getPreservedLinks(adviceRows).reduce((s, r) => s + Number(r.lodingQty || 0), 0)
      const alreadyLoaded = round3(
        preservedLoaded + adviceRows.reduce((s, r, ri) => (ri === idx ? s : s + Number(r.lodingQty || 0)), 0)
      )
      const adviceRemaining = round3(Math.max(0, Number(target.adviceQty || 0) - alreadyLoaded))
      const availRemaining = round3(Math.max(0, Number(target.pendingQty || 0) - Number(target.allotedQty || 0)))
      const autoQty =
        Number(target.lodingQty || 0) > 0
          ? Number(target.lodingQty)
          : Number(target.adviceQty || 0) > 0
            ? Math.min(adviceRemaining, availRemaining)
            : availRemaining
      if (autoQty <= 0) {
        setAlert({
          type: 'warning',
          message:
            Number(target.adviceQty || 0) > 0 && adviceRemaining <= 0
              ? 'Advice Qty is already fully allocated.'
              : 'No available quantity left on this pallet.',
        })
        return
      }
      setAdviceRows((prev) =>
        prev.map((row, i) => (i === idx ? { ...row, select: true, lodingQty: round3(autoQty) } : row))
      )
      return
    }
    setAdviceRows((prev) =>
      prev.map((row, i) => {
        if (i !== idx) return row
        if (!checked) {
          return { ...row, select: false, lodingQty: 0, breakageQty: 0 }
        }
        // WMS.Web parity: auto-fill loading qty only in Insert mode (materialLoadingDetailsId == 0)
        return { ...row, select: true }
      })
    )
  }

  const toggleAllAdviceSelect = (checked: boolean) => {
    setAdviceRows((prev) => {
      if (!checked) {
        return prev.map((row) => {
          const rowLocked = isLocked || Number(row.materialLoadingDetailsPalletLinkId || 0) > 0
          return rowLocked ? row : { ...row, select: false, lodingQty: 0, breakageQty: 0 }
        })
      }
      const adviceTarget = Number(prev[0]?.adviceQty || 0)
      const preservedLoaded = getPreservedLinks(prev).reduce((s, r) => s + Number(r.lodingQty || 0), 0)
      let remaining = round3(
        adviceTarget - preservedLoaded - prev.reduce((s, r) => s + (r.select ? Number(r.lodingQty || 0) : 0), 0)
      )
      return prev.map((row) => {
        const rowLocked = isLocked || Number(row.materialLoadingDetailsPalletLinkId || 0) > 0
        if (rowLocked || row.select) return row
        const avail = Math.max(0, Number(row.pendingQty || 0) - Number(row.allotedQty || 0))
        if (adviceTarget > 0) {
          if (remaining <= 0) return row
          const qty = round3(Math.min(remaining, avail))
          remaining = round3(remaining - qty)
          return { ...row, select: true, lodingQty: qty }
        }
        return { ...row, select: true, lodingQty: round3(avail) }
      })
    })
  }

  const updateAdviceQty = (idx: number, field: 'lodingQty' | 'breakageQty', val: number) => {
    const row = adviceRows[idx]
    if (!row.select) {
      setAlert({ type: 'warning', message: 'Please check the row before editing quantity.' })
      return
    }
    const safeVal = round3(Number.isNaN(val) ? 0 : Math.max(0, val))
    const availMax = round3(Math.max(0, Number(row.pendingQty || 0) - Number(row.allotedQty || 0)))
    const preservedLoaded = getPreservedLinks(adviceRows).reduce((s, r) => s + Number(r.lodingQty || 0), 0)
    const otherLoaded = round3(
      preservedLoaded + adviceRows.reduce((s, r, ri) => (ri === idx ? s : s + Number(r.lodingQty || 0)), 0)
    )
    const adviceRemaining = round3(Math.max(0, Number(row.adviceQty || 0) - otherLoaded))

    if (field === 'lodingQty') {
      const loadAvailCap = round3(Math.max(0, availMax - Number(row.breakageQty || 0)))
      const cap = Number(row.adviceQty || 0) > 0 ? Math.min(adviceRemaining, loadAvailCap) : loadAvailCap
      if (safeVal > cap + 1e-6) {
        setAlert({ type: 'warning', message: `Loading Qty cannot exceed ${cap.toFixed(3)}.` })
        return
      }
    } else if (safeVal + Number(row.lodingQty || 0) > availMax + 1e-6) {
      setAlert({ type: 'warning', message: `Breakage Qty + Loading Qty cannot exceed available qty (${availMax.toFixed(3)}).` })
      return
    }
    setAdviceRows((prev) => prev.map((r, i) => (i === idx ? { ...r, [field]: safeVal } : r)))
  }

  const applyAdviceAllocation = () => {
    if (activeAdviceRowIndex !== null) {
      const activeParent = form.itemTransferDetails[activeAdviceRowIndex]
      // Preserve existing links that were NOT returned in the current modal (e.g. different header Pallet filter)
      const preservedLinks = getPreservedLinks(adviceRows)
      // Preserve saved links (materialLoadingDetailsPalletLinkId > 0) even if qty is set to 0
      const selectedRows = adviceRows.filter(
        (a) =>
          Number(a.materialLoadingDetailsPalletLinkId || 0) > 0 ||
          (a.select && (Number(a.lodingQty ?? 0) > 0 || Number(a.breakageQty ?? 0) > 0))
      )
      const merged = [...preservedLinks, ...selectedRows].map((a) => ({
        ...a,
        quantity: round3(Number(a.lodingQty ?? 0) + Number(a.breakageQty ?? 0)),
      }))
      const totalLoadingQty = round3(merged.reduce((sum, a) => sum + Number(a.lodingQty ?? 0), 0))
      const totalBreakageQty = round3(merged.reduce((sum, a) => sum + Number(a.breakageQty ?? 0), 0))
      const adviceTarget = round3(Number(activeParent?.adviceQty ?? adviceRows[0]?.adviceQty ?? 0))
      if (adviceTarget > 0 && totalLoadingQty > adviceTarget + 1e-6) {
        setAlert({
          type: 'error',
          message: `Total Loading Qty (${totalLoadingQty.toFixed(3)}) cannot exceed Advice Qty (${adviceTarget.toFixed(3)}).`,
        })
        return
      }
      const adviceIds = new Set<number>()
      for (const a of merged) {
        const id = Number(a.salesAdviceId || 0)
        if (id > 0) adviceIds.add(id)
      }
      // Cross-row Same Advice check against other already-allocated rows in this document
      form.itemTransferDetails.forEach((parentRow, pIdx) => {
        if (pIdx === activeAdviceRowIndex) return
        for (const lnk of parentRow.materialLoadingDetailsPalletLink || []) {
          const id = Number(lnk.salesAdviceId || parentRow.salesAdviceId || 0)
          if (id > 0) adviceIds.add(id)
        }
      })
      if (adviceIds.size > 1) {
        setAlert({ type: 'error', message: 'Please Select Same Advice' })
        return
      }

      setForm((prev) => {
        const parent = prev.itemTransferDetails[activeAdviceRowIndex]
        const nextShortClose = parent.shortClose && totalLoadingQty + totalBreakageQty > 0
          ? round3(Math.max(0, Number(parent.adviceQty || 0) - (totalLoadingQty + totalBreakageQty)))
          : 0

        return {
          ...prev,
          // WMS.Web parity: clear header Pallet, Location & Item after applying allocation
          palletMasterId: 0,
          palletName: '',
          locationMasterId: 0,
          locationName: '',
          prevLocationName: '',
          itemMasterId: 0,
          itemName: '',
          itemTransferDetails: prev.itemTransferDetails.map((row, idx) =>
            idx === activeAdviceRowIndex
              ? {
                ...row,
                lodingQty: totalLoadingQty,
                breakageQty: totalBreakageQty,
                shortCloseQty: nextShortClose,
                materialLoadingDetailsPalletLink: merged,
              }
              : row
          ),
        }
      })
    }
    setAdviceModalOpen(false)
    setActiveAdviceRowIndex(null)
  }

  const toggleShortClose = (idx: number, checked: boolean) => {
    setForm((prev) => ({
      ...prev,
      itemTransferDetails: prev.itemTransferDetails.map((r, i) => {
        if (i !== idx) return r
        const load = Number(r.lodingQty || 0)
        const brk = Number(r.breakageQty || 0)
        const scQty = checked && load + brk > 0 ? round3(Math.max(0, Number(r.adviceQty || 0) - (load + brk))) : 0
        return { ...r, shortClose: checked, shortCloseQty: scQty }
      }),
    }))
  }

  const openHeaderItemAllocation = (itemMasterId: number, batchNo?: string) => {
    if (form.itemTransferDetails.length === 0) {
      setAlert({ type: 'error', message: 'Please Load Detail Data' })
      return
    }
    const cleanBatch = (batchNo || '').trim().toLowerCase()
    const matchingIndices: number[] = []
    form.itemTransferDetails.forEach((r, idx) => {
      if (Number(r.itemMasterId || 0) === itemMasterId) matchingIndices.push(idx)
    })
    if (matchingIndices.length === 0) {
      setAlert({ type: 'error', message: 'Item not matched with Advice Item Details, Please Select Diff. Item' })
      return
    }
    let rowIdx = -1
    if (cleanBatch) {
      rowIdx = matchingIndices.find((idx) => String(form.itemTransferDetails[idx].batchNo || '').trim().toLowerCase() === cleanBatch) ?? -1
    }
    if (rowIdx < 0) {
      // Prefer an unfilled row when multiple batches of the same item exist
      rowIdx =
        matchingIndices.find((idx) => {
          const r = form.itemTransferDetails[idx]
          return Number(r.lodingQty || 0) + Number(r.breakageQty || 0) < Number(r.adviceQty || 0)
        }) ?? matchingIndices[0]
    }
    if (!form.palletMasterId || form.palletMasterId <= 0) {
      setAlert({ type: 'error', message: 'Please Select Pallet' })
      return
    }
    openAdviceAllocation(form.itemTransferDetails[rowIdx], rowIdx)
  }

  const handleQrScan = async (code: string) => {
    const clean = code.trim()
    if (!clean) return
    if (scanTarget === 'pallet') {
      const match = await lookupPalletByCode<PalletRaw>(clean, { type: 1, dataFlag: 1 })
      if (!match) {
        setAlert({ type: 'warning', message: 'Pallet not found.' })
        return
      }
      setForm((p) => ({
        ...p,
        palletMasterId: match.palletMasterId,
        palletName: match.palletName,
        locationMasterId: match.locationMasterId || p.locationMasterId,
        locationName: match.locationName || p.locationName,
        prevLocationName: match.prevLocationName || match.locationName || p.prevLocationName,
      }))
    } else if (scanTarget === 'item') {
      if (!hasValidFilter()) {
        setAlert({ type: 'error', message: 'Please Select Party OR (Category and Advice Doc No) first.' })
        return
      }
      if (form.itemTransferDetails.length === 0) {
        setAlert({ type: 'error', message: 'Please Load Detail Data' })
        return
      }
      const parsed = parseItemQr(clean)
      if (!parsed.valid) {
        setAlert({ type: 'error', message: 'Invalid Item QR code.' })
        return
      }
      const qs = new URLSearchParams({
        palletMasterId: String(form.palletMasterId || 0),
        itemName: parsed.itemCode,
        distinct: '1',
      }).toString()
      const res = await api.get<ItemRaw[]>(`${API_ENDPOINTS.MATERIAL_LOADINGS}/items?${qs}`)
      const match = Array.isArray(res.data) ? res.data[0] : undefined
      if (!match) {
        setAlert({ type: 'warning', message: 'Item not found.' })
        return
      }
      setForm((p) => ({ ...p, itemMasterId: match.itemMasterId, itemName: match.itemName }))
      openHeaderItemAllocation(match.itemMasterId, parsed.itemBatch)
    }
  }

  const isLocked = isEdit && Number(form.usedQuantity || 0) > 0
  const filterLocked = isEdit || isLocked || detailsLoaded
  const fyBounds = isEdit ? getFinancialYearBounds(form.yearId) : {}

  const totals = useMemo(
    () => {
      const raw = form.itemTransferDetails.reduce<{ advice: number; loading: number; breakage: number }>(
        (acc, r) => ({
          advice: acc.advice + Number(r.adviceQty || 0),
          loading: acc.loading + Number(r.lodingQty || 0),
          breakage: acc.breakage + Number(r.breakageQty || 0),
        }),
        { advice: 0, loading: 0, breakage: 0 }
      )
      return {
        advice: round3(raw.advice),
        loading: round3(raw.loading),
        breakage: round3(raw.breakage),
      }
    },
    [form.itemTransferDetails]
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
    if (!form.fromDate?.trim()) errs.fromDate = 'Required'
    if (!form.toDate?.trim()) errs.toDate = 'Required'
    if (!isEdit && !hasValidFilter()) addFilterErrors(errs)
    if (Object.keys(errs).length > 0) {
      setFieldErrors(errs)
      scrollToFirstError()
      return
    }
    setFieldErrors({})

    const activeRows = form.itemTransferDetails.filter(
      (r) =>
        Number(r.lodingQty ?? 0) > 0 ||
        Number(r.breakageQty ?? 0) > 0 ||
        Number(r.materialLoadingDetailsId ?? 0) > 0
    )
    if (activeRows.length === 0) {
      setAlert({ type: 'error', message: 'Please allocate at least one item before submitting.' })
      return
    }
    for (let i = 0; i < form.itemTransferDetails.length; i++) {
      const r = form.itemTransferDetails[i]
      const isActive =
        Number(r.lodingQty ?? 0) > 0 ||
        Number(r.breakageQty ?? 0) > 0 ||
        Number(r.materialLoadingDetailsId ?? 0) > 0
      if (!isActive) continue
      const preBrk = Number(r.preBreakageQty ?? 0)
      if (preBrk > 0 && Number(r.breakageQty ?? 0) < preBrk) {
        setAlert({ type: 'error', message: `Breakage Qty cannot be less than previous breakage qty (${preBrk}) At Row ${i + 1}.` })
        return
      }
    }

    setSaving(true)
    try {
      const payloadRows = activeRows.map((r) => ({
        ...r,
        materialLoadingDetailsPalletLink: (r.materialLoadingDetailsPalletLink || []).map((lnk) => {
          const nextQty = round3(Number(lnk.lodingQty ?? 0) + Number(lnk.breakageQty ?? 0))
          const preQty =
            Number(lnk.preQuantity || 0) > 0
              ? Number(lnk.preQuantity)
              : Number(lnk.materialLoadingDetailsPalletLinkId || 0) > 0
                ? nextQty
                : 0
          return {
            ...lnk,
            quantity: nextQty,
            preQuantity: preQty,
          }
        }),
      }))
      const { itemTransferDetails: _unused, ...header } = form
      const res = await commonService.save(API_ENDPOINTS.MATERIAL_LOADINGS, {
        ...header,
        itemTransferDetailsJson: JSON.stringify(payloadRows),
      })
      if (res.code === 200) {
        if (onSaved) onSaved()
        else navigate('/transactions/material-loadings', { replace: true })
      }
      else setAlert({ type: 'error', message: res.message || 'Failed to save material loading.' })
    } catch {
      setAlert({ type: 'error', message: 'Unable to save material loading. Please try again.' })
    } finally {
      setSaving(false)
    }
  }

  return (
    <form onSubmit={handleSave} noValidate className="space-y-3">
      {alert && <AlertBanner type={alert.type} message={alert.message} onClose={() => setAlert(null)} />}

      {loading ? (
        <FormSkeleton fields={9} showTable tableColumns={11} tableRows={6} />
      ) : (
        <>
          <EditPageHeader
            controller="MaterialLoading"
            fallbackTitle="Material Loading"
            isEdit={isEdit}
            isViewOnly={isViewOnly}
            onEditClick={!serverViewOnly ? exitViewMode : undefined}
            documentNo={form.documentNo || (isEdit ? numericId : null)}
            saving={saving}
            onCancel={() => (onClose ? onClose() : navigate('/transactions/material-loadings'))}
            onHistoryClick={() => setHistoryOpen(true)}
          />
          <fieldset disabled={isViewOnly} className="min-w-0 space-y-3">
            <TransactionHeaderCard
              controller="MaterialLoading"
              mode={isViewOnly ? 'view' : isEdit ? 'edit' : 'add'}
              companyName={form.companyName}
              branchName={form.branchGodownName}
              documentNo={form.documentNo}
              documentDate={form.documentDate}
              documentDateDisabled={isEdit || isLocked}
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
                fetchDocNo(0, d)
              }}
              collapsedSummary={
                [
                  form.documentNo ? `#${form.documentNo}` : '',
                  form.documentDate,
                  form.partyAccountName,
                  form.docNo ? `Adv: ${form.docNo}` : '',
                ]
                  .filter(Boolean)
                  .join(' • ')
              }
              adviceNo={{
                label: 'Advice No',
                value: form.docNo,
                placeholder: 'Filter by Doc No',
                disabled: filterLocked,
                error: fieldErrors.docNo,
                onChange: (val) => {
                  setForm({ ...form, docNo: val })
                  if (val.trim() && form.categoryMasterId > 0) clearFilterErrors()
                  else clearFieldError('docNo')
                },
              }}
              partyLookup={{
                label: 'Party Name',
                value: form.partyAccountName,
                disabled: filterLocked,
                error: fieldErrors.party,
                fetchPaged: fetchParties,
                onSelect: (opt) => {
                  setForm((p) => ({ ...p, partyAccountMasterId: opt.raw.accountMasterId, partyAccountName: opt.raw.accountName }))
                  clearFilterErrors()
                },
                onClear: () => setForm((p) => ({ ...p, partyAccountMasterId: 0, partyAccountName: '' })),
              }}
              item={{
                label: 'Item',
                value: form.itemName,
                disabled: isLocked,
                fetchPaged: fetchItems,
                onSelect: (opt) => {
                  setForm((p) => ({ ...p, itemMasterId: opt.raw.itemMasterId, itemName: opt.raw.itemName }))
                  openHeaderItemAllocation(opt.raw.itemMasterId)
                },
                onClear: () => setForm((p) => ({ ...p, itemMasterId: 0, itemName: '' })),
                onQrClick: () => setScanTarget('item'),
              }}
              category={{
                label: 'Advice Category',
                value: form.categoryMasterId,
                initialLabel: form.categoryName || '',
                apiType: 'SalesAdviceCategoryMaster',
                formId: getFormId('MaterialLoading'),
                disabled: filterLocked,
                error: fieldErrors.categoryMasterId,
                onChange: (v) => {
                  const id = Number(v)
                  setForm({ ...form, categoryMasterId: id })
                  if (id > 0 && String(form.docNo ?? '').trim()) clearFilterErrors()
                  else clearFieldError('categoryMasterId')
                  const lock = checkDateLock(form.documentDate, id)
                  if (lock.locked) {
                    setAlert({ type: 'warning', message: lock.message! })
                  }
                },
              }}
              dateRange={{
                fromDate: form.fromDate,
                toDate: form.toDate,
                disabled: filterLocked,
                fromError: fieldErrors.fromDate,
                toError: fieldErrors.toDate,
                onFromChange: (d) => {
                  setForm({ ...form, fromDate: d })
                  clearFieldError('fromDate')
                },
                onToChange: (d) => {
                  setForm({ ...form, toDate: d })
                  clearFieldError('toDate')
                },
              }}
              pallet={{
                label: 'Pallet',
                value: form.palletName,
                disabled: isLocked,
                fetchPaged: fetchPallets,
                onSelect: (opt) =>
                  setForm((p) => ({
                    ...p,
                    palletMasterId: opt.raw.palletMasterId,
                    palletName: opt.raw.palletName,
                    locationMasterId: opt.raw.locationMasterId || p.locationMasterId,
                    locationName: opt.raw.locationName || p.locationName,
                    prevLocationName: opt.raw.prevLocationName || opt.raw.locationName || p.prevLocationName,
                  })),
                onClear: () => setForm((p) => ({ ...p, palletMasterId: 0, palletName: '', prevLocationName: '' })),
                onQrClick: () => setScanTarget('pallet'),
                captionLabel: 'Prev Location',
                captionValue: form.prevLocationName,
              }}
            />

            <CollapsibleCard
              title="Product Details"
              bodyClassName=""
              collapsedSummary={`${form.itemTransferDetails.length} item${form.itemTransferDetails.length === 1 ? '' : 's'} • Loading: ${totals.loading.toFixed(3)} • Breakage: ${totals.breakage.toFixed(3)}`}
              headerCenter={
                <WmsButton variant="dark" icon={faSearch} disabled={filterLocked} onClick={handleGetData} className="px-4">
                  Get Data
                </WmsButton>
              }
            >
              <ResponsiveDetailTable
                controller="MaterialLoading"
                rows={sortedDetails}
                loading={loadingDetails}
                tableClassName="min-w-[1100px]"
                onSort={handleSort}
                renderSortIcon={renderSortIcon}
                emptyTitle="No advice items loaded"
                emptyHint='Click "Get Data" to load Sales Advice items.'
                mobileSummaryLeft={`Total Items (${form.itemTransferDetails.length})`}
                mobileSummaryRight={`Loading: ${totals.loading.toFixed(3)} / ${totals.advice.toFixed(3)}`}
                showSrNo
                srNoWidth={20}
                rowClassName={(d) => {
                  const loadedTotal = Number(d.lodingQty || 0) + Number(d.breakageQty || 0)
                  const isFull = loadedTotal > 0 && loadedTotal >= Number(d.adviceQty || 0)
                  const isPartial = loadedTotal > 0 && !isFull
                  return isFull
                    ? 'bg-violet-100 hover:bg-violet-200 dark:bg-violet-950 dark:hover:bg-violet-900'
                    : isPartial
                      ? 'bg-fuchsia-100 hover:bg-fuchsia-200 dark:bg-fuchsia-950 dark:hover:bg-fuchsia-900'
                      : 'bg-white hover:bg-slate-50 dark:bg-slate-900 dark:hover:bg-slate-800/60'
                }}
                columns={[
                  {
                    key: 'adviceNo',
                    header: 'Advice No',
                    sortKey: 'adviceNo',
                    headerClassName: 'min-w-[100px]',
                    cellClassName: 'font-medium text-slate-800 dark:text-slate-100',
                    footer: () => 'Total',
                    render: (d) => String(d.docNo ?? d.adviceNo ?? d.documentNo ?? ''),
                  },
                  {
                    key: 'adviceDate',
                    header: 'Advice Date',
                    sortKey: 'adviceDate',
                    headerClassName: 'min-w-[110px]',
                    cellClassName: 'text-slate-600 dark:text-slate-300',
                    render: (d) => String(d.adviceDate ?? d.documentDate ?? ''),
                  },
                  {
                    key: 'itemName',
                    header: 'Item',
                    sortKey: 'itemName',
                    sticky: 'left',
                    mobile: 'primary',
                    headerClassName: 'min-w-[260px]',
                    cellClassName: 'text-slate-800 dark:text-slate-100',
                    render: (d) => String(d.itemName ?? ''),
                  },
                  {
                    key: 'batchNo',
                    header: 'Batch No',
                    sortKey: 'batchNo',
                    headerClassName: 'min-w-[100px]',
                    cellClassName: 'text-slate-600 dark:text-slate-300',
                    render: (d) => String(d.batchNo ?? '') || '—',
                  },
                  {
                    key: 'unit',
                    header: 'Unit',
                    sortKey: 'unit',
                    mobile: 'hide',
                    headerClassName: 'min-w-[70px]',
                    cellClassName: 'text-slate-500 dark:text-slate-400',
                    render: (d) => String(d.unit ?? ''),
                  },
                  {
                    key: 'adviceQty',
                    header: 'Advice Qty',
                    sortKey: 'adviceQty',
                    align: 'right',
                    headerClassName: 'min-w-[105px]',
                    cellClassName: 'tabular-nums',
                    footerClassName: 'tabular-nums',
                    footer: () => totals.advice.toFixed(3),
                    mobileLabel: (d) => (d.unit ? `Advice Qty (${d.unit})` : 'Advice Qty'),
                    render: (d) => Number(d.adviceQty ?? 0).toFixed(3),
                  },
                  {
                    key: 'lodingQty',
                    header: 'Loading Qty',
                    sortKey: 'lodingQty',
                    align: 'right',
                    headerClassName: 'min-w-[105px]',
                    cellClassName: 'tabular-nums',
                    footerClassName: 'tabular-nums',
                    footer: () => totals.loading.toFixed(3),
                    render: (d) => Number(d.lodingQty ?? 0).toFixed(3),
                  },
                  {
                    key: 'breakageQty',
                    header: 'Breakage Qty',
                    sortKey: 'breakageQty',
                    align: 'right',
                    headerClassName: 'min-w-[110px]',
                    cellClassName: 'tabular-nums',
                    footerClassName: 'tabular-nums',
                    footer: () => totals.breakage.toFixed(3),
                    render: (d) => Number(d.breakageQty ?? 0).toFixed(3),
                  },
                  {
                    key: 'shortClose',
                    header: 'Short Close',
                    sortKey: 'shortClose',
                    align: 'center',
                    headerClassName: 'min-w-[95px]',
                    render: (d, origIdx) => (
                      <input
                        type="checkbox"
                        checked={Boolean(d.shortClose)}
                        disabled={isLocked}
                        onChange={(e) => toggleShortClose(origIdx, e.target.checked)}
                        className="wms-checkbox"
                      />
                    ),
                  },
                  {
                    key: 'shortCloseQty',
                    header: 'SC Qty',
                    sortKey: 'shortCloseQty',
                    align: 'right',
                    headerClassName: 'min-w-[90px]',
                    cellClassName: 'tabular-nums',
                    render: (d) => Number(d.shortCloseQty ?? 0).toFixed(3),
                  },
                  {
                    key: 'action',
                    header: 'Action',
                    align: 'center',
                    mobile: 'full',
                    render: (d, origIdx) => (
                      <button
                        type="button"
                        onClick={() => openAdviceAllocation(d, origIdx)}
                        className="inline-flex w-full items-center justify-center gap-1 whitespace-nowrap rounded-full bg-brand-50 px-3 py-1.5 text-[11px] font-semibold text-brand-700 hover:bg-brand-100 dark:bg-brand-950/70 dark:text-brand-300 dark:hover:bg-brand-900/70 md:w-auto md:py-1"
                      >
                        <img src={APP_ICONS.stock} alt="" className="h-3.5 w-3.5 shrink-0 object-contain" />
                        Pallet Allocation{d.materialLoadingDetailsPalletLink?.length ? ` (${d.materialLoadingDetailsPalletLink.length})` : ''}
                      </button>
                    ),
                  },
                ]}
              />
            </CollapsibleCard>

          </fieldset>
        </>
      )}

      {/* Advice List Pallet Allocation Modal */}
      <Modal
        open={adviceModalOpen}
        title="Advice List - Pallet Allocation"
        onClose={() => { setAdviceModalOpen(false); setAdviceSearch('') }}
        maxWidth="max-w-full sm:max-w-[92vw] lg:max-w-[90vw] sm:w-[92vw] lg:w-[90vw]"
        headerExtra={
          <div className="relative min-w-0 flex-1 sm:w-64 sm:flex-none">
            <FontAwesomeIcon
              icon={faSearch}
              className="pointer-events-none absolute left-2.5 top-1/2 -translate-y-1/2 text-[11px] text-slate-400 dark:text-slate-500"
            />
            <input
              type="text"
              value={adviceSearch}
              onChange={(e) => setAdviceSearch(e.target.value)}
              placeholder="Search pallet or location..."
              aria-label="Search pallet, location, batch, or advice number"
              className="wms-input h-8 pl-8 pr-7 text-xs"
            />
            {adviceSearch && (
              <button
                type="button"
                onClick={() => setAdviceSearch('')}
                title="Clear search"
                className="absolute right-1.5 top-1/2 -translate-y-1/2 rounded p-1 text-slate-400 hover:bg-slate-100 hover:text-slate-600 dark:hover:bg-slate-800 dark:hover:text-slate-200"
              >
                <FontAwesomeIcon icon={faXmark} className="text-[11px]" />
              </button>
            )}
          </div>
        }
      >
        {(() => {
          const activeParent = activeAdviceRowIndex !== null ? form.itemTransferDetails[activeAdviceRowIndex] : null
          const q = adviceSearch.trim().toLowerCase()
          const filteredAdviceRows = adviceRows
            .map((row, idx) => ({ row, idx }))
            .filter(({ row }) => {
              if (!q) return true
              return (
                String(row.palletName ?? '').toLowerCase().includes(q) ||
                String(row.locationName ?? '').toLowerCase().includes(q) ||
                String(row.batchNo ?? '').toLowerCase().includes(q) ||
                String(row.adviceNo ?? activeParent?.docNo ?? '').toLowerCase().includes(q)
              )
            })
          const adviceTarget = round3(Number(activeParent?.adviceQty ?? adviceRows[0]?.adviceQty ?? 0))
          const availTotal = round3(adviceRows.reduce((s, r) => s + Number(r.pendingQty ?? 0), 0))
          const preservedLinks = getPreservedLinks(adviceRows)
          const preservedLoading = round3(preservedLinks.reduce((s, r) => s + Number(r.lodingQty ?? 0), 0))
          const preservedBreakage = round3(preservedLinks.reduce((s, r) => s + Number(r.breakageQty ?? 0), 0))
          const loadingTotal = round3(adviceRows.reduce((s, r) => s + Number(r.lodingQty ?? 0), 0) + preservedLoading)
          const breakageTotal = round3(adviceRows.reduce((s, r) => s + Number(r.breakageQty ?? 0), 0) + preservedBreakage)
          const diffQty = round3(adviceTarget - loadingTotal)
          const diffCls =
            diffQty > 0
              ? 'border-amber-200 bg-amber-50 text-amber-700 dark:border-amber-800/70 dark:bg-amber-950/60 dark:text-amber-300'
              : diffQty < 0
                ? 'border-rose-200 bg-rose-50 text-rose-700 dark:border-rose-800/70 dark:bg-rose-950/60 dark:text-rose-300'
                : 'border-emerald-200 bg-emerald-50 text-emerald-700 dark:border-emerald-800/70 dark:bg-emerald-950/60 dark:text-emerald-300'
          const diffLabel = diffQty > 0 ? 'Remaining' : diffQty < 0 ? 'Excess' : 'Matched'

          return (
            <>
              {activeParent && (
                <div className="mb-3 flex flex-wrap items-center justify-between gap-2 rounded-xl border border-slate-200/90 bg-slate-50/70 px-3.5 py-2 text-xs dark:border-slate-800 dark:bg-slate-800/60">
                  <div className="min-w-0 truncate">
                    <span className="font-medium text-slate-500 dark:text-slate-400">Item:</span>{' '}
                    <span className="font-bold text-slate-800 dark:text-slate-100">{String(activeParent.itemName ?? '')}</span>
                  </div>
                  <div className="flex flex-wrap items-center gap-x-3 gap-y-1 text-slate-600 dark:text-slate-300">
                    {Boolean(activeParent.batchNo) && (
                      <span><span className="font-medium text-slate-500 dark:text-slate-400">Batch:</span> <span className="font-semibold text-slate-800 dark:text-slate-100">{String(activeParent.batchNo)}</span></span>
                    )}
                    <span><span className="font-medium text-slate-500 dark:text-slate-400">Advice Qty:</span> <span className="font-bold tabular-nums text-slate-800 dark:text-slate-100">{adviceTarget.toFixed(3)}</span></span>
                  </div>
                </div>
              )}

              <div className="max-h-[48vh] overflow-auto rounded-xl border border-slate-200/90 dark:border-slate-800 sm:max-h-[60vh]">
                <ResponsiveDetailTable
                  controller="MaterialLoadingPalletAllocation"
                  rows={filteredAdviceRows.map(({ row, idx }) => ({ row, origIdx: idx }))}
                  loading={adviceLoading}
                  compact
                  tableClassName="min-w-[920px] table-fixed md:table-auto"
                  scrollClassName="overflow-visible"
                  emptyTitle={
                    adviceRows.length === 0
                      ? 'No pallet stock records found'
                      : `No matching pallet or location found for "${adviceSearch.trim()}"`
                  }
                  emptyHint={
                    adviceRows.length === 0
                      ? 'No pallet stock records found for this advice line.'
                      : 'Try searching with another pallet, location, or batch.'
                  }
                  mobileSummaryLeft={`Total (${adviceRows.length})`}
                  mobileSummaryRight={`Loaded: ${loadingTotal.toFixed(3)} / ${adviceTarget.toFixed(3)}`}
                  showSrNo
                  srNoWidth={20}
                  onRowClick={(a, idx) => {
                    const lockCheck = isLocked || Number(a.materialLoadingDetailsPalletLinkId || 0) > 0
                    if (!lockCheck) toggleAdviceSelect(idx, !a.select)
                  }}
                  rowClassName={(a) => {
                    const lockCheck = isLocked || Number(a.materialLoadingDetailsPalletLinkId || 0) > 0
                    return `${lockCheck ? '' : 'cursor-pointer '}${a.select ? 'bg-brand-50/90 hover:bg-brand-100/80 hover:shadow-[inset_3px_0_0_0_rgb(var(--brand-600))] dark:bg-brand-950/60 dark:hover:bg-brand-950/80 dark:hover:shadow-[inset_3px_0_0_0_rgb(var(--brand-500))]' : 'bg-white hover:bg-brand-50/50 hover:shadow-[inset_3px_0_0_0_rgb(var(--brand-600))] dark:bg-slate-900 dark:hover:bg-brand-950/30 dark:hover:shadow-[inset_3px_0_0_0_rgb(var(--brand-500))]'}`
                  }}
                  columns={[
                    {
                      key: 'select',
                      header: 'Select',
                      align: 'center',
                      mobile: 'action',
                      headerClassName: 'w-9 px-1.5',
                      cellClassName: 'w-9 px-1.5',
                      headerNode: (
                        <input
                          type="checkbox"
                          title="Select / Deselect All"
                          disabled={isLocked || adviceRows.length === 0}
                          checked={adviceRows.length > 0 && adviceRows.every((r) => Boolean(r.select))}
                          onChange={(e) => toggleAllAdviceSelect(e.target.checked)}
                          className="wms-checkbox h-4 w-4"
                        />
                      ),
                      render: (a, idx) => {
                        const lockCheck = isLocked || Number(a.materialLoadingDetailsPalletLinkId || 0) > 0
                        return (
                          <div onClick={(e) => e.stopPropagation()}>
                            <input
                              type="checkbox"
                              checked={Boolean(a.select)}
                              disabled={lockCheck}
                              onChange={(e) => toggleAdviceSelect(idx, e.target.checked)}
                              className="wms-checkbox h-4 w-4"
                            />
                          </div>
                        )
                      },
                    },
                    {
                      key: 'adviceNo',
                      header: 'Advice No',
                      headerClassName: 'whitespace-nowrap',
                      cellClassName: 'font-medium text-slate-800 whitespace-nowrap dark:text-slate-100',
                      footer: () => 'Total',
                      render: (a) => String(a.adviceNo ?? activeParent?.docNo ?? ''),
                    },
                    {
                      key: 'adviceDate',
                      header: 'Advice Date',
                      headerClassName: 'whitespace-nowrap',
                      cellClassName: 'text-slate-600 whitespace-nowrap dark:text-slate-300',
                      render: (a) => String(a.adviceDate ?? activeParent?.adviceDate ?? activeParent?.documentDate ?? ''),
                    },
                    {
                      key: 'adviceQty',
                      header: 'Advice Qty',
                      align: 'right',
                      headerClassName: 'w-24 whitespace-nowrap',
                      cellClassName: 'w-24 tabular-nums whitespace-nowrap',
                      render: (a) => Number(a.adviceQty ?? 0).toFixed(3),
                    },
                    {
                      key: 'allotedQty',
                      header: 'Alloted Qty',
                      align: 'right',
                      headerClassName: 'w-24 whitespace-nowrap',
                      cellClassName: 'w-24 tabular-nums whitespace-nowrap',
                      render: (a) => Number(a.allotedQty ?? 0).toFixed(3),
                    },
                    {
                      key: 'lodingQty',
                      header: 'Loading Qty',
                      align: 'right',
                      headerClassName: 'w-24 whitespace-nowrap',
                      cellClassName: 'w-24',
                      footerClassName: 'tabular-nums',
                      footer: () => loadingTotal.toFixed(3),
                      render: (a, idx) => (
                        <div onClick={(e) => e.stopPropagation()}>
                          <WmsInput
                            type="number"
                            step="any"
                            value={Number(a.lodingQty ?? 0)}
                            disabled={isLocked || !a.select}
                            onChange={(e) => updateAdviceQty(idx, 'lodingQty', Number(e.target.value))}
                            className="md:h-7 md:py-0.5 md:px-2"
                          />
                        </div>
                      ),
                    },
                    {
                      key: 'breakageQty',
                      header: 'Breakage Qty',
                      align: 'right',
                      headerClassName: 'w-24 whitespace-nowrap',
                      cellClassName: 'w-24',
                      footerClassName: 'tabular-nums',
                      footer: () => breakageTotal.toFixed(3),
                      render: (a, idx) => (
                        <div onClick={(e) => e.stopPropagation()}>
                          <WmsInput
                            type="number"
                            step="any"
                            value={Number(a.breakageQty ?? 0)}
                            disabled={isLocked || !a.select}
                            onChange={(e) => updateAdviceQty(idx, 'breakageQty', Number(e.target.value))}
                            className="md:h-7 md:py-0.5 md:px-2"
                          />
                        </div>
                      ),
                    },
                    {
                      key: 'pendingQty',
                      header: 'Available Qty',
                      align: 'right',
                      headerClassName: 'w-24 whitespace-nowrap',
                      cellClassName: 'w-24 tabular-nums whitespace-nowrap',
                      footerClassName: 'tabular-nums',
                      footer: () => availTotal.toFixed(3),
                      render: (a) => Number(a.pendingQty ?? 0).toFixed(3),
                    },
                    {
                      key: 'batchNo',
                      header: 'Batch No',
                      headerClassName: 'whitespace-nowrap',
                      cellClassName: 'text-slate-600 whitespace-nowrap dark:text-slate-300',
                      render: (a) => String(a.batchNo ?? '') || '—',
                    },
                    {
                      key: 'palletName',
                      header: 'Pallet Name',
                      mobile: 'primary',
                      headerClassName: 'whitespace-nowrap',
                      cellClassName: 'font-medium text-slate-800 whitespace-nowrap dark:text-slate-100',
                      render: (a) => String(a.palletName ?? ''),
                    },
                    {
                      key: 'locationName',
                      header: 'Location Name',
                      headerClassName: 'whitespace-nowrap',
                      cellClassName: 'text-slate-600 whitespace-nowrap dark:text-slate-300',
                      render: (a) => String(a.locationName ?? '') || '—',
                    },
                  ]}
                />
              </div>

              <div className="mt-3 flex flex-wrap items-center justify-between gap-2">
                <div className={`inline-flex flex-wrap items-center gap-x-2 gap-y-0.5 rounded-md border px-3 py-1.5 text-xs font-semibold ${diffCls}`}>
                  <span>{diffLabel}:</span>
                  <span className="tabular-nums">{Math.abs(diffQty).toFixed(3)}</span>
                  <span className="font-normal opacity-80">
                    (Advice {adviceTarget.toFixed(3)} − Loaded {loadingTotal.toFixed(3)})
                  </span>
                </div>
                <div className="flex w-full items-center justify-end gap-2 sm:w-auto">
                  {isEdit && numericId > 0 && (
                    <button
                      type="button"
                      onClick={() => setHistoryOpen(true)}
                      title="Audit History"
                      className="mr-auto inline-flex h-8 items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-2.5 text-xs font-medium text-slate-600 transition hover:border-brand-300 hover:bg-brand-50 hover:text-brand-700 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-300 dark:hover:border-brand-500/60 dark:hover:text-white sm:mr-0"
                    >
                      <img src={APP_ICONS.activity} alt="" className="h-3.5 w-3.5 object-contain" />
                      <span>History</span>
                    </button>
                  )}
                  <WmsButton variant="secondary" onClick={() => setAdviceModalOpen(false)}>
                    Cancel
                  </WmsButton>
                  <WmsButton variant="primary" disabled={isLocked} onClick={applyAdviceAllocation}>
                    Apply Allocation
                  </WmsButton>
                </div>
              </div>
            </>
          )
        })()}
      </Modal>

      <QrScannerModal
        open={scanTarget !== null}
        title={scanTarget === 'pallet' ? 'Scan Pallet QR' : scanTarget === 'item' ? 'Scan Item QR' : 'Scan QR Code'}
        onClose={() => setScanTarget(null)}
        onScan={handleQrScan}
      />
      <AuditHistoryModal
        open={historyOpen}
        formId={getFormId('MaterialLoading')}
        recordId={numericId}
        title={`Material Loading${form.documentNo ? ` #${form.documentNo}` : ''}`}
        onClose={() => setHistoryOpen(false)}
      />
    </form>
  )
}
