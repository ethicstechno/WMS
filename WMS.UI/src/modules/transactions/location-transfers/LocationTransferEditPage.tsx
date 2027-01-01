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
import { LocationRaw, PalletRaw } from '../../../types/lookups'
import { round3 } from '../shared/palletRules'
import { validateTransactionHeader } from '../shared/transactionValidation'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faQrcode } from '@fortawesome/free-solid-svg-icons'
import { api } from '../../../api/client'
import { commonService } from '../../../api/commonService'
import { applyViewOnlyBanner } from '../../../common/viewOnly'
import { API_ENDPOINTS } from '../../../api/endpoints'
import { AlertBanner } from '../../../common/AlertBanner'
import { FormSkeleton } from '../../../common/WmsSkeleton'
import { AsyncLookupInput } from '../../../common/AsyncLookupInput'
import {
  fetchLocationsPaged,
  fetchPalletsPaged,
  lookupLocationByCode,
  lookupPalletByCode,
} from '../../../common/lookupFetchers'
import { CollapsibleCard } from '../../../common/CollapsibleCard'
import { WmsInput } from '../../../common/WmsInput'
import { QrScannerModal } from '../../../common/QrScannerModal'
import { getFinancialYearBounds, todayDdMmYyyy } from '../../../common/dateUtils'
import { useAuth } from '../../../contexts/AuthContext'

interface GlobalDetailRow {
  locationTransferDetailsId?: number
  itemMasterId?: number
  itemName?: string
  batchNo?: string
  quantity?: number
  pendingQuantity?: number
  unit?: string
  palletName?: string
  locationName?: string
  isDeleted?: boolean
}

interface LocationTransferForm {
  locationTransferId: number
  companyMasterId: number
  companyName: string
  branchGodownMasterId: number
  branchGodownName: string
  documentNo: number
  documentDate: string
  palletMasterId: number
  palletName: string
  currentLocationMasterId: number
  currentLocationName: string
  prevLocationName: string
  toLocationMasterId: number
  toLocationName: string
  godownMasterId: number
  godownName: string
  yearId?: number
  usedQuantity?: number
  itemTransferDetails: GlobalDetailRow[]
}

