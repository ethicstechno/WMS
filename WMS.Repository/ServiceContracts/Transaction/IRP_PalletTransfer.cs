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
    public interface IRP_PalletTransfer
    {
        List<PalletTransferList> GetPalletTransfer(string formdate, string todate, string fromPalletMasterId, string toPalletMasterId, string fromLocationMasterId, string toLocationMasterId, string itemMasterId, string companyMasterId, string branchGodownMasterId, string connectionString);
        decimal InsertUpdatePalletTransfer(PalletTransfer palletTransfer, string connetionString, SqlDbConnection dbContext);
        decimal InsertUpdatePalletTransferDetails(GlobalDetailList palletTransferDetails, string connetionString, SqlDbConnection dbContext, long? actionByUserMasterId = null);
        DataSet GetPalletTransferDetails(decimal palletTransferId, string connecionString);
        bool DeletePalletTransfer(decimal palletTransferId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null);
        bool DeletePalletTransferDetails(decimal palletTransferDetailsId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null);
    }
}
