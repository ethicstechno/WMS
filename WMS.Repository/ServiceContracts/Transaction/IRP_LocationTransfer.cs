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
    public interface IRP_LocationTransfer
    {
        List<LocationTransferList> GetLocationTransfer(string formdate, string todate, string currentLocationMasterId, string tolocationMasterId, string palletMasterId, string itemMasterId, string companyMasterId, string branchGodownMasterId, string connectionString);
        List<ItemTransferDetails> GetLocationTransferDetailsData(string palletMasterId, string itemName,int distinct, string companyMasterId, string branchGodownMasterId,string fromdate,string batchno, string connectionString);
        decimal InsertUpdateLocationTransfer(LocationTransfer locationTransfer, string connetionString);
        decimal InsertUpdateLocationTransferDetails(ItemTransferDetails locationTransferDetails, string connetionString);
        DataSet GetLocationTransferDetails(decimal locationTransferId, string connecionString);
        bool DeleteLocationTransfer(decimal locationTransferId, string connectionString);
        bool DeleteLocationTransferDetails(decimal locationTransferDetailsId, string connectionString);
       }
}
