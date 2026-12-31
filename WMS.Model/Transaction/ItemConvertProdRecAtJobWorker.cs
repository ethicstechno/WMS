using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using WMS.Helper;
using WMS.Model.Global;

namespace WMS.Model.Tansaction
{
    public class ItemConvertProdRecAtJobWorkerList
    {
        public decimal ItemConvertProdRecAtJobWorkerId { get; set; }
        public string DocumentNo { get; set; }
        public string DocumentDate { get; set; }
        public string FromPalletName { get; set; }
        public string ToPalletName { get; set; }
        public string FromLocationName { get; set; }
        public string ToLocationName { get; set; }
        public string FromItemName { get; set; }
        public string ToItemName { get; set; }
        public string BranchName { get; set; }
        public decimal UsedQuantity { get; set; }
        public decimal TotalIWQuantity { get; set; } //09/12/2023 NISARGI
        public decimal TotalOWQuantity { get; set; }//09/12/2023 NISARGI

    }
    public class ItemConvertProdRecAtJobWorker : BaseEntryUser
    {
        public decimal ItemConvertProdRecAtJobWorkerId { get; set; }
        [DisplayName("Company Name")]
        public decimal CompanyMasterId { get; set; }
        public string CompanyName { get; set; } = string.Empty;
        [DisplayName("Branch Name")]
        public decimal BranchGodownMasterId { get; set; }
        public string BranchGodownName { get; set; } = string.Empty;
        [DisplayName("Godown")]
        public string GodownName { get; set; }
        public decimal GodownMasterId { get; set; }     
        [DisplayName("From Pallet")]
        public string FromPalletName { get; set; }
        public decimal FromPalletMasterId { get; set; }
        [DisplayName("To Pallet")]
        public string ToPalletName { get; set; }
        public decimal ToPalletMasterId { get; set; }
        [DisplayName(" ")]
        public string PrevLocationName { get; set; } 
        [DisplayName("From Location")]
        public string FromLocationName { get; set; }
        public decimal FromLocationMasterId { get; set; }
        [DisplayName("To Location")]
        public string ToLocationName { get; set; }
        public decimal ToLocationMasterId { get; set; }
        [DisplayName("Document No")]
        public decimal DocumentNo { get; set; }
        public string DocumentDate { get; set; } = DateTime.Now.ToString(Helpers.DateFormat);
        public List<GlobalDetailList>? ItemTransferDetails { get; set; }
        public string? ItemTransferDetailsJson { get; set; }
        public bool EditMode { get; set; } = false;
        public decimal UsedQuantity { get; set; }
        [DisplayName("From  Item Name")]
        public string ItemNameHeader { get; set; }
        public decimal ItemMasterIdHeader { get; set; }
        [DisplayName("To Item Name")]
        public string ToItemNameHeader { get; set; }
        public decimal ToItemMasterIdHeader { get; set; }
        public string ToItemUnitHeader { get; set; }

        [DisplayName("Batch No")]
        public string BatchNoHeader { get; set; }
    }    
}
