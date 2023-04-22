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
        List<LocationMaster> Get(string locationName, int type, string connectionString);
        LocationMaster GetLocationObj(decimal locationMasterId, string connecionString);
        decimal InsertUpdate(LocationMaster locationMaster, string connectionString);
        bool Delete(decimal locationMasterId, string connectionString);
    }
}
