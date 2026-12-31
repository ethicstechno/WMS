using Microsoft.AspNetCore.Mvc;
using WMS.BLL.Common;
using WMS.Model.Global;

namespace WMS.API.Controllers
{
    [Route("api/after-insert-update")]
    public class AfterInsertUpdateController : BaseApiController
    {
        [HttpPost("validation")]
        public IActionResult UserDefineValidation([FromBody] UserDefineRequest request)
        {
            var result = new BLLAfterInsertUpdate().UserDefineValidation(request);
            return FromStatusCode(result);
        }

        [HttpPost("event")]
        public IActionResult UserDefineEvent([FromBody] UserDefineRequest request)
        {
            var result = new BLLAfterInsertUpdate().UserDefineEvent(request);
            return FromStatusCode(result);
        }
    }
}
