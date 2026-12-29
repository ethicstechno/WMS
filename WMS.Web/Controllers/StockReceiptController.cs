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
    public class StockReceiptController : BaseController
    {
        #region Ctor
        BLLStockReceipt bllStockReceipt;
        public StockReceiptController(IHostingEnvironment hostingEnvironment, IHttpContextAccessor httpContextAccessor) : base(httpContextAccessor)
        {
           
            bllStockReceipt = new BLLStockReceipt();
            //bllItemMaster = new BLLItemMaster();
            Helpers.hostingEnvironment = hostingEnvironment;
            this.FormId = (int)FormModeId.StockReceipt;
        }

        #endregion

        public IActionResult Index()
        {
            Init();
            return View();
        }
        [HttpGet]
        public IActionResult Details(string formdate, string todate, string categorymasterId,string itemMasterId,string divisionMasterId,string partyAccountMasterId)
        {
			#region Data Table Client Side Processing
			StockReceipt stockReceipt = new StockReceipt();
			stockReceipt.FromDate = formdate;
            stockReceipt.ToDate = todate;
            stockReceipt.CategoryMasterId = categorymasterId.ToDecimal();
			stockReceipt.ItemMasterIdMain = itemMasterId.ToDecimal();
			stockReceipt.DivisionMasterId = divisionMasterId.ToDecimal();
			stockReceipt.PartyAccountMasterId = partyAccountMasterId.ToDecimal();
			stockReceipt.CompanyMasterId = this.CompanyMasterId;
			stockReceipt.BranchGodownMasterId = this.BranchGodownMasterId;
		
			var model = bllStockReceipt.GetStockReceipt(stockReceipt);
            return Json(model.Data);
            #endregion
        }
        [HttpGet]
        public IActionResult GetStockReceiptItem(string itemname = "", int type = 0,string batchNo = "")
        {
            #region Data Table Client Side Processing
            BLLCommonAttribute bLLCommonAttribute = new BLLCommonAttribute();
            List<StockReceiptDetails> list = new List<StockReceiptDetails>();
            List<ItemMaster> list2 = new List<ItemMaster>();
            var model = bLLCommonAttribute.GetItem(itemname, type);
            //list.AddRange((IEnumerable<StockReceiptDetails>)model.Data);
            list2 = model.Data as List<ItemMaster>;
            foreach(var item in list2)
            {
                StockReceiptDetails stockReceiptDetails= new StockReceiptDetails();
                stockReceiptDetails.ItemMasterId = item.ItemMasterId;
                stockReceiptDetails.Unit = item.Unit;
                stockReceiptDetails.ItemName = item.ItemName;
                stockReceiptDetails.BatchNo = batchNo;
                list.Add(stockReceiptDetails);
            }
            StockReceipt stockReceipt = new StockReceipt();
            stockReceipt.StockReceiptDetails = list;
            ViewBag.BatchStatus = BLLCommonAttribute.GetDropDown(DropDownType.BatchStatus.ToString(), "", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            return PartialView("~/Views/StockReceipt/_ItemDetails.cshtml", list);
            #endregion
        }
        [Route("StockReceipt/Edit/{id}")]
        public IActionResult Edit(decimal id = 0)
        {
            StockReceipt model = new StockReceipt();
            var result = bllStockReceipt.GetStockReceiptById(id);
            if (result.Code == (int)HttpStatusCode.OK)
            {
                model = result.Data as StockReceipt;
                if(id > 0) { model.EditMode = true; 
                
                }
               
            }

            Init();
            return View(model);
        }
        [HttpPost]
        public IActionResult Save(StockReceipt model)
        {
            StatusCode statusCode = new StatusCode();
            try
            {
                model.YearId = this.GetFinancialYearDatewise(model.DocumentDate);// this.YearId;
                model.EntryUserMasterId = this.UserMasterID;
                statusCode = bllStockReceipt.InsertUpdate(model, SessionUtility.FormID.ToDecimal());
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
        public IActionResult DeleteStockReceipt(decimal Id = 0)
        {
            StatusCode statusCode = new StatusCode();
            statusCode = bllStockReceipt.DeleteStockReceipt(Id, (long)UserMasterID, SessionUtility.FormID.ToDecimal());
            return Json(statusCode);
        }
        [HttpGet]
        public IActionResult DeleteStockReceiptDetails(decimal Id = 0)
        {
            StatusCode statusCode = new StatusCode();
            statusCode = bllStockReceipt.DeleteStockReceiptDetails(Id);
            return Json(statusCode);
        }
     
      

        #region Public
        public void Init()
        {
            ViewBag.CategoryMasterMain = BLLCommonAttribute.GetDropDown(DropDownType.CategoryMaster.ToString(), "", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.CategoryMaster = BLLCommonAttribute.GetDropDown(DropDownType.CategoryMaster.ToString(), "", false, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.DivisionMaster = BLLCommonAttribute.GetDropDown(DropDownType.DivisionMaster.ToString(), "", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.PartyAccountMaster = BLLCommonAttribute.GetDropDown(DropDownType.PartyAccountMaster.ToString(), "", false, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.PartyAccountMasterMain = BLLCommonAttribute.GetDropDown(DropDownType.PartyAccountMaster.ToString(), "", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.BatchStatus = BLLCommonAttribute.GetDropDown(DropDownType.BatchStatus.ToString(), "", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
        }

        #endregion
    }
}
