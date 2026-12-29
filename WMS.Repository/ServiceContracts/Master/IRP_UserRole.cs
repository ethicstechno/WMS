using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using WMS.Model.Master;

namespace WMS.Repository.ServiceContracts.Master
{
    public interface IRP_UserRole
    {
        List<UserRole> Get(string connectionString);
        UserRole GetUserRoleById(decimal userRoleId, string connecionString);
        decimal InsertUpdate(UserRole userRole, string connectionString, SqlDbConnection dbContext);
        decimal InsertUpdate(UserRoleDetails userRoleDetails, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null);
        bool Delete(decimal userRoleId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null);
        bool DeleteAllUserRoleDetails(decimal userRoleId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null);
    }
}
