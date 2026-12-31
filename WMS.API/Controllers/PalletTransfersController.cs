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
    [Route("api/pallet-transfers")]
    public class PalletTransfersController : BaseApiController
    {
        private readonly IDapperContext _dapper;

        public PalletTransfersController(IDapperContext dapper)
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
            [FromQuery] string fromLocationMasterId = "",
            [FromQuery] string toLocationMasterId = "",
            [FromQuery] string itemMasterId = "",
            [FromQuery] decimal companyMasterId = 0,
            [FromQuery] decimal branchGodownMasterId = 0)
        {
            var result = new BLLPalletTransfer().GetPalletTransfer(
                fromDate ?? "",
                toDate ?? "",
                string.IsNullOrWhiteSpace(fromPalletMasterId) ? "0" : fromPalletMasterId,
                string.IsNullOrWhiteSpace(toPalletMasterId) ? "0" : toPalletMasterId,
                string.IsNullOrWhiteSpace(fromLocationMasterId) ? "0" : fromLocationMasterId,
                string.IsNullOrWhiteSpace(toLocationMasterId) ? "0" : toLocationMasterId,
                string.IsNullOrWhiteSpace(itemMasterId) ? "0" : itemMasterId,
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
            [FromQuery] decimal fromLocationMasterId = 0,
            [FromQuery] decimal toLocationMasterId = 0,
            [FromQuery] decimal itemMasterId = 0,
            [FromQuery] decimal companyMasterId = 0,
            [FromQuery] decimal branchGodownMasterId = 0,
            [FromQuery] decimal userMasterId = 0,
            CancellationToken cancellationToken = default)
        {
            var paged = await _dapper.QueryPagedAsync<PalletTransferList>(
                "WMS_PalletTransferGet",
                request,
                new
                {
                    Fromdate = string.IsNullOrWhiteSpace(fromDate) ? (DateTime?)null : Helpers.GetDate(fromDate),
                    todate = string.IsNullOrWhiteSpace(toDate) ? (DateTime?)null : Helpers.GetDate(toDate),
                    FromPalletMasterId = fromPalletMasterId,
                    toPalletMasterId,
                    FromlocationMasterId = fromLocationMasterId,
                    tolocationMasterId = toLocationMasterId,
                    itemMasterId,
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
            var result = new BLLPalletTransfer().GetPalletTransferById(id);
            return FromGetByIdWithValidation(result, id);
        }

        [HttpGet("item-details")]
        [FormPermission(FormMode.AllowView, FormMode.AllowAdd, FormMode.AllowEdit)]
        public IActionResult GetItemDetails(
            [FromQuery] string? palletMasterId = "",
            [FromQuery] string? itemName = "",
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
                "",
                batchNo ?? "");
            return FromStatusCode(result);
        }

        [HttpPost]
        [FormPermission(FormMode.AllowAdd, FormMode.AllowEdit)]
        public IActionResult Save([FromBody] PalletTransfer model)
        {
            model.YearId = GetFinancialYearDatewise(model.DocumentDate);
            var result = new BLLPalletTransfer().InsertUpdate(model, CurrentFormId);
            return FromStatusCode(result);
        }

        [HttpDelete("{id:decimal}")]
        [FormPermission(FormMode.AllowDelete)]
        public IActionResult Delete(decimal id, [FromQuery] decimal actionByUserMasterId = 0)
        {
            var result = new BLLPalletTransfer().DeletePalletTransfer(id, (long)actionByUserMasterId, CurrentFormId);
            return FromStatusCode(result);
        }

        [HttpDelete("details/{detailId:decimal}")]
        [FormPermission(FormMode.AllowDelete, FormMode.AllowEdit)]
        public IActionResult DeleteDetail(decimal detailId, [FromQuery] decimal actionByUserMasterId = 0)
        {
            var result = new BLLPalletTransfer().DeletePalletTransferDetails(detailId, (long)actionByUserMasterId);
            return FromStatusCode(result);
        }
    }
}
