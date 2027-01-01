import { useEffect, useState } from 'react'
import { fromInputDate, isValidFilterDate, toInputDate } from './dateUtils'

interface DateRangeFilterProps {
  fromDate: string
  toDate: string
  onFromDateChange: (val: string) => void
  onToDateChange: (val: string) => void
}

/**
 * Shared From Date / To Date filter inputs (DD/MM/YYYY state <-> <input type="date">).
 * Changes stay local while typing or navigating the calendar popup and commit only
 * when focus leaves the input (onBlur) or on Enter.
 */
export function DateRangeFilter({
  fromDate,
  toDate,
  onFromDateChange,
  onToDateChange,
}: DateRangeFilterProps) {
  const [draftFrom, setDraftFrom] = useState(() => toInputDate(fromDate))
  const [draftTo, setDraftTo] = useState(() => toInputDate(toDate))

  useEffect(() => {
    setDraftFrom(toInputDate(fromDate))
  }, [fromDate])

  useEffect(() => {
    setDraftTo(toInputDate(toDate))
  }, [toDate])

  const commitFrom = (raw: string) => {
    const formatted = fromInputDate(raw)
    if (!isValidFilterDate(formatted)) {
      setDraftFrom(toInputDate(fromDate))
      return
    }
    if (formatted !== fromDate) {
      onFromDateChange(formatted)
    }
  }

  const commitTo = (raw: string) => {
    const formatted = fromInputDate(raw)
    if (!isValidFilterDate(formatted)) {
      setDraftTo(toInputDate(toDate))
      return
    }
    if (formatted !== toDate) {
      onToDateChange(formatted)
    }
  }

  return (
    <div className="grid w-full min-w-0 grid-cols-2 gap-2 sm:contents">
      <div className="min-w-0 overflow-hidden">
        <label className="wms-label">From Date</label>
        <input
          type="date"
          value={draftFrom}
          onChange={(e) => setDraftFrom(e.target.value)}
          onBlur={(e) => commitFrom(e.target.value)}
          onKeyDown={(e) => {
            if (e.key === 'Enter') {
              commitFrom(e.currentTarget.value)
              e.currentTarget.blur()
            }
          }}
          className="wms-input w-full min-w-0 max-w-full appearance-none px-1.5 text-left sm:px-3"
        />
      </div>
      <div className="min-w-0 overflow-hidden">
        <label className="wms-label">To Date</label>
        <input
          type="date"
          value={draftTo}
          onChange={(e) => setDraftTo(e.target.value)}
          onBlur={(e) => commitTo(e.target.value)}
          onKeyDown={(e) => {
            if (e.key === 'Enter') {
              commitTo(e.currentTarget.value)
              e.currentTarget.blur()
            }
          }}
          className="wms-input w-full min-w-0 max-w-full appearance-none px-1.5 text-left sm:px-3"
        />
      </div>
    </div>
  )
}
