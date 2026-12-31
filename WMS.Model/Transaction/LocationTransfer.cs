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
    public class LocationTransferList
    {
        public decimal LocationTransferId { get; set; }
        public string DocumentNo { get; set; }
        public string DocumentDate { get; set; }
        public string FromLocationName { get; set; }
        public string ToLocationName { get; set; }
        public string PalletName { get; set; }
        public string ItemName { get; set; }
        public decimal UsedQuantity { get; set; }
        public string TotalQuantity { get; set; }

    }
    public class LocationTransfer : BaseEntryUser
    {
        public decimal LocationTransferId { get; set; }
        [DisplayName("Company Name")]
        public decimal CompanyMasterId { get; set; }
        public string CompanyName { get; set; } = string.Empty;
        [DisplayName("Branch Name")]
        public decimal BranchGodownMasterId { get; set; }
        public string BranchGodownName { get; set; } = string.Empty;
        [DisplayName("Godown")]
        public string GodownName { get; set; }
        public decimal GodownMasterId { get; set; }
        [DisplayName("From Location")]
        public string CurrentLocationName { get; set; }
        public decimal CurrentLocationMasterId { get; set; }
        [DisplayName(" ")]
        public string PrevLocationName { get; set; }
        [DisplayName("To Location")]
        public string ToLocationName { get; set; }
        public decimal ToLocationMasterId { get; set; }
        [DisplayName("Pallet")]
        public string PalletName { get; set; }
        public decimal PalletMasterId { get; set; }
        [DisplayName("Document No")]
        public decimal DocumentNo { get; set; }
        public string DocumentDate { get; set; } = DateTime.Now.ToString(Helpers.DateFormat);
        public List<GlobalDetailList>? ItemTransferDetails { get; set; } //= new List<ItemTransferDetails> { new ItemTransferDetails() };
        public string? ItemTransferDetailsJson { get; set; }
        public bool EditMode { get; set; } = false;
        public decimal UsedQuantity { get; set; }
    }  
}
