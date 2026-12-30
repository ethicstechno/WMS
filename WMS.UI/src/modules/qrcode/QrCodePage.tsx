import { FormEvent, useState } from 'react'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faDownload, faPrint, faQrcode } from '@fortawesome/free-solid-svg-icons'
import { commonService } from '../../api/commonService'
import { AlertBanner } from '../../common/AlertBanner'
import { CollapsibleCard } from '../../common/CollapsibleCard'
import { WmsButton } from '../../common/WmsButton'
import { WmsInput } from '../../common/WmsInput'

export function QrCodePage() {
  const [data, setData] = useState('')
  const [generatedCode, setGeneratedCode] = useState('')
  const [qrUrl, setQrUrl] = useState('')
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState('')

  const handleGenerate = async (e: FormEvent) => {
    e.preventDefault()
    if (!data.trim()) return
    setError('')
    setLoading(true)
    try {
      const res = await commonService.generateQr({
        data: data.trim(),
      })
      if (res.code === 200 && res.data) {
        setQrUrl(res.data)
        setGeneratedCode(data.trim())
      } else {
        setError(res.message || 'Failed to generate QR code.')
      }
    } catch {
      setError('Unable to reach server. Please try again.')
    } finally {
      setLoading(false)
    }
  }

  const handlePrint = () => {
    if (!qrUrl) return
    const printWin = window.open('', '_blank', 'width=480,height=520')
    if (!printWin) {
      window.print()
      return
    }
    const safeQrUrl =
      qrUrl.startsWith('data:image/') || /^https?:\/\//i.test(qrUrl) ? qrUrl : ''
    if (!safeQrUrl) {
      printWin.close()
      setError('Invalid QR image URL.')
      return
    }
    const doc = printWin.document
    doc.title = `QR - ${generatedCode}`
    doc.body.innerHTML = ''
    const style = doc.createElement('style')
    style.textContent =
      'body{margin:0;display:flex;flex-direction:column;align-items:center;justify-content:center;min-height:100vh;font-family:sans-serif;}img{max-width:260px;width:100%;height:auto;}p{margin:12px 0 0;font-size:13px;color:#334155;font-weight:600;}'
    doc.head.innerHTML = ''
    doc.head.appendChild(style)
    const img = doc.createElement('img')
    img.src = safeQrUrl
    img.alt = generatedCode
    const label = doc.createElement('p')
    label.textContent = generatedCode
    doc.body.appendChild(img)
    doc.body.appendChild(label)
    const runPrint = () => {
      printWin.focus()
      printWin.print()
    }
    printWin.onafterprint = () => printWin.close()
    if (img.complete) runPrint()
    else img.onload = runPrint
  }

  return (
    <div className="space-y-3">
      <div className="flex flex-wrap items-center justify-between gap-2 rounded-xl border border-slate-200/90 border-t-2 border-t-brand-600 bg-white px-4 py-2 shadow-[0_2px_10px_-4px_rgba(15,23,42,0.08)] dark:border-slate-800 dark:border-t-brand-500 dark:bg-slate-900 dark:shadow-none">
        <h2 className="text-xs font-bold uppercase tracking-wide text-slate-700 dark:text-slate-100">
          QR Code Generate
        </h2>
      </div>

      {error && <AlertBanner type="error" message={error} onClose={() => setError('')} />}

      <div className="grid grid-cols-1 gap-3 lg:grid-cols-2">
        <CollapsibleCard title="Generate QR" bodyClassName="px-3.5 py-3">
          <form onSubmit={handleGenerate} className="space-y-3">
            <WmsInput
              label="QR Code"
              required
              value={data}
              onChange={(e) => setData(e.target.value)}
              placeholder="e.g. PLT-0001"
            />
            <div className="flex justify-end">
              <WmsButton type="submit" variant="primary" icon={faQrcode} disabled={loading}>
                {loading ? 'Generating...' : 'Generate QR Code'}
              </WmsButton>
            </div>
          </form>
        </CollapsibleCard>

        <CollapsibleCard title="Preview" bodyClassName="flex min-h-[180px] flex-col items-center justify-center px-3.5 py-4">
          {qrUrl ? (
            <div className="flex flex-col items-center gap-3">
              <img src={qrUrl} alt={generatedCode} className="h-56 w-56 rounded-md border border-slate-200 bg-white p-2 dark:border-slate-700" />
              <div className="text-center text-xs font-semibold text-slate-800 dark:text-slate-100">{generatedCode}</div>
              <div className="flex gap-1.5">
                <a
                  href={qrUrl}
                  download={`QR-${generatedCode}.png`}
                  className="wms-btn-primary"
                >
                  <FontAwesomeIcon icon={faDownload} className="text-[10px]" />
                  Download
                </a>
                <WmsButton variant="secondary" icon={faPrint} onClick={handlePrint}>
                  Print
                </WmsButton>
              </div>
            </div>
          ) : (
            <div className="text-center text-xs text-slate-400 dark:text-slate-500">
              <FontAwesomeIcon icon={faQrcode} className="mb-2 text-3xl text-slate-200 dark:text-slate-700" />
              <p>Enter a code and click Generate to preview QR code</p>
            </div>
          )}
        </CollapsibleCard>
      </div>
    </div>
  )
}
