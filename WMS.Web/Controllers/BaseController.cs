using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;
using Newtonsoft.Json;
using System.Net;
using System.Reflection;
using WMS.BLL.Common;
using WMS.BLL.Master;
using WMS.Helper;
using WMS.Model;
using WMS.Model.Master;
using WMS.Web.Controllers.Authorize;
using WMS.Web.Models;

namespace WMS.Web.Controllers
{
    //[Authorize]
    public class BaseController : Controller
    {

        private IHttpContextAccessor _httpContextAccessor;
        private ISession _session;// => _httpContextAccessor.HttpContext.Session;
        private string _menuType;

        private BaseUserRigths baseUserRigths;
        public BaseController(IHttpContextAccessor httpContextAccessor)
        {
            this._httpContextAccessor = httpContextAccessor;
            this._session = _httpContextAccessor.HttpContext.Session;
            
            this.YearId = this.GetFinancialYear();
        }
        public BaseController()
        {
           this.YearId = this.GetFinancialYear();
        }

        private FormMode _currentFormMode = FormMode.None;
        private short _formId;
        public short FormId
        {
            get { return _formId; }
            set { 
                
                _formId = value;
                string reportName = string.Format("{0}_{1}", value, Enum.GetName(typeof(FormModeId), _formId));
                if (string.IsNullOrEmpty(Enum.GetName(typeof(FormModeId), _formId)))
                {
                    reportName = string.Format("{0}_{1}", value, Enum.GetName(typeof(ReportName), _formId));
                }
                SessionUtility.FormID = value.ToString();
                //SessionUtility.ReportName = reportName;
                //_httpContextAccessor.HttpContext.Session.SetString("ReportName", reportName);
            }
        }
        private string _masterCode;
        public string MasterCode { get { return _masterCode; } set { _masterCode = value; } }

        private string _tableName;
        public string TableName { get { return _tableName; } set { _tableName = value;} }

        private int _yearId;
        public int YearId { get { return _yearId; } set {
                _yearId= value;
            } 
        }

        public ISession Session { get { return _httpContextAccessor.HttpContext.Session; } set { _session = value; } }
        public IHttpContextAccessor HttpContextAccessor { get { return _httpContextAccessor; } set { _httpContextAccessor = value; } }

        //public decimal UserMasterID { get { return _session.GetInt32("UserMasterId").ToString().ToDecimal(); } }
        public decimal UserMasterID { get { return SessionUtility.UserMasterId.ToDecimal(); } }
        public decimal CompanyMasterId { get { return SessionUtility.CompanyMasterId.ToDecimal(); } }
        public string CompanyName { get { return SessionUtility.CompanyMasterId.ToString(); } }
        public decimal BranchGodownMasterId { get { return SessionUtility.BranchGodownMasterId.ToDecimal(); } }

        public string BranchGodownName { get { return SessionUtility.BranchGodownMasterId.ToString(); } }
        public decimal GodownMasterId { get { return SessionUtility.GodownMasterId.ToDecimal(); } }
        public string GodownName { get { return SessionUtility.GodownName.ToString(); } }
        public string MenuType { get { return _menuType; } set { _menuType = value; } }

