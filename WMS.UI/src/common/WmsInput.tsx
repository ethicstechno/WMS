import React, { forwardRef, useEffect, useLayoutEffect, useRef, useState } from 'react'
import { createPortal } from 'react-dom'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faChevronDown } from '@fortawesome/free-solid-svg-icons'

export type WmsInputType =
  | 'text'
  | 'number'
  | 'date'
  | 'password'
  | 'email'
  | 'search'
  | 'textarea'
  | 'checkbox'
  | 'select'

export function formatFieldError(error?: string, label?: string): string {
  if (!error) return ''
  const trimmed = error.trim()
  if (trimmed.toLowerCase() === 'required' && label?.trim()) {
    return `${label.trim()} is required`
  }
  return trimmed
}

export interface WmsInputOption {
  value: string | number
  label: string
}

export interface WmsInputProps
  extends Omit<
    React.InputHTMLAttributes<HTMLInputElement>,
    'type' | 'onChange' | 'size'
  > {
  type?: WmsInputType
  label?: string
  /** Optional inline content rendered on the right edge of the label row (e.g. "Prev: ...") */
  labelRight?: React.ReactNode
  error?: string
  /** Options rendered when type="select" */
  options?: WmsInputOption[]
  rows?: number
  /** Unified change handler returning the DOM event (for input/textarea/select/checkbox) */
  onChange?: (e: React.ChangeEvent<HTMLInputElement | HTMLTextAreaElement | HTMLSelectElement>) => void
  /** Extra classes applied to the outer wrapper div */
  wrapperClassName?: string
}

function WmsCustomSelect({
  value,
  disabled,
  title,
  options,
  errCls,
  disabledCls,
  className,
  onChange,
  ariaLabel,
}: {
  value: string | number | readonly string[] | undefined
  disabled?: boolean
  title?: string
  options: WmsInputOption[]
  errCls: string
  disabledCls: string
  className: string
  ariaLabel?: string
  onChange?: (e: React.ChangeEvent<HTMLInputElement | HTMLTextAreaElement | HTMLSelectElement>) => void
}) {
  const [open, setOpen] = useState(false)
  const [pos, setPos] = useState<{ top: number; left: number; width: number; openUp: boolean }>({
    top: 0,
    left: 0,
    width: 0,
    openUp: false,
  })
  const triggerRef = useRef<HTMLButtonElement>(null)
  const menuRef = useRef<HTMLDivElement>(null)

  const strValue = value === undefined || value === null ? '' : String(value)
  const selectedOpt = options.find((o) => String(o.value) === strValue)
  const displayLabel = selectedOpt?.label ?? (options[0]?.label || 'Please Select')
  const isPlaceholder = !selectedOpt || strValue === '' || strValue === '0'

  const updatePos = () => {
    const el = triggerRef.current
    if (!el) return
    const rect = el.getBoundingClientRect()
    const estMenuHeight = Math.min(240, options.length * 30 + 12)
    const spaceBelow = window.innerHeight - rect.bottom
    const openUp = spaceBelow < estMenuHeight && rect.top > estMenuHeight
    setPos({
      top: openUp ? rect.top - 4 : rect.bottom + 4,
      left: rect.left,
      width: Math.max(rect.width, 120),
      openUp,
    })
  }

  useLayoutEffect(() => {
    if (open) updatePos()
  }, [open, options.length])

  useEffect(() => {
    if (!open) return
    const onOutside = (e: MouseEvent) => {
      const target = e.target as Node
      if (triggerRef.current?.contains(target) || menuRef.current?.contains(target)) return
      setOpen(false)
    }
    const onScrollOrResize = () => updatePos()
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') setOpen(false)
    }
    document.addEventListener('mousedown', onOutside)
    window.addEventListener('scroll', onScrollOrResize, true)
    window.addEventListener('resize', onScrollOrResize)
    document.addEventListener('keydown', onKey)
    return () => {
      document.removeEventListener('mousedown', onOutside)
      window.removeEventListener('scroll', onScrollOrResize, true)
      window.removeEventListener('resize', onScrollOrResize)
      document.removeEventListener('keydown', onKey)
    }
  }, [open])

  const emitSelect = (nextVal: string) => {
    setOpen(false)
    if (!onChange) return
    const syntheticEvent = {
      target: { value: nextVal },
      currentTarget: { value: nextVal },
    } as unknown as React.ChangeEvent<HTMLSelectElement>
    onChange(syntheticEvent)
  }

  return (
    <>
      <button
        ref={triggerRef}
        type="button"
        disabled={disabled}
        title={title}
        aria-label={ariaLabel}
        aria-haspopup="listbox"
        aria-expanded={open}
        onClick={() => !disabled && setOpen((o) => !o)}
        className={`wms-input flex items-center justify-between gap-1 pl-2 pr-1.5 text-left${errCls}${disabledCls}${className ? ` ${className}` : ''}`}
      >
        <span className={`truncate ${isPlaceholder ? 'text-slate-400 dark:text-slate-500' : 'text-slate-800 dark:text-slate-100'}`}>
          {displayLabel}
        </span>
        <FontAwesomeIcon
          icon={faChevronDown}
          className={`shrink-0 text-[9px] text-slate-400 transition-transform dark:text-slate-500 ${open ? 'rotate-180' : ''}`}
        />
      </button>

      {open && !disabled &&
        createPortal(
          <div
            ref={menuRef}
            role="listbox"
            style={{
              position: 'fixed',
              left: pos.left,
              width: pos.width,
              ...(pos.openUp ? { bottom: window.innerHeight - pos.top } : { top: pos.top }),
              zIndex: 9999,
            }}
            className="max-h-60 overflow-y-auto rounded-lg border border-slate-200 bg-white py-1 shadow-lg dark:border-slate-700 dark:bg-slate-900"
          >
            {options.map((opt) => {
              const isSelected = String(opt.value) === strValue
              return (
                <button
                  key={`${opt.value}-${opt.label}`}
                  type="button"
                  role="option"
                  aria-selected={isSelected}
                  onClick={() => emitSelect(String(opt.value))}
                  className={`flex w-full items-center justify-between border-b border-slate-200/80 px-2.5 py-1 text-left text-xs transition last:border-b-0 dark:border-slate-700/70 ${isSelected
                      ? 'bg-brand-50 font-semibold text-brand-700 dark:bg-brand-950/70 dark:text-brand-300'
                      : 'text-slate-700 hover:bg-slate-50 dark:text-slate-200 dark:hover:bg-slate-800'
                    }`}
                >
                  <span className="truncate">{opt.label}</span>
                </button>
              )
            })}
          </div>,
          document.body
        )}
    </>
  )
}

