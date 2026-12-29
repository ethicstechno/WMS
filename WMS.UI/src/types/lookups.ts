export interface PalletRaw {
  palletMasterId: number
  palletName: string
  palletCode?: string
  locationMasterId?: number
  locationName?: string
  prevLocationName?: string
  godownMasterId?: number
  godownName?: string
}

export interface LocationRaw {
  locationMasterId: number
  locationName: string
  locationCode?: string
  godownMasterId?: number
  godownName?: string
}

export interface ItemRaw {
  itemMasterId: number
  itemCode?: string
  itemName: string
  productCode?: string
  unit?: string
}

export interface PartyRaw {
  accountMasterId: number
  accountName: string
  accountCode?: string
}
