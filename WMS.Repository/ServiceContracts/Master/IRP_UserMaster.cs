using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using WMS.Model.Master;

namespace WMS.Repository.ServiceContracts.Master
{
    public interface IRP_UserMaster
    {
        List<UserMaster> Get(string connectionString);
        UserMaster GetUserObj(decimal userMasterId, string connecionString);
        decimal InsertUpdate(UserMaster userMaster, string connectionString, SqlDbConnection dbContext);
        bool Delete(decimal userMasterId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null);
        bool ChangePassword(decimal userMasterId, string newPassword,string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null);
        bool ChangeProfile(decimal userMasterId, string profilePic, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null);
    }
}
