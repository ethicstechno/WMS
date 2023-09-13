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
        List<ProdRecAtJobWorkerList> GetProdRecAtJobWorker(string formdate, string todate, string categorymasterId, string locationMasterId, string palletMasterId, string itemMasterId,string companyMasterId, string branchGodownMasterId, string connectionString);
        decimal InsertUpdateProdRecAtJobWorker(ProdRecAtJobWorker prodRecAtJobWorker, string connetionString);
        decimal InsertUpdateProdRecAtJobWorkerDetails(ProdRecAtJobWorkerDetails prodRecAtJobWorkerDetails, string connetionString);
        DataSet GetProdRecAtJobWorkerDetails(decimal prodRecAtJobWorkerId, string connecionString);
        bool DeleteProdRecAtJobWorker(decimal prodRecAtJobWorkerId, string connectionString);
        bool DeleteProdRecAtJobWorkerDetails(decimal prodRecAtJobWorkerDetailsId, string connectionString);
       }
}
