using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Mvc;
using Newtonsoft.Json;
using System.Net;
using System.Security.Claims;
using System.Text;
using WMS.BLL.Common;
using WMS.BLL.Master;
using WMS.Helper;
using WMS.Model.Master;
using WMS.Web.Models;
using IHostingEnvironment = Microsoft.AspNetCore.Hosting.IHostingEnvironment;
using Microsoft.AspNetCore.Http;
using WMS.Model;

namespace WMS.Web.Controllers
{
    public class LoginController : Controller
    {
        BLLlogin bLLlogin;
        BLLMenuMaster bllMenuMaster;
        SessionUtility sessionUtility;

        private readonly IHttpContextAccessor _httpContextAccessor;
        private ISession _session => _httpContextAccessor.HttpContext.Session;
        public LoginController(IHostingEnvironment hostingEnvironment, IHttpContextAccessor httpContextAccessor) 
        {
            bLLlogin = new BLLlogin();
            bllMenuMaster = new BLLMenuMaster();
            Helpers.hostingEnvironment = hostingEnvironment;
            _httpContextAccessor = httpContextAccessor;
            sessionUtility = new SessionUtility(httpContextAccessor);
        }

        public IActionResult Index()
        {
            return View();
        }

        [HttpPost]
        public IActionResult SingIn(LoginUser login)
        {
            try
            {
                if (ModelState.IsValid)
                {
                    //var encryptPass = BLLCommonAttribute.ProcessPassword(login.Password, CryptographicMode.Encrypt);
                    //login.Password = encryptPass;
                    var userDetails = bLLlogin.CheckUser(login.Username, login.Password);

                    if (userDetails.Code == (int)HttpStatusCode.OK)
                    {
                        var userMaster = userDetails.Data as UserMaster;

                        if (userMaster != null)
                        {
                            HttpContext.Session.SetString("UserId", userMaster.UserName);
                            if (userMaster.ProfilePic == "" || userMaster.ProfilePic == null)
                            {
                                userMaster.ProfilePic = "~/img/Images/avatar5.png";
                            }
                            HttpContext.Session.SetString("ProfilePic", userMaster.ProfilePic);
                            HttpContext.Session.SetInt32("CompanyMasterId", Convert.ToInt32(userMaster?.CompanyMasterId));
                            HttpContext.Session.SetString("CompanyName", userMaster.CompanyName);
                            HttpContext.Session.SetInt32("BranchGodownMasterId", Convert.ToInt32(userMaster?.BranchGodownMasterId));
                            HttpContext.Session.SetString("BranchGodownName", userMaster.BranchGodownName);
                            HttpContext.Session.SetInt32("GodownMasterId", Convert.ToInt32(userMaster?.GodownMasterId));
                            HttpContext.Session.SetString("GodownName", userMaster.GodownName);
                            SessionUtility.CompanyMasterId = userMaster.CompanyMasterId.ToString();
                            SessionUtility.CompanyName = userMaster.CompanyName.ToString();
                            SessionUtility.BranchGodownMasterId = userMaster.BranchGodownMasterId.ToString();
                            SessionUtility.BranchGodownName = userMaster.BranchGodownName.ToString();
                            SessionUtility.GodownMasterId = userMaster.GodownMasterId.ToString();
                            SessionUtility.GodownName = userMaster.GodownName.ToString();

                            var EntryUsername = _session.GetString("UserId");
                            /*var UserMasterId = bLLlogin.GetUserID(EntryUsername);

                            var userMasters = UserMasterId.Data as UserMasters;*/
                            HttpContext.Session.SetInt32("UserMasterId", Convert.ToInt32(userMaster?.UserMasterId));
                            SessionUtility.UserMasterId = userMaster.UserMasterId.ToString();
                            var menu = bllMenuMaster.GetMenuByUserId(userMaster.UserRoleId);
                            
                            if (menu.Code == (int)HttpStatusCode.OK && (menu.Data as List<MenuMaster>).Count > 0)
                            {
                                SessionUtility.UserMenu = JsonConvert.SerializeObject(menu.Data as List<MenuMaster>).ToString();
                                string menuContent = CreateMenuFile.AddTopMenuItems(SessionUtility.UserMenu);
                                SessionUtility.HtmlContent = menuContent;
                                CreateMenuFile.WriteFileMenu(menuContent, SessionUtility.UserMasterId.ToDecimal());
                            }
                            //SessionUtility.UserMenu =
                            return RedirectToAction("Index", "Home");
                        }
                    }
                    else if (userDetails.Code == (int)HttpStatusCode.NotFound)
                    {
                        ViewBag.MessageType = ErrorType.W.ToString();
                        ViewBag.Message = "User not found, please enter valid username or password";
                        return View("Index");
                    }
                }
            }
            catch (Exception)
            {
                ViewBag.Message = "Sorry error occured ";
            }
            return View("Index");
            //return RedirectToAction("Index", "Login");
        }

        //private void SignInAsync(UserMaster user)
        //{
        //    var claims = new List<Claim>
        //    {
        //        new Claim(ClaimTypes.NameIdentifier, user.UserMasterId.ToString()),
        //        new Claim(ClaimTypes.Name, user.UserName)
        //    };

