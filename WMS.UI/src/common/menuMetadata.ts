import {
  faArrowDown,
  faArrowsLeftRight,
  faChartBar,
  faChartColumn,
  faCircleArrowDown,
  faCubes,
  faDatabase,
  faExchangeAlt,
  faFileLines,
  faGears,
  faIndustry,
  faLocationDot,
  faQrcode,
  faRandom,
  faShieldHalved,
  faTruck,
  faUpDownLeftRight,
  faUsers,
} from '@fortawesome/free-solid-svg-icons'
import { IconDefinition } from '@fortawesome/fontawesome-svg-core'
import { MenuMaster } from '../api/types'
import { APP_ICONS } from './appIcons'

export function resolveRoute(menu: MenuMaster): string {
  const ctrl = (menu.controller || '').trim().toLowerCase()
  const action = (menu.action || '').trim()
  if (!ctrl) return '#'
  if (ctrl === 'report') return `/reports/${encodeURIComponent(action || menu.menuText)}`
  if (ctrl === 'userrole') return '/masters/user-roles'
  if (ctrl === 'user') return '/masters/users'
  if (ctrl === 'location') return '/masters/locations'
  if (ctrl === 'pallet') return '/masters/pallets'
  if (ctrl === 'stockreceipt') return '/transactions/stock-receipts'
  if (ctrl === 'locationtransfer') return '/transactions/location-transfers'
  if (ctrl === 'pallettransfer') return '/transactions/pallet-transfers'
  if (ctrl === 'itemconvert') return '/transactions/item-converts'
  if (ctrl === 'materialloading') return '/transactions/material-loadings'
  if (ctrl === 'prodrecatjobworker') return '/transactions/prod-rec-job-workers'
  if (ctrl === 'itemconvertprodrecatjobworker') return '/transactions/item-convert-prajw'
  if (ctrl === 'qrcode') return '/qr-code'
  return '/'
}

export function getGroupIcon(menuText: string): IconDefinition {
  const text = (menuText || '').toLowerCase()
  if (text.includes('master')) return faDatabase
  if (text.includes('transaction')) return faExchangeAlt
  if (text.includes('report')) return faFileLines
  return faCubes
}

export function getChildIcon(menu: MenuMaster): IconDefinition {
  const ctrl = (menu.controller || '').toLowerCase()
  const text = (menu.menuText || '').toLowerCase()
  if (ctrl.includes('userrole') || text.includes('role')) return faShieldHalved
  if (ctrl.includes('user')) return faUsers
  if (ctrl.includes('pallettransfer')) return faArrowsLeftRight
  if (ctrl.includes('pallet')) return faCubes
  if (ctrl.includes('locationtransfer')) return faArrowsLeftRight
  if (ctrl.includes('location')) return faLocationDot
  if (ctrl.includes('stockreceipt')) return faArrowDown
  if (ctrl.includes('itemconvert')) return faRandom
  if (ctrl.includes('materialloading')) return faTruck
  if (ctrl.includes('prodrec')) return faIndustry
  if (ctrl.includes('qrcode')) return faQrcode
  if (ctrl.includes('report')) return faChartBar
  return faCubes
}

