using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;
using Newtonsoft.Json;
using WMS.Helper;
using WMS.Model;
using WMS.Model.Master;
using WMS.Web.Models;

namespace WMS.Web.Controllers.Authorize
{
    public class AuthorizeAttribute : ActionFilterAttribute
    {
        public override void OnActionExecuting(ActionExecutingContext context)
        {
            string userMasterId = context.HttpContext.Session.GetString("UserMasterId");
            if(string.IsNullOrEmpty(userMasterId))
            {
                context.Result = new RedirectResult("/");
                return;
            }
            SessionUtility.UserMenu = context.HttpContext.Session.GetString("UserMenu");
            SessionUtility.UserMasterId = context.HttpContext.Session.GetString("UserMasterId");

            base.OnActionExecuting(context);
        }

        
    }
    public class CustomPermissionAttribute : ActionFilterAttribute
    {
        public IEnumerable<FormMode> PermissionsRequired { get; set; }
        public int FormID { get; set; }
        public CustomPermissionAttribute()
        {

        }
        public CustomPermissionAttribute(int formID,params FormMode[] permissionsRequired)
        {
            this.PermissionsRequired = permissionsRequired;
            this.FormID = formID;
        }
        public override void OnActionExecuting(ActionExecutingContext filterContext)
        {
            var userRigths = GetUserRigths(this.FormID);
            foreach (var item in this.PermissionsRequired)
            {
                if(userRigths.AllowDelete && item.ToString() == FormMode.AllowDelete.ToString())
                {
                    base.OnActionExecuting(filterContext);
                    return;
                }
                if (userRigths.AllowAdd && item.ToString() == FormMode.AllowAdd.ToString())
                {
                    base.OnActionExecuting(filterContext);
                    return;
                }
                if (userRigths.AllowEdit && item.ToString() == FormMode.AllowEdit.ToString())
                {
                    base.OnActionExecuting(filterContext);
                    return;
                }
            }
            filterContext.Result = new RedirectResult("/Home/UnAuthorizeAccess");
            return;

        }
        public BaseUserRigths GetUserRigths(int FormId)
        {
            var baseUserRigths = new BaseUserRigths();
            var menuMaster = JsonConvert.DeserializeObject<List<MenuMaster>>(SessionUtility.UserMenu);
            var allowRigth = menuMaster.Where(x => x.FormId == FormId).FirstOrDefault();
            if (allowRigth != null)
            {
                baseUserRigths.AllowDelete = allowRigth.AllowDelete;
                baseUserRigths.AllowAdd = allowRigth.AllowAdd;
                baseUserRigths.AllowEdit = allowRigth.AllowEdit;
                return baseUserRigths;
            }
            return new BaseUserRigths();
        }
    }
}
    