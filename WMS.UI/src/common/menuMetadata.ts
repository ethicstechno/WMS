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
  badge: string
  tone: string
} {
  const ctrl = (item.controller || '').toLowerCase()
  const text = (item.menuText || '').toLowerCase()

  if (ctrl.includes('report')) {
    return { icon: faChartColumn, badge: 'REPORT', tone: 'bg-emerald-50 text-emerald-600' }
  }
  if (ctrl.includes('userrole') || text.includes('role')) {
    return { icon: faShieldHalved, badge: 'SECURITY', tone: 'bg-brand-50 text-brand-600' }
  }
  if (ctrl.includes('user') || text.includes('user')) {
    return { icon: faUsers, badge: 'MASTER', tone: 'bg-brand-50 text-brand-600' }
  }
  if (ctrl.includes('pallettransfer')) {
    return { icon: faArrowsLeftRight, badge: 'TRANSACTION', tone: 'bg-amber-50 text-amber-600' }
  }
  if (ctrl.includes('pallet')) {
    return { icon: faCubes, badge: 'MASTER', tone: 'bg-brand-50 text-brand-600' }
  }
  if (ctrl.includes('locationtransfer')) {
    return { icon: faUpDownLeftRight, badge: 'TRANSACTION', tone: 'bg-amber-50 text-amber-600' }
  }
  if (ctrl.includes('location')) {
    return { icon: faLocationDot, badge: 'MASTER', tone: 'bg-brand-50 text-brand-600' }
  }
  if (ctrl.includes('stockreceipt')) {
    return { icon: faCircleArrowDown, badge: 'INBOUND', tone: 'bg-emerald-50 text-emerald-600' }
  }
  if (ctrl.includes('itemconvertprodrec') || text.includes('prajw')) {
    return { icon: faGears, badge: 'JOB WORK', tone: 'bg-violet-50 text-violet-600' }
  }
  if (ctrl.includes('itemconvert') || text.includes('convert')) {
    return { icon: faRandom, badge: 'PROCESSING', tone: 'bg-violet-50 text-violet-600' }
  }
  if (ctrl.includes('materialloading')) {
    return { icon: faTruck, badge: 'DISPATCH', tone: 'bg-sky-50 text-sky-600' }
  }
  if (ctrl.includes('prodrec')) {
    return { icon: faIndustry, badge: 'JOB WORK', tone: 'bg-amber-50 text-amber-600' }
  }
  if (ctrl.includes('qrcode') || text.includes('qr code')) {
    return { icon: faQrcode, badge: 'UTILITY', tone: 'bg-rose-50 text-rose-600' }
  }
  return { icon: faCubes, badge: 'MODULE', tone: 'bg-slate-100 text-slate-600' }
}
