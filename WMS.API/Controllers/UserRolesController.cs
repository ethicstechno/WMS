using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Caching.Memory;
using System.Net;
using WMS.API.oAuthHelper;
using WMS.BLL.Master;
using WMS.Helper;
using WMS.Model.Common;
using WMS.Model.Master;
using WMS.Repository;

namespace WMS.API.Controllers
{
    [Route("api/user-roles")]
    public class UserRolesController : BaseApiController
    {
        private readonly IMemoryCache _cache;
        private readonly IDapperContext _dapper;

        public UserRolesController(IMemoryCache cache, IDapperContext dapper)
        {
            _cache = cache;
            _dapper = dapper;
        }

        [HttpGet]
        [FormPermission(FormMode.AllowView)]
        public IActionResult GetAll()
        {
            var result = new BLLUserRole().Get();
            return FromStatusCode(result);
        }

        [HttpGet("paged")]
        [FormPermission(FormMode.AllowView)]
        public async Task<IActionResult> GetPaged(
            [FromQuery] PagedRequest request,
            CancellationToken cancellationToken = default)
        {
            var paged = await _dapper.QueryPagedAsync<UserRole>(
                "WMS_UserRoleGet",
                request,
                cancellationToken: cancellationToken);

            return Ok(new { code = (int)HttpStatusCode.OK, data = paged });
        }

        [HttpGet("{id:decimal}")]
        [FormPermission(FormMode.AllowView, FormMode.AllowAdd, FormMode.AllowEdit)]
        public IActionResult GetById(decimal id)
        {
            var roleResult = new BLLUserRole().GetUserRoleById(id);
            var menuResult = new BLLMenuMaster().GetMenuByUserId(id);

            var combined = new WMS.Model.StatusCode
            {
                Code = (int)HttpStatusCode.OK,
                Data = new
                {
                    role = roleResult.Data,
                    menus = menuResult.Data
                }
            };
            return FromGetByIdWithValidation(combined, id);
        }

        [HttpPost]
        [FormPermission(FormMode.AllowAdd, FormMode.AllowEdit)]
        public IActionResult Save([FromBody] UserRole model)
        {
            if (string.IsNullOrWhiteSpace(model.UserRoleName))
            {
                return BadRequest(new { code = 400, message = "User role name is required." });
            }

            var result = new BLLUserRole().InsertUpdate(model, CurrentFormId);
            return FromStatusCode(result);
        }

        [HttpDelete("{id:decimal}")]
        [FormPermission(FormMode.AllowDelete)]
        public IActionResult Delete(decimal id, [FromQuery] decimal actionByUserMasterId = 0)
        {
            var result = new BLLUserRole().Delete(id, (long)actionByUserMasterId, CurrentFormId);
            return FromStatusCode(result);
        }
    }
}
