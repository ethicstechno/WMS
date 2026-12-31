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

    public class ProdRecAtJobWorkerList
    {
        public decimal DocNo { get; set; }
        public decimal ProdRecAtJobWorkerId { get; set; }
        public string DocumentNo { get; set; }
        public string DocumentDate { get; set; }
        public string DivisionName { get; set; }
        public string LocationName { get; set; }
        public string PalletName { get; set; }
        public string ItemName { get; set; }
        public decimal UsedQuantity { get; set; }
        public string BranchName { get; set; }
        public string GodownName { get; set; }
        public string PartyAccountName { get; set; }
        public string TotalQuantity { get; set; }
    }
    public class ProdRecAtJobWorker : BaseEntryUser
    {
        public decimal ProdRecAtJobWorkerId { get; set; }
        [DisplayName("Company Name")]
        public decimal CompanyMasterId { get; set; }
        public string CompanyName { get; set; } = string.Empty;
        [DisplayName("Category")]
        public decimal CategoryMasterId { get; set; }
        public string CategoryName { get; set; } = string.Empty;
        [DisplayName("Branch Name")]
        public decimal BranchGodownMasterId { get; set; }
        public string BranchGodownName { get; set; } = string.Empty;
        [DisplayName("Godown")]
        public decimal ItemMasterIdMain { get; set; }
        public string ItemNameMain { get; set; } = string.Empty;
        public string GodownName { get; set; }
        public decimal GodownMasterId { get; set; }
        [DisplayName("Division")]
        public decimal DivisionMasterId { get; set; }
        public string DivisionName { get; set; } = string.Empty;
        [DisplayName("Location")]
        public string LocationName { get; set; }
        public decimal LocationMasterId { get; set; }
        [DisplayName("Pallet")]
        public string PalletName { get; set; }
        public decimal PalletMasterId { get; set; }
        [DisplayName("Document No")]
        public decimal DocumentNo { get; set; }
        public string DocumentDate { get; set; } = DateTime.Now.ToString(Helpers.DateFormat);        
        public List<ProdRecAtJobWorkerDetails>? ProdRecAtJobWorkerDetails { get; set; } //= new List<ProdRecAtJobWorkerDetails> { new ProdRecAtJobWorkerDetails() };
        public string? ProdRecAtJobWorkerDetailsJson { get; set; }
        public bool EditMode { get; set; } = false;
        public decimal UsedQuantity { get; set; }
        [DisplayName("Party Name")]
        public decimal PartyAccountMasterId { get; set; }
        public string PartyAccountName { get; set; } = string.Empty;
        public string FromDate { get; set; } //NISARGI 08 12 2023
        public string ToDate { get; set; }//NISARGI 08 12 2023
    }

    public class ProdRecAtJobWorkerDetails
    {
        public decimal ProdRecAtJobWorkerDetailsId { get; set; }
        public decimal ProdRecAtJobWorkerId { get; set; }
        public string ItemName { get; set; }
        public decimal ItemMasterId { get; set; }
        public decimal Quantity { get; set; } = 0;
        public decimal PendingQuantity { get; set; } = 0;
        public decimal PreQuantity { get; set; } = 0;
        public decimal UsedQuantity { get; set; } = 0;
        public string Unit { get; set; }
        public decimal ProdRecAtJobWorkerBatchDetailsStockId { get; set; }
        public decimal ReferanceBatchDetailsStockId { get; set; }
        public string ReferanceType { get; set; }
        public string Remarks { get; set; }
        public string BatchNo { get; set; }
        public decimal DivisionMasterId { get; set; }
        public decimal GodownMasterId { get; set; }
        public decimal PartyAccountMasterId { get; set; }
        public string PalletName { get; set; }
        public decimal PalletMasterId { get; set; }
        public string LocationName { get; set; }
        public decimal LocationMasterId { get; set; }
        public string BatchStatus { get; set; }
    }
  
}
