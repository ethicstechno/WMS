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
    public interface IRP_ItemConvert
    {
        List<ItemConvertList> GetItemConvert(string formdate, string todate, string fromPalletMasterId, string toPalletMasterId, string fromItemMasterId, string toItemMasterId, string companyMasterId, string branchGodownMasterId, string connectionString);
        decimal InsertUpdateItemConvert(ItemConvert itemConvert, int TransID, string connetionString, SqlDbConnection dbContext);
        decimal InsertUpdateItemConvertDetails(GlobalDetailList itemConvertDetails, int TransID, string connetionString, SqlDbConnection dbContext, long? actionByUserMasterId = null);
        decimal InsertUpdateItemConvertDetailsMunimDb(GlobalDetailList itemConvertDetails, int TransID, string connetionString, SqlDbConnection dbContext);
        DataSet GetItemConvertDetails(decimal itemConvertId, string connecionString);
        bool DeleteItemConvert(decimal itemConvertId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null);
        bool DeleteItemConvertDetails(decimal itemConvertDetailsId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null);
    }
}
