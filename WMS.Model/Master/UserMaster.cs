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
        [Range(1, int.MaxValue, ErrorMessage = "Please Select User Role")]
        public decimal UserRoleId { get; set; }
        public string UserRoleName { get; set; } = string.Empty;        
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
        public string CompanyName { get; set; } = string.Empty;
        [DisplayName("Branch Name")]
        [Range(1, int.MaxValue, ErrorMessage = "Please Select Branch Name")]
        public decimal BranchGodownMasterId { get; set; }
        public string BranchGodownName { get; set; } = string.Empty;
        [DisplayName("Godown Name")]
        public decimal GodownMasterId { get; set; } = 0;
        public string GodownName { get; set; } = string.Empty;
        [DisplayName("Division Name")]
        public List<int> DivisionMasterId { get; set; } = new List<int>();
        public string RestrictedDivisionMasterId { get; set; } = string.Empty;
    }
    public class UserMasters
    {
        public decimal UserMasterId { get; set; }
    }
}
