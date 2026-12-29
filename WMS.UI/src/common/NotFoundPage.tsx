import { useNavigate } from 'react-router-dom'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faArrowLeft, faHome } from '@fortawesome/free-solid-svg-icons'

export function NotFoundPage() {
  const navigate = useNavigate()

  return (
    <div className="flex min-h-[70vh] items-center justify-center bg-slate-50 p-4">
      <div className="w-full max-w-md rounded-lg border border-slate-200 bg-white p-8 text-center shadow-sm">
        <div className="text-5xl font-extrabold tracking-tight text-brand-600">404</div>
        <h1 className="mt-2 text-lg font-bold text-slate-900">Page Not Found</h1>
        <p className="mt-1.5 text-[13px] text-slate-600">
          The page you are looking for does not exist or may have been moved.
        </p>
        <div className="mt-6 flex flex-wrap items-center justify-center gap-2">
          <button
            type="button"
            onClick={() => navigate(-1)}
            className="wms-btn-secondary"
          >
            <FontAwesomeIcon icon={faArrowLeft} />
            Go Back
          </button>
          <button
            type="button"
            onClick={() => navigate('/', { replace: true })}
            className="wms-btn-primary"
          >
            <FontAwesomeIcon icon={faHome} />
            Go to Dashboard
          </button>
        </div>
      </div>
    </div>
  )
}
