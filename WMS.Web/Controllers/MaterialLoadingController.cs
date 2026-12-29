using Microsoft.AspNetCore.Mvc;
using Newtonsoft.Json;
using NuGet.Packaging;
using System.Collections;
using System.Net;
using System.Runtime.Serialization.Json;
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
    public class MaterialLoadingController : BaseController
    {
        #region Ctor
        BLLMaterialLoading bllMaterialLoading;
        public MaterialLoadingController(IHostingEnvironment hostingEnvironment, IHttpContextAccessor httpContextAccessor) : base(httpContextAccessor)
        {
           
            bllMaterialLoading = new BLLMaterialLoading();
            //bllItemMaster = new BLLItemMaster();
            Helpers.hostingEnvironment = hostingEnvironment;
            this.FormId = (int)FormModeId.MaterialLoading;
        }

        #endregion

        public IActionResult Index()
        {
            Init();
            return View();
        }
        [HttpGet]
        public IActionResult Details(string formdate = "", string todate = "", string palletMasterId = "", string locationMasterId = "", string partyAccountMasterId = "")
        {
            #region Data Table Client Side Processing
            var model = bllMaterialLoading.GetMaterialLoading(
                formdate,
                todate,
                string.IsNullOrWhiteSpace(palletMasterId) ? "0" : palletMasterId,
                string.IsNullOrWhiteSpace(locationMasterId) ? "0" : locationMasterId,
                string.IsNullOrWhiteSpace(partyAccountMasterId) ? "0" : partyAccountMasterId,
                this.CompanyMasterId.ToString(),
                this.BranchGodownMasterId.ToString());
            return Json(model.Data);
            #endregion
        }
        [Route("MaterialLoading/Edit/{id}")]
        public IActionResult Edit(decimal id = 0)
        {
            MaterialLoading model = new MaterialLoading();
            var result = bllMaterialLoading.GetMaterialLoadingById(id);
            if (result.Code == (int)HttpStatusCode.OK)
            {
                model = result.Data as MaterialLoading;
                if(id > 0) { model.EditMode = true;                    
                }
               
            }

            Init();
            
          //  @ViewBag.arrayList = JsonConvert.SerializeObject(model.ItemTransferDetails[0].MaterialLoadingDetailsPalletLink);
            return View(model);
        }
        [HttpGet]
        public IActionResult GetMaterialLoadingItem(string palletMasterId, string itemName,int distinct)
        {
			BLLCommonAttribute bllCommonAttribute = new BLLCommonAttribute();
			#region Data Table Client Side Processing
			var model = bllCommonAttribute.GetGlobalDetailsData(this.FormId, palletMasterId, itemName, distinct,this.CompanyMasterId.ToString(), this.BranchGodownMasterId.ToString(), this.UserMasterID);
           return Json((model.Data as List<GlobalDetailList>).ToList());
            #endregion
        }
        [HttpGet]
        public IActionResult GetMaterialLoadingDetails(string accountMasterId, string docNo, string fromDate, string toDate,string categoryMasterId)
        {
            #region Data Table Client Side Processing
            var model = bllMaterialLoading.GetMaterialLoadingDetailsData(accountMasterId, docNo, fromDate, toDate, categoryMasterId,this.CompanyMasterId.ToString(),this.BranchGodownMasterId.ToString());           
            return PartialView("~/Views/MaterialLoading/_ItemDetails.cshtml", model.Data);
            #endregion
        }
        
        [HttpPost]
        public IActionResult GetMaterialLoadingAdviceDetails(GetPeraMaterialLoadingDetailsPalletLink modelPara,decimal salesadvicedetailscalculationid,string materialLoadingId,decimal salesAdviceId,decimal shortcloseqty)
        {
            #region Data Table Client Side Processing
            List<MaterialAdviceLoadingList> list = new List<MaterialAdviceLoadingList>();
            var model = bllMaterialLoading.GetMaterialLoadingAdviceDetails(modelPara,materialLoadingId);
            list = ((IEnumerable)model.Data).Cast<MaterialAdviceLoadingList>().ToList();
            if (salesAdviceId > 0)
            {
                list = list.Where(x => x.SalesAdviceId == salesAdviceId).ToList();
            }
            if (salesadvicedetailscalculationid > 0)
            { 
                list = list.Where(x => x.SalesAdviceDetailsCalculationId == salesadvicedetailscalculationid).ToList(); 
            }
            if (modelPara.MaterialAdviceLoadingList != null && modelPara.MaterialAdviceLoadingList.Count > 0)
            {
                List<MaterialAdviceLoadingList> templist = new List<MaterialAdviceLoadingList>();
                templist = modelPara.MaterialAdviceLoadingList;
                list = list.Where(x => x.SalesAdviceDetailsCalculationId == templist[0].SalesAdviceDetailsCalculationId && x.SalesAdviceId == templist[0].SalesAdviceId).ToList();
                
                foreach (var item1 in list) 
                {
                    item1.ArrayCount = 1;
                    foreach (var item in templist)
                    {
                        if(item.SalesAdviceDetailsCalculationId == item1.SalesAdviceDetailsCalculationId &&
                            item.DocumentDetailsId == item1.DocumentDetailsId &&
                            item.DocumentType == item1.DocumentType
                            )
                        {
                            item1.LodingQty = item.LodingQty;
                            item1.BreakageQty = item.BreakageQty;
                        }
                        else if (item.DocumentDetailsId == item1.DocumentDetailsId &&
                            item.DocumentType == item1.DocumentType)
                        {
                            item1.AllotedQty = item.LodingQty + item.BreakageQty;
                        }
                    }
                       
                }

            }
            if(list != null && list.Count > 0)
            {              
                list = list.Select(c => { c.AdviceQty = Convert.ToDecimal(c.AdviceQty - shortcloseqty); return c; }).ToList();
            }
            return PartialView("~/Views/MaterialLoading/_AdviseItemDetails.cshtml", list);
            #endregion
        }
       
        [HttpPost]
        public IActionResult Save(MaterialLoading model)
        {
            StatusCode statusCode = new StatusCode();
            try
            {
                model.YearId = this.GetFinancialYearDatewise(model.DocumentDate);// this.YearId;
                model.EntryUserMasterId = this.UserMasterID;
                model.CompanyMasterId = this.CompanyMasterId;
                model.BranchGodownMasterId = this.BranchGodownMasterId;
                statusCode = bllMaterialLoading.InsertUpdate(model, SessionUtility.FormID.ToDecimal());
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
        public IActionResult DeleteMaterialLoading(decimal Id = 0)
        {
            StatusCode statusCode = new StatusCode();
            statusCode = bllMaterialLoading.DeleteMaterialLoading(Id, (long)UserMasterID, SessionUtility.FormID.ToDecimal());
            return Json(statusCode);
        }
        [HttpGet]
        public IActionResult DeleteMaterialLoadingDetails(decimal Id = 0)
        {
            StatusCode statusCode = new StatusCode();
            statusCode = bllMaterialLoading.DeleteMaterialLoadingDetails(Id);
            return Json(statusCode);
        }
     
        #region Public
        public void Init()
        {
            ViewBag.AccountMaster = BLLCommonAttribute.GetDropDown(DropDownType.AccountMaster.ToString(),"", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.CompanyMaster = BLLCommonAttribute.GetDropDown(DropDownType.CompanyMaster.ToString(), "", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.BranchGodownMaster = BLLCommonAttribute.GetDropDown(DropDownType.BranchGodownMaster.ToString(), "", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.GodownMaster = BLLCommonAttribute.GetDropDown(DropDownType.GodownMaster.ToString(), "", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.CategoryMaster = BLLCommonAttribute.GetDropDown(DropDownType.SalesAdviceCategoryMaster.ToString(), "", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.DivisionMaster = BLLCommonAttribute.GetDropDown(DropDownType.DivisionMaster.ToString(), "", true, this.FormId, this.UserMasterID).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
           
        }

        #endregion
    }
}
