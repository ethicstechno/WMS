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
using WMS.Model.Master;
using WMS.Model.Tansaction;
using IHostingEnvironment = Microsoft.AspNetCore.Hosting.IHostingEnvironment;

namespace WMS.Web.Controllers
{
    public class ProdRecAtJobWorkerController : BaseController
    {
        #region Ctor
        BLLProdRecAtJobWorker bllProdRecAtJobWorker;
        public ProdRecAtJobWorkerController(IHostingEnvironment hostingEnvironment, IHttpContextAccessor httpContextAccessor) : base(httpContextAccessor)
        {
           
            bllProdRecAtJobWorker = new BLLProdRecAtJobWorker();
            Helpers.hostingEnvironment = hostingEnvironment;
            this.FormId = (int)FormModeId.ProdRecAtJobWorker;
        }

        #endregion

        public IActionResult Index()
        {
            Init();
            return View();
        }
        [HttpGet]
        public IActionResult Details(string formdate, string todate, string categorymasterId, string itemMasterId, string divisionMasterId, string partyAccountMasterId)
        {
            #region Data Table Client Side Processing
            ProdRecAtJobWorker prodRecAtJobWorker = new ProdRecAtJobWorker();
            prodRecAtJobWorker.FromDate = formdate;
            prodRecAtJobWorker.ToDate = todate;
            prodRecAtJobWorker.CategoryMasterId = categorymasterId.ToDecimal();
            prodRecAtJobWorker.ItemMasterIdMain = itemMasterId.ToDecimal();
            prodRecAtJobWorker.DivisionMasterId = divisionMasterId.ToDecimal();
            prodRecAtJobWorker.PartyAccountMasterId = partyAccountMasterId.ToDecimal();
            prodRecAtJobWorker.CompanyMasterId = this.CompanyMasterId;
            prodRecAtJobWorker.BranchGodownMasterId = this.BranchGodownMasterId;
            var model = bllProdRecAtJobWorker.GetProdRecAtJobWorker(prodRecAtJobWorker);
            return Json(model.Data);
            #endregion
        }
        [HttpGet]
        public IActionResult GetProdRecAtJobWorkerItem(string itemname = "", int type = 0,string batchNo = "")
        {
            #region Data Table Client Side Processing
            BLLCommonAttribute bLLCommonAttribute = new BLLCommonAttribute();
            List<ProdRecAtJobWorkerDetails> list = new List<ProdRecAtJobWorkerDetails>();
            List<ItemMaster> list2 = new List<ItemMaster>();
            var model = bLLCommonAttribute.GetItem(itemname, type);
            list2 = model.Data as List<ItemMaster>;
            foreach(var item in list2)
            {
                ProdRecAtJobWorkerDetails prodRecAtJobWorkerDetails= new ProdRecAtJobWorkerDetails();
                prodRecAtJobWorkerDetails.ItemMasterId = item.ItemMasterId;
                prodRecAtJobWorkerDetails.Unit = item.Unit;
                prodRecAtJobWorkerDetails.ItemName = item.ItemName;
                prodRecAtJobWorkerDetails.BatchNo = batchNo;
                list.Add(prodRecAtJobWorkerDetails);
            }
            ProdRecAtJobWorker prodRecAtJobWorker = new ProdRecAtJobWorker();
            prodRecAtJobWorker.ProdRecAtJobWorkerDetails = list;
            ViewBag.BatchStatus = BLLCommonAttribute.GetDropDown(DropDownType.BatchStatus.ToString(), "", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            return PartialView("~/Views/ProdRecAtJobWorker/_ItemDetails.cshtml", list);
            #endregion
        }
        [Route("ProdRecAtJobWorker/Edit/{id}")]
        public IActionResult Edit(decimal id = 0)
        {
            ProdRecAtJobWorker model = new ProdRecAtJobWorker();
            var result = bllProdRecAtJobWorker.GetProdRecAtJobWorkerById(id);
            if (result.Code == (int)HttpStatusCode.OK)
            {
                model = result.Data as ProdRecAtJobWorker;
                if(id > 0) {
                    model.EditMode = true;
                }
            }
            Init();
            return View(model);
        }
        [HttpPost]
        public IActionResult Save(ProdRecAtJobWorker model)
        {
            StatusCode statusCode = new StatusCode();
            try
            {
                model.YearId = this.GetFinancialYearDatewise(model.DocumentDate);// this.YearId;
                model.EntryUserMasterId = this.UserMasterID;
                statusCode = bllProdRecAtJobWorker.InsertUpdate(model, SessionUtility.FormID.ToDecimal());
            }
            catch (Exception ex)
            {
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Error.Code = "Exception";
                statusCode.Error.Message = ex.Message;/* + "\n" + ex.StackTrace;*/
            }
            return Json(statusCode);
        }
        [HttpGet]
        public IActionResult DeleteProdRecAtJobWorker(decimal Id = 0)
        {
            StatusCode statusCode = new StatusCode();
            statusCode = bllProdRecAtJobWorker.DeleteProdRecAtJobWorker(Id, (long)UserMasterID, SessionUtility.FormID.ToDecimal());
            return Json(statusCode);
        }
        [HttpGet]
        public IActionResult DeleteProdRecAtJobWorkerDetails(decimal Id = 0)
        {
            StatusCode statusCode = new StatusCode();
            statusCode = bllProdRecAtJobWorker.DeleteProdRecAtJobWorkerDetails(Id);
            return Json(statusCode);
        }
        #region Public
        public void Init()
        {
            ViewBag.CategoryMasterMain = BLLCommonAttribute.GetDropDown(DropDownType.CategoryMaster.ToString(), "", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.CategoryMaster = BLLCommonAttribute.GetDropDown(DropDownType.CategoryMaster.ToString(), "", false, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.DivisionMaster = BLLCommonAttribute.GetDropDown(DropDownType.DivisionMaster.ToString(), "", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.PartyAccountMaster = BLLCommonAttribute.GetDropDown(DropDownType.PartyAccountMaster.ToString(), "", false, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.PartyAccountMasterMain = BLLCommonAttribute.GetDropDown(DropDownType.PartyAccountMaster.ToString(), "", false, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.BatchStatus = BLLCommonAttribute.GetDropDown(DropDownType.BatchStatus.ToString(), "", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
        }

        #endregion
    }
}
