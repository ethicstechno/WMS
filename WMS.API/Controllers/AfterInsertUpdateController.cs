using Microsoft.AspNetCore.Mvc;
using WMS.API.Services;
using WMS.BLL.Common;
using WMS.Model.Global;

namespace WMS.API.Controllers
{
    [Route("api/after-insert-update")]
    public class AfterInsertUpdateController : BaseApiController
    {
        public AfterInsertUpdateController(ICurrentUserService currentUser) : base(currentUser) { }

        [HttpPost("validation")]
        public IActionResult UserDefineValidation([FromBody] UserDefineRequest request)
        {
            request.UserMasterId = UserMasterId;
            var result = new BLLAfterInsertUpdate().UserDefineValidation(request);
            return FromStatusCode(result);
        }

        [HttpPost("event")]
        public IActionResult UserDefineEvent([FromBody] UserDefineRequest request)
        {
            request.UserMasterId = UserMasterId;
            var result = new BLLAfterInsertUpdate().UserDefineEvent(request);
            return FromStatusCode(result);
        }
    }
}
