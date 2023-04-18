using Newtonsoft.Json;
using System.Net;
using System.Text;
using WMS.Helper;
using WMS.Model.Master;

namespace WMS.Web.Models
{
    public static class CreateMenuFile
    {
        public static void WriteFileMenu(string menuContent,decimal userMasterId)
        {
            try
            {
                var filePath = "~/Menu/";//_MenuBar" + SessionUtility.UserMasterId + ".cshtml";
                var filemenu = Path.Combine(Helpers.hostingEnvironment.WebRootPath, filePath);
                if (!Directory.Exists(filemenu.Replace("~/", "/")))
                {
                    Directory.CreateDirectory(filemenu.Replace("~/", "/"));
                }
                filePath = String.Format(filePath + "_MenuBar" + userMasterId + ".cshtml");
                string path = Path.Combine(Helpers.hostingEnvironment.WebRootPath, filePath).Replace("~/", "/"); ;
                if (System.IO.File.Exists(path.Replace("~/", "/")))
                {
                    System.IO.File.Delete(path.Replace("~/", "/"));
                }
                var bytes = Encoding.UTF8.GetBytes(menuContent);
                using (var fs = new FileStream(path.Replace("~/", "/"), FileMode.OpenOrCreate))
                {
                    fs.Write(bytes, 0, bytes.Length);
                    fs.Flush();
                }
            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);

            }


        }
        public static string AddTopMenuItems(string menuContent)
        {
            string pnlMenu = "";

            pnlMenu += "<ul class='sidebar-menu tree' data-widget='tree'>";
            var menuData = JsonConvert.DeserializeObject<List<MenuMaster>>(menuContent);
            foreach (var item in menuData.Where(d => d.ParentId == 1).OrderBy(o => o.DisplayRank).ToList())
            {
                List<MenuMaster> menuList = menuData.Where(d => d.ParentId == item.FormId && d.HasAccess).OrderBy(o => o.DisplayRank).ToList();
                if (menuList.Count <= 0) continue;
                if (menuData.Any(d => d.ParentId == item.FormId))
                {
                    pnlMenu += "<li class='treeview'>";
                    pnlMenu += $"<a href='{(!string.IsNullOrWhiteSpace(item.Controller) ? SessionUtility.GetActionUrl(item.Action, item.Controller) : "javascript:void(0)") }'>"
                               + $"<i class='" + (!string.IsNullOrWhiteSpace(item.Class) ? item.Class : "fa fa-link")
                               + $"'></i> <span>{ item.MenuText }</span><span class='pull-right-container'>"
                               + "<i class='fa fa-angle-left  pull-right'></i> </span> </a>";
                    pnlMenu += AddChildMenuItems(menuData, item.FormId,item.MenuType);
                    pnlMenu += "</li>";
                }
                else
                {
                    pnlMenu += $"<li><a href='{(!string.IsNullOrWhiteSpace(item.Controller) ? SessionUtility.GetActionUrl(item.Action, item.Controller) : "") }'>"
                               + "<i class='" + (!string.IsNullOrWhiteSpace(item.Class) ? item.Class : "fa fa-arrow-circle-o-right") + $"'></i><span>{ item.MenuText}</span></a></li>";

                }
            }
            //pnlMenu += "<li class='treeview'>";
            //pnlMenu += $"<a href='javascript:void(0)'><i class='fa fa-user-secret'></i> <span>Report</span><span class='pull-right-container'>"
            //           + $"<i class='fa fa-angle-left pull-right'></i> </span> </a>";
            //pnlMenu += GetReport();
            //pnlMenu += "</li>";
            pnlMenu += "</ul>";
            return pnlMenu;
        }
        //private static string GetReport()
        //{
        //    string pnlMenu = "";
        //    BLLReport bLLReport = new BLLReport();
        //    try
        //    {
        //        var status = bLLReport.GetReport("%");
        //        if(status.Code== (int)HttpStatusCode.OK && (status.Data as List<ReportMaster>).Count > 0)
        //        {
        //            pnlMenu += "<ul class='treeview-menu'>";
        //            var report = status.Data as List<ReportMaster>;
        //            foreach (var item in report)
        //            {
        //                pnlMenu += $"<li><a href='{SessionUtility.GetActionUrl(item.ReportName, "Report")}'>"
        //                       + $"<i class='fa fa-circle-o"
        //                      + $"'></i><span>{item.ReportName}</span></a></li>";
        //            }
        //            pnlMenu += "</ul>";
        //        }
        //    }
        //    catch (Exception e)
        //    {
        //        ExceptionLog.WriteErrorLog(e);
        //    }
        //    return pnlMenu;
        //}
        private static string AddChildMenuItems(List<MenuMaster> menuData, decimal parentMenuItem,string menuType)
        {
            string pnlMenu = "";
            List<MenuMaster> menuList = menuData.Where(d => d.ParentId == parentMenuItem && (d.MenuType == menuType || (d.Controller == "Report"))).OrderBy(o => o.DisplayRank).ToList();
            if (menuList.Count <= 0) return pnlMenu;
            pnlMenu += "<ul class='treeview-menu'>";
            foreach (MenuMaster u in menuList.Where(d=>d.HasAccess))
            {
                if (menuData.Any(d => d.ParentId>1 && d.ParentId == u.FormId && (d.MenuType == u.MenuType || d.MenuText == "Report")))
                {
                    pnlMenu += "<li class='treeview'>";
                    pnlMenu += $"<a href='{(!string.IsNullOrWhiteSpace(u.Controller) ? SessionUtility.GetActionUrl(u.Action, u.Controller) : "javascript:void(0)") }'>"
                               + $"<i class='" + (!string.IsNullOrWhiteSpace(u.Class) ? u.Class : "fa fa-arrow-circle-o-right")
                               + $"'></i> <span>{ u.MenuText }</span><span class='pull-right-container'> <i class='fa fa-angle-left pull-right'></i> </span> </a>";
                    pnlMenu += AddChildMenuItems(menuData, u.FormId,u.MenuType);
                    pnlMenu += "</li>";
                }
                else
                    pnlMenu += $"<li><a href='{(!string.IsNullOrWhiteSpace(u.Controller) ? SessionUtility.GetActionUrl(u.Action, u.Controller) : "") }'>"
                                + $"<i class='" + (!string.IsNullOrWhiteSpace(u.Class) ? u.Class : "fa fa-circle-o")
                               + $"'></i><span>{u.MenuText}</span></a></li>";
            }
            pnlMenu += "</ul>";
            return pnlMenu;
        }

    }
}
