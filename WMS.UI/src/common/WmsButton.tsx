import { ButtonHTMLAttributes, ReactNode } from 'react'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { IconDefinition } from '@fortawesome/fontawesome-svg-core'

export type WmsButtonVariant = 'primary' | 'secondary' | 'export' | 'dark'

interface WmsButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: WmsButtonVariant
  icon?: IconDefinition
  /** Optional SVG asset path from Dashboard_Icon */
  iconSrc?: string
  iconClassName?: string
  children: ReactNode
}

const VARIANT_CLASSES: Record<WmsButtonVariant, string> = {
  primary: 'wms-btn-primary',
  secondary: 'wms-btn-secondary',
  export: 'wms-btn-export',
  dark: 'wms-btn-dark',
}

/**
 * Shared compact ERP button (h-7, text-xs font-semibold) used across List and Edit headers.
 */
export function WmsButton({
  variant = 'primary',
  icon,
  iconSrc,
  iconClassName = '',
  type = 'button',
  className = '',
  children,
  ...props
}: WmsButtonProps) {
  return (
    <button
      type={type}
      className={`${VARIANT_CLASSES[variant]} ${className}`.trim()}
      {...props}
    >
      {iconSrc ? (
        <img src={iconSrc} alt="" className={`h-3.5 w-3.5 shrink-0 object-contain ${iconClassName}`.trim()} />
      ) : (
        icon && <FontAwesomeIcon icon={icon} className="text-[10px]" />
      )}
      {children}
    </button>
  )
}
