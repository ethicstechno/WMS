using Microsoft.SqlServer.Server;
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
    public class RP_LocationTransfer : IRP_LocationTransfer
    {
        #region Member
        private readonly SqlDbConnection context;
        public RP_LocationTransfer()
        {
            context = new SqlDbConnection();
        }
        public RP_LocationTransfer(SqlDbConnection _context)
        {
            context = _context;
        }
        #endregion
        public bool DeleteLocationTransfer(decimal locationTransferId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            bool returnValue = false;
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_LocationTransferDelete";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@locationTransferId", locationTransferId, DbType.Decimal);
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
        public bool DeleteLocationTransferDetails(decimal locationTransferDetailsId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            bool returnValue = false;
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_LocationTransferDetailsDelete";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@locationTransferDetailsId", locationTransferDetailsId, DbType.Decimal);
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
        public List<LocationTransferList> GetLocationTransfer(string formdate, string todate, string currentLocationMasterId, string tolocationMasterId, string palletMasterId, string itemMasterId, string companyMasterId, string branchGodownMasterId, string connectionString)
        {

            try
            {
                DataTable dtLocationTransfer = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_LocationTransferGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@fromdate", Helpers.GetDate(formdate).ToString("yyyy-MM-dd"), DbType.Date);
                parameter.AddParam("@todate", Helpers.GetDate(todate).ToString("yyyy-MM-dd"), DbType.Date);
                parameter.AddParam("@currentLocationMasterId", currentLocationMasterId, DbType.Decimal);
                parameter.AddParam("@tolocationMasterId", tolocationMasterId, DbType.Decimal);
                parameter.AddParam("@palletMasterId", palletMasterId, DbType.Decimal);
                parameter.AddParam("@itemMasterId", itemMasterId, DbType.Decimal);
                parameter.AddParam("@companyMasterId", companyMasterId, DbType.Decimal);
                parameter.AddParam("@branchGodownMasterId", branchGodownMasterId, DbType.Decimal);
                context.FillDataTable(connectionString, dtLocationTransfer, parameter);
                return dtLocationTransfer.ConvertToList<LocationTransferList>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                throw;

            }
            return new List<LocationTransferList>();
        }
        public DataSet GetLocationTransferDetails(decimal locationTransferId, string connectionString)
        {
            try
            {
                DataSet dsLocationTransferDetails = new DataSet();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_LocationTransferDetailsGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@locationTransferId", locationTransferId, DbType.Decimal);
                context.FillDataSet(connectionString, dsLocationTransferDetails, parameter);
                return dsLocationTransferDetails;
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                throw;
            }
        }
        public decimal InsertUpdateLocationTransfer(LocationTransfer locationTransfer, string connectionString, SqlDbConnection dbContext)
        {
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_LocationTransferInsertUpdate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@locationTransferId", locationTransfer.LocationTransferId, DbType.Decimal);
                parameter.AddParam("@companyMasterId", locationTransfer.CompanyMasterId, DbType.Decimal);
                parameter.AddParam("@branchGodownMasterId", locationTransfer.BranchGodownMasterId, DbType.Decimal);
                parameter.AddParam("@godownMasterId", locationTransfer.GodownMasterId, DbType.Decimal);
                parameter.AddParam("@currentLocationMasterId", locationTransfer.CurrentLocationMasterId, DbType.Decimal);
                parameter.AddParam("@toLocationMasterId", locationTransfer.ToLocationMasterId, DbType.Decimal);
                parameter.AddParam("@palletMasterId", locationTransfer.PalletMasterId, DbType.Decimal);
                parameter.AddParam("@documentNo", locationTransfer.DocumentNo, DbType.Decimal);
                parameter.AddParam("@documentDate", locationTransfer.DocumentDate.ToDateYYYYMMDD(), DbType.Date);
                parameter.AddParam("@yearId", locationTransfer.YearId, DbType.Int32);
                parameter.AddParam("@entryUserMasterId", locationTransfer.EntryUserMasterId);
                parameter.AddParam("@entryVersion", locationTransfer.EntryVersion);
                parameter.AddParam("@detailsJson", locationTransfer.ItemTransferDetailsJson, DbType.String);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    locationTransfer.LocationTransferId = Convert.ToDecimal(arrayList[0]);
                }
            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);
                throw;

            }
            return locationTransfer.LocationTransferId ;

        }
        public decimal InsertUpdateLocationTransferDetails(GlobalDetailList locationTransferDetails, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_LocationTransferDetailsInsertUpdate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@locationTransferDetailsId", locationTransferDetails.LocationTransferDetailsId, DbType.Decimal);
                parameter.AddParam("@locationTransferId", locationTransferDetails.LocationTransferId, DbType.Decimal);
                parameter.AddParam("@itemMasterId", locationTransferDetails.ItemMasterId,DbType.Decimal);             
                parameter.AddParam("@quantity", locationTransferDetails.PendingQuantity,DbType.Decimal);
                parameter.AddParam("@preQuantity", locationTransferDetails.PreQuantity, DbType.Decimal);
                parameter.AddParam("@pendingQuantity", locationTransferDetails.PendingQuantity, DbType.Decimal);
                parameter.AddParam("@unit", locationTransferDetails.Unit);
                parameter.AddParam("@batchNo", locationTransferDetails.BatchNo);
                parameter.AddParam("@referanceBatchDetailsStockId", locationTransferDetails.ReferanceBatchDetailsStockId, DbType.Decimal);
                parameter.AddParam("@referanceType", locationTransferDetails.ReferanceType);
                parameter.AddParam("@remarks", locationTransferDetails.Remarks);
                parameter.AddParam("@documentDetailsId", locationTransferDetails.DocumentDetailsId, DbType.Decimal);
                parameter.AddParam("@documentType", locationTransferDetails.DocumentType);
                parameter.AddParam("@divisionMasterId", locationTransferDetails.DivisionMasterId, DbType.Decimal);
                if (actionByUserMasterId.HasValue && actionByUserMasterId.Value > 0)
                    parameter.AddParam("@actionByUserMasterId", actionByUserMasterId.Value, DbType.Int64);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    locationTransferDetails.LocationTransferDetailsId = Convert.ToDecimal(arrayList[0]);
                }
            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);
                throw;
            }
            return locationTransferDetails.LocationTransferDetailsId;
        }
   }
}
