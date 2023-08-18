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
    public interface IRP_StockReceipt
    {
        List<StockReceiptList> GetStockReceipt(string formdate, string todate, string categorymasterId, string locationMasterId, string palletMasterId, string itemMasterId,string companyMasterId, string branchGodownMasterId, string connectionString);
        decimal InsertUpdateStockReceipt(StockReceipt stockReceipt, string connetionString);
        decimal InsertUpdateStockReceiptDetails(StockReceiptDetails stockReceiptDetails, string connetionString);
        DataSet GetStockReceiptDetails(decimal stockReceiptId, string connecionString);
        bool DeleteStockReceipt(decimal stockReceiptId, string connectionString);
        bool DeleteStockReceiptDetails(decimal stockReceiptDetailsId, string connectionString);
       }
}
