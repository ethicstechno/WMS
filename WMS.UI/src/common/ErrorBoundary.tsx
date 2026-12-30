import React from 'react'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faTriangleExclamation } from '@fortawesome/free-solid-svg-icons'
import { APP_ICONS } from './appIcons'

interface Props {
  children: React.ReactNode
  resetKey?: string
}

interface State {
  hasError: boolean
  error: Error | null
}

export class ErrorBoundary extends React.Component<Props, State> {
  constructor(props: Props) {
    super(props)
    this.state = { hasError: false, error: null }
  }

  static getDerivedStateFromError(error: Error): State {
    return { hasError: true, error }
  }

  componentDidCatch(error: Error, info: React.ErrorInfo) {
    console.error('WMS ErrorBoundary caught error:', error, info)
  }

  componentDidUpdate(prevProps: Props) {
    if (this.state.hasError && prevProps.resetKey !== this.props.resetKey) {
      this.setState({ hasError: false, error: null })
    }
  }

  render() {
    if (!this.state.hasError) {
      return this.props.children
    }

    return (
      <div className="flex min-h-[60vh] items-center justify-center p-4">
        <div className="w-full max-w-md rounded-lg border border-slate-200 bg-white p-6 text-center shadow-sm dark:border-slate-800 dark:bg-slate-900">
          <div className="mx-auto mb-4 flex h-12 w-12 items-center justify-center rounded-md border border-rose-200 bg-rose-50 text-rose-600 dark:border-rose-800/70 dark:bg-rose-950/60 dark:text-rose-400">
            <FontAwesomeIcon icon={faTriangleExclamation} className="text-xl" />
          </div>
          <h2 className="text-base font-bold text-slate-900 dark:text-slate-100">Something went wrong</h2>
          <p className="mt-1.5 text-[13px] text-slate-600 dark:text-slate-400">
            This page encountered an unexpected error. Try reloading or return to the dashboard.
          </p>
          {import.meta.env.DEV && this.state.error?.message && (
            <pre className="mt-3 max-h-28 overflow-auto rounded-md border border-slate-200 bg-slate-50 p-2.5 text-left text-[11px] text-rose-700 dark:border-slate-700 dark:bg-slate-950 dark:text-rose-300">
              {this.state.error.message}
            </pre>
          )}
          <div className="mt-5 flex flex-wrap items-center justify-center gap-2">
            <button
              type="button"
              onClick={() => window.location.reload()}
              className="wms-btn-primary"
            >
              <img src={APP_ICONS.refresh} alt="" className="h-3.5 w-3.5 object-contain invert" />
              Reload Page
            </button>
            <button
              type="button"
              onClick={() => {
                this.setState({ hasError: false, error: null })
                window.location.href = '/'
              }}
              className="wms-btn-secondary"
            >
              <img src={APP_ICONS.dashboard} alt="" className="h-3.5 w-3.5 object-contain" />
              Go to Dashboard
            </button>
          </div>
        </div>
      </div>
    )
  }
}
