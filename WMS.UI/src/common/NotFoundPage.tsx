import { useNavigate } from 'react-router-dom'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faArrowLeft } from '@fortawesome/free-solid-svg-icons'
import { APP_ICONS } from './appIcons'

export function NotFoundPage() {
  const navigate = useNavigate()

  return (
    <div className="flex min-h-[70vh] items-center justify-center bg-slate-50 p-4 dark:bg-[#0b1120]">
      <div className="w-full max-w-md rounded-lg border border-slate-200 bg-white p-8 text-center shadow-sm dark:border-slate-800 dark:bg-slate-900">
        <div className="text-5xl font-extrabold tracking-tight text-brand-600 dark:text-brand-400">404</div>
        <h1 className="mt-2 text-lg font-bold text-slate-900 dark:text-slate-100">Page Not Found</h1>
        <p className="mt-1.5 text-[13px] text-slate-600 dark:text-slate-400">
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
            <img src={APP_ICONS.dashboard} alt="" className="h-3.5 w-3.5 rounded-sm bg-white p-[1px] object-contain" />
            Go to Dashboard
          </button>
        </div>
      </div>
    </div>
  )
}
