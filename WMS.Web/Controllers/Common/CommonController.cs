using Microsoft.AspNetCore.Mvc;
using WMS.BLL.Common;
using WMS.BLL.Master;
using WMS.Helper;
using WMS.Model.Master;
using WMS.Web.Models;

namespace WMS.Web.Controllers.Common
{
    [AuthorizeUsers]
    public class CommonController : BaseController
    {
        public CommonController() :base()
        {

        }
        [HttpGet]
        public IActionResult DropDownMasterByJson(string type, bool isSelectedAdd = true)
        {
            var result = DropDownByJson(type, "", isSelectedAdd);
            return Json(result);
        }
        [HttpGet]
        public IActionResult DropDownByJson(string type, string searchcretiria, bool isSelectedAdd = true)
        {
            var result = BLLCommonAttribute.GetSearchType(type, searchcretiria, isSelectedAdd,this.FormId,this.UserMasterID);
            return Json(result);
        }
        //[HttpGet]
        //public IActionResult DropDownAccounrByJson(string search, string type)
        //{
        //    var result = BLLCommonAttribute.GetSearchAccountType(search, type);
        //    return Json(result);
        //}
        [HttpGet]
        public IActionResult AutoGenerateCode(string tableName,decimal companyMasterId,decimal categoryMasterId,string documentDate)
        {
            var result = BLLCommonAttribute.GetDocumentNo(tableName, companyMasterId,categoryMasterId, this.YearId,  documentDate);
            return Json(result);
        }

        //[HttpGet]
        //public IActionResult ItemDetails(string itemname = "",decimal idNotAllowed=0,int type=0)
        //{
        //    BLLItemMaster bllItemMaster = new BLLItemMaster();
        //    var model = bllItemMaster.Get(itemname,type);
        //    return Json((model.Data as List<ItemMaster>).Where(x=>!x.DeActivated && x.ItemMasterId!= idNotAllowed).ToList());
        //}
        [HttpGet]
        public IActionResult ItemDetails(string itemname = "", int type = 0)
        {
            BLLCommonAttribute bLLCommonAttribute = new BLLCommonAttribute();
            var model = bLLCommonAttribute.GetItem(itemname, type);
            return Json((model.Data as List<ItemMaster>).ToList());
            
        }
        [HttpGet]
        public IActionResult LocationDetails(string locationname = "", decimal palletMasterId = 0, int type = 0)
        {
            BLLCommonAttribute bLLCommonAttribute = new BLLCommonAttribute();
            LocationMaster locationMaster = new LocationMaster();
            locationMaster.LocationName = locationname;
            locationMaster.Type = type;
            locationMaster.BranchGodownMasterId = this.BranchGodownMasterId;
            locationMaster.GodownMasterId = this.GodownMasterId;
            locationMaster.PalletMasterId = palletMasterId;
            var model = bLLCommonAttribute.GetLocation(locationMaster);
            return Json((model.Data as List<LocationMaster>).ToList());

        }
       
        [HttpGet]
        public IActionResult PalletDetails(string palletName = "", int type = 0,int dataFlag = 0,int Unallocated = 0,decimal itemmasterid = 0,string batchno = "")
        {
            BLLCommonAttribute bLLCommonAttribute = new BLLCommonAttribute();
            var model = bLLCommonAttribute.GetPallet(palletName, type , dataFlag, Unallocated, itemmasterid, batchno, this.CompanyMasterId.ToString(),this.BranchGodownMasterId.ToString());
            return Json((model.Data as List<PalletMaster>).ToList());
        }
        [HttpGet]
        public IActionResult GetPartyName(string partyAccountName = "", int type = 0)
        {
            BLLCommonAttribute bLLCommonAttribute = new BLLCommonAttribute();
            var model = bLLCommonAttribute.GetPartyName(partyAccountName, type);
            return Json((model.Data as List<AccountMaster>).ToList());
        }
    }
}