export function LocationTransferEditPage({ onClose, onSaved }: InlineFormProps = {}) {
  const { numericId, isEdit, isViewMode, exitViewMode } = useRouteId()
  const navigate = useNavigate()
  const { user, getFormId } = useAuth()

  const createEmptyForm = useCallback((): LocationTransferForm => ({
    locationTransferId: 0,
    companyMasterId: user?.companyMasterId || 0,
    companyName: user?.companyName || '',
    branchGodownMasterId: user?.branchGodownMasterId || 0,
    branchGodownName: user?.branchGodownName || '',
    documentNo: 0,
    documentDate: todayDdMmYyyy(),
    palletMasterId: 0,
    palletName: '',
    currentLocationMasterId: 0,
    currentLocationName: '',
    prevLocationName: '',
    toLocationMasterId: 0,
    toLocationName: '',
    godownMasterId: user?.godownMasterId || 0,
    godownName: user?.godownName || '',
    itemTransferDetails: [],
  }), [user])

  const [form, setForm] = useState<LocationTransferForm>(createEmptyForm)
  const [loading, setLoading] = useState(isEdit)
  const [loadingDetails, setLoadingDetails] = useState(false)
  const [saving, setSaving] = useState(false)
  const [historyOpen, setHistoryOpen] = useState(false)
  const [serverViewOnly, setIsViewOnly] = useState(false)
  const isViewOnly = serverViewOnly || isViewMode
  const [alert, setAlert] = useState<{ type: 'success' | 'error' | 'warning'; message: string } | null>(null)
  const { fieldErrors, setFieldErrors, clearFieldError, scrollToFirstError } = useFieldErrors()
  const [scanTarget, setScanTarget] = useState<'pallet' | 'toLocation' | null>(null)
  const { handleSort, renderSortIcon, sortRows } = useTableSort<GlobalDetailRow>()

  const activeDetails = useMemo(
    () => form.itemTransferDetails.filter((d) => !d.isDeleted),
    [form.itemTransferDetails]
  )

  const sortedDetails = useMemo(
    () =>
      sortRows(activeDetails, (a, b, col) => {
        if (col === 'quantity') return compareValues(a.pendingQuantity ?? a.quantity ?? 0, b.pendingQuantity ?? b.quantity ?? 0, 'number')
        if (col === 'palletName') return compareValues(a.palletName || form.palletName, b.palletName || form.palletName, 'string')
        if (col === 'locationName') return compareValues(a.locationName || form.currentLocationName, b.locationName || form.currentLocationName, 'string')
        return compareValues((a as Record<string, unknown>)[col], (b as Record<string, unknown>)[col], 'string')
      }),
    [activeDetails, form.palletName, form.currentLocationName, sortRows]
  )
  const getOrigIdx = useRowIndexLookup(form.itemTransferDetails)

  const fetchDocNoBase = useDocumentNo('LocationTransfer', isEdit, (docNo) => {
    setForm((prev) => ({ ...prev, documentNo: docNo }))
  })
  const fetchDocNo = useCallback((docDate: string) => fetchDocNoBase(0, docDate), [fetchDocNoBase])
  const { checkDateLock } = useDataLock(getFormId('LocationTransfer'), !isViewOnly)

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
    setAlert(null)
    setIsViewOnly(false)
    setFieldErrors({})
    setScanTarget(null)
    setLoadingDetails(false)
    if (!isEdit) {
      const empty = createEmptyForm()
      setForm(empty)
      fetchDocNo(empty.documentDate)
      setLoading(false)
      return
    }
    setLoading(true)
    commonService
      .getById<LocationTransferForm>(API_ENDPOINTS.LOCATION_TRANSFERS, numericId)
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
          setAlert({ type: 'error', message: res.message || 'Location transfer not found.' })
        }
      })
      .catch(() => {
        if (active) setAlert({ type: 'error', message: 'Failed to load location transfer.' })
      })
      .finally(() => {
        if (active) setLoading(false)
      })
    return () => {
      active = false
    }
  }, [isEdit, numericId, createEmptyForm, fetchDocNo])

  const fetchPallets = (query: string, pageNumber: number, pageSize: number, signal?: AbortSignal) =>
    fetchPalletsPaged(query, pageNumber, pageSize, { type: 1, dataFlag: 1 }, signal)

  const fetchLocations = (query: string, pageNumber: number, pageSize: number, signal?: AbortSignal) =>
    fetchLocationsPaged(query, pageNumber, pageSize, { type: 1 }, signal)

  const palletReqRef = useRef(0)
  const fetchPalletDetails = async (palletMasterId: number) => {
    if (!palletMasterId) return
    const reqId = ++palletReqRef.current
    setLoadingDetails(true)
    try {
      const res = await api.get<GlobalDetailRow[]>(`${API_ENDPOINTS.LOCATION_TRANSFERS}/item-details?palletMasterId=${palletMasterId}`)
      if (reqId !== palletReqRef.current) return
      setForm((prev) => ({
        ...prev,
        itemTransferDetails: res.code === 200 && Array.isArray(res.data) ? res.data : [],
      }))
    } catch {
      if (reqId === palletReqRef.current) {
        setAlert({ type: 'error', message: 'Failed to load pallet details.' })
      }
    } finally {
      if (reqId === palletReqRef.current) setLoadingDetails(false)
    }
  }

  const handleQrScan = async (code: string) => {
    const clean = code.trim()
    if (!clean) return
    if (scanTarget === 'pallet') {
      const match = await lookupPalletByCode<PalletRaw>(clean, { type: 1, dataFlag: 1 })
      if (match) {
        setForm((prev) => ({
          ...prev,
          palletMasterId: match.palletMasterId,
          palletName: match.palletName,
          currentLocationMasterId: match.locationMasterId || 0,
          currentLocationName: match.locationName || '',
          prevLocationName: match.prevLocationName || '',
          godownMasterId: match.godownMasterId || 0,
          godownName: match.godownName || '',
        }))
        clearFieldError('pallet')
        fetchPalletDetails(match.palletMasterId)
      } else {
        setAlert({ type: 'warning', message: `No pallet found for "${clean}".` })
      }
    } else if (scanTarget === 'toLocation') {
      const match = await lookupLocationByCode<LocationRaw>(clean, { type: 1 })
      if (match) {
        setForm((prev) => ({
          ...prev,
          toLocationMasterId: match.locationMasterId,
          toLocationName: match.locationName,
          godownMasterId: match.godownMasterId || 0,
          godownName: match.godownName || '',
        }))
        clearFieldError('toLocation')
      } else {
        setAlert({ type: 'warning', message: `No location found for "${clean}".` })
      }
    }
  }

  const isLocked = isEdit && Number(form.usedQuantity || 0) > 0
  const fyBounds = isEdit ? getFinancialYearBounds(form.yearId) : {}

  const removeDetail = (idx: number, detail: GlobalDetailRow) => {
    setFieldErrors((prev) => {
      const next: Record<string, string> = {}
      for (const [k, v] of Object.entries(prev)) {
        if (!k.startsWith('row_')) next[k] = v
      }
      return next
    })
    if (Number(detail.locationTransferDetailsId || 0) > 0) {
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
    () => round3(activeDetails.reduce((sum, d) => sum + Number(d.pendingQuantity ?? d.quantity ?? 0), 0)),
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
    if (!form.palletMasterId || form.palletMasterId <= 0) errs.pallet = 'Required'
    if (!form.toLocationMasterId || form.toLocationMasterId <= 0) errs.toLocation = 'Required'
    else if (form.currentLocationMasterId > 0 && form.currentLocationMasterId === form.toLocationMasterId) {
      errs.toLocation = 'Choose a different location'
    }
    if (Object.keys(errs).length > 0) {
      setFieldErrors(errs)
      scrollToFirstError()
      return
    }
    setFieldErrors({})
    if (!form.currentLocationMasterId || form.currentLocationMasterId <= 0) {
      setAlert({ type: 'error', message: 'Please Enter Current Location.' })
      return
    }
    if (activeDetails.length === 0) {
      setAlert({ type: 'error', message: 'Please Select Atleast one Item.' })
      return
    }
    const { itemTransferDetails, ...header } = form
    const payload = {
      ...header,
      itemTransferDetailsJson: JSON.stringify(
        itemTransferDetails.map((d) => ({ ...d, isDeleted: Boolean(d.isDeleted) }))
      ),
    }
    setSaving(true)
    try {
      const res = await commonService.save(API_ENDPOINTS.LOCATION_TRANSFERS, payload)
      if (res.code === 200) {
        if (onSaved) onSaved()
        else navigate('/transactions/location-transfers', { replace: true })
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
            controller="LocationTransfer"
            fallbackTitle="Location Transfer"
            isEdit={isEdit}
            isViewOnly={isViewOnly}
            onEditClick={!serverViewOnly ? exitViewMode : undefined}
            documentNo={form.documentNo || (isEdit ? numericId : null)}
            saving={saving}
            onCancel={() => (onClose ? onClose() : navigate('/transactions/location-transfers'))}
            onHistoryClick={() => setHistoryOpen(true)}
          />
          <fieldset disabled={isViewOnly} className="min-w-0 space-y-3">
            <TransactionHeaderCard
              controller="LocationTransfer"
              mode={isViewOnly ? 'view' : isEdit ? 'edit' : 'add'}
              companyName={form.companyName}
              branchName={form.branchGodownName}
              documentNo={form.documentNo}
              documentDate={form.documentDate}
              documentDateDisabled={isLocked}
              documentDateMin={fyBounds.min}
              documentDateMax={fyBounds.max}
              documentDateError={fieldErrors.documentDate}
              onDocumentDateChange={(d) => {
                const lock = checkDateLock(d)
                if (lock.locked) {
                  setAlert({ type: 'warning', message: lock.message! })
                  return
                }
                setForm((p) => ({ ...p, documentDate: d }))
                clearFieldError('documentDate')
                fetchDocNo(d)
              }}
              collapsedSummary={
                [
                  form.documentNo ? `#${form.documentNo}` : '',
                  form.documentDate,
                  form.palletName,
                  form.currentLocationName && form.toLocationName ? `${form.currentLocationName} → ${form.toLocationName}` : '',
                ]
                  .filter(Boolean)
                  .join(' • ')
              }
              pallet={{
                label: 'Pallet',
                value: form.palletName,
                placeholder: 'Search pallet...',
                disabled: isLocked,
                required: true,
                error: fieldErrors.pallet,
                fetchPaged: fetchPallets,
                onSelect: (opt) => {
                  setForm((prev) => ({
                    ...prev,
                    palletMasterId: opt.raw.palletMasterId,
                    palletName: opt.raw.palletName,
                    currentLocationMasterId: opt.raw.locationMasterId || 0,
                    currentLocationName: opt.raw.locationName || '',
                    prevLocationName: opt.raw.prevLocationName || '',
                    godownMasterId: opt.raw.godownMasterId || 0,
                    godownName: opt.raw.godownName || '',
                  }))
                  clearFieldError('pallet')
                  fetchPalletDetails(opt.raw.palletMasterId)
                },
                onClear: () => {
                  palletReqRef.current++
                  setLoadingDetails(false)
                  setForm((prev) => ({ ...prev, palletMasterId: 0, palletName: '', currentLocationMasterId: 0, currentLocationName: '', prevLocationName: '', godownMasterId: 0, godownName: '', itemTransferDetails: [] }))
                },
                onQrClick: () => setScanTarget('pallet'),
              }}
              fromLocation={{ value: form.currentLocationName || '', prevValue: form.prevLocationName }}
              toLocation={{
                label: 'To Location',
                value: form.toLocationName,
                placeholder: 'Search destination location...',
                disabled: isLocked,
                required: true,
                error: fieldErrors.toLocation,
                fetchPaged: fetchLocations,
                onSelect: (opt) => {
                  setForm((prev) => ({ ...prev, toLocationMasterId: opt.raw.locationMasterId, toLocationName: opt.raw.locationName, godownMasterId: opt.raw.godownMasterId || 0, godownName: opt.raw.godownName || '' }))
                  clearFieldError('toLocation')
                },
                onClear: () => setForm((prev) => ({ ...prev, toLocationMasterId: 0, toLocationName: '', godownMasterId: 0, godownName: '' })),
                onQrClick: () => setScanTarget('toLocation'),
              }}
              godownName={form.godownName || ''}
            />

            <CollapsibleCard
              title="Product Details"
              bodyClassName=""
              collapsedSummary={`${activeDetails.length} item${activeDetails.length === 1 ? '' : 's'} • Total: ${totalQty.toFixed(3)}`}
            >
              <ResponsiveDetailTable
                controller="LocationTransfer"
                rows={sortedDetails}
                rowKey={(d) => {
                  const id = Number(d.locationTransferDetailsId || 0)
                  return id > 0 ? `id-${id}` : `idx-${getOrigIdx(d)}`
                }}
                loading={loadingDetails}
                tableClassName="min-w-[1140px]"
                onSort={handleSort}
                renderSortIcon={renderSortIcon}
                emptyTitle="No items loaded"
                emptyHint="Select a pallet above to load its stock items."
                mobileSummaryLeft={`Total Items (${activeDetails.length})`}
                mobileSummaryRight={`Qty: ${totalQty.toFixed(3)}`}
                showSrNo
                srNoWidth={20}
                columns={[
                  {
                    key: 'itemName',
                    header: 'Item Name',
                    sortKey: 'itemName',
                    sticky: 'left',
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
                    key: 'quantity',
                    header: 'Qty',
                    sortKey: 'quantity',
                    align: 'right',
                    headerClassName: 'min-w-[100px]',
                    cellClassName: 'font-semibold tabular-nums',
                    footerClassName: 'tabular-nums',
                    footer: () => totalQty.toFixed(3),
                    mobileLabel: (d) => (d.unit ? `Qty (${d.unit})` : 'Qty'),
                    render: (d) => Number(d.pendingQuantity ?? d.quantity ?? 0).toFixed(3),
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
                    key: 'palletName',
                    header: 'Pallet',
                    sortKey: 'palletName',
                    headerClassName: 'min-w-[110px]',
                    cellClassName: 'text-slate-600 dark:text-slate-300',
                    render: (d) => d.palletName || form.palletName || '—',
                  },
                  {
                    key: 'locationName',
                    header: 'Location',
                    sortKey: 'locationName',
                    headerClassName: 'min-w-[130px]',
                    cellClassName: 'text-slate-600 dark:text-slate-300',
                    render: (d) => d.locationName || form.currentLocationName || '—',
                  },
                  {
                    key: 'divisionName',
                    header: 'Division Name',
                    sortKey: 'divisionName',
                    headerClassName: 'min-w-[120px]',
                    cellClassName: 'text-slate-600 dark:text-slate-300',
                    render: (d) => String((d as { divisionName?: string }).divisionName || '') || '—',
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
                          value={String((d as { remarks?: string }).remarks || '')}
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
                      const rowUsed = Number((d as { usedQuantity?: number }).usedQuantity || 0) !== 0
                      if (rowUsed) return null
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

      <QrScannerModal open={scanTarget !== null} title={scanTarget === 'pallet' ? 'Scan Pallet QR' : 'Scan Location QR'} onClose={() => setScanTarget(null)} onScan={handleQrScan} />
      <AuditHistoryModal
        open={historyOpen}
        formId={getFormId('LocationTransfer')}
        recordId={numericId}
        title={`Location Transfer${form.documentNo ? ` #${form.documentNo}` : ''}`}
        onClose={() => setHistoryOpen(false)}
      />
    </form>
  )
}
