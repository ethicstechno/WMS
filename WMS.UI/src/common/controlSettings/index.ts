import userJson from './user.json'
import userRoleJson from './userRole.json'
import palletJson from './pallet.json'
import locationJson from './location.json'
import stockReceiptJson from './stockReceipt.json'
import locationTransferJson from './locationTransfer.json'
import palletTransferJson from './palletTransfer.json'
import itemConvertJson from './itemConvert.json'
import materialLoadingJson from './materialLoading.json'
import prodRecAtJobWorkerJson from './prodRecAtJobWorker.json'
import itemConvertPrajwJson from './itemConvertPrajw.json'
import type {
  ControlSettingFormJson,
  ControlSettingItem,
  ControlSettingPage,
} from './types'

/**
 * Central JSON registry for EthicsConnect-style ControlSettings.
 * Covers all 11 MenuMaster modules (4 Masters + 7 Transactions + Pallet Allocation modal).
 *
 * Future DB switch: replace this static lookup with
 *   GET /api/ControlSettingMaster/get/{formId}/{userId}/{pageName}?userRoleId={roleId}
 * returning the same ControlSettingItem[] shape — zero page edits needed.
 */
const CONTROL_SETTING_JSON_REGISTRY: Record<string, ControlSettingFormJson> = {
  // Masters (4)
  User: userJson as ControlSettingFormJson,
  UserRole: userRoleJson as ControlSettingFormJson,
  Pallet: palletJson as ControlSettingFormJson,
  Location: locationJson as ControlSettingFormJson,

  // Transactions (7)
  StockReceipt: stockReceiptJson as ControlSettingFormJson,
  LocationTransfer: locationTransferJson as ControlSettingFormJson,
  PalletTransfer: palletTransferJson as ControlSettingFormJson,
  ItemConvert: itemConvertJson as ControlSettingFormJson,
  MaterialLoading: materialLoadingJson as ControlSettingFormJson,
  ProdRecAtJobWorker: prodRecAtJobWorkerJson as ControlSettingFormJson,
  ItemConvertProdRecAtJobWorker: itemConvertPrajwJson as ControlSettingFormJson,
}

export function getControlSettingJson(controller?: string): ControlSettingFormJson | undefined {
  if (!controller) return undefined
  const exact = CONTROL_SETTING_JSON_REGISTRY[controller]
  if (exact) return exact
  const key = controller.trim().toLowerCase()
  const matched = Object.keys(CONTROL_SETTING_JSON_REGISTRY).find((k) => k.toLowerCase() === key)
  return matched ? CONTROL_SETTING_JSON_REGISTRY[matched] : undefined
}

export function getControlSettings(
  controller?: string,
  pageName: ControlSettingPage = 'ADD'
): ControlSettingItem[] {
  const json = getControlSettingJson(controller)
  if (!json) return []
  const items =
    json.pages[pageName] ??
    (pageName === 'EDIT' || pageName === 'VIEW' ? json.pages.ADD : undefined) ??
    []
  return [...items].sort((a, b) => a.displayOrder - b.displayOrder)
}

export {
  LOCKED_VISIBLE_FIELDS,
  type ControlSettingFormJson,
  type ControlSettingHeaderMeta,
  type ControlSettingItem,
  type ControlSettingListMeta,
  type ControlSettingPage,
  type ControlType,
  type FormMode,
} from './types'
