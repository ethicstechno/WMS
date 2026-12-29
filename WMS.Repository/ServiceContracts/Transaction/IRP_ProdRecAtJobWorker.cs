using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using WMS.Model.Global;
using WMS.Model.Tansaction;

namespace WMS.Repository.ServiceContracts.Transaction
{
    public interface IRP_ProdRecAtJobWorker
    {
        List<ProdRecAtJobWorkerList> GetProdRecAtJobWorker(ProdRecAtJobWorker prodRecAtJobWorker, string connectionString);
        decimal InsertUpdateProdRecAtJobWorker(ProdRecAtJobWorker prodRecAtJobWorker, string connetionString, SqlDbConnection dbContext);
        decimal InsertUpdateProdRecAtJobWorkerDetails(ProdRecAtJobWorkerDetails prodRecAtJobWorkerDetails, string connetionString, SqlDbConnection dbContext, long? actionByUserMasterId = null);
        DataSet GetProdRecAtJobWorkerDetails(decimal prodRecAtJobWorkerId, string connecionString);
        bool DeleteProdRecAtJobWorker(decimal prodRecAtJobWorkerId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null);
        bool DeleteProdRecAtJobWorkerDetails(decimal prodRecAtJobWorkerDetailsId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null);
       }
}
