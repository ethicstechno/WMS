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
            var model = bllMaterialLoading.GetMaterialLoading(formdate, todate, palletMasterId, locationMasterId, partyAccountMasterId, this.CompanyMasterId.ToString(), this.BranchGodownMasterId.ToString());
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
                    List<MaterialLoadingDetailsPalletLink> MaterialLoadingDetailsPalletLinkList = new List<MaterialLoadingDetailsPalletLink>();
                    MaterialLoadingDetailsPalletLinkList = model.ItemTransferDetails[0].MaterialLoadingDetailsPalletLink;
                    @ViewBag.arrayList1 = MaterialLoadingDetailsPalletLinkList;
                }
               
            }

            Init();
            
          //  @ViewBag.arrayList = JsonConvert.SerializeObject(model.ItemTransferDetails[0].MaterialLoadingDetailsPalletLink);
            return View(model);
        }
        [HttpGet]
        public IActionResult GetMaterialLoadingItem(string palletMasterId, string itemName,int distinct)
        {
            BLLLocationTransfer bllLocationTransfer = new BLLLocationTransfer();
            #region Data Table Client Side Processing
            var model = bllLocationTransfer.GetLocationTransferDetailsData(palletMasterId, itemName, distinct,this.CompanyMasterId.ToString(), this.BranchGodownMasterId.ToString());
           return Json((model.Data as List<ItemTransferDetails>).ToList());
            #endregion
        }
        [HttpGet]
        public IActionResult GetMaterialLoadingDetails(string accountMasterId, string docNo, string fromDate, string toDate,string categoryMasterId)
        {
            #region Data Table Client Side Processing
            List<ItemTransferDetails> list = new List<ItemTransferDetails>();
            var model = bllMaterialLoading.GetMaterialLoadingDetailsData(accountMasterId, docNo, fromDate, toDate, categoryMasterId,this.CompanyMasterId.ToString(),this.BranchGodownMasterId.ToString());
            //list = model.Data as List<ItemTransferDetails>;
            ////list.Where()
            //ViewBag.PalletMasterId = palletMasterId;
            //list.Select(c => { c.PalletMasterId = Convert.ToDecimal(palletMasterId); c.LocationMasterId = Convert.ToDecimal(locationMasterId); return c; }).ToList();
            return PartialView("~/Views/MaterialLoading/_ItemDetails.cshtml", model.Data);
            #endregion
        }
        //[HttpGet]
        //public IActionResult GetMaterialLoadingAdviceDetails(string accountMasterId, string docNo, string fromDate, string toDate,string palletMasterId,string batchno,string itemMasterId, string referanceBatchDetailsStockId, string referanceType, List<MaterialLoadingDetailsPalletLink> materialLoadingDetailsPalletLink)
        //{
        //    #region Data Table Client Side Processing
        //    List<MaterialAdviceLoadingList> list = new List<MaterialAdviceLoadingList>();
        //    var model = bllMaterialLoading.GetMaterialLoadingAdviceDetails(accountMasterId, docNo, fromDate, toDate, palletMasterId, batchno, itemMasterId,referanceBatchDetailsStockId,referanceType);
        //    return PartialView("~/Views/MaterialLoading/_AdviseItemDetails.cshtml", model.Data);
        //    #endregion
        //}
        [HttpPost]
        public IActionResult GetMaterialLoadingAdviceDetails(GetPeraMaterialLoadingDetailsPalletLink modelPara,decimal salesadvicedetailscalculationid,string materialLoadingId)
        {
            #region Data Table Client Side Processing
            int arrayCount = 0;
            List<MaterialAdviceLoadingList> list = new List<MaterialAdviceLoadingList>();
            var model = bllMaterialLoading.GetMaterialLoadingAdviceDetails(materialLoadingId,modelPara.PartyAccountMasterId.ToString(), modelPara.DocNo, modelPara.FromDate, modelPara.ToDate, modelPara.PalletMasterId.ToString(), modelPara.BatchNo, modelPara.ItemMasterId.ToString(), modelPara.ReferanceBatchDetailsStockId.ToString(), modelPara.ReferanceType,modelPara.MaterialLoadingDetailsId.ToString(),modelPara.CategoryMasterId.ToString());
            list = ((IEnumerable)model.Data).Cast<MaterialAdviceLoadingList>().ToList();
            if(salesadvicedetailscalculationid > 0)
            { 
                list = list.Where(x => x.SalesAdviceDetailsCalculationId == salesadvicedetailscalculationid).ToList(); 
            }
            if (modelPara.MaterialAdviceLoadingList != null && modelPara.MaterialAdviceLoadingList.Count > 0)
            {
                arrayCount = 1;
                List<MaterialAdviceLoadingList> templist = new List<MaterialAdviceLoadingList>();
                templist = modelPara.MaterialAdviceLoadingList;
                list = list.Where(x => x.SalesAdviceDetailsCalculationId == templist[0].SalesAdviceDetailsCalculationId).ToList();
                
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
                statusCode = bllMaterialLoading.InsertUpdate(model);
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
        public IActionResult DeleteMaterialLoading(decimal Id = 0)
        {
            StatusCode statusCode = new StatusCode();
            statusCode = bllMaterialLoading.DeleteMaterialLoading(Id);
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
            ViewBag.AccountMaster = BLLCommonAttribute.GetDropDown(DropDownType.AccountMaster.ToString(),"", true).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.CompanyMaster = BLLCommonAttribute.GetDropDown(DropDownType.CompanyMaster.ToString(), "", true).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.BranchGodownMaster = BLLCommonAttribute.GetDropDown(DropDownType.BranchGodownMaster.ToString(), "", true).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.GodownMaster = BLLCommonAttribute.GetDropDown(DropDownType.GodownMaster.ToString(), "", true).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.CategoryMaster = BLLCommonAttribute.GetDropDown(DropDownType.SalesAdviceCategoryMaster.ToString(), "", true).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
            ViewBag.DivisionMaster = BLLCommonAttribute.GetDropDown(DropDownType.DivisionMaster.ToString(), "", true).Select(o => new { DisplayName = o.DisplayName, Value = o.Value });
           
        }

        #endregion
    }
}
