using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace WMS.Model.Master
{
    public class FinancialYear : BaseEntryUser
    {
        public decimal FinancialYearId { get; set; }
        public string StartDate { get; set; }
        public string EndDate { get; set; }
        public int YearId { get; set; } = 0;
    }
    public class ItemMaster : BaseEntryUser
    {
        public decimal ItemMasterId { get; set; }
        public decimal ItemGroupMasterId { get; set; }
        public string ItemCode { get; set; }
        public string ItemName { get; set; }
        public string Unit { get; set; }
        public string AlternateUnit { get; set; }
    }
    public class AccountMaster : BaseEntryUser
    {
        public decimal AccountMasterId { get; set; }
        public string AccountName { get; set; }
    }
}
