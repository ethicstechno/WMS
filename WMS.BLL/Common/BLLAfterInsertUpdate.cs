using System;
using System.Data;
using System.Net;
using System.Threading.Tasks;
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

        public static void ExecuteUserDefineEventIsolated(
            string connectionString,
            decimal formId,
            decimal referenceId,
            string actions,
            decimal userMasterId,
            string entryVersion)
        {
            _ = Task.Run(() =>
            {
                var eventContext = new SqlDbConnection();
                bool transactionStarted = false;
                try
                {
                    eventContext.BeginTransaction(connectionString, IsolationLevel.ReadCommitted);
                    transactionStarted = true;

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

                    bool result = rp.UserDefineEvent(req, connectionString, eventContext, out string errorMessage);
                    if (result)
                    {
                        eventContext.CommitTransaction();
                        transactionStarted = false;
                    }
                    else
                    {
                        eventContext.RollbackTransaction();
                        transactionStarted = false;
                        if (!string.IsNullOrWhiteSpace(errorMessage))
                        {
                            ExceptionLog.WriteErrorLog(new Exception($"WMS_UserDefineEvent failed ({actions}, FormId={formId}, RefId={referenceId}): {errorMessage}"));
                        }
                    }
                }
                catch (Exception ex)
                {
                    if (transactionStarted)
                    {
                        try { eventContext.RollbackTransaction(); } catch (Exception rollbackEx) { ExceptionLog.WriteErrorLog(rollbackEx); }
                    }
                    ExceptionLog.WriteErrorLog(ex);
                }
            });
        }
    }
}
