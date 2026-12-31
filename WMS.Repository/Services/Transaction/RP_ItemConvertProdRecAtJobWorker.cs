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
    public class RP_ItemConvertProdRecAtJobWorker : IRP_ItemConvertProdRecAtJobWorker
    {
        #region Member
        private readonly SqlDbConnection context;
        public RP_ItemConvertProdRecAtJobWorker()
        {
            context = new SqlDbConnection();
        }
        public RP_ItemConvertProdRecAtJobWorker(SqlDbConnection _context)
        {
            context = _context;
        }
        #endregion
        public bool DeleteItemConvertProdRecAtJobWorker(decimal itemConvertProdRecAtJobWorkerId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            bool returnValue = false;
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_ItemConvertProdRecAtJobWorkerDelete";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@itemConvertProdRecAtJobWorkerId", itemConvertProdRecAtJobWorkerId, DbType.Decimal);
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
        public bool DeleteItemConvertProdRecAtJobWorkerDetails(decimal itemConvertProdRecAtJobWorkerDetailsId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            bool returnValue = false;
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_ItemConvertProdRecAtJobWorkerDetailsDelete";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@itemConvertProdRecAtJobWorkerDetailsId", itemConvertProdRecAtJobWorkerDetailsId, DbType.Decimal);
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
        public List<ItemConvertProdRecAtJobWorkerList> GetItemConvertProdRecAtJobWorker(string formdate, string todate, string fromPalletMasterId, string toPalletMasterId, string fromItemMasterId, string toItemMasterId, string companyMasterId, string branchGodownMasterId, string connectionString)
        {

            try
            {
                DataTable dtItemConvertProdRecAtJobWorker = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_ItemConvertProdRecAtJobWorkerGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@fromdate", Helpers.GetDate(formdate).ToString("yyyy-MM-dd"),DbType.Date);
                parameter.AddParam("@todate", Helpers.GetDate(todate).ToString("yyyy-MM-dd"), DbType.Date);
                parameter.AddParam("@fromPalletMasterId", fromPalletMasterId, DbType.Decimal);
                parameter.AddParam("@toPalletMasterId", toPalletMasterId, DbType.Decimal);
                parameter.AddParam("@fromItemMasterId", fromItemMasterId, DbType.Decimal);
                parameter.AddParam("@toItemMasterId", toItemMasterId, DbType.Decimal);
                parameter.AddParam("@companyMasterId", companyMasterId, DbType.Decimal);
                parameter.AddParam("@branchGodownMasterId", branchGodownMasterId, DbType.Decimal);
                context.FillDataTable(connectionString, dtItemConvertProdRecAtJobWorker, parameter);
                return dtItemConvertProdRecAtJobWorker.ConvertToList<ItemConvertProdRecAtJobWorkerList>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                throw;

            }
            return new List<ItemConvertProdRecAtJobWorkerList>();
        }
        public DataSet GetItemConvertProdRecAtJobWorkerDetails(decimal itemConvertProdRecAtJobWorkerId, string connectionString)
        {
            try
            {
                DataSet dsItemConvertProdRecAtJobWorkerDetails = new DataSet();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_ItemConvertProdRecAtJobWorkerDetailsGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@itemConvertProdRecAtJobWorkerId", itemConvertProdRecAtJobWorkerId, DbType.Decimal);
                context.FillDataSet(connectionString, dsItemConvertProdRecAtJobWorkerDetails, parameter);
                return dsItemConvertProdRecAtJobWorkerDetails;
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                throw;
            }
        }
        public decimal InsertUpdateItemConvertProdRecAtJobWorker(ItemConvertProdRecAtJobWorker itemConvertProdRecAtJobWorker, int TransID, string connectionString, SqlDbConnection dbContext)
        {
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                //context.BeginTransaction(connectionString,ref TransID, IsolationLevel.ReadUncommitted);
                parameter.CommandText = "WMS_ItemConvertProdRecAtJobWorkerInsertUpdate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@itemConvertProdRecAtJobWorkerId", itemConvertProdRecAtJobWorker.ItemConvertProdRecAtJobWorkerId, DbType.Decimal);
                parameter.AddParam("@companyMasterId", itemConvertProdRecAtJobWorker.CompanyMasterId, DbType.Decimal);
                parameter.AddParam("@branchGodownMasterId", itemConvertProdRecAtJobWorker.BranchGodownMasterId, DbType.Decimal);
                parameter.AddParam("@fromPalletMasterId", itemConvertProdRecAtJobWorker.FromPalletMasterId, DbType.Decimal);
                parameter.AddParam("@toPalletMasterId", itemConvertProdRecAtJobWorker.ToPalletMasterId, DbType.Decimal);
                parameter.AddParam("@fromLocationMasterId", itemConvertProdRecAtJobWorker.FromLocationMasterId, DbType.Decimal);
                parameter.AddParam("@toLocationMasterId", itemConvertProdRecAtJobWorker.ToLocationMasterId, DbType.Decimal);
                parameter.AddParam("@documentNo", itemConvertProdRecAtJobWorker.DocumentNo, DbType.Decimal);
                parameter.AddParam("@documentDate", itemConvertProdRecAtJobWorker.DocumentDate.ToDateYYYYMMDD(), DbType.Date);
                parameter.AddParam("@yearId", itemConvertProdRecAtJobWorker.YearId, DbType.Int32);
                parameter.AddParam("@entryUserMasterId", itemConvertProdRecAtJobWorker.EntryUserMasterId);
                parameter.AddParam("@entryVersion", itemConvertProdRecAtJobWorker.EntryVersion);
                parameter.AddParam("@detailsJson", itemConvertProdRecAtJobWorker.ItemTransferDetailsJson, DbType.String);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    //context.CommitTransaction(ref TransID);
                    itemConvertProdRecAtJobWorker.ItemConvertProdRecAtJobWorkerId = Convert.ToDecimal(arrayList[0]);
                }
                return itemConvertProdRecAtJobWorker.ItemConvertProdRecAtJobWorkerId;
            }
            catch (Exception ex)
            {
                //context.RollbackTransaction(ref TransID);
                ExceptionLog.WriteErrorLog(ex);
                throw;

            }
            //finally
            //{
            //    context.Disconnect();
            //}
            

        }
        public decimal InsertUpdateItemConvertProdRecAtJobWorkerDetails(GlobalDetailList itemConvertProdRecAtJobWorkerDetails, int TransID, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                //context.BeginTransaction(connectionString,ref TransID, IsolationLevel.ReadUncommitted);
                parameter.CommandText = "WMS_ItemConvertProdRecAtJobWorkerDetailsInsertUpdate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@itemConvertProdRecAtJobWorkerDetailsId", itemConvertProdRecAtJobWorkerDetails.ItemConvertProdRecAtJobWorkerDetailsId, DbType.Decimal);
                parameter.AddParam("@itemConvertProdRecAtJobWorkerId", itemConvertProdRecAtJobWorkerDetails.ItemConvertProdRecAtJobWorkerId, DbType.Decimal);
                parameter.AddParam("@itemMasterId", itemConvertProdRecAtJobWorkerDetails.ItemMasterId,DbType.Decimal);
                parameter.AddParam("@toItemMasterId", itemConvertProdRecAtJobWorkerDetails.ToItemMasterId, DbType.Decimal);
                parameter.AddParam("@quantity", itemConvertProdRecAtJobWorkerDetails.Quantity,DbType.Decimal);
                parameter.AddParam("@inwardQuantity", itemConvertProdRecAtJobWorkerDetails.InwardQuantity, DbType.Decimal);
                parameter.AddParam("@preQuantity", itemConvertProdRecAtJobWorkerDetails.PreQuantity, DbType.Decimal);
                parameter.AddParam("@pendingQuantity", itemConvertProdRecAtJobWorkerDetails.PendingQuantity, DbType.Decimal);
                parameter.AddParam("@unit", itemConvertProdRecAtJobWorkerDetails.Unit);
                parameter.AddParam("@inwardUnit", itemConvertProdRecAtJobWorkerDetails.InwardUnit);
                parameter.AddParam("@batchNo", itemConvertProdRecAtJobWorkerDetails.BatchNo);
                parameter.AddParam("@inwardBatchNo", itemConvertProdRecAtJobWorkerDetails.InwardBatchNo);
                parameter.AddParam("@referanceBatchDetailsStockId", itemConvertProdRecAtJobWorkerDetails.ReferanceBatchDetailsStockId, DbType.Decimal);
                parameter.AddParam("@referanceType", itemConvertProdRecAtJobWorkerDetails.ReferanceType);
                parameter.AddParam("@remarks", itemConvertProdRecAtJobWorkerDetails.Remarks);
                parameter.AddParam("@documentDetailsId", itemConvertProdRecAtJobWorkerDetails.DocumentDetailsId, DbType.Decimal);
                parameter.AddParam("@documentType", itemConvertProdRecAtJobWorkerDetails.DocumentType);
                parameter.AddParam("@divisionMasterId", itemConvertProdRecAtJobWorkerDetails.DivisionMasterId, DbType.Decimal);
                parameter.AddParam("@palletMasterId", itemConvertProdRecAtJobWorkerDetails.PalletMasterId, DbType.Decimal);
                parameter.AddParam("@locationMasterId", itemConvertProdRecAtJobWorkerDetails.LocationMasterId, DbType.Decimal);
                parameter.AddParam("@toPalletMasterId", itemConvertProdRecAtJobWorkerDetails.ToPalletMasterId, DbType.Decimal);
                parameter.AddParam("@toLocationMasterId", itemConvertProdRecAtJobWorkerDetails.ToLocationMasterId, DbType.Decimal);
                parameter.AddParam("@iReferanceBatchDetailsStockId", itemConvertProdRecAtJobWorkerDetails.IreferanceBatchDetailsStockId, DbType.Decimal);
                if (actionByUserMasterId.HasValue && actionByUserMasterId.Value > 0)
                    parameter.AddParam("@actionByUserMasterId", actionByUserMasterId.Value, DbType.Int64);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    //context.CommitTransaction(ref TransID);
                    itemConvertProdRecAtJobWorkerDetails.ItemConvertProdRecAtJobWorkerDetailsId = Convert.ToDecimal(arrayList[0]);
                }
                return itemConvertProdRecAtJobWorkerDetails.ItemConvertProdRecAtJobWorkerDetailsId;
            }
            catch (Exception ex)
            {
                //context.RollbackTransaction(ref TransID);
                ExceptionLog.WriteErrorLog(ex);
                throw;
            }
            //finally
            //{
            //    context.Disconnect();
            //}
            //return itemConvertProdRecAtJobWorkerDetails.ItemConvertProdRecAtJobWorkerDetailsId;
        }
        public decimal InsertUpdateItemConvertProdRecAtJobWorkerDetailsMunimDb(GlobalDetailList itemConvertProdRecAtJobWorkerDetails, int TransID, string connectionString, SqlDbConnection dbContext)
        {
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                context.BeginTransaction(connectionString, ref TransID, IsolationLevel.ReadUncommitted);
                parameter.CommandText = "WMS_MunimItemConvertProdRecAtJobWorkerInsertUpdate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@itemConvertProdRecAtJobWorkerDetailsId", itemConvertProdRecAtJobWorkerDetails.ItemConvertProdRecAtJobWorkerDetailsId, DbType.Decimal);
                parameter.AddParam("@itemConvertProdRecAtJobWorkerId", itemConvertProdRecAtJobWorkerDetails.ItemConvertProdRecAtJobWorkerId, DbType.Decimal);
                parameter.AddParam("@itemMasterIdOutaward", itemConvertProdRecAtJobWorkerDetails.ItemMasterId, DbType.Decimal);
                parameter.AddParam("@itemMasterIdInward", itemConvertProdRecAtJobWorkerDetails.ToItemMasterId, DbType.Decimal);
                parameter.AddParam("@quantity", itemConvertProdRecAtJobWorkerDetails.Quantity, DbType.Decimal);
                parameter.AddParam("@inwardQuantity", itemConvertProdRecAtJobWorkerDetails.InwardQuantity, DbType.Decimal);
                parameter.AddParam("@previousQuantity ", itemConvertProdRecAtJobWorkerDetails.PreQuantity, DbType.Decimal);
                parameter.AddParam("@unit", itemConvertProdRecAtJobWorkerDetails.Unit);
                parameter.AddParam("@inwardUnit", itemConvertProdRecAtJobWorkerDetails.InwardUnit);
                parameter.AddParam("@inwardBatchNo", itemConvertProdRecAtJobWorkerDetails.InwardBatchNo);
                parameter.AddParam("@batchNo", itemConvertProdRecAtJobWorkerDetails.BatchNo);
                parameter.AddParam("@referanceType", itemConvertProdRecAtJobWorkerDetails.ReferanceType);
                parameter.AddParam("@referanceBatchDetailsStockId", itemConvertProdRecAtJobWorkerDetails.ReferanceBatchDetailsStockId, DbType.Decimal);
				parameter.AddParam("@divisionMasterId", itemConvertProdRecAtJobWorkerDetails.DivisionMasterId, DbType.Decimal);
				parameter.AddParam("@remarks", itemConvertProdRecAtJobWorkerDetails.Remarks);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    context.CommitTransaction(ref TransID);
                    itemConvertProdRecAtJobWorkerDetails.IreferanceBatchDetailsStockId = Convert.ToDecimal(arrayList[0]);
                }
                return itemConvertProdRecAtJobWorkerDetails.IreferanceBatchDetailsStockId;
                //return itemConvertProdRecAtJobWorkerDetails.ItemConvertProdRecAtJobWorkerDetailsId;
            }
            catch (Exception ex)
            {
                context.RollbackTransaction(ref TransID);
                ExceptionLog.WriteErrorLog(ex);
                throw;
            }
            finally
            {
                context.Disconnect();
            }
            //return itemConvertProdRecAtJobWorkerDetails.ItemConvertProdRecAtJobWorkerDetailsId;
        }

    }
}
