using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace WMS.Model.Global
{
    public class FileAttachment
    {
        public decimal FileAttachmentDetailsId { get; set; }
        public decimal FileAttachmentId { get; set; }
        [DisplayFormat(ConvertEmptyStringToNull = false)]
        public string FileName { get; set; }
        [DisplayFormat(ConvertEmptyStringToNull = false)]
        public string FileAttachmentData { get; set; }
        [DisplayFormat(ConvertEmptyStringToNull = false)]
        public string FileURL { get; set; }
    }
}
