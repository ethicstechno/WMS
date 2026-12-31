using Microsoft.AspNetCore.Mvc;
using System.Net;
using WMS.API.oAuthHelper;
using WMS.BLL.Common;
using WMS.BLL.Transaction;
using WMS.Helper;
using WMS.Model.Common;
using WMS.Model.Master;
using WMS.Model.Tansaction;
using WMS.Repository;

namespace WMS.API.Controllers
{
    [Route("api/prod-rec-job-workers")]
    public class ProdRecAtJobWorkersController : BaseApiController
    {
        private readonly IDapperContext _dapper;

        public ProdRecAtJobWorkersController(IDapperContext dapper)
        {
            _dapper = dapper;
        }

        [HttpGet]
        [FormPermission(FormMode.AllowView)]
        public IActionResult GetList(
            [FromQuery] string fromDate = "",
            [FromQuery] string toDate = "",
            [FromQuery] decimal categoryMasterId = 0,
            [FromQuery] decimal itemMasterId = 0,
            [FromQuery] decimal divisionMasterId = 0,
            [FromQuery] decimal partyAccountMasterId = 0,
            [FromQuery] decimal companyMasterId = 0,
            [FromQuery] decimal branchGodownMasterId = 0)
        {
            var model = new ProdRecAtJobWorker
            {
                FromDate = fromDate,
                ToDate = toDate,
                CategoryMasterId = categoryMasterId,
                ItemMasterIdMain = itemMasterId,
                DivisionMasterId = divisionMasterId,
                PartyAccountMasterId = partyAccountMasterId,
                CompanyMasterId = companyMasterId,
                BranchGodownMasterId = branchGodownMasterId
            };
            var result = new BLLProdRecAtJobWorker().GetProdRecAtJobWorker(model);
            return FromStatusCode(result);
        }

        [HttpGet("paged")]
        [FormPermission(FormMode.AllowView)]
        public async Task<IActionResult> GetPaged(
            [FromQuery] PagedRequest request,
            [FromQuery] string fromDate = "",
            [FromQuery] string toDate = "",
            [FromQuery] decimal categoryMasterId = 0,
            [FromQuery] decimal divisionMasterId = 0,
            [FromQuery] decimal partyAccountMasterId = 0,
            [FromQuery] decimal companyMasterId = 0,
            [FromQuery] decimal branchGodownMasterId = 0,
            [FromQuery] decimal userMasterId = 0,
            CancellationToken cancellationToken = default)
        {
            var paged = await _dapper.QueryPagedAsync<ProdRecAtJobWorkerList>(
                "WMS_ProdRecAtJobWorkerGet",
                request,
                new
                {
                    Fromdate = string.IsNullOrWhiteSpace(fromDate) ? (DateTime?)null : Helpers.GetDate(fromDate),
                    todate = string.IsNullOrWhiteSpace(toDate) ? (DateTime?)null : Helpers.GetDate(toDate),
                    categorymasterId = categoryMasterId,
                    companyMasterId,
                    branchGodownMasterId,
                    divisionMasterId,
                    partyAccountMasterId
                },
                cancellationToken: cancellationToken);

            return Ok(new { code = (int)HttpStatusCode.OK, data = paged });
        }

        [HttpGet("{id:decimal}")]
        [FormPermission(FormMode.AllowView, FormMode.AllowAdd, FormMode.AllowEdit)]
        public IActionResult GetById(decimal id)
        {
            var result = new BLLProdRecAtJobWorker().GetProdRecAtJobWorkerById(id);
            return FromGetByIdWithValidation(result, id);
        }

        [HttpGet("item-details")]
        public IActionResult GetItemDetails(
            [FromQuery] string itemName = "",
            [FromQuery] int type = 0,
            [FromQuery] string batchNo = "")
        {
            var bll = new BLLCommonAttribute();
            var model = bll.GetItem(itemName, type);
            var list2 = model.Data as List<ItemMaster> ?? new List<ItemMaster>();
            var list = list2.Select(item => new ProdRecAtJobWorkerDetails
            {
                ItemMasterId = item.ItemMasterId,
                Unit = item.Unit,
                ItemName = item.ItemName,
                BatchNo = batchNo
            }).ToList();

            return Ok(new { code = (int)HttpStatusCode.OK, data = list });
        }

        [HttpPost]
        [FormPermission(FormMode.AllowAdd, FormMode.AllowEdit)]
        public IActionResult Save([FromBody] ProdRecAtJobWorker model)
        {
            model.YearId = GetFinancialYearDatewise(model.DocumentDate);
            var result = new BLLProdRecAtJobWorker().InsertUpdate(model, CurrentFormId);
            return FromStatusCode(result);
        }

        [HttpDelete("{id:decimal}")]
        [FormPermission(FormMode.AllowDelete)]
        public IActionResult Delete(decimal id, [FromQuery] decimal actionByUserMasterId = 0)
        {
            var result = new BLLProdRecAtJobWorker().DeleteProdRecAtJobWorker(id, (long)actionByUserMasterId, CurrentFormId);
            return FromStatusCode(result);
        }

        [HttpDelete("details/{detailId:decimal}")]
        [FormPermission(FormMode.AllowDelete, FormMode.AllowEdit)]
        public IActionResult DeleteDetail(decimal detailId, [FromQuery] decimal actionByUserMasterId = 0)
        {
            var result = new BLLProdRecAtJobWorker().DeleteProdRecAtJobWorkerDetails(detailId, (long)actionByUserMasterId);
            return FromStatusCode(result);
        }

        [HttpGet("lookups")]
        [FormPermission(FormMode.AllowView, FormMode.AllowAdd, FormMode.AllowEdit)]
        public IActionResult GetLookups([FromQuery] decimal userMasterId = 0)
        {
            short formId = (short)CurrentFormId;
            return Ok(new
            {
                code = (int)HttpStatusCode.OK,
                data = new
                {
                    batchStatuses = BLLCommonAttribute.GetDropDown(DropDownType.BatchStatus.ToString(), "", true, formId, userMasterId)
                }
            });
        }
    }
}
