import { useCallback, useState } from 'react'
import { commonService } from '../api/commonService'
import { Modal } from './Modal'

export interface QrPreviewState {
  title: string
  image: string
}

/**
 * Shared QR preview generation state and handler for master list pages.
 */
export function useQrPreview(setAlert: (alert: { type: 'success' | 'error' | 'warning'; message: string } | null) => void) {
  const [qrPreview, setQrPreview] = useState<QrPreviewState | null>(null)

  const openQrPreview = useCallback(
    async (params: { data: string; name: string; folderName: string; title: string }) => {
      try {
        const res = await commonService.generateQr({
          data: params.data,
          name: params.name,
          folderName: params.folderName,
        })
        if (res.code === 200 && res.data) {
          setQrPreview({ title: params.title, image: res.data })
        } else {
          setAlert({ type: 'error', message: res.message || 'Unable to generate QR code.' })
        }
      } catch {
        setAlert({ type: 'error', message: 'Unable to generate QR code. Please try again.' })
      }
    },
    [setAlert]
  )

  const closeQrPreview = useCallback(() => setQrPreview(null), [])

  return { qrPreview, openQrPreview, closeQrPreview }
}

/**
 * Shared modal to preview and download a generated QR code PNG.
 */
export function QrPreviewModal({
  preview,
  onClose,
}: {
  preview: QrPreviewState | null
  onClose: () => void
}) {
  return (
    <Modal open={!!preview} title={preview?.title || 'QR Code'} onClose={onClose} maxWidth="max-w-sm">
      {preview && (
        <div className="flex flex-col items-center gap-4">
          <img src={preview.image} alt={preview.title} className="h-56 w-56 rounded-md border border-slate-200 bg-white p-2 dark:border-slate-700" />
          <a
            href={preview.image}
            download={`${preview.title}.png`}
            className="wms-btn-primary"
          >
            Download PNG
          </a>
        </div>
      )}
    </Modal>
  )
}
