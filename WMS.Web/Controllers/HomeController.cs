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
            var sb = new System.Text.StringBuilder();
            var menuData = JsonConvert.DeserializeObject<List<MenuMaster>>(SessionUtility.UserMenu) ?? new List<MenuMaster>();
            foreach (var item in menuData.Where(d => d.ParentId > 1).OrderBy(o => o.DisplayRank).ToList())
            {
                string url = !string.IsNullOrWhiteSpace(item.Controller)
                    ? SessionUtility.GetActionUrl(item.Action, item.Controller)
                    : "javascript:void(0)";
                var (iconClass, themeClass, categoryLabel) = ResolveCardVisual(item.Controller, item.MenuText, item.Class);

                sb.Append($"<div class='col-lg-3 col-md-4 col-sm-6 col-xs-12 wms-card-col' data-title='{System.Net.WebUtility.HtmlEncode(item.MenuText?.ToLowerInvariant() ?? "")}'>");
                sb.Append($"<a href='{url}' class='wms-dash-card wms-theme-{themeClass}'>");
                sb.Append("<div class='wms-dash-card-top'>");
                sb.Append($"<span class='wms-dash-icon'><i class='{iconClass}'></i></span>");
                sb.Append($"<span class='wms-dash-badge'>{categoryLabel}</span>");
                sb.Append("</div>");
                sb.Append($"<div class='wms-dash-title'>{System.Net.WebUtility.HtmlEncode(item.MenuText)}</div>");
                sb.Append("<div class='wms-dash-footer'><span>Open module</span><i class='fa fa-arrow-right'></i></div>");
                sb.Append("</a>");
                sb.Append("</div>");
            }
            ViewBag.DashBoard = sb.ToString();
        }

        private static (string icon, string theme, string category) ResolveCardVisual(string? controller, string? title, string? existingClass)
        {
            string ctrl = (controller ?? string.Empty).Trim().ToLowerInvariant();
            string text = (title ?? string.Empty).Trim().ToLowerInvariant();

            if (ctrl.Contains("userrole") || text.Contains("role"))
                return ("fa fa-shield", "indigo", "Security");
            if (ctrl.Contains("user") || text.Contains("user"))
                return ("fa fa-users", "indigo", "Master");
            if (ctrl.Contains("pallettransfer") || text.Contains("pallet transfer"))
                return ("fa fa-exchange", "amber", "Transaction");
            if (ctrl.Contains("pallet") || text.Contains("pallet"))
                return ("fa fa-cubes", "indigo", "Master");
            if (ctrl.Contains("locationtransfer") || text.Contains("location transfer"))
                return ("fa fa-arrows-alt", "amber", "Transaction");
            if (ctrl.Contains("location") || text.Contains("location"))
                return ("fa fa-map-marker", "indigo", "Master");
            if (ctrl.Contains("stockreceipt") || text.Contains("stock receipt"))
                return ("fa fa-arrow-circle-down", "emerald", "Inbound");
            if (ctrl.Contains("itemconvertprod") || text.Contains("prajw"))
                return ("fa fa-cogs", "violet", "Job Work");
            if (ctrl.Contains("itemconvert") || text.Contains("convert"))
                return ("fa fa-random", "violet", "Processing");
            if (ctrl.Contains("materialloading") || text.Contains("loading"))
                return ("fa fa-truck", "sky", "Dispatch");
            if (ctrl.Contains("prodrec") || text.Contains("job worker"))
                return ("fa fa-industry", "amber", "Job Work");
            if (ctrl.Contains("qrcode") || text.Contains("qr"))
                return ("fa fa-qrcode", "rose", "Utility");
            if (ctrl.Contains("report") || text.Contains("register") || text.Contains("report"))
                return ("fa fa-bar-chart", "emerald", "Report");

            string fallbackIcon = !string.IsNullOrWhiteSpace(existingClass) && !existingClass.Contains("user-secret")
                ? existingClass
                : "fa fa-th-large";
            return (fallbackIcon, "indigo", "Module");
        }
    }
}