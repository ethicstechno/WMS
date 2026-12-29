import { FormEvent, useCallback, useEffect, useMemo, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { useRouteId } from '../../../hooks/useRouteId'
import { useTableSort, compareValues, useRowIndexLookup } from '../../../hooks/useTableSort'
import { useDocumentNo } from '../../../hooks/useDocumentNo'
import { useFieldErrors } from '../../../hooks/useFieldErrors'
import { useRemoveDetailRow } from '../../../hooks/useRemoveDetailRow'
import { RowActions } from '../../../common/RowActions'
import { EditPageHeader } from '../../../common/EditPageHeader'
import { ResponsiveDetailTable } from '../../../common/ResponsiveDetailTable'
import { TransactionHeaderCard } from '../../../common/TransactionHeaderCard'
import { LocationRaw, PalletRaw } from '../../../types/lookups'
import { findPalletLocationConflict, round3 } from '../shared/palletRules'
import { validateTransactionHeader } from '../shared/transactionValidation'
import { api } from '../../../api/client'
import { DropDownKeyValue, PagedResult } from '../../../api/types'
import { AlertBanner } from '../../../common/AlertBanner'
import { FormSkeleton } from '../../../common/WmsSkeleton'
import { AsyncLookupInput } from '../../../common/AsyncLookupInput'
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

export function StockReceiptEditPage() {
  const { numericId, isEdit } = useRouteId()
  const navigate = useNavigate()
  const { user, getFormId } = useAuth()
  const removeDetailRow = useRemoveDetailRow()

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
  const [isViewOnly, setIsViewOnly] = useState(false)
  const [historyOpen, setHistoryOpen] = useState(false)
  const [alert, setAlert] = useState<{ type: 'success' | 'error' | 'warning'; message: string } | null>(null)
  const { fieldErrors, setFieldErrors, clearFieldError, scrollToFirstError } = useFieldErrors()
  const [itemSearch, setItemSearch] = useState('')
  const [batchNoInput, setBatchNoInput] = useState('')
  const [scanTarget, setScanTarget] = useState<
    'pallet' | 'location' | 'item' | { type: 'rowPallet' | 'rowLocation'; idx: number } | null
  >(null)
  const [locationLockedByPallet, setLocationLockedByPallet] = useState(false)
  const [swappedDeleteIds, setSwappedDeleteIds] = useState<number[]>([])
  const { handleSort, renderSortIcon, sortRows } = useTableSort<StockReceiptDetail>()

  const sortedDetails = useMemo(
    () =>
      sortRows(form.stockReceiptDetails, (a, b, col) => {
        if (col === 'quantity') return compareValues(a.quantity, b.quantity, 'number')
        return compareValues(a[col as keyof StockReceiptDetail], b[col as keyof StockReceiptDetail], 'string')
      }),
    [form.stockReceiptDetails, sortRows]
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
        i !== idx &&
        ex.itemMasterId === item.itemMasterId &&
        (ex.batchNo || '').trim().toLowerCase() === rowBatch
    )
    if (dupFound) {
      setAlert({ type: 'warning', message: 'This Item Already Exist,Please Select Diff. Item' })
      return
    }
    if (row.stockReceiptDetailsId > 0) {
      const oldId = row.stockReceiptDetailsId
      setSwappedDeleteIds((prev) => (prev.includes(oldId) ? prev : [...prev, oldId]))
    }
    setForm((prev) => ({
      ...prev,
      stockReceiptDetails: prev.stockReceiptDetails.map((d, i) =>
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
      ),
    }))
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
    api.get<Lookups>('/stock-receipts/lookups').then((res) => {
      if (res.code === 200 && res.data) setLookups(res.data)
    })
  }, [])

  const fetchDocNo = useDocumentNo('StockReceipt', isEdit, (docNo) => {
    setForm((prev) => ({ ...prev, documentNo: docNo }))
  })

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
    api
      .get<StockReceiptForm>(`/stock-receipts/${numericId}`)
      .then((res) => {
        if (!active) return
        if (res.code === 200 && res.data) {
          if (res.isViewOnly) { setIsViewOnly(true); setAlert({ type: 'warning', message: res.message || 'This record is opened in view-only mode.' }) }
          setForm({
            ...createEmptyForm(),
            ...res.data,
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
    const res = await api.get<StockReceiptDetail[]>(`/stock-receipts/item-details?${qs}`)
    if (res.code === 200 && Array.isArray(res.data) && res.data.length > 0) {
      const defaultStatus = lookups.batchStatuses.find((b) => String(b.value) !== '0')?.displayName || ''
      const dupFound = res.data.some((d) =>
        form.stockReceiptDetails.some(
          (ex) => ex.itemMasterId === d.itemMasterId && (ex.batchNo || '').trim().toLowerCase() === (d.batchNo || queryBatch).trim().toLowerCase()
        )
      )
      if (dupFound) {
        setAlert({ type: 'warning', message: 'This Item Already Exist,Please Select Diff. Item' })
        return
      }
      setForm((prev) => {
        const alreadyInPrev = res.data!.some((d) =>
          prev.stockReceiptDetails.some(
            (ex) => ex.itemMasterId === d.itemMasterId && (ex.batchNo || '').trim().toLowerCase() === (d.batchNo || queryBatch).trim().toLowerCase()
          )
        )
        if (alreadyInPrev) return prev
        const headerLocConflict = prev.palletMasterId > 0 && prev.locationMasterId > 0
          ? findPalletLocationConflict(prev.stockReceiptDetails, -1, prev.palletMasterId, prev.locationMasterId, prev.palletMasterId, prev.locationMasterId)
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

  const updateDetail = (idx: number, patch: Partial<StockReceiptDetail>) => {
    setForm((prev) => ({
      ...prev,
      stockReceiptDetails: prev.stockReceiptDetails.map((d, i) => (i === idx ? { ...d, ...patch } : d)),
    }))
  }

  const removeDetail = (idx: number, detail: StockReceiptDetail) =>
    removeDetailRow({
      endpoint: '/stock-receipts/details',
      rowCount: form.stockReceiptDetails.length,
      detailId: detail.stockReceiptDetailsId,
      setAlert,
      onRemoved: () => {
        setFieldErrors((prev) => {
          const next: Record<string, string> = {}
          for (const [k, v] of Object.entries(prev)) {
            if (!k.startsWith('row_')) next[k] = v
          }
          return next
        })
        setForm((prev) => ({
          ...prev,
          stockReceiptDetails: prev.stockReceiptDetails.filter((_, i) => i !== idx),
        }))
      },
    })

  const isLocked = isEdit && Number(form.usedQuantity || 0) > 0
  const fyBounds = isEdit ? getFinancialYearBounds(form.yearId) : {}

  const totalQty = useMemo(
    () => round3(form.stockReceiptDetails.reduce((sum, d) => sum + Number(d.quantity || 0), 0)),
    [form.stockReceiptDetails]
  )

  const handleSave = async (e: FormEvent) => {
    e.preventDefault()
    if (isViewOnly) return
    if (saving) return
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
      const rowNo = i + 1
      if (!row.itemMasterId || row.itemMasterId <= 0) errs[`row_${i}_item`] = 'Required'
      if (!row.batchNo || row.batchNo.replace(/\s+/g, '').length === 0) errs[`row_${i}_batchNo`] = 'Required'
      if (!Number(row.quantity) || Number(row.quantity) <= 0) errs[`row_${i}_quantity`] = 'Must be > 0'
      const resolvedPalletId = row.palletMasterId || form.palletMasterId
      if (!resolvedPalletId || resolvedPalletId <= 0) errs[`row_${i}_pallet`] = 'Required'
      const resolvedLocationId = row.locationMasterId || form.locationMasterId
      if (!resolvedLocationId || resolvedLocationId <= 0) errs[`row_${i}_location`] = 'Required'

      if (!firstBusinessError) {
        if (resolvedPalletId > 0 && resolvedLocationId > 0) {
          const conflict = findPalletLocationConflict(
            form.stockReceiptDetails,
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
    if (form.stockReceiptDetails.length === 0) {
      setAlert({ type: 'error', message: 'Please Enter Atleast one Item.' })
      return
    }
    if (firstBusinessError) {
      setAlert({ type: 'error', message: firstBusinessError })
      return
    }

    const payload: StockReceiptForm = {
      ...form,
      stockReceiptDetails: form.stockReceiptDetails.map((d) => ({
        ...d,
        divisionMasterId: form.divisionMasterId,
        palletMasterId: d.palletMasterId || form.palletMasterId,
        palletName: d.palletName || form.palletName,
        locationMasterId: d.locationMasterId || form.locationMasterId,
        locationName: d.locationName || form.locationName,
      })),
    }

    setSaving(true)
    try {
      const res = await api.post('/stock-receipts', payload)
      if (res.code === 200) {
        const failedIds: number[] = []
        for (const oldId of swappedDeleteIds) {
          try {
            const delRes = await api.del(`/stock-receipts/details/${oldId}`)
            if (delRes.code !== 200) failedIds.push(oldId)
          } catch {
            failedIds.push(oldId)
          }
        }
        setSwappedDeleteIds(failedIds)
        if (failedIds.length > 0) {
          if (isEdit && numericId > 0) {
            try {
              const reloadRes = await api.get<StockReceiptForm>(`/stock-receipts/${numericId}`)
              if (reloadRes.code === 200 && reloadRes.data) {
                setForm({
                  ...createEmptyForm(),
                  ...reloadRes.data,
                  stockReceiptDetails: reloadRes.data.stockReceiptDetails || [],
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
        navigate('/transactions/stock-receipts', { replace: true })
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
            documentNo={form.documentNo || (isEdit ? numericId : null)}
            saving={saving}
            onCancel={() => navigate('/transactions/stock-receipts')}
            onHistoryClick={() => setHistoryOpen(true)}
          />
          <fieldset disabled={isViewOnly} className="min-w-0 space-y-3">
            <TransactionHeaderCard
              companyName={form.companyName || user?.companyName || ''}
              branchName={form.branchGodownName || user?.branchGodownName || ''}
              documentNo={form.documentNo}
              documentDate={form.documentDate}
              documentDateDisabled={isEdit}
              documentDateMin={fyBounds.min}
              documentDateMax={fyBounds.max}
              documentDateError={fieldErrors.documentDate}
              onDocumentDateChange={(nextDate) => {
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
              title="Stock Receipt Details"
              bodyClassName=""
              collapsedSummary={`${form.stockReceiptDetails.length} item${form.stockReceiptDetails.length === 1 ? '' : 's'} • Total: ${totalQty.toFixed(3)}`}
              headerCenter={
                <div className="flex flex-1 max-w-md items-center">
                  <AsyncLookupInput<{ itemMasterId: number; itemCode?: string; itemName: string; unit?: string }>
                    label=""
                    value={itemSearch}
                    disabled={isLocked}
                    minChars={1}
                    clearOnSelect
                    placeholder="Search item name or code..."
                    fetchPaged={fetchItems}
                    onSelect={(opt) => {
                      addItemBySearch(opt.raw.itemCode || opt.raw.itemName, '')
                    }}
                    onClear={() => setItemSearch('')}
                    onQrClick={() => setScanTarget('item')}
                    qrTitle="Scan Item QR"
                  />
                </div>
              }
            >
              <ResponsiveDetailTable
                rows={sortedDetails}
                rowKey={(d) => {
                  const id = Number(d.stockReceiptDetailsId || 0)
                  return id > 0 ? `id-${id}` : `idx-${getOrigIdx(d)}`
                }}
                tableClassName="min-w-[1280px]"
                onSort={handleSort}
                renderSortIcon={renderSortIcon}
                mobileSummaryLeft={`Total Items (${form.stockReceiptDetails.length})`}
                mobileSummaryRight={`Qty: ${totalQty.toFixed(3)}`}
                columns={[
                  {
                    key: 'itemName',
                    header: 'Item Name',
                    sortKey: 'itemName',
                    sticky: 'left',
                    mobile: 'primary',
                    headerClassName: 'min-w-[260px]',
                    cellClassName: 'min-w-[260px]',
                    footer: () => 'Total',
                    render: (d) => {
                      const origIdx = getOrigIdx(d)
                      const rowLocked = Number(d.usedQuantity || 0) > 0
                      return (
                        <AsyncLookupInput<{ itemMasterId: number; itemCode?: string; itemName: string; unit?: string }>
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
                            updateDetail(origIdx, { batchNo: e.target.value })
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
                    sortKey: 'quantity',
                    align: 'right',
                    headerClassName: 'min-w-[105px]',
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
                            updateDetail(origIdx, { quantity: Number(e.target.value) })
                            clearFieldError(`row_${origIdx}_quantity`)
                          }}
                          className="md:w-24"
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
                    cellClassName: 'text-slate-500',
                    render: (d) => d.unit,
                  },
                  {
                    key: 'palletName',
                    header: 'Pallet',
                    sortKey: 'palletName',
                    mobile: 'full',
                    headerClassName: 'min-w-[180px]',
                    cellClassName: 'min-w-[170px]',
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
                            })
                          }
                          error={fieldErrors[`row_${origIdx}_pallet`]}
                          onQrClick={() => setScanTarget({ type: 'rowPallet', idx: origIdx })}
                          qrTitle="Scan Row Pallet QR"
                          hideQrWhenDisabled
                        />
                      )
                    },
                  },
                  {
                    key: 'locationName',
                    header: 'Location',
                    sortKey: 'locationName',
                    mobile: 'full',
                    headerClassName: 'min-w-[180px]',
                    cellClassName: 'min-w-[170px]',
                    render: (d) => {
                      const origIdx = getOrigIdx(d)
                      const rowLocLocked = Number(d.usedQuantity || 0) > 0 || Boolean(d.locationLocked)
                      return (
                        <AsyncLookupInput<LocationRaw>
                          label=""
                          value={d.locationName || ''}
                          disabled={rowLocLocked}
                          minChars={1}
                          fetchPaged={async (q, pn, ps, sig) => {
                            if (!d.palletMasterId || d.palletMasterId <= 0) {
                              setAlert({ type: 'error', message: 'Please Select Pallet Name' })
                              return { total: 0, items: [] }
                            }
                            return fetchLocationsPaged(q, pn, ps, { palletMasterId: d.palletMasterId, type: 1 }, sig)
                          }}
                          onSelect={(opt) => {
                            applyRowLocation(origIdx, opt.raw)
                            clearFieldError(`row_${origIdx}_location`)
                          }}
                          onClear={() => updateDetail(origIdx, { locationMasterId: 0, locationName: '' })}
                          error={fieldErrors[`row_${origIdx}_location`]}
                          onQrClick={() => setScanTarget({ type: 'rowLocation', idx: origIdx })}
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
                    headerClassName: 'min-w-[125px]',
                    render: (d) => {
                      const origIdx = getOrigIdx(d)
                      return (
                        <WmsInput
                          type="select"
                          value={d.batchStatus === 'Please Select' ? '' : d.batchStatus || ''}
                          onChange={(e) => updateDetail(origIdx, { batchStatus: e.target.value })}
                          options={lookups.batchStatuses.map((b) => ({
                            value: String(b.value) === '0' ? '' : b.displayName,
                            label: b.displayName,
                          }))}
                          className="md:min-w-[115px]"
                        />
                      )
                    },
                  },
                  {
                    key: 'remarks',
                    header: 'Remarks',
                    sortKey: 'remarks',
                    headerClassName: 'min-w-[170px]',
                    render: (d) => {
                      const origIdx = getOrigIdx(d)
                      return (
                        <WmsInput
                          type="textarea"
                          rows={1}
                          maxLength={250}
                          value={d.remarks || ''}
                          onChange={(e) => updateDetail(origIdx, { remarks: e.target.value })}
                          className="md:w-36"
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
                      const rowLocked = Number(d.usedQuantity || 0) > 0
                      if (rowLocked) return null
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
