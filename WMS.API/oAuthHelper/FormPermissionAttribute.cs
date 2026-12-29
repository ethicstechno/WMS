using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;
using System.Net;
using WMS.API.Services;
using WMS.BLL.Master;
using WMS.Helper;
using WMS.Model.Master;

namespace WMS.API.oAuthHelper
{
    /// <summary>
    /// Enforces live WMS Menu/Role rights strictly using the request's formId (no fallback/cache).
    /// </summary>
    [AttributeUsage(AttributeTargets.Class | AttributeTargets.Method, AllowMultiple = true)]
    public class FormPermissionAttribute : Attribute, IActionFilter
    {
        private readonly FormMode[] _requiredPermissions;

        public FormPermissionAttribute(params FormMode[] requiredPermissions)
        {
            _requiredPermissions = requiredPermissions;
        }

        public void OnActionExecuting(ActionExecutingContext context)
        {
            var currentUser = context.HttpContext.RequestServices.GetService<ICurrentUserService>();

            if (currentUser == null || currentUser.UserMasterId <= 0)
            {
                context.Result = new UnauthorizedObjectResult(new
                {
                    code = 401,
                    message = "SESSION_EXPIRED",
                    detail = "Please login again."
                });
                return;
            }

            var rawFormId = context.HttpContext.Request.Query["formId"].FirstOrDefault();
            if (!decimal.TryParse(rawFormId, out decimal reqFormId) || reqFormId <= 0)
            {
                context.Result = new BadRequestObjectResult(new
                {
                    code = 400,
                    message = "formId is required."
                });
                return;
            }

            List<MenuMaster>? menus = null;
            var bllMenu = new BLLMenuMaster();
            var result = bllMenu.GetMenuByUserId(currentUser.UserRoleId);
            if (result.Code == (int)HttpStatusCode.OK)
            {
                menus = result.Data as List<MenuMaster> ?? new List<MenuMaster>();
            }

            var right = menus?.FirstOrDefault(x => x.FormId == reqFormId);
            if (right == null || !right.AllowRights)
            {
                context.Result = new ObjectResult(new
                {
                    code = 403,
                    message = "FORBIDDEN",
                    detail = "You do not have permission to access this module."
                })
                { StatusCode = 403 };
                return;
            }

            // Store verified request FormId for Controllers / BLL / UserDefineValidation / UserDefineEvent
            context.HttpContext.Items["CurrentFormId"] = reqFormId;

            if (_requiredPermissions.Length == 0)
            {
                return;
            }

            bool allowed = _requiredPermissions.Any(p => p switch
            {
                FormMode.AllowAdd => right.AllowAdd,
                FormMode.AllowEdit => right.AllowEdit,
                FormMode.AllowDelete => right.AllowDelete,
                FormMode.AllowView => right.AllowView || right.AllowRights,
                _ => right.AllowRights
            });

            if (!allowed)
            {
                context.Result = new ObjectResult(new
                {
                    code = 403,
                    message = "FORBIDDEN",
                    detail = "You do not have permission to perform this action."
                })
                { StatusCode = 403 };
            }
        }

        public void OnActionExecuted(ActionExecutedContext context)
        {
        }
    }
}
