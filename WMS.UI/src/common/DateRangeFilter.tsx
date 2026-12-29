import { fromInputDate, toInputDate } from './dateUtils'

interface DateRangeFilterProps {
  fromDate: string
  toDate: string
  onFromDateChange: (val: string) => void
  onToDateChange: (val: string) => void
}

/**
 * Shared From Date / To Date filter inputs (DD/MM/YYYY state <-> <input type="date">).
 */
export function DateRangeFilter({
  fromDate,
  toDate,
  onFromDateChange,
  onToDateChange,
}: DateRangeFilterProps) {
  return (
    <div className="grid w-full min-w-0 grid-cols-2 gap-2 sm:contents">
      <div className="min-w-0 overflow-hidden">
        <label className="wms-label">From Date</label>
        <input
          type="date"
          value={toInputDate(fromDate)}
          onChange={(e) => onFromDateChange(fromInputDate(e.target.value))}
          className="wms-input w-full min-w-0 max-w-full appearance-none px-1.5 text-left sm:px-3"
        />
      </div>
      <div className="min-w-0 overflow-hidden">
        <label className="wms-label">To Date</label>
        <input
          type="date"
          value={toInputDate(toDate)}
          onChange={(e) => onToDateChange(fromInputDate(e.target.value))}
          className="wms-input w-full min-w-0 max-w-full appearance-none px-1.5 text-left sm:px-3"
        />
      </div>
    </div>
  )
}
