import dashboardIcon from '../assets/Dashboard_Icon/dashboard_1.svg'
import masterIcon from '../assets/Dashboard_Icon/master_1.svg'
import transactionIcon from '../assets/Dashboard_Icon/sales_1.svg'
import reportIcon from '../assets/Dashboard_Icon/task_1.svg'
import stockIcon from '../assets/Dashboard_Icon/Stock.svg'
import activityIcon from '../assets/Dashboard_Icon/activity_1.svg'
import settingIcon from '../assets/Dashboard_Icon/setting_1.svg'
import serviceIcon from '../assets/Dashboard_Icon/service_1.svg'
import prospectsIcon from '../assets/Dashboard_Icon/Prospects.svg'
import pendingApprovalsIcon from '../assets/Dashboard_Icon/Pending Approvals.svg'
import salesLeadsIcon from '../assets/Dashboard_Icon/Sales Leads.svg'
import salesOrderIcon from '../assets/Dashboard_Icon/Sales Order.svg'
import orderDueIcon from '../assets/Dashboard_Icon/Order Due.svg'
import sideMenuIcon from '../assets/Dashboard_Icon/Side Menu.svg'
import logoutIcon from '../assets/Dashboard_Icon/logout 1.svg'
import gridIcon from '../assets/Dashboard_Icon/Grid.svg'
import listIcon from '../assets/Dashboard_Icon/List.svg'
import refreshIcon from '../assets/Dashboard_Icon/Refresh.svg'
import exportIcon from '../assets/Dashboard_Icon/Export.svg'
import addIcon from '../assets/Dashboard_Icon/add.svg'

export const DASHBOARD_ICON_SRC = dashboardIcon

export const APP_ICONS = {
  dashboard: dashboardIcon,
  master: masterIcon,
  transaction: transactionIcon,
  report: reportIcon,
  stock: stockIcon,
  activity: activityIcon,
  setting: settingIcon,
  service: serviceIcon,
  prospects: prospectsIcon,
  pendingApprovals: pendingApprovalsIcon,
  salesLeads: salesLeadsIcon,
  salesOrder: salesOrderIcon,
  orderDue: orderDueIcon,
  sideMenu: sideMenuIcon,
  logout: logoutIcon,
  grid: gridIcon,
  list: listIcon,
  refresh: refreshIcon,
  export: exportIcon,
  add: addIcon,
} as const

export function getGroupIconSrc(menuText: string): string {
  const text = (menuText || '').toLowerCase()
  if (text.includes('dashboard')) return dashboardIcon
  if (text.includes('master')) return masterIcon
  if (text.includes('transaction')) return transactionIcon
  if (text.includes('report')) return reportIcon
  if (text.includes('stock')) return stockIcon
  if (text.includes('setting')) return settingIcon
  if (text.includes('service')) return serviceIcon
  return activityIcon
}
