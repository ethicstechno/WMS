import { useCallback, useEffect, useId, useRef, useState } from 'react'
import { Html5Qrcode, Html5QrcodeSupportedFormats } from 'html5-qrcode'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faCamera, faCopy, faXmark } from '@fortawesome/free-solid-svg-icons'
import { WmsButton } from './WmsButton'
import { WmsInput } from './WmsInput'
import { useToast } from './Toast'
import { APP_ICONS } from './appIcons'

const FORMATS_TO_SUPPORT = [
  Html5QrcodeSupportedFormats.CODE_39,
  Html5QrcodeSupportedFormats.QR_CODE,
  Html5QrcodeSupportedFormats.CODE_93,
  Html5QrcodeSupportedFormats.CODE_128,
  Html5QrcodeSupportedFormats.UPC_A,
]

const qrboxFunction = (viewfinderWidth: number, viewfinderHeight: number) => {
  const minEdgeSize = Math.min(viewfinderWidth, viewfinderHeight)
  const qrboxSize = Math.max(120, Math.floor(minEdgeSize * 0.7))
  return { width: qrboxSize, height: qrboxSize }
}

type ErrorKind = 'denied' | 'not_found' | 'insecure' | 'generic' | null

export function QrScannerModal({
  open,
  title = 'Scan QR / Barcode',
  onClose,
  onScan,
}: {
  open: boolean
  title?: string
  onClose: () => void
  onScan: (decodedText: string) => void
}) {
  const toast = useToast()
  const reactId = useId().replace(/:/g, '')
  const elementId = `wms-qr-reader-${reactId}`
  const [error, setError] = useState('')
  const [errorKind, setErrorKind] = useState<ErrorKind>(null)
  const [retryCount, setRetryCount] = useState(0)
  const [manualValue, setManualValue] = useState('')
  const onScanRef = useRef(onScan)
  onScanRef.current = onScan
  const onCloseRef = useRef(onClose)
  onCloseRef.current = onClose

  const copySettingsUrl = useCallback(() => {
    const url = 'chrome://settings/content/camera'
    if (navigator.clipboard?.writeText) {
      navigator.clipboard.writeText(url).then(
        () => toast.info('Copied! Paste in a new browser tab to allow Camera.'),
        () => toast.info(`Open in a new tab: ${url}`)
      )
    } else {
      toast.info(`Open in a new tab: ${url}`)
    }
  }, [toast])

  useEffect(() => {
    if (!open) return
    setError('')
    setErrorKind(null)
    setManualValue('')

    let scanner: Html5Qrcode | null = null
    let cancelled = false

    const start = async () => {
      // Non-HTTPS LAN IP check (browsers block camera on plain http:// except localhost)
      if (!window.isSecureContext || !navigator.mediaDevices?.getUserMedia) {
        if (!cancelled) {
          setErrorKind('insecure')
          setError('Camera requires HTTPS or localhost. You can enter or paste the scanned code below.')
        }
        return
      }

      // Trigger native browser Allow/Block prompt first and detect exact error type
      try {
        const testStream = await navigator.mediaDevices.getUserMedia({ video: true })
        testStream.getTracks().forEach((t) => t.stop())
      } catch (err) {
        if (cancelled) return
        const name = (err as { name?: string })?.name || ''
        if (name === 'NotAllowedError' || name === 'PermissionDeniedError') {
          setErrorKind('denied')
          setError('Camera permission is blocked. Click the site icon in the address bar, set Camera to Allow, and retry.')
        } else if (name === 'NotFoundError' || name === 'DevicesNotFoundError') {
          setErrorKind('not_found')
          setError('No camera found on this device. Connect a webcam or enter/scan barcode below.')
        } else {
          setErrorKind('generic')
          setError('Camera access unavailable. You can enter or paste the scanned code below.')
        }
        return
      }

      if (cancelled) return

      try {
        scanner = new Html5Qrcode(elementId, { formatsToSupport: FORMATS_TO_SUPPORT, verbose: false })
        const onDecoded = (decodedText: string) => {
          if (cancelled) return
          cancelled = true
          onScanRef.current(decodedText)
          onCloseRef.current()
        }

        try {
          await scanner.start(
            { facingMode: 'environment' },
            { fps: 10, qrbox: qrboxFunction },
            onDecoded,
            () => { /* Ignore per-frame decode misses */ }
          )
        } catch {
          const cameras = await Html5Qrcode.getCameras()
          if (!cameras || cameras.length === 0) throw new Error('NO_CAMERA')
          if (cancelled) return
          await scanner.start(
            cameras[0].id,
            { fps: 10, qrbox: qrboxFunction },
            onDecoded,
            () => { /* Ignore per-frame decode misses */ }
          )
        }

        if (cancelled && scanner.isScanning) {
          scanner.stop().catch(() => { }).finally(() => {
            try { scanner?.clear() } catch { /* ignore */ }
          })
        }
      } catch {
        if (!cancelled) {
          setErrorKind('generic')
          setError('Camera access unavailable. You can enter or paste the scanned code below.')
        }
      }
    }

    const timer = window.setTimeout(start, 100)

    return () => {
      cancelled = true
      window.clearTimeout(timer)
      if (scanner && scanner.isScanning) {
        const s = scanner
        s.stop().catch(() => { }).finally(() => {
          try { s.clear() } catch { /* ignore */ }
        })
      }
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [open, elementId, retryCount])

  if (!open) return null

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center p-4">
      <div className="fixed inset-0 bg-slate-900/60 backdrop-blur-sm dark:bg-black/70" onClick={onClose} />
      <div className="relative z-10 flex max-h-[92vh] w-full max-w-md flex-col overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-2xl dark:border-slate-700 dark:bg-slate-900">
        <div className="flex shrink-0 items-center justify-between border-b border-slate-200 px-5 py-3.5 dark:border-slate-800">
          <div className="flex items-center gap-2 text-sm font-bold text-slate-900 dark:text-slate-100">
            <FontAwesomeIcon icon={faCamera} className="text-brand-600 dark:text-brand-400" />
            <span>{title}</span>
          </div>
          <button
            type="button"
            onClick={onClose}
            className="rounded-lg p-1.5 text-slate-400 hover:bg-slate-100 hover:text-slate-700 dark:hover:bg-slate-800 dark:hover:text-slate-200"
          >
            <FontAwesomeIcon icon={faXmark} />
          </button>
        </div>

        <div className="space-y-4 overflow-y-auto p-5">
          <div
            id={elementId}
            className={error ? 'hidden' : 'min-h-[240px] w-full overflow-hidden rounded-md bg-slate-900'}
          />

          {error && (
            <div className="flex flex-col items-center gap-2.5 rounded-lg border border-amber-200 bg-amber-50 px-4 py-5 text-center text-xs text-amber-800 dark:border-amber-800/70 dark:bg-amber-950/50 dark:text-amber-200">
              <span className="flex h-10 w-10 items-center justify-center rounded-full bg-amber-100 text-amber-600 dark:bg-amber-900/60 dark:text-amber-400">
                <FontAwesomeIcon icon={faCamera} className="text-base" />
              </span>
              <p className="leading-relaxed">{error}</p>
              <div className="flex flex-wrap items-center justify-center gap-2 pt-0.5">
                {errorKind !== 'insecure' && (
                  <WmsButton
                    variant="secondary"
                    iconSrc={APP_ICONS.refresh}
                    iconClassName="dark:invert"
                    onClick={() => setRetryCount((c) => c + 1)}
                  >
                    Allow / Retry Camera
                  </WmsButton>
                )}
                {errorKind === 'denied' && (
                  <WmsButton
                    variant="secondary"
                    icon={faCopy}
                    onClick={copySettingsUrl}
                  >
                    Copy Settings URL
                  </WmsButton>
                )}
              </div>
            </div>
          )}

          <div className="flex gap-2">
            <WmsInput
              type="text"
              value={manualValue}
              onChange={(e) => setManualValue(e.target.value)}
              onKeyDown={(e) => {
                if (e.key === 'Enter' && manualValue.trim()) {
                  e.preventDefault()
                  onScan(manualValue.trim())
                  onClose()
                }
              }}
              placeholder="Or type/scan barcode manually..."
              wrapperClassName="min-w-0 flex-1"
            />
            <WmsButton
              variant="primary"
              onClick={() => {
                if (!manualValue.trim()) return
                onScan(manualValue.trim())
                onClose()
              }}
            >
              Use
            </WmsButton>
          </div>
        </div>
      </div>
    </div>
  )
}
