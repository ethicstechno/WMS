using Microsoft.AspNetCore.Mvc;
using System.Diagnostics;
using System.Security.Claims;
using WMS.BLL.Master;
using WMS.Helper;
using WMS.Web.Models;
using IHostingEnvironment = Microsoft.AspNetCore.Hosting.IHostingEnvironment;

namespace WMS.Web.Controllers
{
	public class HomeController : Controller
    {
        public IActionResult Index()
		{
			var userID = HttpContext.User.FindFirstValue(ClaimTypes.NameIdentifier);
            return View("~/Views/Home/Index1.cshtml");
		}
        public IActionResult Index1()
        {
            var userID = HttpContext.User.FindFirstValue(ClaimTypes.NameIdentifier);
            return View();
        }
        public IActionResult UnAuthorizeAccess()
        {
            return View("~/Views/Shared/UnAuthorized.cshtml");
        }
    }
}