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
    public class RP_MenuMaster : IRP_MenuMaster
    {
        private readonly SqlDbConnection context;
        public RP_MenuMaster()
        {
            context = new SqlDbConnection();
        }
        public RP_MenuMaster(SqlDbConnection _context)
        {
            context = _context;
        }
        public List<MenuMaster> Get(decimal userRoleId, string connectionString)
        {
            try
            {
                DataTable dtMenuMaster = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_MenuMasterGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@userRoleId", userRoleId , DbType.Decimal);
                context.FillDataTable(connectionString, dtMenuMaster, parameter);
                return dtMenuMaster.ConvertToList<MenuMaster>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return new List<MenuMaster>();
        }

        public List<UserRoleDetails> GetByUserRight(decimal userRoleId, string connectionString)
        {
            try
            {
                DataTable dtMenuMaster = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_MenuMasterGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@userRoleId", userRoleId, DbType.Decimal);
                context.FillDataTable(connectionString, dtMenuMaster, parameter);
                return dtMenuMaster.ConvertToList<UserRoleDetails>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return new List<UserRoleDetails>();
        }
    }
}
