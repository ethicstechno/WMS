using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using System.ComponentModel.DataAnnotations;
using System.Net;
using WMS.BLL.Common;
using WMS.BLL.Master;
using WMS.Helper;
using WMS.Model;
using WMS.Web.Models;
using WMS.Model.Master;
using IHostingEnvironment = Microsoft.AspNetCore.Hosting.IHostingEnvironment;

namespace WMS.Web.Controllers
{
    public class LocationController : BaseController
    {

        BLLLocationMaster bllLocationMaster;
        //private readonly IHttpContextAccessor _httpContextAccessor;
        // private ISession _session => _httpContextAccessor.HttpContext.Session;
        public LocationController() 
        {
            bllLocationMaster = new BLLLocationMaster();
            //Helpers.hostingEnvironment = hostingEnvironment;
            //_httpContextAccessor = httpContextAccessor;
            this.FormId = (int)FormModeId.LocationMaster;
            ////this.LocationRigths = this.GetLocationRigths(this.FormId);
        }
        public IActionResult Index()
        {
            return View();
        }
        [HttpGet]
        public IActionResult Details()
        {            
            var model = bllLocationMaster.Get();
            return Json(model.Data);
        }

        [HttpGet]
        public IActionResult Edit(int Id = 0)
        {
            LocationMaster model = new LocationMaster();
            var result = bllLocationMaster.GetLocationObj(Id);
            Init();
            if (result.Code == (int)HttpStatusCode.OK)
            {
                model = result.Data as LocationMaster;
                var checkDeleteValidation = BLLCommonAttribute.CheckMasterValidation("LocationMaster", "LocationMaster", Id);
                if (checkDeleteValidation.Code == (int)HttpStatusCode.OK && checkDeleteValidation.Data.ToBool())
                {
                    model.AllowDelete = Convert.ToBoolean(checkDeleteValidation.Data);
                }
            }
            if(Id == 0)
            {
                this.AutoGenerateCode();
                model.LocationCode = this.MasterCode;
            }
           
            return View(model);
        }
        [HttpPost]
        public IActionResult Edit(LocationMaster model)
        {
            try
            {


                if (ModelState.IsValid)
                {
                    model.EntryUserMasterId = this.UserMasterID;
                    model.FormId = this.FormId;
                    var result = bllLocationMaster.InsertUpdate(model, SessionUtility.FormID.ToDecimal());
                    if (result.Code == (int)HttpStatusCode.OK)
                    {
                        ViewBag.MessageType = ErrorType.S.ToString();
                        ViewBag.Message = result.Message;
                        return RedirectToAction("Index");
                    }
                    else if (result.Code == (int)HttpStatusCode.Found)
                    {
                        ViewBag.MessageType = ErrorType.W.ToString();
                        ViewBag.Message = "Location Already Exists";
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
                    ViewBag.Message = ModelState.GetModelStateError<LocationMaster>();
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
            statusCode = bllLocationMaster.Delete(id, (long)UserMasterID, SessionUtility.FormID.ToDecimal());
            return Json(statusCode);
        }

        #region Public Methods
        public void Init()
        {
            ViewBag.GodownMaster = BLLCommonAttribute.GetDropDown(DropDownType.GodownMaster.ToString(), "", true,this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
        }
        #endregion
    }
}
