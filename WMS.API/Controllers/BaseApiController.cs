using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Net;
using WMS.BLL.Common;
using WMS.BLL.Master;
using WMS.Helper;
using WMS.Model;
using WMS.Repository;

namespace WMS.API.Controllers
{
    [ApiController]
    [Authorize]
    public abstract class BaseApiController : ControllerBase
    {
        protected decimal CurrentFormId =>
            HttpContext?.Items["CurrentFormId"] is decimal formId ? formId : 0;

        protected decimal RequestUserMasterId =>
            decimal.TryParse(Request?.Query["userMasterId"].FirstOrDefault(), out var uid) ? uid : 0;

        protected int GetFinancialYear()
        {
            var year = new BLLFinancialYear();
            var currentFinancialYear = year.GetFinancialYear();
            return currentFinancialYear ?? DateTime.Now.Year;
        }

        protected int GetFinancialYearDatewise(string documentDate)
        {
            var dt = Convert.ToDateTime(documentDate);
            return dt.Month < 4 ? dt.Year - 1 : dt.Year;
        }

        protected string AutoGenerateMasterCode(short formId)
        {
            var statusCode = new BLLCommonAttribute().AutoGenerateCode(formId);
            if (statusCode.Code == (int)HttpStatusCode.OK)
            {
                return Convert.ToString(statusCode.Data) ?? string.Empty;
            }
            return string.Empty;
        }

        protected IActionResult FromStatusCode(StatusCode statusCode)
        {
            return Ok(statusCode);
        }

        protected IActionResult FromGetByIdWithValidation(StatusCode statusCode, decimal id)
        {
            bool isViewOnly = false;
            string message = statusCode.Message;

            if (id > 0 && statusCode.Code == (int)HttpStatusCode.OK && statusCode.Data != null)
            {
                var ok = BLLAfterInsertUpdate.RunValidation(
                    new SqlDbConnection(),
                    Helpers.ConnectionString,
                    CurrentFormId,
                    id,
                    "GET",
                    RequestUserMasterId,
                    string.Empty,
                    out string validationMessage);

                if (!ok)
                {
                    isViewOnly = true;
                    message = validationMessage;
                }
            }

            return Ok(new
            {
                code = statusCode.Code,
                data = statusCode.Data,
                message,
                error = statusCode.Error,
                isViewOnly
            });
        }
    }
}
