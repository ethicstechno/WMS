using Dapper;
using Microsoft.AspNetCore.Mvc;
using System.Data;
using WMS.BLL.Common;
using WMS.Helper;
using WMS.Model.Common;
using WMS.Model.Master;
using WMS.Repository;

namespace WMS.API.Controllers
{
    [Route("api/common")]
    public class CommonController : BaseApiController
    {
        private readonly IDapperContext _dapper;

        public CommonController(IDapperContext dapper)
        {
            _dapper = dapper;
        }

        [HttpGet("dropdown/{type}/paged")]
        public async Task<IActionResult> GetDropdownPaged(
            string type,
            [FromQuery] string searchText = "",
            [FromQuery] string searchCriteria = "",
            [FromQuery] short formId = 0,
            [FromQuery] int pageNumber = 1,
            [FromQuery] int pageSize = 20,
            [FromQuery] decimal userMasterId = 0,
            CancellationToken cancellationToken = default)
        {
            pageNumber = Math.Max(1, pageNumber);
            pageSize = Math.Clamp(pageSize, 1, 200);

            var dynParams = new DynamicParameters();
            dynParams.Add("@formId", formId, DbType.Int16);
            dynParams.Add("@userMasterId", userMasterId, DbType.Decimal);
            dynParams.Add("@type", type, DbType.String);
            dynParams.Add("@searchcretiria", searchCriteria ?? string.Empty, DbType.String);
            dynParams.Add("@SearchText", string.IsNullOrWhiteSpace(searchText) ? null : searchText.Trim(), DbType.String);
            dynParams.Add("@PageNumber", pageNumber, DbType.Int32);
            dynParams.Add("@PageSize", pageSize, DbType.Int32);
            dynParams.Add("@TotalRecords", dbType: DbType.Int32, direction: ParameterDirection.Output);

            using var conn = (Microsoft.Data.SqlClient.SqlConnection)_dapper.CreateConnection();
            await conn.OpenAsync(cancellationToken);
            var cmd = new CommandDefinition("WMS_GetDropDown", dynParams, commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
            var rows = (await conn.QueryAsync<DropDownPagedItem>(cmd)).AsList();
            int totalRecords = dynParams.Get<int?>("@TotalRecords") ?? rows.Count;

            return Ok(new
            {
                code = 200,
                data = new PagedResult<DropDownPagedItem>
                {
                    PageNumber = pageNumber,
                    PageSize = pageSize,
                    RecordsTotal = totalRecords,
                    RecordsFiltered = totalRecords,
                    Data = rows
                }
            });
        }

        [HttpGet("dropdown/{type}")]
        public IActionResult GetDropdown(
            string type,
            [FromQuery] string searchCriteria = "",
            [FromQuery] bool isSelectedAdd = true,
            [FromQuery] short formId = 0,
            [FromQuery] decimal userMasterId = 0)
        {
            var result = BLLCommonAttribute.GetDropDown(type, searchCriteria, isSelectedAdd, formId, userMasterId);
            return Ok(new { code = 200, data = result });
        }

        [HttpGet("search-type/{type}")]
        public IActionResult GetSearchType(
            string type,
            [FromQuery] string searchCriteria = "",
            [FromQuery] bool isSelectedAdd = true,
            [FromQuery] short formId = 0,
            [FromQuery] decimal userMasterId = 0)
        {
            var result = BLLCommonAttribute.GetSearchType(type, searchCriteria, isSelectedAdd, formId, userMasterId);
            return FromStatusCode(result);
        }

        [HttpGet("document-no")]
        public IActionResult GetDocumentNo(
            [FromQuery] string tableName,
            [FromQuery] decimal companyMasterId = 0,
            [FromQuery] decimal categoryMasterId = 0,
            [FromQuery] string documentDate = "",
            [FromQuery] decimal branchGodownMasterId = 0)
        {
            var result = BLLCommonAttribute.GetDocumentNo(tableName, companyMasterId, categoryMasterId, GetFinancialYear(), documentDate, branchGodownMasterId);
            return FromStatusCode(result);
        }

        [HttpGet("auto-code/{formId:int}")]
        public IActionResult AutoGenerateCode(short formId)
        {
            var result = new BLLCommonAttribute().AutoGenerateCode(formId);
            return FromStatusCode(result);
        }

        [HttpGet("check-delete")]
        public IActionResult CheckMasterValidation(
            [FromQuery] string tableName,
            [FromQuery] string ignoreTableList,
            [FromQuery] decimal referenceId)
        {
            var result = BLLCommonAttribute.CheckMasterValidation(tableName, ignoreTableList, referenceId);
            return FromStatusCode(result);
        }

        [HttpGet("items/paged")]
        public async Task<IActionResult> GetItemsPaged(
            [FromQuery] string itemName = "",
            [FromQuery] int type = 0,
            [FromQuery] int pageNumber = 1,
            [FromQuery] int pageSize = 20,
            CancellationToken cancellationToken = default)
        {
            pageNumber = Math.Max(1, pageNumber);
            pageSize = Math.Clamp(pageSize, 1, 100);

            var p = new DynamicParameters();
            p.Add("@ItemName", itemName ?? string.Empty, DbType.String);
            p.Add("@type", type, DbType.Int32);
            p.Add("@PageNumber", pageNumber, DbType.Int32);
            p.Add("@PageSize", pageSize, DbType.Int32);
            p.Add("@TotalRecords", dbType: DbType.Int32, direction: ParameterDirection.Output);

            using var conn = (Microsoft.Data.SqlClient.SqlConnection)_dapper.CreateConnection();
            await conn.OpenAsync(cancellationToken);
            var cmd = new CommandDefinition("WMS_ItemGlobalGet", p, commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
            var rows = (await conn.QueryAsync<ItemGlobalDto>(cmd)).AsList();
            int totalRecords = p.Get<int?>("@TotalRecords") ?? rows.Count;

            return Ok(new
            {
                code = 200,
                data = new PagedResult<ItemGlobalDto>
                {
                    PageNumber = pageNumber,
                    PageSize = pageSize,
                    RecordsTotal = totalRecords,
                    RecordsFiltered = totalRecords,
                    Data = rows
                }
            });
        }

        [HttpGet("locations/paged")]
        public async Task<IActionResult> GetLocationsPaged(
            [FromQuery] string locationName = "",
            [FromQuery] decimal palletMasterId = 0,
            [FromQuery] decimal godownMasterId = 0,
            [FromQuery] decimal branchGodownMasterId = 0,
            [FromQuery] int type = 0,
            [FromQuery] int pageNumber = 1,
            [FromQuery] int pageSize = 20,
            CancellationToken cancellationToken = default)
        {
            pageNumber = Math.Max(1, pageNumber);
            pageSize = Math.Clamp(pageSize, 1, 100);

            var p = new DynamicParameters();
            p.Add("@locationName", locationName ?? string.Empty, DbType.String);
            p.Add("@type", type, DbType.Int32);
            p.Add("@godownMasterId", godownMasterId > 0 ? godownMasterId : 0, DbType.Decimal);
            p.Add("@branchGodownMasterId", branchGodownMasterId, DbType.Decimal);
            p.Add("@palletMasterId", palletMasterId, DbType.Decimal);
            p.Add("@PageNumber", pageNumber, DbType.Int32);
            p.Add("@PageSize", pageSize, DbType.Int32);
            p.Add("@TotalRecords", dbType: DbType.Int32, direction: ParameterDirection.Output);

            using var conn = (Microsoft.Data.SqlClient.SqlConnection)_dapper.CreateConnection();
            await conn.OpenAsync(cancellationToken);
            var cmd = new CommandDefinition("WMS_LocationGlobalGet", p, commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
            var rows = (await conn.QueryAsync<LocationMaster>(cmd)).AsList();
            int totalRecords = p.Get<int?>("@TotalRecords") ?? rows.Count;

            return Ok(new
            {
                code = 200,
                data = new PagedResult<LocationMaster>
                {
                    PageNumber = pageNumber,
                    PageSize = pageSize,
                    RecordsTotal = totalRecords,
                    RecordsFiltered = totalRecords,
                    Data = rows
                }
            });
        }

        [HttpGet("pallets/paged")]
        public async Task<IActionResult> GetPalletsPaged(
            [FromQuery] string palletName = "",
            [FromQuery] int type = 0,
            [FromQuery] int dataFlag = 0,
            [FromQuery] int unallocated = 0,
            [FromQuery] decimal itemMasterId = 0,
            [FromQuery] string batchNo = "",
            [FromQuery] decimal companyMasterId = 0,
            [FromQuery] decimal branchGodownMasterId = 0,
            [FromQuery] int pageNumber = 1,
            [FromQuery] int pageSize = 20,
            CancellationToken cancellationToken = default)
        {
            pageNumber = Math.Max(1, pageNumber);
            pageSize = Math.Clamp(pageSize, 1, 100);

            var p = new DynamicParameters();
            p.Add("@palletName", palletName ?? string.Empty, DbType.String);
            p.Add("@type", type, DbType.Int32);
            p.Add("@dataFlag", dataFlag, DbType.Int32);
            p.Add("@itemmasterid", itemMasterId, DbType.Decimal);
            p.Add("@batchno", batchNo ?? string.Empty, DbType.String);
            p.Add("@companyMasterId", companyMasterId, DbType.Decimal);
            p.Add("@branchGodownMasterId", branchGodownMasterId, DbType.Decimal);
            p.Add("@topRecord", (short)0, DbType.Int16);
            p.Add("@PageNumber", pageNumber, DbType.Int32);
            p.Add("@PageSize", pageSize, DbType.Int32);
            p.Add("@TotalRecords", dbType: DbType.Int32, direction: ParameterDirection.Output);

            using var conn = (Microsoft.Data.SqlClient.SqlConnection)_dapper.CreateConnection();
            await conn.OpenAsync(cancellationToken);
            var cmd = new CommandDefinition("WMS_PalletGlobalGet2", p, commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
            var rows = (await conn.QueryAsync<PalletMaster>(cmd)).AsList();
            int totalRecords = p.Get<int?>("@TotalRecords") ?? rows.Count;

            if (unallocated == 1 && pageNumber == 1)
            {
                rows.Add(new PalletMaster
                {
                    PalletMasterId = -1,
                    PalletName = "Unalloted",
                    LocationName = "Unalloted",
                    LocationMasterId = -1,
                    PrevLocationName = ""
                });
            }

            return Ok(new
            {
                code = 200,
                data = new PagedResult<PalletMaster>
                {
                    PageNumber = pageNumber,
                    PageSize = pageSize,
                    RecordsTotal = totalRecords,
                    RecordsFiltered = totalRecords,
                    Data = rows
                },
                message = rows.Count > 0 ? MessageResources.DataFound : MessageResources.DataNotFound
            });
        }

        [HttpGet("parties/paged")]
        public async Task<IActionResult> GetPartiesPaged(
            [FromQuery] string partyAccountName = "",
            [FromQuery] int type = 0,
            [FromQuery] int pageNumber = 1,
            [FromQuery] int pageSize = 20,
            CancellationToken cancellationToken = default)
        {
            pageNumber = Math.Max(1, pageNumber);
            pageSize = Math.Clamp(pageSize, 1, 100);

            var p = new DynamicParameters();
            p.Add("@partyAccountName", partyAccountName ?? string.Empty, DbType.String);
            p.Add("@type", type, DbType.Int32);
            p.Add("@PageNumber", pageNumber, DbType.Int32);
            p.Add("@PageSize", pageSize, DbType.Int32);
            p.Add("@TotalRecords", dbType: DbType.Int32, direction: ParameterDirection.Output);

            using var conn = (Microsoft.Data.SqlClient.SqlConnection)_dapper.CreateConnection();
            await conn.OpenAsync(cancellationToken);
            var cmd = new CommandDefinition("WMS_PartyAccountGlobalGet", p, commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
            var rows = (await conn.QueryAsync<PartyGlobalDto>(cmd)).AsList();
            int totalRecords = p.Get<int?>("@TotalRecords") ?? rows.Count;

            return Ok(new
            {
                code = 200,
                data = new PagedResult<PartyGlobalDto>
                {
                    PageNumber = pageNumber,
                    PageSize = pageSize,
                    RecordsTotal = totalRecords,
                    RecordsFiltered = totalRecords,
                    Data = rows
                }
            });
        }

        [HttpGet("items")]
        public IActionResult GetItems([FromQuery] string itemName = "", [FromQuery] int type = 0)
        {
            var bll = new BLLCommonAttribute();
            var result = bll.GetItem(itemName, type);
            return FromStatusCode(result);
        }

        [HttpGet("locations")]
        public IActionResult GetLocations(
            [FromQuery] string locationName = "",
            [FromQuery] decimal palletMasterId = 0,
            [FromQuery] decimal branchGodownMasterId = 0,
            [FromQuery] decimal godownMasterId = 0,
            [FromQuery] int type = 0)
        {
            var bll = new BLLCommonAttribute();
            var locationMaster = new LocationMaster
            {
                LocationName = locationName,
                Type = type,
                BranchGodownMasterId = branchGodownMasterId,
                GodownMasterId = godownMasterId,
                PalletMasterId = palletMasterId
            };
            var result = bll.GetLocation(locationMaster);
            return FromStatusCode(result);
        }

        [HttpGet("pallets")]
        public async Task<IActionResult> GetPallets(
            [FromQuery] string palletName = "",
            [FromQuery] int type = 0,
            [FromQuery] int dataFlag = 0,
            [FromQuery] int unallocated = 0,
            [FromQuery] decimal itemMasterId = 0,
            [FromQuery] string batchNo = "",
            [FromQuery] decimal companyMasterId = 0,
            [FromQuery] decimal branchGodownMasterId = 0,
            [FromQuery] short topRecord = 20,
            CancellationToken cancellationToken = default)
        {
            var palletList = (await _dapper.QueryAsync<PalletMaster>(
                "WMS_PalletGlobalGet2",
                new
                {
                    palletName = palletName ?? string.Empty,
                    type,
                    dataFlag,
                    itemmasterid = itemMasterId,
                    batchno = batchNo ?? string.Empty,
                    companyMasterId,
                    branchGodownMasterId,
                    topRecord
                },
                cancellationToken: cancellationToken)).ToList();

            if (unallocated == 1)
            {
                palletList.Add(new PalletMaster
                {
                    PalletMasterId = -1,
                    PalletName = "Unalloted",
                    LocationName = "Unalloted",
                    LocationMasterId = -1,
                    PrevLocationName = ""
                });
            }

            return Ok(new
            {
                code = 200,
                data = palletList,
                message = palletList.Count > 0 ? MessageResources.DataFound : MessageResources.DataNotFound
            });
        }

        [HttpGet("parties")]
        public IActionResult GetParties([FromQuery] string partyAccountName = "", [FromQuery] int type = 0)
        {
            var bll = new BLLCommonAttribute();
            var result = bll.GetPartyName(partyAccountName, type);
            return FromStatusCode(result);
        }

        [HttpGet("global-details")]
        public IActionResult GetGlobalDetails(
            [FromQuery] short formId,
            [FromQuery] string palletMasterId = "",
            [FromQuery] string itemName = "",
            [FromQuery] int distinct = 0,
            [FromQuery] string fromDate = "",
            [FromQuery] string batchNo = "",
            [FromQuery] decimal companyMasterId = 0,
            [FromQuery] decimal branchGodownMasterId = 0,
            [FromQuery] decimal userMasterId = 0)
        {
            var bll = new BLLCommonAttribute();
            var result = bll.GetGlobalDetailsData(
                formId,
                palletMasterId,
                itemName,
                distinct,
                companyMasterId.ToString(),
                branchGodownMasterId.ToString(),
                userMasterId,
                fromDate,
                batchNo);
            return FromStatusCode(result);
        }

        [HttpGet("audit-history/{formId:int}/{recordId:decimal}")]
        public async Task<IActionResult> GetAuditHistory(
            int formId,
            decimal recordId,
            CancellationToken cancellationToken = default)
        {
            using var conn = (Microsoft.Data.SqlClient.SqlConnection)_dapper.CreateConnection();
            await conn.OpenAsync(cancellationToken);

            using var multi = await conn.QueryMultipleAsync(new CommandDefinition(
                "WMS_GetAuditHistory",
                new { referenceFormId = formId, referenceId = (long)recordId },
                commandType: CommandType.StoredProcedure,
                cancellationToken: cancellationToken));

            var totalCount = await multi.ReadFirstOrDefaultAsync<int>();
            var items = (await multi.ReadAsync()).AsList();

            return Ok(new { code = 200, data = new { totalCount, items } });
        }

        [HttpGet("data-lock")]
        public async Task<IActionResult> DataLockGet(
            [FromQuery] decimal formId = 0,
            [FromQuery] decimal companyMasterId = 0,
            CancellationToken cancellationToken = default)
        {
            using var conn = (Microsoft.Data.SqlClient.SqlConnection)_dapper.CreateConnection();
            await conn.OpenAsync(cancellationToken);

            var rows = (await conn.QueryAsync<DataLockDto>(new CommandDefinition(
                "WMS_DataLockGet",
                new
                {
                    FormId = formId > 0 ? formId : CurrentFormId,
                    CompanyMasterId = companyMasterId
                },
                commandType: CommandType.StoredProcedure,
                cancellationToken: cancellationToken))).AsList();

            return Ok(new { code = 200, data = rows });
        }
    }

    public class DataLockDto
    {
        public decimal CategoryMasterId { get; set; }
        public string DataLockTillDate { get; set; } = string.Empty;
    }

    public class DropDownPagedItem
    {
        public string Id { get; set; } = string.Empty;
        public string Name { get; set; } = string.Empty;
    }

    public class ItemGlobalDto
    {
        public decimal ItemMasterId { get; set; }
        public string ProductCode { get; set; } = string.Empty;
        public string ItemCode { get; set; } = string.Empty;
        public string ItemName { get; set; } = string.Empty;
        public string Unit { get; set; } = string.Empty;
    }

    public class PartyGlobalDto
    {
        public decimal AccountMasterId { get; set; }
        public string AccountCode { get; set; } = string.Empty;
        public string AccountName { get; set; } = string.Empty;
     }

}
