namespace WMS.Web.Models
{
    public class ReportRequest
    {
        public string ReportName { get; set; }
        public decimal DocumentId { get; set; }
        public string Criteria { get; set; }
        public decimal UserMasterId { get; set; }
    }
}
