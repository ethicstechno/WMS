using Microsoft.AspNetCore.Mvc;
using NuGet.Packaging;
using System.Net;
using WMS.BLL.Common;
using WMS.BLL.Master;
using WMS.BLL.Transaction;
using WMS.Helper;
using WMS.Model;
using WMS.Web.Models;
using WMS.Model.Global;
using WMS.Model.Tansaction;
using IHostingEnvironment = Microsoft.AspNetCore.Hosting.IHostingEnvironment;

namespace WMS.Web.Controllers
{
    public class ItemConvertProdRecAtJobWorkerController : BaseController
    {
        #region Ctor
        BLLItemConvertProdRecAtJobWorker bllItemConvertProdRecAtJobWorker;
        public ItemConvertProdRecAtJobWorkerController(IHostingEnvironment hostingEnvironment, IHttpContextAccessor httpContextAccessor) : base(httpContextAccessor)
        {           
            bllItemConvertProdRecAtJobWorker = new BLLItemConvertProdRecAtJobWorker();
            Helpers.hostingEnvironment = hostingEnvironment;
            this.FormId = (int)FormModeId.ItemConvertProdRecAtJobWorker;
        }

        #endregion

        public IActionResult Index()
        {
            Init();
            return View();
        }
        [HttpGet]
        public IActionResult Details(string formdate, string todate, string fromPalletMasterId, string toPalletMasterId, string fromItemMasterId, string toItemMasterId)
        {
            #region Data Table Client Side Processing
            var model = bllItemConvertProdRecAtJobWorker.GetItemConvertProdRecAtJobWorker(formdate, todate, fromPalletMasterId, toPalletMasterId, fromItemMasterId, toItemMasterId, this.CompanyMasterId.ToString(), this.BranchGodownMasterId.ToString());
            return Json(model.Data);
            #endregion
        }
        [Route("ItemConvertProdRecAtJobWorker/Edit/{id}")]
        public IActionResult Edit(decimal id = 0)
        {
            ItemConvertProdRecAtJobWorker model = new ItemConvertProdRecAtJobWorker();
            var result = bllItemConvertProdRecAtJobWorker.GetItemConvertProdRecAtJobWorkerById(id);
            if (result.Code == (int)HttpStatusCode.OK)
            {
                model = result.Data as ItemConvertProdRecAtJobWorker;
                if(id > 0) { model.EditMode = true; }
               
            }

            Init();
            return View(model);
        }
        [HttpGet]
        public IActionResult GetItemConvertProdRecAtJobWorkerDetails(string palletMasterId,string itemname, string fromdate,string batchno)
        {
			BLLCommonAttribute bllCommonAttribute = new BLLCommonAttribute();
			#region Data Table Client Side Processing
			var model = bllCommonAttribute.GetGlobalDetailsData(this.FormId, palletMasterId, itemname, 0,this.CompanyMasterId.ToString(),this.BranchGodownMasterId.ToString(), this.UserMasterID, fromdate, batchno);
            return PartialView("~/Views/ItemConvertProdRecAtJobWorker/_ItemDetails.cshtml", model.Data as List<GlobalDetailList>);
            #endregion
        }
        [HttpPost]
        public IActionResult Save(ItemConvertProdRecAtJobWorker model)
        {
            StatusCode statusCode = new StatusCode();
            try
            {
                model.YearId = this.GetFinancialYearDatewise(model.DocumentDate);// this.YearId;
                model.EntryUserMasterId = this.UserMasterID;
                model.CompanyMasterId = this.CompanyMasterId;
                model.BranchGodownMasterId = this.BranchGodownMasterId;
                statusCode = bllItemConvertProdRecAtJobWorker.InsertUpdate(model, SessionUtility.FormID.ToDecimal());
            }
            catch (Exception ex)
            {
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Error.Code = "Exception";
                statusCode.Error.Message = ex.Message; /*+ "\n" + ex.StackTrace;*/
            }
            return Json(statusCode);
        }
        [HttpGet]
        public IActionResult DeleteItemConvertProdRecAtJobWorker(decimal Id = 0)
        {
            StatusCode statusCode = new StatusCode();
            statusCode = bllItemConvertProdRecAtJobWorker.DeleteItemConvertProdRecAtJobWorker(Id, (long)UserMasterID, SessionUtility.FormID.ToDecimal());
            return Json(statusCode);
        }
        [HttpGet]
        public IActionResult DeleteItemConvertProdRecAtJobWorkerDetails(decimal Id = 0)
        {
            StatusCode statusCode = new StatusCode();
            statusCode = bllItemConvertProdRecAtJobWorker.DeleteItemConvertProdRecAtJobWorkerDetails(Id);
            return Json(statusCode);
        }
     
        #region Public
        public void Init()
        {
            ViewBag.AccountMaster = BLLCommonAttribute.GetDropDown(DropDownType.AccountMaster.ToString(),"", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.CompanyMaster = BLLCommonAttribute.GetDropDown(DropDownType.CompanyMaster.ToString(), "", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.BranchGodownMaster = BLLCommonAttribute.GetDropDown(DropDownType.BranchGodownMaster.ToString(), "", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.GodownMaster = BLLCommonAttribute.GetDropDown(DropDownType.GodownMaster.ToString(), "", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.CategoryMaster = BLLCommonAttribute.GetDropDown(DropDownType.CategoryMaster.ToString(), "", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.DivisionMaster = BLLCommonAttribute.GetDropDown(DropDownType.DivisionMaster.ToString(), "", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });

        }

        #endregion
    }
}