export const WmsInput = forwardRef<HTMLElement, WmsInputProps>(function WmsInput(
  {
    type = 'text',
    label,
    labelRight,
    required,
    error,
    options = [],
    rows = 1,
    className = '',
    wrapperClassName = '',
    title,
    value,
    checked,
    readOnly,
    disabled,
    onChange,
    onKeyDown,
    onWheel,
    ...rest
  },
  ref
) {
  const errCls = error ? ' wms-input-error' : ''
  const readOnlyCls = readOnly ? ' read-only:cursor-not-allowed read-only:bg-slate-100 read-only:text-slate-500 dark:read-only:bg-slate-800/60 dark:read-only:text-slate-400' : ''
  const disabledCls = disabled ? ' disabled:cursor-not-allowed disabled:bg-slate-100 disabled:text-slate-500 dark:disabled:bg-slate-800/60 dark:disabled:text-slate-400' : ''
  const hoverTitle = title ?? (typeof value === 'string' && value.trim() ? value : undefined)

  const renderLabel = () => {
    if (!label) return null
    const labelCls = `wms-label${error ? ' text-rose-600' : ''}`
    if (labelRight) {
      return (
        <div className="flex items-center justify-between gap-2">
          <label className={labelCls}>
            {label} {required && <span className="text-rose-500">*</span>}
          </label>
          {labelRight}
        </div>
      )
    }
    return (
      <label className={labelCls}>
        {label} {required && <span className="text-rose-500">*</span>}
      </label>
    )
  }

  const displayError = formatFieldError(error, label)

  if (type === 'checkbox') {
    return (
      <div className={wrapperClassName}>
        {renderLabel()}
        <div className={label ? 'flex h-[var(--wms-control-h)] items-center' : 'flex items-center justify-center'}>
          <input
            ref={ref as React.Ref<HTMLInputElement>}
            type="checkbox"
            checked={Boolean(checked)}
            disabled={disabled}
            onChange={onChange}
            className={`wms-checkbox${className ? ` ${className}` : ''}`}
            {...rest}
          />
        </div>
        {displayError && <p className="wms-field-error">{displayError}</p>}
      </div>
    )
  }

  if (type === 'textarea') {
    return (
      <div className={wrapperClassName}>
        {renderLabel()}
        <textarea
          ref={ref as React.Ref<HTMLTextAreaElement>}
          rows={rows}
          value={value}
          readOnly={readOnly}
          disabled={disabled}
          required={required}
          title={hoverTitle}
          onChange={onChange}
          onKeyDown={onKeyDown as unknown as React.KeyboardEventHandler<HTMLTextAreaElement>}
          onWheel={onWheel as unknown as React.WheelEventHandler<HTMLTextAreaElement>}
          className={`wms-textarea${errCls}${readOnlyCls}${disabledCls}${className ? ` ${className}` : ''}`}
          {...(rest as unknown as React.TextareaHTMLAttributes<HTMLTextAreaElement>)}
        />
        {displayError && <p className="wms-field-error">{displayError}</p>}
      </div>
    )
  }

  if (type === 'select') {
    return (
      <div className={wrapperClassName}>
        {renderLabel()}
        <WmsCustomSelect
          value={value}
          disabled={disabled}
          title={hoverTitle}
          ariaLabel={rest['aria-label']}
          options={options}
          errCls={errCls}
          disabledCls={disabledCls}
          className={className}
          onChange={onChange}
        />
        {displayError && <p className="wms-field-error">{displayError}</p>}
      </div>
    )
  }

  const isNumber = type === 'number'

  return (
    <div className={wrapperClassName}>
      {renderLabel()}
      <input
        ref={ref as React.Ref<HTMLInputElement>}
        type={type}
        value={value}
        readOnly={readOnly}
        disabled={disabled}
        required={required}
        title={hoverTitle}
        onChange={onChange}
        onKeyDown={(e) => {
          if (isNumber && (e.key === 'ArrowUp' || e.key === 'ArrowDown')) {
            e.preventDefault()
          }
          onKeyDown?.(e)
        }}
        onWheel={(e) => {
          if (isNumber) {
            e.currentTarget.blur()
          }
          onWheel?.(e)
        }}
        className={`wms-input${isNumber ? ' wms-no-spin text-right' : ''}${errCls}${readOnlyCls}${disabledCls}${className ? ` ${className}` : ''}`}
        {...rest}
      />
      {displayError && <p className="wms-field-error">{displayError}</p>}
    </div>
  )
})
