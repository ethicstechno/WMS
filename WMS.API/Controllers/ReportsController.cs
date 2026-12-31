using Microsoft.AspNetCore.Mvc;
using Newtonsoft.Json;
using System.Data;
using System.Net;
using System.Text;
using WMS.BLL.Report;
using WMS.Helper;
using WMS.Model;
using WMS.Model.Common;
using WMS.Model.Report;
using WMS.Repository;

namespace WMS.API.Controllers
{
    [Route("api/reports")]
    public class ReportsController : BaseApiController
    {
        private readonly IHttpClientFactory _httpClientFactory;
        // Max lookup rows loaded eagerly; above this threshold, UI switches to server-side paged search
        private readonly int _eagerLookupLimit;

        public ReportsController(IHttpClientFactory httpClientFactory, IConfiguration config)
        {
            _httpClientFactory = httpClientFactory;
            _eagerLookupLimit = config.GetValue<int?>("Reports:EagerLookupLimit")
                ?? throw new InvalidOperationException("Configuration key 'Reports:EagerLookupLimit' is not configured.");
        }

        [HttpGet("{type}")]
        public IActionResult GetReportConfig(string type, [FromQuery] decimal userMasterId = 0)
        {
            var bllReport = new BLLReport();
            var status = bllReport.GetReport(type);
            if (status.Code != (int)HttpStatusCode.OK || status.Data is not List<ReportMaster> reports)
            {
                return FromStatusCode(status);
            }

            var report = reports.FirstOrDefault();
            if (report == null)
            {
                return NotFound(new { code = 404, message = "Report not found." });
            }

            var detailsResult = bllReport.GetReportDetails(type);
            var reportDetails = detailsResult.Code == (int)HttpStatusCode.OK && detailsResult.Data is List<ReportDetails> d
                ? d
                : new List<ReportDetails>();

            var (lookups, pagedLookups) = BuildLookups(bllReport, reportDetails, userMasterId);

            return Ok(new
            {
                code = (int)HttpStatusCode.OK,
                data = new
                {
                    report,
                    parameters = reportDetails,
                    lookups,
                    pagedLookups
                }
            });
        }

        [HttpGet("{type}/lookup")]
        public IActionResult GetReportLookupPaged(
            string type,
            [FromQuery] string controlName,
            [FromQuery] string searchText = "",
            [FromQuery] int pageNumber = 1,
            [FromQuery] int pageSize = 30,
            [FromQuery] bool isUpdate = false,
            [FromQuery] decimal userMasterId = 0)
        {
            if (string.IsNullOrWhiteSpace(controlName))
            {
                return BadRequest(new { code = 400, message = "controlName is required." });
            }

            var bllReport = new BLLReport();
            var detailsResult = isUpdate
                ? bllReport.GetReportUpdateParameterDetails(type)
                : bllReport.GetReportDetails(type);
            var reportDetails = detailsResult.Code == (int)HttpStatusCode.OK && detailsResult.Data is List<ReportDetails> d
                ? d
                : new List<ReportDetails>();

            var param = reportDetails.FirstOrDefault(p =>
                string.Equals(p.ControlName ?? p.SPName, controlName, StringComparison.OrdinalIgnoreCase));
            if (param == null || string.IsNullOrEmpty(param.SPName))
            {
                return NotFound(new { code = 404, message = "Report lookup parameter not found." });
            }

            var status = bllReport.GetReportDataTable(param.SPName, param.Criteria, userMasterId);
            if (status.Code != (int)HttpStatusCode.OK)
            {
                return FromStatusCode(status);
            }

            var allOptions = status.Data is DataTable dt
                ? dt.ConvertToList<DropDownKeyValue>()
                : new List<DropDownKeyValue>();

            var q = (searchText ?? string.Empty).Trim();
            if (!string.IsNullOrEmpty(q))
            {
                allOptions = allOptions
                    .Where(o =>
                        (!string.IsNullOrEmpty(o.DisplayName) && o.DisplayName.Contains(q, StringComparison.OrdinalIgnoreCase)) ||
                        (!string.IsNullOrEmpty(o.DisplayName1) && o.DisplayName1.Contains(q, StringComparison.OrdinalIgnoreCase)) ||
                        (!string.IsNullOrEmpty(o.Value) && o.Value.Contains(q, StringComparison.OrdinalIgnoreCase)))
                    .ToList();
            }

            var safePageSize = Math.Clamp(pageSize, 1, 100);
            var safePageNumber = Math.Max(1, pageNumber);
            var total = allOptions.Count;
            var items = allOptions
                .Skip((safePageNumber - 1) * safePageSize)
                .Take(safePageSize)
                .ToList();

            return Ok(new
            {
                code = (int)HttpStatusCode.OK,
                data = new
                {
                    total,
                    items
                }
            });
        }

        [HttpGet("data")]
        public IActionResult GetReportData(
            [FromQuery] string spName,
            [FromQuery] string criteria = "",
            [FromQuery] string reportName = "",
            [FromQuery] decimal userMasterId = 0)
        {
            var bllReport = new BLLReport();
            var status = bllReport.GetReportDataTable(spName, criteria, userMasterId);
            if (status.Code != (int)HttpStatusCode.OK)
            {
                return FromStatusCode(status);
            }

            var table = status.Data as DataTable;
            return Ok(new
            {
                code = (int)HttpStatusCode.OK,
                message = status.Message,
                data = new
                {
                    reportName,
                    columns = table?.Columns.Cast<DataColumn>().Select(c => c.ColumnName).ToList() ?? new List<string>(),
                    rows = DataTableToList(table)
                }
            });
        }

