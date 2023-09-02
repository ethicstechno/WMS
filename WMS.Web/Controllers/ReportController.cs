using Microsoft.AspNetCore.Mvc;
using Newtonsoft.Json;
using System.Data;
using System.Net;
using System.Text;
using WMS.Helper;
using WMS.Model.Common;
using WMS.Model;
using WMS.Web.Models;
using WMS.BLL.Report;
using IHostingEnvironment = Microsoft.AspNetCore.Hosting.IHostingEnvironment;
using WMS.Model.Report;
using WMS.Repository;

namespace WMS.Web.Controllers
{
    public class ReportController : BaseController
    {
        BLLReport bllReport;
        public ReportController(IHostingEnvironment hostingEnvironment, IHttpContextAccessor httpContextAccessor) : base(httpContextAccessor)
        {
            Helpers.hostingEnvironment = hostingEnvironment;
            bllReport = new BLLReport();
        }
        [Route("Report/{type}")]
        public IActionResult Index(string type)
        {
            
            ViewBag.Title = type;
            var status = bllReport.GetReport(type);
            if (status.Code == (int)HttpStatusCode.OK)
            {
                var report = (status.Data as List<ReportMaster>).FirstOrDefault();
                if (report != null && !string.IsNullOrEmpty(report.ReportName))
                {
                    ViewBag.ReportName = report.ReportName;
                    ViewBag.SPName = report.ReportSPName;
                    SessionUtility.ReportName = string.Format("{0}_{1}", report.ReportId, report.ReportName.Replace(" ", "").Trim());

                    var statusdet = bllReport.GetReportDetails(type);
                    if (statusdet.Code == (int)HttpStatusCode.OK)
                    {
                        var reportDetails = (statusdet.Data as List<ReportDetails>);
                        ViewBag.ReportDetails = reportDetails;
                        Init(reportDetails);
                    }
                }
            }

            return View();
        }
        [HttpGet]
        [Route("Report/GetDetails")]
        public IActionResult GetDetails(string spname, string criteria, string reportName)
        {
            ViewBag.ReportName = reportName;
            var status = bllReport.GetReportDataTable(spname, criteria, this.UserMasterID);
            if (status.Code == (int)HttpStatusCode.OK)
            {
                ViewBag.ReportDetails = status.Data as DataTable;
            }
            return PartialView("~/Views/Report/GetReportDetails.cshtml", status.Data as DataTable);
        }

        [Route("Report/{type}/{table}/{id}")]
        public IActionResult ReportUpdate(string type, string table, string id)
        {
            ViewBag.ReportName = type;
            ViewBag.Table = table;
            ViewBag.Id = id;
            ViewBag.Title = type;
            var status = bllReport.GetReportUpdate(type);
            if (status.Code == (int)HttpStatusCode.OK)
            {

                var report = (status.Data as List<ReportMaster>).FirstOrDefault();
                if (report != null && !string.IsNullOrEmpty(report.ReportName))
                {
                    ViewBag.ReportName = report.ReportName;
                    ViewBag.SPName = report.ReportSPName;
                    ViewBag.ReportDetailsView = null;
                    var statusdet = bllReport.GetReportUpdateParameterDetails(type);
                    if (statusdet.Code == (int)HttpStatusCode.OK)
                    {
                        var reportDetails = (statusdet.Data as List<ReportDetails>);
                        ViewBag.ReportDetails = reportDetails;
                        Init(reportDetails);
                    }
                    if (!string.IsNullOrEmpty(report.SPViewName))
                    {
                        var viewReport = bllReport.ReportUpdateView(report.SPViewName, table, id, this.UserMasterID);
                        if (viewReport.Code == (int)HttpStatusCode.OK)
                        {
                            ViewBag.ReportDetailsView = viewReport.Data as DataTable;
                        }
                    }

                }
            }
            return View("~/Views/Report/ReportUpdate.cshtml");
        }
        [HttpPost]
        [Route("Report/edit")]
        public IActionResult Edit(string spname, string tableName, string id, string criteria)
        {

            var ressult = bllReport.ReportEdit(spname, tableName, id, criteria, this.UserMasterID);
            return Json(ressult);
        }

