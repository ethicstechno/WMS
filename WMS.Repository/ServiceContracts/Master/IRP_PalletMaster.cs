using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using WMS.Model.Master;

namespace WMS.Repository.ServiceContracts.Master
{
    public interface IRP_PalletMaster
    {
        List<PalletMaster> Get(string palletName, int type,string connectionString);
        PalletMaster GetPalletObj(decimal palletMasterId, string connecionString);
        decimal InsertUpdate(PalletMaster palletMaster, string connectionString);
        bool Delete(decimal palletMasterId, string connectionString);
       
    }
}
