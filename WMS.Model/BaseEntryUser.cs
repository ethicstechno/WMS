using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using WMS.Helper;

namespace WMS.Model
{
	public class BaseEntryUser : BaseUserRigths
	{
        public BaseEntryUser()
        {
			DeActivated = false;
			FormId = 0;
        }
		public decimal EntryUserMasterId { get; set; }
		[DisplayFormat(ConvertEmptyStringToNull = false)]
		public string EntryVersion { get; set; } = Helpers.Version;
		[DisplayName("DeActivated")]
		public bool DeActivated { get; set; }
        public  int YearId { get; set; }
        public short FormId { get; set; }

    }
}
