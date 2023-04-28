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

    public class PalletTransferList
    {
        public decimal PalletTransferId { get; set; }
        public string DocumentNo { get; set; }
        public string DocumentDate { get; set; }
        public string FromPalletName { get; set; }
        public string ToPalletName { get; set; }
        public string FromLocationName { get; set; }
        public string ToLocationName { get; set; }
        public string ItemName { get; set; }
        public decimal UsedQuantity { get; set; }

    }
    public class PalletTransfer : BaseEntryUser
    {
        public decimal PalletTransferId { get; set; }
        [DisplayName("Company")]
        public decimal CompanyMasterId { get; set; }
        [DisplayName("BranchGodown")]
        public decimal BranchGodownMasterId { get; set; }
        [DisplayName("Godown")]
        public string GodownName { get; set; }
        public decimal GodownMasterId { get; set; }
     
        [DisplayName("From Pallet")]
        public string FromPalletName { get; set; }
        public decimal FromPalletMasterId { get; set; }
        [DisplayName("To Pallet")]
        public string ToPalletName { get; set; }
        public decimal ToPalletMasterId { get; set; }

        [DisplayName("From Location")]
        public string FromLocationName { get; set; }
        public decimal FromLocationMasterId { get; set; }

        [DisplayName("To Location")]
        public string ToLocationName { get; set; }
        public decimal ToLocationMasterId { get; set; }
        [DisplayName("Document No")]
        public decimal DocumentNo { get; set; }
        public string DocumentDate { get; set; } = DateTime.Now.ToString(Helpers.DateFormat);        
       // public List<PalletTransferDetails> PalletTransferDetails { get; set; } = new List<PalletTransferDetails> { new PalletTransferDetails() };
        public List<ItemTransferDetails> ItemTransferDetails { get; set; } = new List<ItemTransferDetails> { new ItemTransferDetails() };
        public bool EditMode { get; set; } = false;        
        public bool DataLock { get; set; }

    }

    public class PalletTransferDetails
    {
        public decimal PalletTransferDetailsId { get; set; }
        public decimal PalletTransferId { get; set; }
        public string ItemName { get; set; }
        public decimal ItemMasterId { get; set; }
        public decimal Quantity { get; set; } = 0;
        public decimal PendingQuantity { get; set; } = 0;
        public string Unit { get; set; }
        public decimal StockReceiptBatchDetailsStockId { get; set; }
        public string Remarks { get; set; }
        public string BatchNo { get; set; }
        public decimal DocumentDetailsId { get; set; } = 0;
        public string DocumentType { get; set; }
        public bool DataLock { get; set; }
    }
    
}
