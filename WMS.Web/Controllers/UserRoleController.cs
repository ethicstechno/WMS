using Microsoft.AspNetCore.Mvc;
using System.ComponentModel.DataAnnotations;
using System.Net;
using WMS.BLL.Master;
using WMS.Helper;
using WMS.Model;
using WMS.Web.Models;
using WMS.Model.Master;
using IHostingEnvironment = Microsoft.AspNetCore.Hosting.IHostingEnvironment;
namespace WMS.Web.Controllers
{
    public class UserRoleController : BaseController
    {
        #region ctor
        BLLUserRole bllUserRole;
        BLLMenuMaster bllMenuMaster;
        private readonly IHttpContextAccessor _httpContextAccessor;
        private ISession _session => _httpContextAccessor.HttpContext.Session;
        public UserRoleController(IHostingEnvironment hostingEnvironment, IHttpContextAccessor httpContextAccessor)
        {
            bllUserRole = new BLLUserRole();
            bllMenuMaster = new BLLMenuMaster();
            Helpers.hostingEnvironment = hostingEnvironment;
            _httpContextAccessor = httpContextAccessor;
            this.FormId = (int)FormModeId.UserRole;
            //this.UserRigths = this.GetUserRigths(this.FormId);
        }
        #endregion
        #region UserRole
        public IActionResult Index()
        {
            return View();
        }
        [HttpGet]
        public IActionResult Details()
        {
            #region Data Table Client Side Processing
            var model = bllUserRole.Get();
            return Json(model.Data);
            #endregion
        }
        [HttpGet]
        public IActionResult Edit(decimal id = 0)
        {
            UserRole model = new UserRole();
            var result = bllUserRole.GetUserRoleById(id);
            if (result.Code == (int)HttpStatusCode.OK)
            {
                model = result.Data as UserRole;
            }
            Init(model.UserRoleId);
            return View(model);
        }
        [HttpPost]
        public IActionResult Edit(UserRole model)
        {
            try
            {
                if (!string.IsNullOrEmpty(model.UserRoleName))
                {                   
                    model.EntryUserMasterId = this.UserMasterID;
                    var result = bllUserRole.InsertUpdate(model, SessionUtility.FormID.ToDecimal());
                    if (result.Code == (int)HttpStatusCode.OK)
                    {
                        ViewBag.MessageType = ErrorType.S.ToString();
                        ViewBag.Message = result.Message;
                        return RedirectToAction("Index");
                    }
                    else
                    {
                        ViewBag.MessageType = ErrorType.E.ToString();
                        ViewBag.Message = result.Message;
                    }
                }
                else
                {
                    ViewBag.MessageType = ErrorType.E.ToString();
                    ViewBag.Message = ModelState["UserRoleName"].Errors.Select(x => x.ErrorMessage).First().ToString();
                }
            }
            catch (Exception ex)
            {
                ViewBag.Message = "Sorry error occured ";
            }
            Init(model.UserRoleId);
            return View(model);
        }
        [HttpGet]
        public IActionResult Delete(decimal Id = 0)
        {
            StatusCode statusCode = new StatusCode();
            statusCode = bllUserRole.Delete(Id, (long)UserMasterID, SessionUtility.FormID.ToDecimal());
            return Json(statusCode);
        }
        #endregion
        #region Public
        public void Init(decimal userRoleID)
        {
            ViewBag.MenuMaster = bllMenuMaster.Get(userRoleID);
        }
        #endregion

    }
}
