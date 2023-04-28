using Microsoft.AspNetCore.Mvc;
using Newtonsoft.Json;
using WMS.Model.Master;

namespace WMS.Web.Models
{
    public class SessionUtility
    {
        private static IHttpContextAccessor _httpContextAccessor;
        private static ISession _session;// => _httpContextAccessor.HttpContext.Session;

        public SessionUtility(IHttpContextAccessor httpContextAccessor)
        {
            _httpContextAccessor= httpContextAccessor;
            _session = _httpContextAccessor.HttpContext.Session;
            Session = _httpContextAccessor.HttpContext.Session;
        }
        public static ISession Session { get { return _session; } set { _session = value; } }
        private static string GetFromSession(string key)
        {
            string returnValue = "";
            if (Session != null)
                returnValue = Session.GetString(key);
            return returnValue;
        }
        public static string UserMasterId
        {
            get { return GetFromSession("UserMasterId"); }
            set { 
                _httpContextAccessor.HttpContext.Session.SetString("UserMasterId", value);
                Session = _httpContextAccessor.HttpContext.Session;
            }
        }

        public static string CompanyMasterId
        {
            get { return GetFromSession("CompanyMasterId"); }
            set
            {
                _httpContextAccessor.HttpContext.Session.SetString("CompanyMasterId", value);
                Session = _httpContextAccessor.HttpContext.Session;
            }
        }
        public static string CompanyName
        {
            get { return GetFromSession("CompanyName"); }
            set
            {
                _httpContextAccessor.HttpContext.Session.SetString("CompanyName", value);
                Session = _httpContextAccessor.HttpContext.Session;
            }
        }

        public static string BranchGodownMasterId
        {
            get { return GetFromSession("BranchGodownMasterId"); }
            set
            {
                _httpContextAccessor.HttpContext.Session.SetString("BranchGodownMasterId", value);
                Session = _httpContextAccessor.HttpContext.Session;
            }
        }
        public static string BranchGodownName
        {
            get { return GetFromSession("BranchGodownName"); }
            set
            {
                _httpContextAccessor.HttpContext.Session.SetString("BranchGodownName", value);
                Session = _httpContextAccessor.HttpContext.Session;
            }
        }

        public static string GodownMasterId
        {
            get { return GetFromSession("GodownMasterId"); }
            set
            {
                _httpContextAccessor.HttpContext.Session.SetString("GodownMasterId", value);
                Session = _httpContextAccessor.HttpContext.Session;
            }
        }
        public static string GodownName
        {
            get { return GetFromSession("GodownName"); }
            set
            {
                _httpContextAccessor.HttpContext.Session.SetString("GodownName", value);
                Session = _httpContextAccessor.HttpContext.Session;
            }
        }
        public static string UserMenu
        {
            get { return GetFromSession("UserMenu"); }
            set {
                _httpContextAccessor.HttpContext.Session.SetString("UserMenu", value);
                Session = _httpContextAccessor.HttpContext.Session;
                //_session = _httpContextAccessor.HttpContext.Session;
            }

        }

        public static string GetActionUrl(string actionname, string controller, object parameters = null)
        {
            string url = "/";
            url += controller;
            if(!string.IsNullOrEmpty(actionname) && actionname.ToLower()!="index")
            {
                url += "/"+actionname;
            }
            return url;
        }

        public static string HtmlContent
        {
            get { return GetFromSession("htmlContent"); }
            set {
                _httpContextAccessor.HttpContext.Session.SetString("htmlContent", value);
                Session = _httpContextAccessor.HttpContext.Session;
            }
        }
        public static string ReportName
        {
            get { return GetFromSession("ReportName"); }
            set
            {
                _httpContextAccessor.HttpContext.Session.SetString("ReportName", value);
                Session = _httpContextAccessor.HttpContext.Session;
            }
        }
        public static string FormID
        {
            get { return GetFromSession("FormID"); }
            set
            {
                _httpContextAccessor.HttpContext.Session.SetString("FormID", value);
                Session = _httpContextAccessor.HttpContext.Session;
            }
        }
    }
}