        //    var identity = new ClaimsIdentity(claims, CookieAuthenticationDefaults.AuthenticationScheme);
        //    HttpContext.SignInAsync(CookieAuthenticationDefaults.AuthenticationScheme, new ClaimsPrincipal(identity));
        //}

        public IActionResult SignOut()
        {
            HttpContext.Session.Clear();
            return RedirectToAction("Index");
        }

        #region OLD CODE
        //private void WriteFileMenu(string menuContent)
        //{
        //    try
        //    {
        //        var filePath = "~/Menu/";//_MenuBar" + SessionUtility.UserMasterId + ".cshtml";
        //        var filemenu = Path.Combine(Helpers.hostingEnvironment.WebRootPath, filePath);
        //        if (!Directory.Exists(filemenu.Replace("~/", "/")))
        //        {
        //            Directory.CreateDirectory(filemenu.Replace("~/", "/"));
        //        }
        //        filePath = String.Format(filePath + "_MenuBar"+SessionUtility.UserMasterId+".cshtml");
        //        string path = Path.Combine(Helpers.hostingEnvironment.WebRootPath, filePath).Replace("~/", "/"); ;
        //        if (System.IO.File.Exists(path.Replace("~/", "/")))
        //        {
        //            System.IO.File.Delete(path.Replace("~/", "/"));
        //        }
        //        var bytes = Encoding.UTF8.GetBytes(menuContent);
        //        using (var fs = new FileStream(path.Replace("~/", "/"), FileMode.OpenOrCreate))
        //        {
        //            fs.Write(bytes, 0, bytes.Length);
        //            fs.Flush();
        //        }
        //    }
        //    catch (Exception ex)
        //    {
        //        ExceptionLog.WriteErrorLog(ex);

        //    }


        //}

        //protected string AddTopMenuItems()
        //{
        //    string pnlMenu = "";

        //    pnlMenu += "<ul class='sidebar-menu tree' data-widget='tree'>";
        //    var menuData = JsonConvert.DeserializeObject<List<MenuMaster>>(SessionUtility.UserMenu);
        //    foreach (var item in menuData.Where(d => d.ParentId == 1).OrderBy(o => o.DisplayRank).ToList())
        //    {
        //        if (menuData.Any(d => d.ParentId == item.FormId))
        //        {
        //            pnlMenu += "<li class='treeview'>";
        //            pnlMenu += $"<a href='{(!string.IsNullOrWhiteSpace(item.Controller) ? SessionUtility.GetActionUrl(item.Action, item.Controller) : "javascript:void(0)") }'>"
        //                       + $"<i class='" + (!string.IsNullOrWhiteSpace(item.Class) ? item.Class : "fa fa-link")
        //                       + $"'></i> <span>{ item.MenuText }</span><span class='pull-right-container'>"
        //                       + "<i class='fa fa-angle-left  pull-right'></i> </span> </a>";
        //            pnlMenu += AddChildMenuItems(menuData, item.FormId);
        //            pnlMenu += "</li>";
        //        }
        //        else
        //        {
        //            pnlMenu += $"<li><a href='{(!string.IsNullOrWhiteSpace(item.Controller) ? SessionUtility.GetActionUrl(item.Action, item.Controller) : "") }'>"
        //                       + "<i class='" + (!string.IsNullOrWhiteSpace(item.Class) ? item.Class : "fa fa-arrow-circle-o-right") + $"'></i><span>{ item.MenuText}</span></a></li>";

        //        }
        //    }
        //    pnlMenu += "</ul>";
        //    return pnlMenu;
        //}

        //protected string AddChildMenuItems(List<MenuMaster> menuData, decimal parentMenuItem)
        //{
        //    string pnlMenu = "";
        //    List<MenuMaster> menuList = menuData.Where(d => d.ParentId == parentMenuItem).OrderBy(o => o.DisplayRank).ToList();
        //    if (menuList.Count <= 0) return pnlMenu;
        //    pnlMenu += "<ul class='treeview-menu'>";
        //    foreach (MenuMaster u in menuList)
        //    {
        //        if (menuData.Any(d => d.ParentId == u.FormId))
        //        {
        //            pnlMenu += "<li class='treeview'>";
        //            pnlMenu += $"<a href='{(!string.IsNullOrWhiteSpace(u.Controller) ? SessionUtility.GetActionUrl(u.Action, u.Controller) : "javascript:void(0)") }'>"
        //                       + $"<i class='" + (!string.IsNullOrWhiteSpace(u.Class) ? u.Class : "fa fa-arrow-circle-o-right")
        //                       + $"'></i> <span>{ u.MenuText }</span><span class='pull-right-container'> <i class='fa fa-angle-left pull-right'></i> </span> </a>";
        //            pnlMenu += AddChildMenuItems(menuData, u.FormId);
        //            pnlMenu += "</li>";
        //        }
        //        else
        //            pnlMenu += $"<li><a href='{(!string.IsNullOrWhiteSpace(u.Controller) ? SessionUtility.GetActionUrl(u.Action, u.Controller) : "") }'>"
        //                        + $"<i class='" + (!string.IsNullOrWhiteSpace(u.Class) ? u.Class : "fa fa-circle-o")
        //                       + $"'></i><span>{u.MenuText}</span></a></li>";
        //    }
        //    pnlMenu += "</ul>";
        //    return pnlMenu;
        //}
        #endregion
    }
}
