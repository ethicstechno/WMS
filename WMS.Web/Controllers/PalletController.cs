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
    public class PalletController : BaseController
    {

        BLLPalletMaster bllPalletMaster;
        private readonly IHttpContextAccessor _httpContextAccessor;
        private ISession _session => _httpContextAccessor.HttpContext.Session;
        public PalletController(IHostingEnvironment hostingEnvironment, IHttpContextAccessor httpContextAccessor)
        {
            bllPalletMaster = new BLLPalletMaster();
            Helpers.hostingEnvironment = hostingEnvironment;
            _httpContextAccessor = httpContextAccessor;
            this.FormId = (int)FormModeId.PalletMaster;
           // this.PalletRigths = this.GetPalletRigths(this.FormId);
        }
        public IActionResult Index()
        {
            return View();
        }
        [HttpGet]
        public IActionResult Details()
        {            
            var model = bllPalletMaster.Get();
            return Json(model.Data);
        }

        [HttpGet]
        public IActionResult Edit(int Id = 0)
        {
            PalletMaster model = new PalletMaster();
            var result = bllPalletMaster.GetPalletObj(Id);
            if (result.Code == (int)HttpStatusCode.OK)
            {
                model = result.Data as PalletMaster;
            }
            if (Id == 0)
            {
                this.AutoGenerateCode();
                model.PalletCode = this.MasterCode;
            }            
            return View(model);
        }
        [HttpPost]
        public IActionResult Edit([Required] PalletMaster model)
        {
            try
            {
                if (ModelState.IsValid)
                {
                    model.EntryUserMasterId = this.UserMasterID;
                    model.FormId = this.FormId;
                    var result = bllPalletMaster.InsertUpdate(model, SessionUtility.FormID.ToDecimal());
                    if (result.Code == (int)HttpStatusCode.OK)
                    {
                        ViewBag.MessageType = ErrorType.S.ToString();
                        ViewBag.Message = result.Message;
                        return RedirectToAction("Index");
                    }
                    else if (result.Code == (int)HttpStatusCode.Found)
                    {
                        ViewBag.MessageType = ErrorType.W.ToString();
                        ViewBag.Message = "Pallet Already Exists";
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
                    ViewBag.Message = ModelState.GetModelStateError<PalletMaster>();
                }
            }
            catch (Exception)
            {
                ViewBag.Message = "Sorry error occured ";
            }
            return View(model);
        }
        [HttpGet]
        public IActionResult Delete(decimal id)
        {
            StatusCode statusCode = new StatusCode();
            statusCode = bllPalletMaster.Delete(id, (long)UserMasterID, SessionUtility.FormID.ToDecimal());
            return Json(statusCode);
        }
              
    }
}
