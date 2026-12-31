using Microsoft.AspNetCore.Mvc;
using System.Collections;
using System.Net;
using WMS.API.oAuthHelper;
using WMS.BLL.Common;
using WMS.BLL.Transaction;
using WMS.Helper;
using WMS.Model.Common;
using WMS.Model.Tansaction;
using WMS.Repository;

namespace WMS.API.Controllers
{
    [Route("api/material-loadings")]
    public class MaterialLoadingsController : BaseApiController
    {
        private readonly IDapperContext _dapper;

        public MaterialLoadingsController(IDapperContext dapper)
        {
            _dapper = dapper;
        }

        [HttpGet]
        [FormPermission(FormMode.AllowView)]
        public IActionResult GetList(
            [FromQuery] string fromDate = "",
            [FromQuery] string toDate = "",
            [FromQuery] string palletMasterId = "",
            [FromQuery] string locationMasterId = "",
            [FromQuery] string partyAccountMasterId = "",
            [FromQuery] decimal companyMasterId = 0,
            [FromQuery] decimal branchGodownMasterId = 0)
        {
            var result = new BLLMaterialLoading().GetMaterialLoading(
                fromDate ?? "",
                toDate ?? "",
                string.IsNullOrWhiteSpace(palletMasterId) ? "0" : palletMasterId,
                string.IsNullOrWhiteSpace(locationMasterId) ? "0" : locationMasterId,
                string.IsNullOrWhiteSpace(partyAccountMasterId) ? "0" : partyAccountMasterId,
                companyMasterId.ToString(),
                branchGodownMasterId.ToString());
            return FromStatusCode(result);
        }

        [HttpGet("paged")]
        [FormPermission(FormMode.AllowView)]
        public async Task<IActionResult> GetPaged(
            [FromQuery] PagedRequest request,
            [FromQuery] string fromDate = "",
            [FromQuery] string toDate = "",
            [FromQuery] decimal palletMasterId = 0,
            [FromQuery] decimal locationMasterId = 0,
            [FromQuery] decimal partyAccountMasterId = 0,
            [FromQuery] decimal companyMasterId = 0,
            [FromQuery] decimal branchGodownMasterId = 0,
            [FromQuery] decimal userMasterId = 0,
            CancellationToken cancellationToken = default)
        {
            var paged = await _dapper.QueryPagedAsync<MaterialLoadingList>(
                "WMS_MaterialLoadingGet",
                request,
                new
                {
                    Fromdate = string.IsNullOrWhiteSpace(fromDate) ? (DateTime?)null : Helpers.GetDate(fromDate),
                    todate = string.IsNullOrWhiteSpace(toDate) ? (DateTime?)null : Helpers.GetDate(toDate),
                    palletMasterId,
                    locationMasterId,
                    partyAccountMasterId,
                    companyMasterId,
                    branchGodownMasterId
                },
                cancellationToken: cancellationToken);

            return Ok(new { code = (int)HttpStatusCode.OK, data = paged });
        }

        [HttpGet("{id:decimal}")]
        [FormPermission(FormMode.AllowView, FormMode.AllowAdd, FormMode.AllowEdit)]
        public IActionResult GetById(decimal id)
        {
            var result = new BLLMaterialLoading().GetMaterialLoadingById(id);
            return FromGetByIdWithValidation(result, id);
        }

        [HttpGet("items")]
        [FormPermission(FormMode.AllowView, FormMode.AllowAdd, FormMode.AllowEdit)]
        public IActionResult GetItems(
            [FromQuery] string palletMasterId = "",
            [FromQuery] string itemName = "",
            [FromQuery] int distinct = 0,
            [FromQuery] decimal companyMasterId = 0,
            [FromQuery] decimal branchGodownMasterId = 0,
            [FromQuery] decimal userMasterId = 0)
        {
            var result = new BLLCommonAttribute().GetGlobalDetailsData(
                (short)CurrentFormId,
                palletMasterId,
                itemName,
                distinct,
                companyMasterId.ToString(),
                branchGodownMasterId.ToString(),
                userMasterId);
            return FromStatusCode(result);
        }

