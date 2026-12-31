using System;
using System.Collections;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using WMS.Helper;
using WMS.Model.Global;
using WMS.Model.Tansaction;
using WMS.Repository;
using WMS.Repository.ServiceContracts.Transaction;

namespace WMS.Repository.Services.Transaction
{
    public class RP_StockReceipt : IRP_StockReceipt
    {
        private readonly SqlDbConnection context;
        public RP_StockReceipt()
        {
            context = new SqlDbConnection();
        }
        public RP_StockReceipt(SqlDbConnection _context)
        {
            context = _context;
        }       
        public bool DeleteStockReceipt(decimal stockReceiptId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            bool returnValue = false;
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_StockReceiptDelete";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@stockReceiptId", stockReceiptId, DbType.Decimal);
                if (actionByUserMasterId.HasValue && actionByUserMasterId.Value > 0)
                    parameter.AddParam("@actionByUserMasterId", actionByUserMasterId.Value, DbType.Int64);
                parameter.AddParam("@returnValue", 0, DbType.Boolean, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    returnValue = Convert.ToBoolean(arrayList[0]);
                }
            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);
                returnValue = false;
                throw;
            }
            return returnValue;
        }
        public bool DeleteStockReceiptDetails(decimal stockReceiptDetailsId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            bool returnValue = false;
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_StockReceiptDetailsDelete";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@stockReceiptDetailsId", stockReceiptDetailsId, DbType.Decimal);
                if (actionByUserMasterId.HasValue && actionByUserMasterId.Value > 0)
                    parameter.AddParam("@actionByUserMasterId", actionByUserMasterId.Value, DbType.Int64);
                parameter.AddParam("@returnValue", 0, DbType.Boolean, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    returnValue = Convert.ToBoolean(arrayList[0]);
                }
            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);
                returnValue = false;
                throw;
            }
            return returnValue;
        }
        public List<StockReceiptList> GetStockReceipt(StockReceipt stockReceipt, string connectionString)
        {

            try
            {
                DataTable dtStockReceipt = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_StockReceiptGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@fromdate", Helpers.GetDate(stockReceipt.FromDate).ToString("yyyy-MM-dd"),DbType.Date);
                parameter.AddParam("@todate", Helpers.GetDate(stockReceipt.ToDate).ToString("yyyy-MM-dd"), DbType.Date);
                parameter.AddParam("@categorymasterId", stockReceipt.CategoryMasterId, DbType.Decimal);
               // parameter.AddParam("@itemMasterId", stockReceipt.ItemMasterIdMain, DbType.Decimal);
                parameter.AddParam("@companyMasterId", stockReceipt.CompanyMasterId, DbType.Decimal);
                parameter.AddParam("@branchGodownMasterId", stockReceipt.BranchGodownMasterId, DbType.Decimal);
				parameter.AddParam("@divisionMasterId", stockReceipt.DivisionMasterId, DbType.Decimal);
				parameter.AddParam("@partyAccountMasterId", stockReceipt.PartyAccountMasterId, DbType.Decimal);
				context.FillDataTable(connectionString, dtStockReceipt, parameter);
                return dtStockReceipt.ConvertToList<StockReceiptList>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                throw;

            }
            return new List<StockReceiptList>();
        }
        public DataSet GetStockReceiptDetails(decimal stockReceiptId, string connectionString)
        {
            try
            {
                DataSet dsStockReceiptDetails = new DataSet();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_StockReceiptDetailsGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@stockReceiptId", stockReceiptId, DbType.Decimal);
                context.FillDataSet(connectionString, dsStockReceiptDetails, parameter);
                return dsStockReceiptDetails;
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                throw;
            }
        }
        public decimal InsertUpdateStockReceipt(StockReceipt stockReceipt, string connectionString, SqlDbConnection dbContext)
        {
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_StockReceiptInsertUpdate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@stockReceiptId", stockReceipt.StockReceiptId, DbType.Decimal);
                parameter.AddParam("@companyMasterId", stockReceipt.CompanyMasterId, DbType.Decimal);
                parameter.AddParam("@branchGodownMasterId", stockReceipt.BranchGodownMasterId, DbType.Decimal);
                parameter.AddParam("@godownMasterId", stockReceipt.GodownMasterId, DbType.Decimal);
                parameter.AddParam("@categoryMasterId", stockReceipt.CategoryMasterId, DbType.Decimal);
                parameter.AddParam("@divisionMasterId", stockReceipt.DivisionMasterId, DbType.Decimal);
                parameter.AddParam("@partyAccountMasterId", stockReceipt.PartyAccountMasterId, DbType.Decimal);
                parameter.AddParam("@locationMasterId", stockReceipt.LocationMasterId, DbType.Decimal);
                parameter.AddParam("@palletMasterId", stockReceipt.PalletMasterId, DbType.Decimal);
                parameter.AddParam("@documentNo", stockReceipt.DocumentNo, DbType.Decimal);
                parameter.AddParam("@yearId", stockReceipt.YearId, DbType.Int32);
                parameter.AddParam("@documentDate", stockReceipt.DocumentDate.ToDateYYYYMMDD(), DbType.Date);                
                parameter.AddParam("@entryUserMasterId", stockReceipt.EntryUserMasterId);
                parameter.AddParam("@entryVersion", stockReceipt.EntryVersion);
                parameter.AddParam("@detailsJson", stockReceipt.StockReceiptDetailsJson, DbType.String);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    stockReceipt.StockReceiptId = Convert.ToDecimal(arrayList[0]);
                }
            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);
                throw;

            }
            return stockReceipt.StockReceiptId ;

        }
        public decimal InsertUpdateStockReceiptDetails(StockReceiptDetails stockReceiptDetails, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_StockReceiptDetailsInsertUpdate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@stockReceiptDetailsId", stockReceiptDetails.StockReceiptDetailsId, DbType.Decimal);
                parameter.AddParam("@stockReceiptId", stockReceiptDetails.StockReceiptId, DbType.Decimal);
                parameter.AddParam("@itemMasterId", stockReceiptDetails.ItemMasterId,DbType.Decimal);             
                parameter.AddParam("@quantity", stockReceiptDetails.Quantity,DbType.Decimal);
                parameter.AddParam("@pendingQuantity", stockReceiptDetails.PendingQuantity, DbType.Decimal);
                parameter.AddParam("@preQuantity", stockReceiptDetails.PreQuantity, DbType.Decimal);
                parameter.AddParam("@unit", stockReceiptDetails.Unit);
                parameter.AddParam("@batchNo", stockReceiptDetails.BatchNo);
                parameter.AddParam("@referanceBatchDetailsStockId", stockReceiptDetails.ReferanceBatchDetailsStockId, DbType.Decimal);
                parameter.AddParam("@referanceType", stockReceiptDetails.ReferanceType);
                parameter.AddParam("@remarks", stockReceiptDetails.Remarks);
                parameter.AddParam("@divisionMasterId", stockReceiptDetails.DivisionMasterId, DbType.Decimal);
                parameter.AddParam("@partyAccountMasterId", stockReceiptDetails.PartyAccountMasterId, DbType.Decimal);
                parameter.AddParam("@palletMasterId", stockReceiptDetails.PalletMasterId, DbType.Decimal);
                parameter.AddParam("@locationMasterId", stockReceiptDetails.LocationMasterId, DbType.Decimal);
                parameter.AddParam("@batchStatus", stockReceiptDetails.BatchStatus);
                parameter.AddParam("@godownMasterId", stockReceiptDetails.GodownMasterId, DbType.Decimal);
                if (actionByUserMasterId.HasValue && actionByUserMasterId.Value > 0)
                    parameter.AddParam("@actionByUserMasterId", actionByUserMasterId.Value, DbType.Int64);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    stockReceiptDetails.StockReceiptDetailsId = Convert.ToDecimal(arrayList[0]);
                }
            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);
                throw;
            }
            return stockReceiptDetails.StockReceiptDetailsId;
        }
   }
}
