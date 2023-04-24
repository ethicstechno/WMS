using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace WMS.Model.Master
{
    public class UserMaster : BaseEntryUser
    {
        public decimal UserMasterId { get; set; }
        [DisplayName("Employee Name")]
        [Range(1, int.MaxValue, ErrorMessage = "Please Select Employee Name")]
        public decimal AccountMasterId { get; set; }
        [DisplayName("User Role")]
        public decimal UserRoleId { get; set; }
        [DisplayName("User Name")]
        [Required(ErrorMessage ="Please Enter UserName")]
        public string UserName { get; set; }
        [Required(ErrorMessage = "Please Enter Password")]
        public string Password { get; set; }
        public string EmployeeName { get; set; }
        public string ProfilePic { get; set; }
        [DisplayName("Company Name")]
        [Range(1, int.MaxValue, ErrorMessage = "Please Select Company Name")]
        public decimal CompanyMasterId { get; set; }
        [DisplayName("Branch Godown Name")]
        [Range(1, int.MaxValue, ErrorMessage = "Please Select Branch Godown Name")]
        public decimal BranchGodownMasterId { get; set; }
        [DisplayName("Godown Name")]
        public decimal GodownMasterId { get; set; }
        public string GodownName { get; set; } = string.Empty;
    }
    public class UserMasters
    {
        public decimal UserMasterId { get; set; }
    }
}