        [HttpGet("item-details")]
        public IActionResult GetItemDetails(
            [FromQuery] string accountMasterId = "",
            [FromQuery] string docNo = "",
            [FromQuery] string fromDate = "",
            [FromQuery] string toDate = "",
            [FromQuery] string categoryMasterId = "",
            [FromQuery] decimal companyMasterId = 0,
            [FromQuery] decimal branchGodownMasterId = 0)
        {
            var result = new BLLMaterialLoading().GetMaterialLoadingDetailsData(
                accountMasterId,
                docNo,
                fromDate,
                toDate,
                categoryMasterId,
                companyMasterId.ToString(),
                branchGodownMasterId.ToString());
            return FromStatusCode(result);
        }

        [HttpPost("advice-details")]
        public IActionResult GetAdviceDetails(
            [FromBody] GetPeraMaterialLoadingDetailsPalletLink modelPara,
            [FromQuery] decimal salesAdviceDetailsCalculationId = 0,
            [FromQuery] string materialLoadingId = "",
            [FromQuery] decimal salesAdviceId = 0,
            [FromQuery] decimal shortCloseQty = 0)
        {
            var result = new BLLMaterialLoading().GetMaterialLoadingAdviceDetails(modelPara, materialLoadingId);
            var list = result.Data is IEnumerable enumerable
                ? enumerable.Cast<MaterialAdviceLoadingList>().ToList()
                : new List<MaterialAdviceLoadingList>();

            if (salesAdviceId > 0)
            {
                list = list.Where(x => x.SalesAdviceId == salesAdviceId).ToList();
            }
            if (salesAdviceDetailsCalculationId > 0)
            {
                list = list.Where(x => x.SalesAdviceDetailsCalculationId == salesAdviceDetailsCalculationId).ToList();
            }
            if (modelPara.MaterialAdviceLoadingList != null && modelPara.MaterialAdviceLoadingList.Count > 0)
            {
                var templist = modelPara.MaterialAdviceLoadingList;
                if (templist[0].SalesAdviceDetailsCalculationId > 0 && templist[0].SalesAdviceId > 0)
                {
                    list = list.Where(x =>
                        x.SalesAdviceDetailsCalculationId == templist[0].SalesAdviceDetailsCalculationId &&
                        x.SalesAdviceId == templist[0].SalesAdviceId).ToList();
                }

                foreach (var item1 in list)
                {
                    item1.ArrayCount = 1;
                    foreach (var item in templist)
                    {
                        bool sameAdviceLine = item.SalesAdviceDetailsCalculationId == 0
                            || item.SalesAdviceDetailsCalculationId == item1.SalesAdviceDetailsCalculationId;

                        if (sameAdviceLine &&
                            item.DocumentDetailsId == item1.DocumentDetailsId &&
                            item.DocumentType == item1.DocumentType)
                        {
                            item1.LodingQty = item.LodingQty;
                            item1.BreakageQty = item.BreakageQty;
                        }
                        else if (item.DocumentDetailsId == item1.DocumentDetailsId &&
                                 item.DocumentType == item1.DocumentType)
                        {
                            item1.AllotedQty = item.LodingQty + item.BreakageQty;
                        }
                    }
                }
            }
            if (list.Count > 0)
            {
                list = list.Select(c =>
                {
                    c.AdviceQty = Convert.ToDecimal(c.AdviceQty - shortCloseQty);
                    return c;
                }).ToList();
            }

            return Ok(new { code = (int)HttpStatusCode.OK, data = list });
        }

        [HttpPost]
        [FormPermission(FormMode.AllowAdd, FormMode.AllowEdit)]
        public IActionResult Save([FromBody] MaterialLoading model)
        {
            model.YearId = GetFinancialYearDatewise(model.DocumentDate);
            var result = new BLLMaterialLoading().InsertUpdate(model, CurrentFormId);
            return FromStatusCode(result);
        }

        [HttpDelete("{id:decimal}")]
        [FormPermission(FormMode.AllowDelete)]
        public IActionResult Delete(decimal id, [FromQuery] decimal actionByUserMasterId = 0)
        {
            var result = new BLLMaterialLoading().DeleteMaterialLoading(id, (long)actionByUserMasterId, CurrentFormId);
            return FromStatusCode(result);
        }

        [HttpDelete("details/{detailId:decimal}")]
        [FormPermission(FormMode.AllowDelete, FormMode.AllowEdit)]
        public IActionResult DeleteDetail(decimal detailId, [FromQuery] decimal actionByUserMasterId = 0)
        {
            var result = new BLLMaterialLoading().DeleteMaterialLoadingDetails(detailId, (long)actionByUserMasterId);
            return FromStatusCode(result);
        }
    }
}
