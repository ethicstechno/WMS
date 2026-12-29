using Microsoft.AspNetCore.Mvc;
using System.Net;
using System.Reflection;
using WMS.BLL.Common;
using WMS.BLL.Master;
using WMS.Helper;
using WMS.Model;
using WMS.Web.Models;
using WMS.Model.Common;
using WMS.Model.Master;
using IHostingEnvironment = Microsoft.AspNetCore.Hosting.IHostingEnvironment;

namespace WMS.Web.Controllers
{
    public class UserController : BaseController
    {

        BLLUserMaster bllUserMaster;
        private readonly IHttpContextAccessor _httpContextAccessor;
        private ISession _session => _httpContextAccessor.HttpContext.Session;
        public UserController(IHostingEnvironment hostingEnvironment, IHttpContextAccessor httpContextAccessor)
        {
            bllUserMaster = new BLLUserMaster();
            Helpers.hostingEnvironment = hostingEnvironment;
            _httpContextAccessor = httpContextAccessor;
            this.FormId = (int)FormModeId.UserMaster;
            this.UserRigths = this.GetUserRigths(this.FormId);
        }
        public IActionResult Index()
        {
            return View();
        }
        [HttpGet]
        public IActionResult Details()
        {            
            var model = bllUserMaster.Get();
            return Json(model.Data);
        }
        [HttpGet]
        public IActionResult Edit(int Id = 0)
        {
            UserMaster model = new UserMaster();
            var result = bllUserMaster.GetUserObj(Id);
            decimal BranchGodownMasterId = 0;
            if (result.Code == (int)HttpStatusCode.OK)
            {
                model = result.Data as UserMaster;
                if (model != null)
                {
                    BranchGodownMasterId = model.BranchGodownMasterId;
                }
                //if (model != null)
                //{
                //    var decryptPass = BLLCommonAttribute.ProcessPassword(model.Password, CryptographicMode.Decrypt);
                //    model.Password = decryptPass;
                //}
            }           
            Init(BranchGodownMasterId);
            return View(model);
        }
        [HttpPost]
        public IActionResult Edit(UserMaster model)
        {
            try
            {
                var _modelState = BLLCommonAttribute.ValidateModel(ModelState, new List<string>()
                {
                    new string("EmployeeName"),
                    new string("ProfilePic")
                });

                if (_modelState.IsValid)
                {
                    //var encryptPass = BLLCommonAttribute.ProcessPassword(model.Password, CryptographicMode.Encrypt);
                    //model.Password = encryptPass;

                    model.EntryUserMasterId = this.UserMasterID;
                    var result = bllUserMaster.InsertUpdate(model, SessionUtility.FormID.ToDecimal());
                    if (result.Code == (int)HttpStatusCode.OK)
                    {
                        ViewBag.MessageType = ErrorType.S.ToString();
                        ViewBag.Message = result.Message;
                        return RedirectToAction("Index");
                    }
                    else if (result.Code == (int)HttpStatusCode.Found)
                    {
                        ViewBag.MessageType = ErrorType.W.ToString();
                        ViewBag.Message = "User Already Exists";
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
                    ViewBag.Message = ModelState.GetModelStateError<UserMaster>();
                }
            }
            catch (Exception)
            {
                ViewBag.Message = "Sorry error occured ";
            }
            Init();
            return View(model);
        }
        [HttpGet]
        public IActionResult Delete(decimal id)
        {
            StatusCode statusCode = new StatusCode();
            statusCode = bllUserMaster.Delete(id, (long)UserMasterID, SessionUtility.FormID.ToDecimal());
            return Json(statusCode);
        }
        [HttpPost]
        [Route("User/ChangePassword")]
        public IActionResult ChangePassword(decimal userMasterId, string newPassword, string oldPassword)
        {
            BLLUserMaster bllUserMaster = new BLLUserMaster();
            var result = bllUserMaster.ChangePassword(userMasterId,newPassword,oldPassword);
            if (result != null)
            {
                return Json(result);
            }
            else
            {
                return Json(0);
            }

        }
        [HttpPost]
        [Route("User/ChangeProfile")]
        public IActionResult ChangeProfile(decimal userMasterId, string attachmentData, string attachmentFileName)
        {
            BLLUserMaster bllUserMaster = new BLLUserMaster();
            var result = bllUserMaster.ChangeProfile(userMasterId,attachmentData,attachmentFileName);
            if (result != null)
            {
                return Json(result);
            }
            else
            {
                return Json(0);
            }

        }
        #region Public Methods
        public void Init(decimal BranchGodownMasterId = 0)
        {
            List<DropDownKeyValue> dropDownKeyValue = new List<DropDownKeyValue>();
            dropDownKeyValue.Add(new DropDownKeyValue
            {
                DisplayName = "Please Select",
                DisplayName1 = "",
                Value = "0",
            });
            ViewBag.UserRole = BLLCommonAttribute.GetDropDown(DropDownType.UserRole.ToString(),"", true,this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.AccountMaster = BLLCommonAttribute.GetDropDown(DropDownType.AccountMaster.ToString(), "", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.CompanyMaster = BLLCommonAttribute.GetDropDown(DropDownType.CompanyMaster.ToString(), "", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.BranchGodownMaster = BLLCommonAttribute.GetDropDown(DropDownType.BranchGodownMaster.ToString(), "", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.GodownMaster = BLLCommonAttribute.GetDropDown(DropDownType.GodownMaster.ToString(), "And BranchGodownMasterId =" + BranchGodownMasterId, true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.DivisionMaster = BLLCommonAttribute.GetDropDown(DropDownType.DivisionMaster.ToString(), "", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
        }
        #endregion
    }
}
