using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;
using WMS.Helper;

namespace WMS.API.oAuthHelper
{
    public class GlobalErrorLoggingFilter : IActionFilter
    {
        public void OnActionExecuting(ActionExecutingContext context)
        {
        }

        public void OnActionExecuted(ActionExecutedContext context)
        {
            if (context.Exception != null)
            {
                ExceptionLog.WriteErrorLog(context.Exception);
                return;
            }

            if (context.Result is ObjectResult objResult && objResult.Value != null)
            {
                var valueType = objResult.Value.GetType();
                int code = 0;
                string message = string.Empty;
                string errorMsg = string.Empty;

                try
                {
                    var codeProp = valueType.GetProperty("Code");
                    if (codeProp != null)
                    {
                        code = Convert.ToInt32(codeProp.GetValue(objResult.Value));
                    }

                    var msgProp = valueType.GetProperty("Message");
                    if (msgProp != null)
                    {
                        message = msgProp.GetValue(objResult.Value)?.ToString() ?? string.Empty;
                    }

                    var errorProp = valueType.GetProperty("Error");
                    if (errorProp != null)
                    {
                        var errorObj = errorProp.GetValue(objResult.Value);
                        if (errorObj != null)
                        {
                            var errMsgProp = errorObj.GetType().GetProperty("Message");
                            if (errMsgProp != null)
                            {
                                errorMsg = errMsgProp.GetValue(errorObj)?.ToString() ?? string.Empty;
                            }
                        }
                    }
                }
                catch
                {
                    // Ignore reflection errors
                }

                if (code == 500)
                {
                    var controllerName = context.RouteData.Values["controller"]?.ToString() ?? "UnknownController";
                    var actionName = context.RouteData.Values["action"]?.ToString() ?? "UnknownAction";
                    ExceptionLog.WriteWarninglog(
                        $"[API Handled Error 500] Message: {message}. Details: {errorMsg}",
                        controllerName,
                        actionName);
                }
            }
        }
    }
}
