using Microsoft.AspNetCore.Mvc;
using Newtonsoft.Json;
using System.Diagnostics;
using System.Security.Claims;
using WMS.BLL.Master;
using WMS.Helper;
using WMS.Model.Master;
using WMS.Web.Models;
using IHostingEnvironment = Microsoft.AspNetCore.Hosting.IHostingEnvironment;

namespace WMS.Web.Controllers
{
	public class HomeController : Controller
    {
        public IActionResult Index()
		{
			var userID = HttpContext.User.FindFirstValue(ClaimTypes.NameIdentifier);
            GenerateDashboard();
            return View("~/Views/Home/Index1.cshtml");
		}
        public IActionResult QRCodeGenerator()
        {
            var userID = HttpContext.User.FindFirstValue(ClaimTypes.NameIdentifier);
            //GenerateDashboard();
            return View("~/Views/Home/Index2.cshtml");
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

        private void GenerateDashboard()
        {
            string pnlMenu = string.Empty;
            var menuData = JsonConvert.DeserializeObject<List<MenuMaster>>(SessionUtility.UserMenu);
            foreach (var item in menuData.Where(d => d.ParentId > 1).OrderBy(o => o.DisplayRank).ToList())
            {
                pnlMenu += $"<div class='col-lg-2 col-3'>";
                pnlMenu += $"<div class='small-box box text-center bg'>";
                pnlMenu += $"<div class='inner'>";
                pnlMenu += $"<h3><a href='{(!string.IsNullOrWhiteSpace(item.Controller) ? SessionUtility.GetActionUrl(item.Action, item.Controller) : "javascript:void(0)")}'><span><i class='{(!string.IsNullOrWhiteSpace(item.Class) ? item.Class : "fa fa-user-secret")}'></i></span></a></h3>";
                pnlMenu += $"</div>";
                pnlMenu += $" <a href='{(!string.IsNullOrWhiteSpace(item.Controller) ? SessionUtility.GetActionUrl(item.Action, item.Controller) : "javascript:void(0)")}' class='small-box-footer'>{item.MenuText}</a>";
                pnlMenu += $"</div>";
                pnlMenu += $"</div>";
            }
            ViewBag.DashBoard = pnlMenu;

        }
    }
}