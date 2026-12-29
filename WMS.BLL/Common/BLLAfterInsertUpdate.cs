using System;
using System.Net;
using WMS.Helper;
using WMS.Model;
using WMS.Model.Global;
using WMS.Repository;
using WMS.Repository.ServiceContracts.Common;
using WMS.Repository.Services.Common;

namespace WMS.BLL.Common
{
    public class BLLAfterInsertUpdate
    {
        private readonly string connectionString;
        private readonly IRP_AfterInsertUpdate rpAfterInsertUpdate;

        public BLLAfterInsertUpdate()
        {
            connectionString = Helpers.ConnectionString;
            rpAfterInsertUpdate = new RP_AfterInsertUpdate();
        }

        public StatusCode UserDefineValidation(UserDefineRequest request)
        {
            var status = new StatusCode();
            try
            {
                var context = new SqlDbConnection();
                bool result = rpAfterInsertUpdate.UserDefineValidation(request, connectionString, context, out string validationMessage);
                status.Data = result;
                status.Code = result ? (int)HttpStatusCode.OK : (int)HttpStatusCode.NotAcceptable;
                status.Message = result ? "User defined validation check passed." : validationMessage;
            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);
                status.Code = (int)HttpStatusCode.InternalServerError;
                status.Message = ex.Message;
            }
            return status;
        }

        public StatusCode UserDefineEvent(UserDefineRequest request)
        {
            var status = new StatusCode();
            try
            {
                var context = new SqlDbConnection();
                bool result = rpAfterInsertUpdate.UserDefineEvent(request, connectionString, context, out string errorMessage);
                status.Data = result;
                status.Code = result ? (int)HttpStatusCode.OK : (int)HttpStatusCode.InternalServerError;
                status.Message = result ? "User defined event executed." : errorMessage;
            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);
                status.Code = (int)HttpStatusCode.InternalServerError;
                status.Message = ex.Message;
            }
            return status;
        }

        public static bool RunValidation(
            SqlDbConnection context,
            string connectionString,
            decimal formId,
            decimal referenceId,
            string actions,
            decimal userMasterId,
            string entryVersion,
            out string validationMessage)
        {
            var rp = new RP_AfterInsertUpdate(context);
            var req = new UserDefineRequest
            {
                ReferenceFormId = formId,
                ReferenceId = referenceId,
                Actions = actions,
                UserMasterId = userMasterId,
                EntryVersion = entryVersion ?? string.Empty,
                CreatedDeviceId = string.Empty
            };
            return rp.UserDefineValidation(req, connectionString, context, out validationMessage);
        }

        public static void RunEvent(
            string connectionString,
            decimal formId,
            decimal referenceId,
            string actions,
            decimal userMasterId,
            string entryVersion)
        {
            try
            {
                var eventContext = new SqlDbConnection();
                var rp = new RP_AfterInsertUpdate(eventContext);
                var req = new UserDefineRequest
                {
                    ReferenceFormId = formId,
                    ReferenceId = referenceId,
                    Actions = actions,
                    UserMasterId = userMasterId,
                    EntryVersion = entryVersion ?? string.Empty,
                    CreatedDeviceId = string.Empty
                };
                rp.UserDefineEvent(req, connectionString, eventContext, out _);
            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);
            }
        }
    }
}