export function resolveCardVisual(item: MenuMaster): {
  icon: IconDefinition
  iconSrc?: string
  iconDarkClass?: string
  badge: string
  tone: string
} {
  const ctrl = (item.controller || '').toLowerCase()
  const text = (item.menuText || '').toLowerCase()

  if (ctrl.includes('report')) {
    return {
      icon: faChartColumn,
      iconSrc: APP_ICONS.report,
      badge: 'REPORT',
      tone: 'bg-emerald-50 text-emerald-600 dark:bg-emerald-950/60 dark:text-emerald-400',
    }
  }
  if (ctrl.includes('userrole') || text.includes('role')) {
    return {
      icon: faShieldHalved,
      iconSrc: APP_ICONS.pendingApprovals,
      badge: 'SECURITY',
      tone: 'bg-indigo-50 text-indigo-600 dark:bg-indigo-950/60 dark:text-indigo-400',
    }
  }
  if (ctrl.includes('user') || text.includes('user')) {
    return {
      icon: faUsers,
      iconSrc: APP_ICONS.prospects,
      badge: 'MASTER',
      tone: 'bg-sky-50 text-sky-600 dark:bg-sky-950/60 dark:text-sky-400',
    }
  }
  if (ctrl.includes('pallettransfer')) {
    return {
      icon: faArrowsLeftRight,
      iconSrc: APP_ICONS.salesLeads,
      badge: 'TRANSACTION',
      tone: 'bg-amber-50 text-amber-600 dark:bg-amber-950/60 dark:text-amber-400',
    }
  }
  if (ctrl.includes('pallet')) {
    return {
      icon: faCubes,
      iconSrc: APP_ICONS.stock,
      badge: 'MASTER',
      tone: 'bg-teal-50 text-teal-600 dark:bg-teal-950/60 dark:text-teal-400',
    }
  }
  if (ctrl.includes('locationtransfer')) {
    return {
      icon: faUpDownLeftRight,
      iconSrc: APP_ICONS.activity,
      badge: 'TRANSACTION',
      tone: 'bg-rose-50 text-rose-600 dark:bg-rose-950/60 dark:text-rose-400',
    }
  }
  if (ctrl.includes('location')) {
    return {
      icon: faLocationDot,
      iconSrc: APP_ICONS.orderDue,
      badge: 'MASTER',
      tone: 'bg-amber-50 text-amber-600 dark:bg-amber-950/60 dark:text-amber-400',
    }
  }
  if (ctrl.includes('stockreceipt')) {
    return {
      icon: faCircleArrowDown,
      iconSrc: APP_ICONS.stock,
      badge: 'INBOUND',
      tone: 'bg-emerald-50 text-emerald-600 dark:bg-emerald-950/60 dark:text-emerald-400',
    }
  }
  if (ctrl.includes('itemconvertprodrec') || text.includes('prajw')) {
    return {
      icon: faGears,
      iconSrc: APP_ICONS.setting,
      iconDarkClass: 'dark:brightness-0 dark:invert dark:opacity-90',
      badge: 'JOB WORK',
      tone: 'bg-violet-50 text-violet-600 dark:bg-violet-950/60 dark:text-violet-400',
    }
  }
  if (ctrl.includes('itemconvert') || text.includes('convert')) {
    return {
      icon: faRandom,
      iconSrc: APP_ICONS.service,
      badge: 'PROCESSING',
      tone: 'bg-orange-50 text-orange-600 dark:bg-orange-950/60 dark:text-orange-400',
    }
  }
  if (ctrl.includes('materialloading')) {
    return {
      icon: faTruck,
      iconSrc: APP_ICONS.salesOrder,
      iconDarkClass: 'dark:brightness-0 dark:invert dark:opacity-90',
      badge: 'DISPATCH',
      tone: 'bg-sky-50 text-sky-600 dark:bg-sky-950/60 dark:text-sky-400',
    }
  }
  if (ctrl.includes('prodrec')) {
    return {
      icon: faIndustry,
      iconSrc: APP_ICONS.service,
      badge: 'JOB WORK',
      tone: 'bg-amber-50 text-amber-600 dark:bg-amber-950/60 dark:text-amber-400',
    }
  }
  if (ctrl.includes('qrcode') || text.includes('qr code')) {
    return {
      icon: faQrcode,
      badge: 'UTILITY',
      tone: 'bg-rose-50 text-rose-600 dark:bg-rose-950/60 dark:text-rose-400',
    }
  }
  return {
    icon: faCubes,
    iconSrc: APP_ICONS.stock,
    badge: 'MODULE',
    tone: 'bg-slate-100 text-slate-600 dark:bg-slate-800 dark:text-slate-300',
  }
}
