using System;
using System.Collections;
using System.Data;
using WMS.Helper;
using WMS.Model.Global;
using WMS.Repository.ServiceContracts.Common;

namespace WMS.Repository.Services.Common
{
    public class RP_AfterInsertUpdate : IRP_AfterInsertUpdate
    {
        private readonly SqlDbConnection context;

        public RP_AfterInsertUpdate()
        {
            context = new SqlDbConnection();
        }

        public RP_AfterInsertUpdate(SqlDbConnection _context)
        {
            context = _context;
        }

        public bool UserDefineValidation(UserDefineRequest request, string connectionString, SqlDbConnection dbContext, out string errorMessage)
        {
            errorMessage = string.Empty;
            try
            {
                if (dbContext == null)
                    dbContext = context;

                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_UserDefineValidation";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@ReferenceFormId", request.ReferenceFormId, DbType.Int64);
                parameter.AddParam("@ReferenceId", request.ReferenceId, DbType.Int64);
                parameter.AddParam("@Actions", request.Actions ?? string.Empty);
                parameter.AddParam("@UserMasterId", request.UserMasterId, DbType.Int64);
                parameter.AddParam("@EntryVersion", request.EntryVersion ?? string.Empty);
                parameter.AddParam("@CreatedDeviceId", request.CreatedDeviceId ?? string.Empty);
                parameter.AddParam("@ReturnValue", 0, DbType.Int32, ParameterDirection.Output);

                ArrayList results = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (results != null && results.Count > 0)
                    return Convert.ToInt32(results[0]) == 1;

                return false;
            }
            catch (Exception ex)
            {
                errorMessage = ex.Message;
                return false;
            }
        }

        public bool UserDefineEvent(UserDefineRequest request, string connectionString, SqlDbConnection dbContext, out string errorMessage)
        {
            errorMessage = string.Empty;
            try
            {
                if (dbContext == null)
                    dbContext = context;

                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_UserDefineEvent";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@ReferenceFormId", request.ReferenceFormId, DbType.Int64);
                parameter.AddParam("@ReferenceId", request.ReferenceId, DbType.Int64);
                parameter.AddParam("@Actions", request.Actions ?? string.Empty);
                parameter.AddParam("@UserMasterId", request.UserMasterId, DbType.Int64);
                parameter.AddParam("@EntryVersion", request.EntryVersion ?? string.Empty);
                parameter.AddParam("@CreatedDeviceId", request.CreatedDeviceId ?? string.Empty);
                parameter.AddParam("@ReturnValue", 0, DbType.Int32, ParameterDirection.Output);

                ArrayList results = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (results != null && results.Count > 0)
                    return Convert.ToInt32(results[0]) == 1;

                return false;
            }
            catch (Exception ex)
            {
                errorMessage = ex.Message;
                ExceptionLog.WriteErrorLog(ex);
                return false;
            }
        }
    }
}
