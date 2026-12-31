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
    public class RP_ItemConvert : IRP_ItemConvert
    {
        #region Member
        private readonly SqlDbConnection context;
        public RP_ItemConvert()
        {
            context = new SqlDbConnection();
        }
        public RP_ItemConvert(SqlDbConnection _context)
        {
            context = _context;
        }
        #endregion
        public bool DeleteItemConvert(decimal itemConvertId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            bool returnValue = false;
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_ItemConvertDelete";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@itemConvertId", itemConvertId, DbType.Decimal);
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
        public bool DeleteItemConvertDetails(decimal itemConvertDetailsId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            bool returnValue = false;
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_ItemConvertDetailsDelete";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@itemConvertDetailsId", itemConvertDetailsId, DbType.Decimal);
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
        public List<ItemConvertList> GetItemConvert(string formdate, string todate, string fromPalletMasterId, string toPalletMasterId, string fromItemMasterId, string toItemMasterId, string companyMasterId, string branchGodownMasterId, string connectionString)
        {

            try
            {
                DataTable dtItemConvert = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_ItemConvertGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@fromdate", Helpers.GetDate(formdate).ToString("yyyy-MM-dd"),DbType.Date);
                parameter.AddParam("@todate", Helpers.GetDate(todate).ToString("yyyy-MM-dd"), DbType.Date);
                parameter.AddParam("@fromPalletMasterId", fromPalletMasterId, DbType.Decimal);
                parameter.AddParam("@toPalletMasterId", toPalletMasterId, DbType.Decimal);
                parameter.AddParam("@fromItemMasterId", fromItemMasterId, DbType.Decimal);
                parameter.AddParam("@toItemMasterId", toItemMasterId, DbType.Decimal);
                parameter.AddParam("@companyMasterId", companyMasterId, DbType.Decimal);
                parameter.AddParam("@branchGodownMasterId", branchGodownMasterId, DbType.Decimal);
                context.FillDataTable(connectionString, dtItemConvert, parameter);
                return dtItemConvert.ConvertToList<ItemConvertList>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                throw;

            }
            return new List<ItemConvertList>();
        }
        public DataSet GetItemConvertDetails(decimal itemConvertId, string connectionString)
        {
            try
            {
                DataSet dsItemConvertDetails = new DataSet();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_ItemConvertDetailsGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@itemConvertId", itemConvertId, DbType.Decimal);
                context.FillDataSet(connectionString, dsItemConvertDetails, parameter);
                return dsItemConvertDetails;
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                throw;
            }
        }
        public decimal InsertUpdateItemConvert(ItemConvert itemConvert, int TransID, string connectionString, SqlDbConnection dbContext)
        {
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                //context.BeginTransaction(connectionString,ref TransID, IsolationLevel.ReadUncommitted);
                parameter.CommandText = "WMS_ItemConvertInsertUpdate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@itemConvertId", itemConvert.ItemConvertId, DbType.Decimal);
                parameter.AddParam("@companyMasterId", itemConvert.CompanyMasterId, DbType.Decimal);
                parameter.AddParam("@branchGodownMasterId", itemConvert.BranchGodownMasterId, DbType.Decimal);
                parameter.AddParam("@fromPalletMasterId", itemConvert.FromPalletMasterId, DbType.Decimal);
                parameter.AddParam("@toPalletMasterId", itemConvert.ToPalletMasterId, DbType.Decimal);
                parameter.AddParam("@fromLocationMasterId", itemConvert.FromLocationMasterId, DbType.Decimal);
                parameter.AddParam("@toLocationMasterId", itemConvert.ToLocationMasterId, DbType.Decimal);
                parameter.AddParam("@documentNo", itemConvert.DocumentNo, DbType.Decimal);
                parameter.AddParam("@documentDate", itemConvert.DocumentDate.ToDateYYYYMMDD(), DbType.Date);
                parameter.AddParam("@yearId", itemConvert.YearId, DbType.Int32);
                parameter.AddParam("@entryUserMasterId", itemConvert.EntryUserMasterId);
                parameter.AddParam("@entryVersion", itemConvert.EntryVersion);
                parameter.AddParam("@detailsJson", itemConvert.ItemTransferDetailsJson, DbType.String);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                   // context.CommitTransaction(ref TransID);
                    itemConvert.ItemConvertId = Convert.ToDecimal(arrayList[0]);
                }
                return itemConvert.ItemConvertId;
            }
            catch (Exception ex)
            {
               // context.RollbackTransaction(ref TransID);
                ExceptionLog.WriteErrorLog(ex);
                throw;

            }
            //finally
            //{
            //    context.Disconnect();
            //}
            

        }
        public decimal InsertUpdateItemConvertDetails(GlobalDetailList itemConvertDetails, int TransID, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
               // context.BeginTransaction(connectionString,ref TransID, IsolationLevel.ReadUncommitted);
                parameter.CommandText = "WMS_ItemConvertDetailsInsertUpdate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@itemConvertDetailsId", itemConvertDetails.ItemConvertDetailsId, DbType.Decimal);
                parameter.AddParam("@itemConvertId", itemConvertDetails.ItemConvertId, DbType.Decimal);
                parameter.AddParam("@itemMasterId", itemConvertDetails.ItemMasterId,DbType.Decimal);
                parameter.AddParam("@toItemMasterId", itemConvertDetails.ToItemMasterId, DbType.Decimal);
                parameter.AddParam("@quantity", itemConvertDetails.Quantity,DbType.Decimal);
                parameter.AddParam("@inwardQuantity", itemConvertDetails.InwardQuantity, DbType.Decimal);
                parameter.AddParam("@preQuantity", itemConvertDetails.PreQuantity, DbType.Decimal);
                parameter.AddParam("@pendingQuantity", itemConvertDetails.PendingQuantity, DbType.Decimal);
                parameter.AddParam("@unit", itemConvertDetails.Unit);
                parameter.AddParam("@inwardUnit", itemConvertDetails.InwardUnit);
                parameter.AddParam("@batchNo", itemConvertDetails.BatchNo);
                parameter.AddParam("@inwardBatchNo", itemConvertDetails.InwardBatchNo);
                parameter.AddParam("@referanceBatchDetailsStockId", itemConvertDetails.ReferanceBatchDetailsStockId, DbType.Decimal);
                parameter.AddParam("@referanceType", itemConvertDetails.ReferanceType);
                parameter.AddParam("@remarks", itemConvertDetails.Remarks);
                parameter.AddParam("@documentDetailsId", itemConvertDetails.DocumentDetailsId, DbType.Decimal);
                parameter.AddParam("@documentType", itemConvertDetails.DocumentType);
                parameter.AddParam("@divisionMasterId", itemConvertDetails.DivisionMasterId, DbType.Decimal);
                parameter.AddParam("@palletMasterId", itemConvertDetails.PalletMasterId, DbType.Decimal);
                parameter.AddParam("@locationMasterId", itemConvertDetails.LocationMasterId, DbType.Decimal);
                parameter.AddParam("@toPalletMasterId", itemConvertDetails.ToPalletMasterId, DbType.Decimal);
                parameter.AddParam("@toLocationMasterId", itemConvertDetails.ToLocationMasterId, DbType.Decimal);
                parameter.AddParam("@iReferanceBatchDetailsStockId", itemConvertDetails.IreferanceBatchDetailsStockId, DbType.Decimal);
                if (actionByUserMasterId.HasValue && actionByUserMasterId.Value > 0)
                    parameter.AddParam("@actionByUserMasterId", actionByUserMasterId.Value, DbType.Int64);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    //context.CommitTransaction(ref TransID);
                    itemConvertDetails.ItemConvertDetailsId = Convert.ToDecimal(arrayList[0]);
                }
                return itemConvertDetails.ItemConvertDetailsId;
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
            //return itemConvertDetails.ItemConvertDetailsId;
        }
        public decimal InsertUpdateItemConvertDetailsMunimDb(GlobalDetailList itemConvertDetails, int TransID, string connectionString, SqlDbConnection dbContext)
        {
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                context.BeginTransaction(connectionString, ref TransID, IsolationLevel.ReadUncommitted);
                parameter.CommandText = "WMS_MunimStockTransferInsertUpdate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@itemConvertDetailsId", itemConvertDetails.ItemConvertDetailsId, DbType.Decimal);
                parameter.AddParam("@itemConvertId", itemConvertDetails.ItemConvertId, DbType.Decimal);
                parameter.AddParam("@itemMasterIdOutaward", itemConvertDetails.ItemMasterId, DbType.Decimal);
                parameter.AddParam("@itemMasterIdInward", itemConvertDetails.ToItemMasterId, DbType.Decimal);
                parameter.AddParam("@quantity", itemConvertDetails.Quantity, DbType.Decimal);
                parameter.AddParam("@inwardQuantity", itemConvertDetails.InwardQuantity, DbType.Decimal);
                parameter.AddParam("@previousQuantity ", itemConvertDetails.PreQuantity, DbType.Decimal);
                parameter.AddParam("@unit", itemConvertDetails.Unit);
                parameter.AddParam("@inwardUnit", itemConvertDetails.InwardUnit);
                parameter.AddParam("@inwardBatchNo", itemConvertDetails.InwardBatchNo);
                parameter.AddParam("@batchNo", itemConvertDetails.BatchNo);
                parameter.AddParam("@referanceType", itemConvertDetails.ReferanceType);
                parameter.AddParam("@referanceBatchDetailsStockId", itemConvertDetails.ReferanceBatchDetailsStockId, DbType.Decimal);
				parameter.AddParam("@divisionMasterId", itemConvertDetails.DivisionMasterId, DbType.Decimal);
				parameter.AddParam("@remarks", itemConvertDetails.Remarks);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    context.CommitTransaction(ref TransID);
                    itemConvertDetails.IreferanceBatchDetailsStockId = Convert.ToDecimal(arrayList[0]);
                }
                return itemConvertDetails.IreferanceBatchDetailsStockId;
                //return itemConvertDetails.ItemConvertDetailsId;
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
            //return itemConvertDetails.ItemConvertDetailsId;
        }

    }
}
