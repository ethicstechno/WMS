using System;
using System.Collections;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using WMS.Helper;
using WMS.Model.Master;
using WMS.Repository.ServiceContracts.Master;

namespace WMS.Repository.Services.Master
{
    public class RP_UserRole : IRP_UserRole
    {
        private readonly SqlDbConnection context;
        public RP_UserRole()
        {
            context = new SqlDbConnection();
        }
        public RP_UserRole(SqlDbConnection _context)
        {
            context = _context;
        }
        public bool Delete(decimal userRoleId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            bool returnValue = false;
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_UserRoleDelete";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@userRoleId", userRoleId, DbType.Decimal);
                if (actionByUserMasterId.HasValue && actionByUserMasterId.Value > 0)
                    parameter.AddParam("@actionByUserMasterId", actionByUserMasterId.Value, DbType.Int64);
                parameter.AddParam("@returnValue", 0, DbType.Boolean, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    returnValue = Convert.ToBoolean(arrayList[0]);
                }
            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);
                returnValue = false;
            }
            return returnValue;
        }
        public bool DeleteAllUserRoleDetails(decimal userRoleId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            bool returnValue = false;
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_UserRoleDetailsDelete";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@userRoleId", userRoleId, DbType.Decimal);
                if (actionByUserMasterId.HasValue && actionByUserMasterId.Value > 0)
                    parameter.AddParam("@actionByUserMasterId", actionByUserMasterId.Value, DbType.Int64);
                parameter.AddParam("@returnValue", 0, DbType.Boolean, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    returnValue = Convert.ToBoolean(arrayList[0]);
                }
            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);
                returnValue = false;
            }
            return returnValue;
        }
        public List<UserRole> Get(string connectionString)
        {
            try
            {
                DataTable dtCompanyMaster = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_UserRoleGet";
                parameter.CommandType = CommandType.StoredProcedure;
                context.FillDataTable(connectionString, dtCompanyMaster, parameter);
                return dtCompanyMaster.ConvertToList<UserRole>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return new List<UserRole>();
        }
        public UserRole GetUserRoleById(decimal userRoleId, string connecionString)
        {
            try
            {
                DataTable dtCompanyMaster = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_UserRoleObj";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@userRoleId", userRoleId);
                context.FillDataTable(connecionString, dtCompanyMaster, parameter);
                return dtCompanyMaster.ConvertToModel<UserRole>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return new UserRole();
        }
        public decimal InsertUpdate(UserRole userRole, string connectionString, SqlDbConnection dbContext)
        {
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_UserRoleInsertUpdate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@userRoleId", userRole.UserRoleId, DbType.Decimal);
                parameter.AddParam("@userRoleName", userRole.UserRoleName);
                parameter.AddParam("@deactivated", userRole.DeActivated, DbType.Boolean);
                parameter.AddParam("@entryUserMasterId", userRole.EntryUserMasterId, DbType.Decimal);
                parameter.AddParam("@entryVersion", userRole.EntryVersion);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    userRole.UserRoleId = Convert.ToDecimal(arrayList[0]);
                }
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return userRole.UserRoleId;
        }
        public decimal InsertUpdate(UserRoleDetails userRole, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_UserRoleDetailsInsertUpdate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@userRoleDetailsId", userRole.UserRoleDetailsId, DbType.Decimal);
                parameter.AddParam("@userRoleId", userRole.UserRoleId, DbType.Decimal);
                parameter.AddParam("@formId", userRole.FormId, DbType.Decimal);
                parameter.AddParam("@allowRights", userRole.AllowRights, DbType.Boolean);
                parameter.AddParam("@allowAdd", userRole.AllowAdd, DbType.Boolean);
                parameter.AddParam("@allowEdit", userRole.AllowEdit, DbType.Boolean);
                parameter.AddParam("@allowDelete", userRole.AllowDelete, DbType.Boolean);
                parameter.AddParam("@allowView", userRole.AllowView, DbType.Boolean);
                parameter.AddParam("@menuType", userRole.MenuType, DbType.Boolean);
                if (actionByUserMasterId.HasValue && actionByUserMasterId.Value > 0)
                    parameter.AddParam("@actionByUserMasterId", actionByUserMasterId.Value, DbType.Int64);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    userRole.UserRoleDetailsId = Convert.ToDecimal(arrayList[0]);
                }
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return userRole.UserRoleDetailsId;
        }
    }
}
