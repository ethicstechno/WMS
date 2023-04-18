using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using WMS.Model.Master;

namespace WMS.Repository.ServiceContracts.Master
{
    public interface IRP_MenuMaster
    {
        List<MenuMaster> Get(decimal userRoleId,string connectionString);
        List<UserRoleDetails> GetByUserRight(decimal userRoleId,string connectionString);
    }
}
