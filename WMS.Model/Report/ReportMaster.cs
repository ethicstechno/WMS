using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace WMS.Model.Report
{
    public class ReportMaster
    {
        public decimal ReportId { get; set; }
        public string ReportName { get; set; }
        public string ReportSPName { get; set; }
        public string SPViewName { get; set; }
    }

    public class ReportDetails
    {
        public decimal ReportParameterDetailsId { get; set; }
        public decimal ReportId { get; set; }
        public string SPName { get; set; }
        public string ControlName { get; set; }
        public string Criteria { get; set; }
        public string DatabasefieldName { get; set; }
        public string LableName { get; set; }
        public string CompareCriteria { get; set; }
        public int ParameterOrder { get; set; }
        public string ParameterType { get; set; }
        public string ClassName { get; set; } = String.Empty;
    }
}
