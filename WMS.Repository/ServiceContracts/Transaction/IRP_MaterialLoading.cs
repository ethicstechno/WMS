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
        decimal InsertUpdateMaterialLoading(MaterialLoading itemConvert, string connetionString, SqlDbConnection dbContext);
        decimal InsertUpdateMaterialLoadingDetails(GlobalDetailList itemConvertDetails, string connetionString, SqlDbConnection dbContext, long? actionByUserMasterId = null);
        decimal InsertUpdateMaterialLoadingDetailsPalletLink(MaterialLoadingDetailsPalletLink itemDetailsPalletLink, string connetionString, SqlDbConnection dbContext, long? actionByUserMasterId = null);
        List<GlobalDetailList> GetMaterialLoadingDetailsData(string accountMasterId, string docNo, string fromDate, string toDate,string categoryMasterId, string companyMasterId, string branchGodownMasterId, string connectionString);
        List<MaterialAdviceLoadingList> GetMaterialLoadingAdviceDetails(GetPeraMaterialLoadingDetailsPalletLink modelPara, string materialLoadingId, string connectionString);
        
        DataSet GetMaterialLoadingDetails(decimal materialLoadingId, string connecionString);
        bool DeleteMaterialLoading(decimal materialLoadingId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null);
        bool DeleteMaterialLoadingAdviceDetails(decimal materialLoadingDetailsPalletLinkId, string connectionString,SqlDbConnection dbContext, long? actionByUserMasterId = null);
        bool DeleteMaterialLoadingDetails(decimal materialLoadingDetailsId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null);
    }
}
