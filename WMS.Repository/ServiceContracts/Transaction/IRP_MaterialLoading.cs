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
    public interface IRP_MaterialLoading
    {
        List<MaterialLoadingList> GetMaterialLoading(string formdate, string todate, string palletMasterId, string locationMasterId, string partyAccountMasterId, string connectionString);
        decimal InsertUpdateMaterialLoading(MaterialLoading itemConvert, string connetionString);
        decimal InsertUpdateMaterialLoadingDetails(ItemTransferDetails itemConvertDetails, string connetionString);
        List<ItemTransferDetails> GetMaterialLoadingDetailsData(string accountMasterId, string itemMasterId, string itemName, string itemCode, string pendingQuantity,string batchNo, string connectionString);
        DataSet GetMaterialLoadingDetails(decimal materialLoadingId, string connecionString);
        bool DeleteMaterialLoading(decimal itemConvertId, string connectionString);
        bool DeleteMaterialLoadingDetails(decimal itemConvertDetailsId, string connectionString);
       }
}
