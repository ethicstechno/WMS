using Microsoft.AspNetCore.Mvc;
using WMS.BLL.Common;
using WMS.BLL.Master;
using WMS.Model.Master;

namespace WMS.Web.Controllers.Common
{
    public class CommonController : BaseController
    {
        public CommonController() :base()
        {

        }
        [HttpGet]
        public IActionResult DropDownMasterByJson(string type, bool isSelectedAdd = true)
        {
            var result = BLLCommonAttribute.GetSearchType(type, isSelectedAdd);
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
    }
}
