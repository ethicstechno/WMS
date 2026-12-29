export interface ApiError {
  code?: string
  message?: string
}

export interface ApiResponse<T = unknown> {
  code: number
  message?: string
  data?: T
  error?: ApiError
  isViewOnly?: boolean
}

export interface UserInfo {
  userMasterId: number
  userName: string
  userRoleId: number
  profilePic?: string
  companyMasterId: number
  companyName: string
  branchGodownMasterId: number
  branchGodownName: string
  godownMasterId: number
  godownName: string
}

export interface MenuMaster {
  formId: number
  parentId: number
  menuText: string
  controller: string
  action: string
  class?: string
  displayRank: number
  menuType: string
  hasAccess: boolean
  allowRights: boolean
  allowView: boolean
  allowAdd: boolean
  allowEdit: boolean
  allowDelete: boolean
}

export interface DropDownKeyValue {
  displayName: string
  displayName1?: string
  value: string
}

export interface PagedResult<T> {
  draw: number
  pageNumber: number
  pageSize: number
  recordsTotal: number
  recordsFiltered: number
  data: T[]
  totals?: Record<string, number>
}
