using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using WMS.Model.Master;

namespace WMS.Repository.ServiceContracts.Master
{
    public interface IRP_Login
    {
        UserMaster CheckUser(string username, string password, string connecionString);
        UserMasters GetUserID(string userName, string connecionString);
    }
}
