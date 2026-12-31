using Microsoft.AspNetCore.Mvc;
using System.Net;
using WMS.API.oAuthHelper;
using WMS.BLL.Common;
using WMS.BLL.Master;
using WMS.Helper;
using WMS.Model.Common;
using WMS.Model.Master;
using WMS.Repository;

namespace WMS.API.Controllers
{
    [Route("api/users")]
    public class UsersController : BaseApiController
    {
        private readonly IDapperContext _dapper;

        public UsersController(IDapperContext dapper)
        {
            _dapper = dapper;
        }

        [HttpGet]
        [FormPermission(FormMode.AllowView)]
        public IActionResult GetAll()
        {
            var result = new BLLUserMaster().Get();
            return FromStatusCode(result);
        }

        [HttpGet("paged")]
        [FormPermission(FormMode.AllowView)]
        public async Task<IActionResult> GetPaged(
            [FromQuery] PagedRequest request,
            CancellationToken cancellationToken = default)
        {
            var paged = await _dapper.QueryPagedAsync<UserMaster>(
                "WMS_UserMasterGet",
                request,
                cancellationToken: cancellationToken);

            return Ok(new { code = (int)HttpStatusCode.OK, data = paged });
        }

        [HttpGet("{id:int}")]
        [FormPermission(FormMode.AllowView, FormMode.AllowAdd, FormMode.AllowEdit)]
        public IActionResult GetById(int id)
        {
            var result = new BLLUserMaster().GetUserObj(id);
            return FromGetByIdWithValidation(result, id);
        }

        [HttpPost]
        [FormPermission(FormMode.AllowAdd, FormMode.AllowEdit)]
        public IActionResult Save([FromBody] UserMaster model)
        {
            var result = new BLLUserMaster().InsertUpdate(model, CurrentFormId);
            return FromStatusCode(result);
        }

        [HttpDelete("{id:decimal}")]
        [FormPermission(FormMode.AllowDelete)]
        public IActionResult Delete(decimal id, [FromQuery] decimal actionByUserMasterId = 0)
        {
            var result = new BLLUserMaster().Delete(id, (long)actionByUserMasterId, CurrentFormId);
            return FromStatusCode(result);
        }

        [HttpPost("change-password")]
        public IActionResult ChangePassword([FromBody] ChangePasswordRequest request)
        {
            var targetUserId = request.UserMasterId > 0 ? request.UserMasterId : request.ActionByUserMasterId;
            var actorId = request.ActionByUserMasterId > 0 ? request.ActionByUserMasterId : targetUserId;
            var result = new BLLUserMaster().ChangePassword(targetUserId, request.NewPassword, request.OldPassword, (long)actorId);
            return Ok(result);
        }

        [HttpPost("change-profile")]
        public IActionResult ChangeProfile([FromBody] ChangeProfileRequest request)
        {
            var targetUserId = request.UserMasterId > 0 ? request.UserMasterId : request.ActionByUserMasterId;
            var actorId = request.ActionByUserMasterId > 0 ? request.ActionByUserMasterId : targetUserId;
            var result = new BLLUserMaster().ChangeProfile(targetUserId, request.AttachmentData, request.AttachmentFileName, (long)actorId);
            return Ok(result);
        }

        [HttpGet("lookups")]
        [FormPermission(FormMode.AllowView, FormMode.AllowAdd, FormMode.AllowEdit)]
        public IActionResult GetLookups([FromQuery] decimal branchGodownMasterId = 0, [FromQuery] decimal userMasterId = 0)
        {
            short formId = (short)CurrentFormId;
            return Ok(new
            {
                code = (int)HttpStatusCode.OK,
                data = new
                {
                    divisionMasters = BLLCommonAttribute.GetDropDown(DropDownType.DivisionMaster.ToString(), "", true, formId, userMasterId)
                }
            });
        }
    }

    public class ChangePasswordRequest
    {
        public decimal UserMasterId { get; set; }
        public decimal ActionByUserMasterId { get; set; }
        public string OldPassword { get; set; } = string.Empty;
        public string NewPassword { get; set; } = string.Empty;
    }

    public class ChangeProfileRequest
    {
        public decimal UserMasterId { get; set; }
        public decimal ActionByUserMasterId { get; set; }
        public string AttachmentData { get; set; } = string.Empty;
        public string AttachmentFileName { get; set; } = string.Empty;
    }
}
