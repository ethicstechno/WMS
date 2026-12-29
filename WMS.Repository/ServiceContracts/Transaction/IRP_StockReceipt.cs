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
        List<StockReceiptList> GetStockReceipt(StockReceipt stockReceipt, string connectionString);
        decimal InsertUpdateStockReceipt(StockReceipt stockReceipt, string connetionString, SqlDbConnection dbContext);
        decimal InsertUpdateStockReceiptDetails(StockReceiptDetails stockReceiptDetails, string connetionString, SqlDbConnection dbContext, long? actionByUserMasterId = null);
        DataSet GetStockReceiptDetails(decimal stockReceiptId, string connecionString);
        bool DeleteStockReceipt(decimal stockReceiptId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null);
        bool DeleteStockReceiptDetails(decimal stockReceiptDetailsId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null);
       }
}
