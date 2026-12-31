using Microsoft.AspNetCore.Mvc;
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
    [Route("api/item-convert-prajw")]
    public class ItemConvertPrajwController : BaseApiController
    {
        private readonly IDapperContext _dapper;

        public ItemConvertPrajwController(IDapperContext dapper)
        {
            _dapper = dapper;
        }

        [HttpGet]
        [FormPermission(FormMode.AllowView)]
        public IActionResult GetList(
            [FromQuery] string fromDate = "",
            [FromQuery] string toDate = "",
            [FromQuery] string fromPalletMasterId = "",
            [FromQuery] string toPalletMasterId = "",
            [FromQuery] string fromItemMasterId = "",
            [FromQuery] string toItemMasterId = "",
            [FromQuery] decimal companyMasterId = 0,
            [FromQuery] decimal branchGodownMasterId = 0)
        {
            var result = new BLLItemConvertProdRecAtJobWorker().GetItemConvertProdRecAtJobWorker(
                fromDate ?? "",
                toDate ?? "",
                string.IsNullOrWhiteSpace(fromPalletMasterId) ? "0" : fromPalletMasterId,
                string.IsNullOrWhiteSpace(toPalletMasterId) ? "0" : toPalletMasterId,
                string.IsNullOrWhiteSpace(fromItemMasterId) ? "0" : fromItemMasterId,
                string.IsNullOrWhiteSpace(toItemMasterId) ? "0" : toItemMasterId,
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
            [FromQuery] decimal fromPalletMasterId = 0,
            [FromQuery] decimal toPalletMasterId = 0,
            [FromQuery] decimal fromItemMasterId = 0,
            [FromQuery] decimal toItemMasterId = 0,
            [FromQuery] decimal companyMasterId = 0,
            [FromQuery] decimal branchGodownMasterId = 0,
            [FromQuery] decimal userMasterId = 0,
            CancellationToken cancellationToken = default)
        {
            var paged = await _dapper.QueryPagedAsync<ItemConvertProdRecAtJobWorkerList>(
                "WMS_ItemConvertProdRecAtJobWorkerGet",
                request,
                new
                {
                    Fromdate = string.IsNullOrWhiteSpace(fromDate) ? (DateTime?)null : Helpers.GetDate(fromDate),
                    todate = string.IsNullOrWhiteSpace(toDate) ? (DateTime?)null : Helpers.GetDate(toDate),
                    FromPalletMasterId = fromPalletMasterId,
                    toPalletMasterId,
                    FromItemMasterId = fromItemMasterId,
                    toItemMasterId,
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
            var result = new BLLItemConvertProdRecAtJobWorker().GetItemConvertProdRecAtJobWorkerById(id);
            return FromGetByIdWithValidation(result, id);
        }

        [HttpGet("item-details")]
        [FormPermission(FormMode.AllowView, FormMode.AllowAdd, FormMode.AllowEdit)]
        public IActionResult GetItemDetails(
            [FromQuery] string? palletMasterId = "",
            [FromQuery] string? itemName = "",
            [FromQuery] string? fromDate = "",
            [FromQuery] string? batchNo = "",
            [FromQuery] decimal companyMasterId = 0,
            [FromQuery] decimal branchGodownMasterId = 0,
            [FromQuery] decimal userMasterId = 0)
        {
            var result = new BLLCommonAttribute().GetGlobalDetailsData(
                (short)CurrentFormId,
                palletMasterId ?? "",
                itemName ?? "",
                0,
                companyMasterId.ToString(),
                branchGodownMasterId.ToString(),
                userMasterId,
                fromDate ?? "",
                batchNo ?? "");
            return FromStatusCode(result);
        }

        [HttpPost]
        [FormPermission(FormMode.AllowAdd, FormMode.AllowEdit)]
        public IActionResult Save([FromBody] ItemConvertProdRecAtJobWorker model)
        {
            model.YearId = GetFinancialYearDatewise(model.DocumentDate);
            var result = new BLLItemConvertProdRecAtJobWorker().InsertUpdate(model, CurrentFormId);
            return FromStatusCode(result);
        }

        [HttpDelete("{id:decimal}")]
        [FormPermission(FormMode.AllowDelete)]
        public IActionResult Delete(decimal id, [FromQuery] decimal actionByUserMasterId = 0)
        {
            var result = new BLLItemConvertProdRecAtJobWorker().DeleteItemConvertProdRecAtJobWorker(id, (long)actionByUserMasterId, CurrentFormId);
            return FromStatusCode(result);
        }

        [HttpDelete("details/{detailId:decimal}")]
        [FormPermission(FormMode.AllowDelete, FormMode.AllowEdit)]
        public IActionResult DeleteDetail(decimal detailId, [FromQuery] decimal actionByUserMasterId = 0)
        {
            var result = new BLLItemConvertProdRecAtJobWorker().DeleteItemConvertProdRecAtJobWorkerDetails(detailId, (long)actionByUserMasterId);
            return FromStatusCode(result);
        }
    }
}
