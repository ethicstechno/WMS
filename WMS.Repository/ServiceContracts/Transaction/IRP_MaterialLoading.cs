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
        List<MaterialLoadingList> GetMaterialLoading(string formdate, string todate, string palletMasterId, string locationMasterId, string partyAccountMasterId, string companyMasterId, string branchGodownMasterId, string connectionString);
        decimal InsertUpdateMaterialLoading(MaterialLoading itemConvert, string connetionString);
        decimal InsertUpdateMaterialLoadingDetails(ItemTransferDetails itemConvertDetails, string connetionString);
        decimal InsertUpdateMaterialLoadingDetailsPalletLink(MaterialLoadingDetailsPalletLink itemDetailsPalletLink, string connetionString);
        List<ItemTransferDetails> GetMaterialLoadingDetailsData(string accountMasterId, string docNo, string fromDate, string toDate,string categoryMasterId, string companyMasterId, string branchGodownMasterId, string connectionString);
        List<MaterialAdviceLoadingList> GetMaterialLoadingAdviceDetails(string materialLoadingId, string accountMasterId, string docNo, string fromDate, string toDate, string palletMasterId, string batchno, string itemMasterId, string referanceBatchDetailsStockId, string referanceType,string materialLoadingDetailsId, string categoryMasterId,string connectionString);
        
        DataSet GetMaterialLoadingDetails(decimal materialLoadingId, string connecionString);
        bool DeleteMaterialLoading(decimal materialLoadingId, string connectionString);
        bool DeleteMaterialLoadingAdviceDetails(decimal materialLoadingDetailsPalletLinkId, string connectionString);
        bool DeleteMaterialLoadingDetails(decimal materialLoadingDetailsId, string connectionString);
    }
}