        private int GetFinancialYear()
        {
            BLLFinancialYear year = new BLLFinancialYear();
            var currentFinacialYear = year.GetFinancialYear();
            _yearId = currentFinacialYear.HasValue ? currentFinacialYear.Value : DateTime.Now.Year;
            this.YearId = _yearId;
            return this.YearId;
        }
        public int GetFinancialYearDatewise(string DocumentDate)
        {
            int year = 0;
            year = Convert.ToDateTime(DocumentDate).Month < 4 ?  Convert.ToDateTime(DocumentDate).Year - 1 : Convert.ToDateTime(DocumentDate).Year;
            return year;
        }
        public BaseUserRigths UserRigths
        {
            get { return baseUserRigths; }
            set { baseUserRigths = value; }
        }
        public BaseUserRigths GetUserRigths(int FormId,string reportName = "")
        {
            var baseUserRigths = new BaseUserRigths();
            var menuMaster = JsonConvert.DeserializeObject<List<MenuMaster>>(SessionUtility.UserMenu);
            var allowRigth = menuMaster.Where(x=>(x.FormId == FormId && this.MenuType == "M") || (x.MenuText == reportName && this.MenuType=="R")).FirstOrDefault();
            if (allowRigth != null)
            {
                baseUserRigths.AllowDelete = allowRigth.AllowDelete;
                baseUserRigths.AllowAdd = allowRigth.AllowAdd;
                baseUserRigths.AllowEdit = allowRigth.AllowEdit;
                baseUserRigths.AllowView = allowRigth.AllowView;
                baseUserRigths.AllowRights = allowRigth.AllowRights;
                
                this.baseUserRigths = baseUserRigths;
                ViewBag.AllowDelete = allowRigth.AllowDelete;
                ViewBag.AllowAdd = allowRigth.AllowAdd;
                ViewBag.AllowEdit = allowRigth.AllowEdit;
                ViewBag.AllowView = allowRigth.AllowView;
                ViewBag.AllowRights = allowRigth?.AllowRights;
                //ViewBag.AllowDelete = false;
                //ViewBag.AllowAdd = false;
                //ViewBag.AllowEdit = false;
                //ViewBag.AllowView = false;
                return this.baseUserRigths;
            }
            return new BaseUserRigths();
        }
        

        public override void OnActionExecuted(ActionExecutedContext context)
        {
            string userMasterId = context.HttpContext.Session.GetString("UserMasterId");
            if (string.IsNullOrEmpty(userMasterId))
            {
                context.Result = new RedirectResult("/");
                return;
            }
            //_httpContextAccessor.HttpContext.Session.SetString("MenuType", "M");
            if(context.HttpContext.Request.RouteValues.Keys.Where(x=>x == "type").Any() && !context.HttpContext.Request.RouteValues.Values.Where(x => x.ToString().ToLower() == "report").Any())
            {
                string type = context.HttpContext.GetRouteValue("type").ToString();
                if (!string.IsNullOrEmpty(type))
                {
                    type = type.Replace(" ", "");
                    this.FormId = (short)type.ToEnumValue<FormModeId>();
                    //_httpContextAccessor.HttpContext.Session.SetString("MenuType", "R");
                }
                //SessionUtility.Session = _httpContextAccessor.HttpContext.Session;
            }
            this.MenuType = "M";
            string reportName = string.Empty;
            if(context.HttpContext.Request.RouteValues.Values.Where(x => x.ToString().ToLower() == "report").Any())
            {
                if(context.HttpContext.Request.RouteValues.Keys.Where(x => x == "type").Any())
                { 
                    reportName = context.HttpContext.GetRouteValue("type").ToString();
                }
                this.MenuType = "R";
            }
           // SessionUtility.UserMenu = context.HttpContext.Session.GetString("UserMenu");
            SessionUtility.UserMasterId = context.HttpContext.Session.GetString("UserMasterId");
            if((context.HttpContext.Request.RouteValues.Values.Where(x => x.ToString().ToLower() == "report").Any() || 
                context.HttpContext.Request.RouteValues.Values.Where(x => x.ToString().ToLower() == "productionreceipt").Any())
                &&
                (context.HttpContext.Request.RouteValues.Values.Where(x => x.ToString().ToLower() == "getdetails").Any() ||
                context.HttpContext.Request.RouteValues.Values.Where(x => x.ToString().ToLower() == "edit").Any())
                )
               
            {
                base.OnActionExecuted(context);
                return;
            }
            var rigths = GetUserRigths(SessionUtility.FormID.ToInt(), reportName);
            if (!rigths.AllowRights && !context.HttpContext.Request.RouteValues.Values.Where(x => x.ToString().ToLower() == "home").Any())
            {
                context.Result = new RedirectResult("/Home/UnAuthorizeAccess");
                return;
            }
            base.OnActionExecuted(context);
        }
        public void AutoGenerateCode()
        {
            try
            {
                StatusCode statusCode = new BLLCommonAttribute().AutoGenerateCode(this.FormId);
                if (statusCode.Code == (int)HttpStatusCode.OK)
                {
                    _masterCode = Convert.ToString(statusCode.Data);
                }
                else
                {
                   // this.ShowMessage("Error Code : " + statusCode.Error.Code + "\n" + statusCode.Error.Message);
                }
            }
            catch (Exception)
            {
                throw;
            }
        }
    }
}
