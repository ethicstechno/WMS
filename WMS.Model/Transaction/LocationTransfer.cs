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
        public List<ItemTransferDetails> ItemTransferDetails { get; set; } //= new List<ItemTransferDetails> { new ItemTransferDetails() };
        public bool EditMode { get; set; } = false;
        public decimal UsedQuantity { get; set; }
    }

    public class ItemTransferDetails
    {
        public bool Select { get; set; }
        public decimal LocationTransferDetailsId { get; set; }
        public decimal LocationTransferId { get; set; }
        public decimal PalletTransferDetailsId { get; set; }
        public decimal PalletTransferId { get; set; }
        public decimal ItemConvertDetailsId { get; set; }
        public decimal ItemConvertId { get; set; }
        public decimal ItemConvertProdRecAtJobWorkerDetailsId { get; set; }
        public decimal ItemConvertProdRecAtJobWorkerId { get; set; }
        public decimal MaterialLoadingDetailsId { get; set; }
        public decimal MaterialLoadingId { get; set; }
        public decimal UsedQuantity { get; set; }
        public decimal PreQuantity { get; set; } = 0;
        public string ItemName { get; set; }
        public decimal ItemMasterId { get; set; }
        public string ItemCode { get; set; }
        public string ToItemName { get; set; }
        public decimal ToItemMasterId { get; set; }
        public decimal Quantity { get; set; } = 0;
        public decimal InwardQuantity { get; set; } = 0;
        public decimal PendingQuantity { get; set; } = 0;
        public string Unit { get; set; }
        public string InwardUnit { get; set; }
        public decimal StockReceiptBatchDetailsStockId { get; set; }
        public decimal ReferanceBatchDetailsStockId { get; set; }
        public string ReferanceType { get; set; }
        public string Remarks { get; set; }
        public string BatchNo { get; set; }
        public string InwardBatchNo { get; set; }
        public decimal DocumentDetailsId { get; set; } = 0;
        public string DocumentType { get; set; }
        public decimal SalesAdviceId { get; set; }
        public decimal SalesAdviceDetailsId { get; set; }
        public decimal SalesAdviceDetailsCalculationId { get; set; }
        public decimal PalletMasterId { get; set; }
        public decimal LocationMasterId { get; set; }
        public decimal DivisionMasterId { get; set; }
        public decimal PreDocumentPendingQuantity { get; set; }
        public decimal IreferanceBatchDetailsStockId { get; set; }
        public string DocNo { get; set; }
        public string DocumentDate { get; set; } = DateTime.Now.ToString(Helpers.DateFormat);
        public string DivisionName { get; set; }
        public string PalletName { get; set; }
        public decimal AdviceQty { get; set; } = 0;
        //public decimal LodingQty { get; set; } = 0;
        public decimal BreakageQty { get; set; } = 0;
        public decimal LodingQty { get; set; } = 0;
        public List<MaterialLoadingDetailsPalletLink> MaterialLoadingDetailsPalletLink { get; set; }
    }
    
    public class MaterialLoadingDetailsPalletLink
    {
        public decimal MaterialLoadingDetailsPalletLinkId { get; set; }
        public decimal MaterialLoadingDetailsId { get; set; }
        public decimal MaterialLoadingId { get; set; }
        public decimal ReferanceBatchDetailsStockId { get; set; }
        public string ReferanceType { get; set; }
        public decimal DocumentDetailsId { get; set; } = 0;
        public string DocumentType { get; set; }
        public decimal Quantity { get; set; } = 0;
        public decimal PreQuantity { get; set; } = 0;
        public decimal PalletMasterId { get; set; }
        public decimal LocationMasterId { get; set; }
        public decimal SalesAdviceDetailsCalculationId { get; set; }
		public decimal BreakageQty { get; set; } = 0; // 12/8/2023 NISARGI
		public decimal LodingQty { get; set; } = 0; // 12/8/2023 NISARGI
	}
}
