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
    public class MaterialLoadingList
    {
        public decimal MaterialLoadingId { get; set; }
        public string DocumentNo { get; set; }
        public string DocumentDate { get; set; }
        public string PalletName { get; set; }
        public string LocationName { get; set; }
        public string AccountName { get; set; }
        public string ItemName { get; set; }
        public decimal UsedQuantity { get; set; }
        public string AdviceNo { get; set; } // NISARGI 19/08/2023
        public string AdviceDate { get; set; }// NISARGI 19/08/2023
        public decimal TotalAdviceQty { get; set; }// NISARGI 19/08/2023
        public decimal TotalLodingQty { get; set; }// NISARGI 19/08/2023        
        public decimal TotalBreakageQty { get; set; }// NISARGI 19/08/2023
        public string BranchName { get; set; }
        public string DivisionName { get; set; }
    }
    public class MaterialLoading : BaseEntryUser
    {
        public decimal SalesAdviceId { get; set; }
        public decimal MaterialLoadingId { get; set; }
        [DisplayName("Company Name")]
        public decimal CompanyMasterId { get; set; }
        public string CompanyName { get; set; } = string.Empty;
        [DisplayName("Branch Name")]
        public decimal BranchGodownMasterId { get; set; }
        public string BranchGodownName { get; set; } = string.Empty;
        [DisplayName("Pallet")]
        public string PalletName { get; set; }
        public decimal PalletMasterId { get; set; }
        [DisplayName(" ")]
        public string PrevLocationName { get; set; } 
        [DisplayName("Party Name")]
        public string PartyAccountName { get; set; }
        public decimal PartyAccountMasterId { get; set; }
        [DisplayName("Location")]
        public string LocationName { get; set; }
        [DisplayName("Advice No")]
        public string DocNo { get; set; }
        [DisplayName("Advice Category")]
        public decimal CategoryMasterId { get; set; }
        public string CategoryName { get; set; } = string.Empty;
        public string ToDate { get; set; } = DateTime.Now.ToString(Helpers.DateFormat);
        public string FromDate { get; set; } = DateTime.Now.ToString(Helpers.DateFormat);
        public decimal LocationMasterId { get; set; }
        [DisplayName("Item")]
        public string ItemName { get; set; }
        public decimal ItemMasterId { get; set; }
        [DisplayName("Document No")]
        public decimal DocumentNo { get; set; }
        public string DocumentDate { get; set; } = DateTime.Now.ToString(Helpers.DateFormat);    
        public List<GlobalDetailList>? ItemTransferDetails { get; set; }
        public string? ItemTransferDetailsJson { get; set; }
        public bool EditMode { get; set; } = false;
        public decimal UsedQuantity { get; set; }
    }
    public class GetPeraMaterialLoadingDetailsPalletLink
    {
        public decimal MaterialLoadingDetailsId { get; set; }
        public decimal PartyAccountMasterId { get; set; }
        public string DocNo { get; set; }
        public string ToDate { get; set; } = DateTime.Now.ToString(Helpers.DateFormat);
        public string FromDate { get; set; } = DateTime.Now.ToString(Helpers.DateFormat);
        public decimal PalletMasterId { get; set; }
        public string BatchNo { get; set; }
        public string ItemName { get; set; }
        public decimal ItemMasterId { get; set; }
        public decimal ReferanceBatchDetailsStockId { get; set; }
        public string ReferanceType { get; set; }

        public decimal CategoryMasterId { get; set; }
        public List<MaterialAdviceLoadingList> MaterialAdviceLoadingList { get; set; }
    }
    public class MaterialAdviceLoadingList
    {
        public int ArrayCount { get; set; }
        public bool Select { get; set; }
        public string AdviceNo { get; set; }
        public string AdviceDate { get; set; }
        public string ItemName { get; set; }
        public decimal ItemMasterId { get; set; }
        public string BatchNo { get; set; }
        public decimal BreakageQty { get; set; }
        public decimal AllotedQty { get; set; } // already allow done
        public decimal PendingQty { get; set; }// wms pending
        public decimal LodingQty { get; set; } // minimum compare wms and munim
        public decimal AdviceQty { get; set; } // munim pending
        public decimal ValidQty { get; set; } // minimum compare wms and munim
        public string PalletName { get; set; }
        public string LocationName { get; set; }
        public decimal ReferanceBatchDetailsStockId { get; set; }
        public string ReferanceType { get; set; }
        public decimal SalesAdviceId { get; set; }
        public decimal SalesAdviceDetailsId { get; set; }
        public decimal SalesAdviceDetailsCalculationId { get; set; }
        public decimal PalletMasterId { get; set; }
        public decimal LocationMasterId { get; set; }
        public decimal DocumentDetailsId { get; set; } = 0;
        public string DocumentType { get; set; }
        public decimal MaterialLoadingDetailsId { get; set; }
        public decimal MaterialLoadingId { get; set; }
        public decimal MaterialLoadingDetailsPalletLinkId { get; set; }
        public decimal PreQuantity { get; set; } = 0;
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
