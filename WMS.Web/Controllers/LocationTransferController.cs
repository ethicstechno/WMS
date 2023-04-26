using Microsoft.AspNetCore.Mvc;
using NuGet.Packaging;
using System.Collections.Generic;
using System.Net;
using WMS.BLL.Common;
using WMS.BLL.Master;
using WMS.BLL.Transaction;
using WMS.Helper;
using WMS.Model;
using WMS.Model.Global;
using WMS.Model.Tansaction;
using IHostingEnvironment = Microsoft.AspNetCore.Hosting.IHostingEnvironment;

namespace WMS.Web.Controllers
{
    public class LocationTransferController : BaseController
    {
        #region Ctor
        BLLLocationTransfer bllLocationTransfer;
        public LocationTransferController(IHostingEnvironment hostingEnvironment, IHttpContextAccessor httpContextAccessor) : base(httpContextAccessor)
        {
           
            bllLocationTransfer = new BLLLocationTransfer();
            //bllItemMaster = new BLLItemMaster();
            Helpers.hostingEnvironment = hostingEnvironment;
            this.FormId = (int)FormModeId.LocationTransfer;
        }

        #endregion

        public IActionResult Index()
        {
            Init();
            return View();
        }
        [HttpGet]
        public IActionResult Details(string formdate, string todate, string currentLocationMasterId, string tolocationMasterId, string palletMasterId, string itemMasterId)
        {
            #region Data Table Client Side Processing
            var model = bllLocationTransfer.GetLocationTransfer(formdate, todate, currentLocationMasterId, tolocationMasterId, palletMasterId, itemMasterId);
            return Json(model.Data);
            #endregion
        }
        [Route("LocationTransfer/Edit/{id}")]
        public IActionResult Edit(decimal id = 0)
        {
            LocationTransfer model = new LocationTransfer();
            var result = bllLocationTransfer.GetLocationTransferById(id);
            if (result.Code == (int)HttpStatusCode.OK)
            {
                model = result.Data as LocationTransfer;
                if(id > 0) { model.EditMode = true; }
               
            }

            Init();
            return View(model);
        }
        [HttpGet]
        public IActionResult GetLocationTransferDetails(string palletMasterId)
        {
            #region Data Table Client Side Processing
            var model = bllLocationTransfer.GetLocationTransferDetailsData(palletMasterId);
            List<LocationTransferDetails> list = new List<LocationTransferDetails>();
            List<LocationTransferDetails> list1 = model.Data as List<LocationTransferDetails>;
            return PartialView("~/Views/LocationTransfer/_ItemDetails.cshtml", list1);
            #endregion
        }

        [HttpPost]
        public IActionResult Save(LocationTransfer model)
        {
            StatusCode statusCode = new StatusCode();
            try
            {
                model.YearId = this.GetFinancialYearDatewise(model.DocumentDate);// this.YearId;
                model.EntryUserMasterId = this.UserMasterID;
                model.CompanyMasterId = this.CompanyMasterId;
                model.BranchGodownMasterId = this.BranchGodownMasterId;
                statusCode = bllLocationTransfer.InsertUpdate(model);
            }
            catch (Exception ex)
            {
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Error.Code = "Exception";
                statusCode.Error.Message = ex.Message + "\n" + ex.StackTrace;
            }
            return Json(statusCode);
        }
        [HttpGet]
        public IActionResult DeleteLocationTransfer(decimal Id = 0)
        {
            StatusCode statusCode = new StatusCode();
            statusCode = bllLocationTransfer.DeleteLocationTransfer(Id);
            return Json(statusCode);
        }
        [HttpGet]
        public IActionResult DeleteLocationTransferDetails(decimal Id = 0)
        {
            StatusCode statusCode = new StatusCode();
            statusCode = bllLocationTransfer.DeleteLocationTransferDetails(Id);
            return Json(statusCode);
        }
     
      

        #region Public
        public void Init()
        {
            ViewBag.AccountMaster = BLLCommonAttribute.GetDropDown(DropDownType.AccountMaster.ToString(),"", true).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.CompanyMaster = BLLCommonAttribute.GetDropDown(DropDownType.CompanyMaster.ToString(), "", true).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.BranchGodownMaster = BLLCommonAttribute.GetDropDown(DropDownType.BranchGodownMaster.ToString(), "", true).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.GodownMaster = BLLCommonAttribute.GetDropDown(DropDownType.GodownMaster.ToString(), "", true).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.CategoryMaster = BLLCommonAttribute.GetDropDown(DropDownType.CategoryMaster.ToString(), "", true).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.DivisionMaster = BLLCommonAttribute.GetDropDown(DropDownType.DivisionMaster.ToString(), "", true).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });

        }

        #endregion
    }
}
