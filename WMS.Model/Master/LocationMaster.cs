using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace WMS.Model.Master
{
    public class LocationMaster : BaseEntryUser
    {
        public decimal LocationMasterId { get; set; }
        [DisplayName("Location Name")]
        [Required(ErrorMessage = "Please Enter Location Name")]
        public string LocationName { get; set; }
        [DisplayName("Location Code")]
        [Required(ErrorMessage = "Please Enter Location Code")]
        public string LocationCode { get; set; }
        [DisplayName("Godown Name")]
        public decimal GodownMasterId { get; set; }
        public string GodownName { get; set; } = string.Empty;
    }
    public class LocationMasters
    {
        public decimal LocationMasterId { get; set; }
    }
}
