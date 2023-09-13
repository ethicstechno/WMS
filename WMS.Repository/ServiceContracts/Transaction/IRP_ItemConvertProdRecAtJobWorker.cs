using System;
using System.Collections;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using WMS.Model.Global;
using WMS.Model.Tansaction;

namespace WMS.Repository.ServiceContracts.Transaction
{
    public interface IRP_ItemConvertProdRecAtJobWorker
    {
        List<ItemConvertProdRecAtJobWorkerList> GetItemConvertProdRecAtJobWorker(string formdate, string todate, string fromPalletMasterId, string toPalletMasterId, string fromItemMasterId, string toItemMasterId, string companyMasterId, string branchGodownMasterId, string connectionString);
        decimal InsertUpdateItemConvertProdRecAtJobWorker(ItemConvertProdRecAtJobWorker itemConvertProdRecAtJobWorker, int TransID, string connetionString);
        decimal InsertUpdateItemConvertProdRecAtJobWorkerDetails(ItemTransferDetails itemConvertProdRecAtJobWorkerDetails, int TransID, string connetionString);
        decimal InsertUpdateItemConvertProdRecAtJobWorkerDetailsMunimDb(ItemTransferDetails itemConvertProdRecAtJobWorkerDetails, int TransID, string connetionString);
        DataSet GetItemConvertProdRecAtJobWorkerDetails(decimal itemConvertProdRecAtJobWorkerId, string connecionString);
        bool DeleteItemConvertProdRecAtJobWorker(decimal itemConvertProdRecAtJobWorkerId, string connectionString);
        bool DeleteItemConvertProdRecAtJobWorkerDetails(decimal itemConvertProdRecAtJobWorkerDetailsId, string connectionString);
       }
}
