using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using WMS.Model.Master;

namespace WMS.Repository.ServiceContracts.Master
{
    public interface IRP_FinancialYear
    {
        List<FinancialYear> Get( string connectionString);
        decimal InsertUpdate(FinancialYear financial,string connetionString, SqlDbConnection dbContext);
    }
}