        private void Init(List<ReportDetails> reportDetails)
        {
            if (reportDetails != null && reportDetails.Count > 0)
            {
                foreach (var item in reportDetails)
                {
                    if (string.IsNullOrEmpty(item.SPName))
                    {
                        continue;
                    }
                    List<DropDownKeyValue> dropDownKeyValue = new List<DropDownKeyValue>();
                    dropDownKeyValue.Add(new DropDownKeyValue
                    {
                        DisplayName = "Select",
                        DisplayName1 = "",
                        Value = "0",
                    });
                    var status = bllReport.GetReportDataTable(item.SPName, item.Criteria, this.UserMasterID);
                    if (status.Code == (int)HttpStatusCode.OK && status.Data != null)
                    {
                        dropDownKeyValue.AddRange((status.Data as DataTable).ConvertToList<DropDownKeyValue>().ToList());
                    }
                    
                    if (item.ControlName.ToLower() == "pallet")
                    {
                        ViewBag.Pallet = dropDownKeyValue;
                    }
                    /*else if (item.ControlName.ToLower() == "party")
                    {
                        ViewBag.PartyMaster = dropDownKeyValue;
                    }
                    else if (item.ControlName.ToLower() == "salesexecutive")
                    {
                        ViewBag.SaleExecutive = dropDownKeyValue;
                    }
                    else if (item.ControlName.ToLower() == "adminexecutive")
                    {
                        ViewBag.AdminExecutive = dropDownKeyValue;
                    }
                    else if (item.ControlName.ToLower() == "driver")
                    {
                        ViewBag.Driver = dropDownKeyValue;
                    }
                    else if (item.ControlName.ToLower() == "transporter")
                    {
                        ViewBag.Transporter = dropDownKeyValue;
                    }
                    else if (item.ControlName.ToLower() == "itemgroup")
                    {
                        ViewBag.ItemGroupMaster = dropDownKeyValue;
                    }
                    else if (item.ControlName.ToLower() == "item")
                    {
                        ViewBag.ItemMaster = dropDownKeyValue;
                    }
                    else if (item.ControlName.ToLower() == "country")
                    {
                        ViewBag.CountryMaster = dropDownKeyValue;
                    }
                    else if (item.ControlName.ToLower() == "state")
                    {
                        ViewBag.StateMaster = dropDownKeyValue;
                    }
                    else if (item.ControlName.ToLower() == "area")
                    {
                        ViewBag.AreaMaster = dropDownKeyValue;
                    }
                    else if (item.ControlName.ToLower() == "company")
                    {
                        ViewBag.CompanyMaster = dropDownKeyValue;
                    }
                    else if (item.ControlName.ToLower() == "category")
                    {
                        ViewBag.CategoryMaster = dropDownKeyValue;
                    }
                    else if (item.ControlName.ToLower() == "process")
                    {
                        ViewBag.ProcessMaster = dropDownKeyValue;
                    }
                    else if (item.ControlName.ToLower() == "equipment")
                    {
                        ViewBag.EquipmentMaster = dropDownKeyValue;
                    }
                    else if (item.ControlName.ToLower() == "city")
                    {
                        ViewBag.CityMaster = dropDownKeyValue;
                    }
                    else if (item.ControlName.ToLower() == "employee")
                    {
                        ViewBag.Employee = dropDownKeyValue;
                    }
                    else if (item.ControlName.ToLower() == "route".ToLower())
                    {
                        ViewBag.Route = dropDownKeyValue;
                    }
                    else if (item.ControlName.ToLower() == "status".ToLower())
                    {
                        ViewBag.Status = dropDownKeyValue;
                    }
                    else if (item.ControlName.ToLower() == "user".ToLower())
                    {
                        ViewBag.User = dropDownKeyValue;
                    }
                    else if (item.ControlName.ToLower() == "reporttype".ToLower())
                    {
                        ViewBag.ReportType = dropDownKeyValue;
                    }
                    else if (item.ControlName.ToLower() == "reportgroupby".ToLower())
                    {
                        ViewBag.ReportGroupBy = dropDownKeyValue;
                    }
                    else if (item.ControlName.ToLower() == "vehicle".ToLower())
                    {
                        ViewBag.Vehicle = dropDownKeyValue;
                    }*/
                }
            }
        }

        [HttpPost]
        [Route("Report/GetCryStalReport")]
        public IActionResult GetCryStalReport(ReportRequest model)
        {
            StatusCode statusCode = new StatusCode();
            model.UserMasterId = this.UserMasterID;
            var res = Post<ReportRequest>(model, false);
            if (res.IsSuccessStatusCode)
            {
                if (res.Content != null)
                {
                    statusCode = JsonConvert.DeserializeObject<StatusCode>(res.Content.ReadAsStringAsync().Result);
                }
                else
                {
                    statusCode.Data = null;
                    statusCode.Message = "Record Not Update";
                    statusCode.Code = (int)HttpStatusCode.BadRequest;

                }
            }
            else
            {
                statusCode.Data = null;
                statusCode.Message = "Record Not Update";
                statusCode.Code = (int)HttpStatusCode.BadRequest;

            }
            return Json(statusCode);
        }

        public static HttpResponseMessage Post<T>(T contentValue, bool authorization)
        {
            HttpResponseMessage response = new HttpResponseMessage();
            using (var client = new HttpClient())
            {
                client.BaseAddress = new Uri(Helpers.CrystalReportURL);
                if (authorization)
                {
                    client.DefaultRequestHeaders.Accept.Clear();
                }
                var content = new StringContent(JsonConvert.SerializeObject(contentValue), Encoding.UTF8, "application/json");
                var result = client.PostAsync("", content);
                if (result.Result.IsSuccessStatusCode)
                {
                    response = result.Result;
                }
            }
            return response;
        }
    }
}
