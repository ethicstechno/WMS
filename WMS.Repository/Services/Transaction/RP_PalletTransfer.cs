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
    public class RP_PalletTransfer : IRP_PalletTransfer
    {
        #region Member
        private readonly SqlDbConnection context;
        public RP_PalletTransfer()
        {
            context = new SqlDbConnection();
        }
        public RP_PalletTransfer(SqlDbConnection _context)
        {
            context = _context;
        }
        #endregion
        public bool DeletePalletTransfer(decimal palletTransferId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            bool returnValue = false;
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_PalletTransferDelete";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@palletTransferId", palletTransferId, DbType.Decimal);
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
        public bool DeletePalletTransferDetails(decimal palletTransferDetailsId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            bool returnValue = false;
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_PalletTransferDetailsDelete";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@palletTransferDetailsId", palletTransferDetailsId, DbType.Decimal);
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
        public List<PalletTransferList> GetPalletTransfer(string formdate, string todate, string fromPalletMasterId, string toPalletMasterId, string fromLocationMasterId, string toLocationMasterId, string itemMasterId, string companyMasterId, string branchGodownMasterId,  string connectionString)
        {

            try
            {
                DataTable dtPalletTransfer = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_PalletTransferGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@fromdate", Helpers.GetDate(formdate).ToString("yyyy-MM-dd"),DbType.Date);
                parameter.AddParam("@todate", Helpers.GetDate(todate).ToString("yyyy-MM-dd"), DbType.Date);
                parameter.AddParam("@fromPalletMasterId", fromPalletMasterId, DbType.Decimal);
                parameter.AddParam("@toPalletMasterId", toPalletMasterId, DbType.Decimal);
                parameter.AddParam("@fromLocationMasterId", fromLocationMasterId, DbType.Decimal);
                parameter.AddParam("@toLocationMasterId", toLocationMasterId, DbType.Decimal);
                parameter.AddParam("@itemMasterId", itemMasterId, DbType.Decimal);
                parameter.AddParam("@companyMasterId", companyMasterId, DbType.Decimal);
                parameter.AddParam("@branchGodownMasterId", branchGodownMasterId, DbType.Decimal);
                context.FillDataTable(connectionString, dtPalletTransfer, parameter);
                return dtPalletTransfer.ConvertToList<PalletTransferList>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                throw;

            }
            return new List<PalletTransferList>();
        }
        public DataSet GetPalletTransferDetails(decimal palletTransferId, string connectionString)
        {
            try
            {
                DataSet dsPalletTransferDetails = new DataSet();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_PalletTransferDetailsGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@palletTransferId", palletTransferId, DbType.Decimal);
                context.FillDataSet(connectionString, dsPalletTransferDetails, parameter);
                return dsPalletTransferDetails;
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                throw;
            }
        }
        public decimal InsertUpdatePalletTransfer(PalletTransfer palletTransfer, string connectionString, SqlDbConnection dbContext)
        {
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_PalletTransferInsertUpdate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@palletTransferId", palletTransfer.PalletTransferId, DbType.Decimal);
                parameter.AddParam("@companyMasterId", palletTransfer.CompanyMasterId, DbType.Decimal);
                parameter.AddParam("@branchGodownMasterId", palletTransfer.BranchGodownMasterId, DbType.Decimal);
                parameter.AddParam("@fromPalletMasterId", palletTransfer.FromPalletMasterId, DbType.Decimal);
                parameter.AddParam("@toPalletMasterId", palletTransfer.ToPalletMasterId, DbType.Decimal);
                parameter.AddParam("@fromLocationMasterId", palletTransfer.FromLocationMasterId, DbType.Decimal);
                parameter.AddParam("@toLocationMasterId", palletTransfer.ToLocationMasterId, DbType.Decimal);
                parameter.AddParam("@documentNo", palletTransfer.DocumentNo, DbType.Decimal);
                parameter.AddParam("@documentDate", palletTransfer.DocumentDate.ToDateYYYYMMDD(), DbType.Date);
                parameter.AddParam("@yearId", palletTransfer.YearId, DbType.Int32);
                parameter.AddParam("@entryUserMasterId", palletTransfer.EntryUserMasterId);
                parameter.AddParam("@entryVersion", palletTransfer.EntryVersion);
                parameter.AddParam("@detailsJson", palletTransfer.ItemTransferDetailsJson, DbType.String);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    palletTransfer.PalletTransferId = Convert.ToDecimal(arrayList[0]);
                }
            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);
                throw;

            }
            return palletTransfer.PalletTransferId ;

        }
        public decimal InsertUpdatePalletTransferDetails(GlobalDetailList palletTransferDetails, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_PalletTransferDetailsInsertUpdate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@palletTransferDetailsId", palletTransferDetails.PalletTransferDetailsId, DbType.Decimal);
                parameter.AddParam("@palletTransferId", palletTransferDetails.PalletTransferId, DbType.Decimal);
                parameter.AddParam("@itemMasterId", palletTransferDetails.ItemMasterId,DbType.Decimal);             
                parameter.AddParam("@quantity", palletTransferDetails.Quantity,DbType.Decimal);
                parameter.AddParam("@preQuantity", palletTransferDetails.PreQuantity, DbType.Decimal);
                parameter.AddParam("@pendingQuantity", palletTransferDetails.PendingQuantity, DbType.Decimal);
                parameter.AddParam("@unit", palletTransferDetails.Unit);
                parameter.AddParam("@batchNo", palletTransferDetails.BatchNo);
                parameter.AddParam("@referanceBatchDetailsStockId", palletTransferDetails.ReferanceBatchDetailsStockId, DbType.Decimal);
                parameter.AddParam("@referanceType", palletTransferDetails.ReferanceType);
                parameter.AddParam("@remarks", palletTransferDetails.Remarks);
                parameter.AddParam("@documentDetailsId", palletTransferDetails.DocumentDetailsId, DbType.Decimal);
                parameter.AddParam("@documentType", palletTransferDetails.DocumentType);
                parameter.AddParam("@divisionMasterId", palletTransferDetails.DivisionMasterId, DbType.Decimal);
                if (actionByUserMasterId.HasValue && actionByUserMasterId.Value > 0)
                    parameter.AddParam("@actionByUserMasterId", actionByUserMasterId.Value, DbType.Int64);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    palletTransferDetails.PalletTransferDetailsId = Convert.ToDecimal(arrayList[0]);
                }
            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);
                throw;
            }
            return palletTransferDetails.PalletTransferDetailsId;
        }
   }
}
