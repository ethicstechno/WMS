using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace WMS.Model.Master
{
    public class UserRole : BaseEntryUser
    {
        public decimal UserRoleId { get; set; }
        [Required(ErrorMessage ="Please Enter User Role Name")]
		[DisplayName("User Role Name")]
        public string UserRoleName { get; set; }
		public List<UserRoleDetails> UserRoleDetails { get; set; } = null!;
	}
	public class UserRoleDetails
	{
		public decimal UserRoleDetailsId { get; set; }
		public decimal UserRoleId { get; set; }
		public string MenuText { get; set; }
		public int ParentId { get; set; }
		public decimal FormId { get; set; }
        public bool AllowRights { get; set; }
		public bool AllowAdd { get; set; }
		public bool AllowView { get; set; }
		public bool AllowEdit { get; set; }
		public bool AllowDelete { get; set; }
        public string MenuType { get; set; }
		public int row_num { get; set; }
    }
}
