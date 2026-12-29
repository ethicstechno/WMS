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
    public class RP_UserMaster : IRP_UserMaster
    {
        private readonly SqlDbConnection context;
        public RP_UserMaster()
        {
            context = new SqlDbConnection();
        }
        public RP_UserMaster(SqlDbConnection _context)
        {
            context = _context;
        }
        public List<UserMaster> Get(string connectionString)
        {
            try
            {
                DataTable dtUserMaster = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_UserMasterGet";
                parameter.CommandType = CommandType.StoredProcedure;
                context.FillDataTable(connectionString, dtUserMaster, parameter);
                return dtUserMaster.ConvertToList<UserMaster>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return new List<UserMaster>();
        }
        public UserMaster GetUserObj(decimal userMasterId, string connecionString)
        {
            try
            {
                DataTable dtUser = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_UserMasterObj";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@userMasterId", userMasterId, DbType.Decimal);
                context.FillDataTable(connecionString, dtUser, parameter);
                return dtUser.ConvertToModel<UserMaster>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return new UserMaster();
        }
        public decimal InsertUpdate(UserMaster userMaster, string connectionString, SqlDbConnection dbContext)
        {
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_UserMasterInsertUpdate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@userMasterId", userMaster.UserMasterId, DbType.Decimal);
                parameter.AddParam("@userRoleId", userMaster.UserRoleId);
                parameter.AddParam("@username", userMaster.UserName);
                parameter.AddParam("@password", userMaster.Password);
                parameter.AddParam("@accountMasterId", userMaster.AccountMasterId, DbType.Decimal);
                parameter.AddParam("@companyMasterId", userMaster.CompanyMasterId, DbType.Decimal);
                parameter.AddParam("@branchGodownMasterId", userMaster.BranchGodownMasterId, DbType.Decimal);
                parameter.AddParam("@godownMasterId", userMaster.GodownMasterId, DbType.Decimal);
                parameter.AddParam("@restrictedDivisionMasterId", (string.IsNullOrEmpty(userMaster.RestrictedDivisionMasterId) ? "0" : userMaster.RestrictedDivisionMasterId), DbType.Decimal);
                parameter.AddParam("@entryUserMasterId", userMaster.EntryUserMasterId, DbType.Decimal);
                parameter.AddParam("@entryVersion", userMaster.EntryVersion);
                parameter.AddParam("@deActivated", userMaster.DeActivated);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    userMaster.UserMasterId = Convert.ToDecimal(arrayList[0]);
                }
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return userMaster.UserMasterId;
        }
        public bool Delete(decimal userMasterId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            bool returnValue = false;
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_UserMasterDelete";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@userMasterId", userMasterId, DbType.Decimal);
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
        public bool ChangePassword(decimal userMasterId, string newPassword, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            bool returnValue = false;
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_UserChangePassword";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@userMasterId", userMasterId, DbType.Decimal);
                parameter.AddParam("@newPassword", newPassword);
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
        public bool ChangeProfile(decimal userMasterId,string profilePic, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            bool returnValue = false;
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_UserChangeProfile";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@userMasterId", userMasterId, DbType.Decimal);
                parameter.AddParam("@profilePic", profilePic);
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

    }
}