        [HttpGet("update/{type}/{table}/{id}")]
        public IActionResult GetReportUpdate(string type, string table, string id, [FromQuery] decimal userMasterId = 0)
        {
            var bllReport = new BLLReport();
            var status = bllReport.GetReportUpdate(type);
            if (status.Code != (int)HttpStatusCode.OK || status.Data is not List<ReportMaster> reports)
            {
                return FromStatusCode(status);
            }

            var report = reports.FirstOrDefault();
            if (report == null)
            {
                return NotFound(new { code = 404, message = "Report update config not found." });
            }

            var paramResult = bllReport.GetReportUpdateParameterDetails(type);
            var reportDetails = paramResult.Code == (int)HttpStatusCode.OK && paramResult.Data is List<ReportDetails> p
                ? p
                : new List<ReportDetails>();

            List<Dictionary<string, object?>> viewRows = new();
            List<string> viewColumns = new();

            if (!string.IsNullOrEmpty(report.SPViewName))
            {
                var viewResult = bllReport.ReportUpdateView(report.SPViewName, table, id, userMasterId);
                if (viewResult.Code == (int)HttpStatusCode.OK && viewResult.Data is DataTable dt)
                {
                    viewColumns = dt.Columns.Cast<DataColumn>().Select(c => c.ColumnName).ToList();
                    viewRows = DataTableToList(dt);
                }
            }

            var (lookups, pagedLookups) = BuildLookups(bllReport, reportDetails, userMasterId);

            return Ok(new
            {
                code = (int)HttpStatusCode.OK,
                data = new
                {
                    report,
                    table,
                    id,
                    parameters = reportDetails,
                    lookups,
                    pagedLookups,
                    view = new { columns = viewColumns, rows = viewRows }
                }
            });
        }

        [HttpPost("edit")]
        public IActionResult EditReport([FromBody] ReportEditRequest request)
        {
            var actorId = request.ActionByUserMasterId > 0 ? request.ActionByUserMasterId : request.UserMasterId;
            var result = new BLLReport().ReportEdit(request.SpName, request.TableName, request.Id, request.Criteria, actorId);
            return Ok(result);
        }

        [HttpPost("crystal")]
        public async Task<IActionResult> GetCrystalReport([FromBody] CrystalReportRequest model, CancellationToken cancellationToken)
        {
            if (model.UserMasterId <= 0) model.UserMasterId = model.ActionByUserMasterId;
            var client = _httpClientFactory.CreateClient();
            var content = new StringContent(JsonConvert.SerializeObject(model), Encoding.UTF8, "application/json");
            var response = await client.PostAsync(Helpers.CrystalReportURL, content, cancellationToken);

            if (!response.IsSuccessStatusCode)
            {
                return Ok(new StatusCode
                {
                    Code = (int)HttpStatusCode.BadRequest,
                    Message = "Record Not Update",
                    Data = null
                });
            }

            var body = await response.Content.ReadAsStringAsync(cancellationToken);
            var statusCode = JsonConvert.DeserializeObject<StatusCode>(body) ?? new StatusCode
            {
                Code = (int)HttpStatusCode.BadRequest,
                Message = "Record Not Update"
            };
            return Ok(statusCode);
        }

        private (Dictionary<string, List<DropDownKeyValue>> lookups, List<string> pagedLookups) BuildLookups(BLLReport bllReport, List<ReportDetails> reportDetails, decimal userMasterId)
        {
            var lookups = new Dictionary<string, List<DropDownKeyValue>>(StringComparer.OrdinalIgnoreCase);
            var pagedLookups = new List<string>();
            foreach (var item in reportDetails)
            {
                if (string.IsNullOrEmpty(item.SPName))
                {
                    continue;
                }

                var key = item.ControlName ?? item.SPName;
                var status = bllReport.GetReportDataTable(item.SPName, item.Criteria, userMasterId);
                if (status.Code == (int)HttpStatusCode.OK && status.Data is DataTable dt)
                {
                    if (dt.Rows.Count > _eagerLookupLimit)
                    {
                        pagedLookups.Add(key);
                        continue;
                    }

                    var options = new List<DropDownKeyValue>
                    {
                        new() { DisplayName = "Select", DisplayName1 = "", Value = "0" }
                    };
                    options.AddRange(dt.ConvertToList<DropDownKeyValue>());
                    lookups[key] = options;
                }
                else
                {
                    lookups[key] = new List<DropDownKeyValue>
                    {
                        new() { DisplayName = "Select", DisplayName1 = "", Value = "0" }
                    };
                }
            }
            return (lookups, pagedLookups);
        }

        private static List<Dictionary<string, object?>> DataTableToList(DataTable? table)
        {
            var rows = new List<Dictionary<string, object?>>();
            if (table == null) return rows;

            foreach (DataRow row in table.Rows)
            {
                var dict = new Dictionary<string, object?>(StringComparer.OrdinalIgnoreCase);
                foreach (DataColumn col in table.Columns)
                {
                    dict[col.ColumnName] = row[col] == DBNull.Value ? null : row[col];
                }
                rows.Add(dict);
            }
            return rows;
        }
    }

    public class ReportEditRequest
    {
        public string SpName { get; set; } = string.Empty;
        public string TableName { get; set; } = string.Empty;
        public string Id { get; set; } = string.Empty;
        public string Criteria { get; set; } = string.Empty;
        public decimal UserMasterId { get; set; }
        public decimal ActionByUserMasterId { get; set; }
    }

    public class CrystalReportRequest
    {
        public decimal UserMasterId { get; set; }
        public decimal ActionByUserMasterId { get; set; }
        public string? DocumentId { get; set; }
        public string? ReportName { get; set; }
        public string? ReportPath { get; set; }
        public string? Criteria { get; set; }
        public string? ExportType { get; set; }
        public Dictionary<string, object?>? Parameters { get; set; }
    }
}
