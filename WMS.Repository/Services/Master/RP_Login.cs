using System;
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
    public class RP_Login : IRP_Login
    {
        private readonly SqlDbConnection context;
        public RP_Login()
        {
            context = new SqlDbConnection();
        }
        public RP_Login(SqlDbConnection _context)
        {
            context = _context;
        }

        public UserMaster CheckUser(string username, string password, string connecionString)
        {
            try
            {

                DataTable dtUser = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_CheckUser";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@username", username);
                parameter.AddParam("@password", password);
                context.FillDataTable(connecionString, dtUser, parameter);
                return dtUser.ConvertToModel<UserMaster>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }

            return new UserMaster();
        }
        public UserMasters GetUserID(string userName, string connecionString)
        {
            try
            {
                DataTable dtCompanyMaster = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_UserIdGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@userName", userName);
                context.FillDataTable(connecionString, dtCompanyMaster, parameter);
                return dtCompanyMaster.ConvertToModel<UserMasters>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return new UserMasters();
        }
    }
}
