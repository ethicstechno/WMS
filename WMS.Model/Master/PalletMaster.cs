using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace WMS.Model.Master
{
    public class PalletMaster : BaseEntryUser
    {
        public decimal PalletMasterId { get; set; }
        [DisplayName("Pallet Name")]
        [Required(ErrorMessage ="Please Enter Pallet Name")]
        public string PalletName { get; set; }
        [DisplayName("Pallet Code")]
        [Required(ErrorMessage = "Please Enter Pallet Code")]
        public string PalletCode { get; set; }
        public decimal LocationMasterId { get; set; } = 0;
        public string LocationName { get; set; } = string.Empty;
        public decimal GodownMasterId { get; set; } = 0;
        public string GodownName { get; set; } = string.Empty;
        public string? QRCodeUrl { get; set; }
        public string PrevLocationName { get; set; } = string.Empty;
    }
    public class PalletMasters
    {
        public decimal PalletMasterId { get; set; }
    }
}
