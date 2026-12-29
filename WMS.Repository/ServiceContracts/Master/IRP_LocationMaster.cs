using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using WMS.Model.Master;

namespace WMS.Repository.ServiceContracts.Master
{
    public interface IRP_LocationMaster
    {
        List<LocationMaster> Get(string connectionString);
        LocationMaster GetLocationObj(decimal locationMasterId, string connecionString);
        decimal InsertUpdate(LocationMaster locationMaster, string connectionString, SqlDbConnection dbContext);
        bool Delete(decimal locationMasterId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null);
    }
}
