using Microsoft.AspNetCore.Mvc;
using NuGet.Packaging;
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
        public IActionResult Details(string formdate, string todate, string categorymasterId, string locationMasterId, string palletMasterId, string itemMasterId)
        {
            #region Data Table Client Side Processing
            var model = bllStockReceipt.GetStockReceipt(formdate, todate, categorymasterId, locationMasterId, palletMasterId, itemMasterId);
            return Json(model.Data);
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
                if(id > 0) { model.EditMode = true; }
               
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
                statusCode = bllStockReceipt.InsertUpdate(model);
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
        public IActionResult DeleteStockReceipt(decimal Id = 0)
        {
            StatusCode statusCode = new StatusCode();
            statusCode = bllStockReceipt.DeleteStockReceipt(Id);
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
