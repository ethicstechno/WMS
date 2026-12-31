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
    public class RP_ProdRecAtJobWorker : IRP_ProdRecAtJobWorker
    {
        private readonly SqlDbConnection context;
        public RP_ProdRecAtJobWorker()
        {
            context = new SqlDbConnection();
        }
        public RP_ProdRecAtJobWorker(SqlDbConnection _context)
        {
            context = _context;
        }       
        public bool DeleteProdRecAtJobWorker(decimal prodRecAtJobWorkerId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            bool returnValue = false;
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_ProdRecAtJobWorkerDelete";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@prodRecAtJobWorkerId", prodRecAtJobWorkerId, DbType.Decimal);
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
        public bool DeleteProdRecAtJobWorkerDetails(decimal prodRecAtJobWorkerDetailsId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            bool returnValue = false;
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_ProdRecAtJobWorkerDetailsDelete";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@prodRecAtJobWorkerDetailsId", prodRecAtJobWorkerDetailsId, DbType.Decimal);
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
        public List<ProdRecAtJobWorkerList> GetProdRecAtJobWorker(ProdRecAtJobWorker prodRecAtJobWorker,  string connectionString)
        {

            try
            {
                DataTable dtProdRecAtJobWorker = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_ProdRecAtJobWorkerGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@fromdate", Helpers.GetDate(prodRecAtJobWorker.FromDate).ToString("yyyy-MM-dd"), DbType.Date);
                parameter.AddParam("@todate", Helpers.GetDate(prodRecAtJobWorker.ToDate).ToString("yyyy-MM-dd"), DbType.Date);
                parameter.AddParam("@categorymasterId", prodRecAtJobWorker.CategoryMasterId, DbType.Decimal);
                // parameter.AddParam("@itemMasterId", prodRecAtJobWorker.ItemMasterIdMain, DbType.Decimal);
                parameter.AddParam("@companyMasterId", prodRecAtJobWorker.CompanyMasterId, DbType.Decimal);
                parameter.AddParam("@branchGodownMasterId", prodRecAtJobWorker.BranchGodownMasterId, DbType.Decimal);
                parameter.AddParam("@divisionMasterId", prodRecAtJobWorker.DivisionMasterId, DbType.Decimal);
                parameter.AddParam("@partyAccountMasterId", prodRecAtJobWorker.PartyAccountMasterId, DbType.Decimal);
                context.FillDataTable(connectionString, dtProdRecAtJobWorker, parameter);
                return dtProdRecAtJobWorker.ConvertToList<ProdRecAtJobWorkerList>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                throw;

            }
            return new List<ProdRecAtJobWorkerList>();
        }
        public DataSet GetProdRecAtJobWorkerDetails(decimal prodRecAtJobWorkerId, string connectionString)
        {
            try
            {
                DataSet dsProdRecAtJobWorkerDetails = new DataSet();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_ProdRecAtJobWorkerDetailsGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@prodRecAtJobWorkerId", prodRecAtJobWorkerId, DbType.Decimal);
                context.FillDataSet(connectionString, dsProdRecAtJobWorkerDetails, parameter);
                return dsProdRecAtJobWorkerDetails;
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                throw;
            }
        }
        public decimal InsertUpdateProdRecAtJobWorker(ProdRecAtJobWorker prodRecAtJobWorker, string connectionString, SqlDbConnection dbContext)
        {
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_ProdRecAtJobWorkerInsertUpdate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@prodRecAtJobWorkerId", prodRecAtJobWorker.ProdRecAtJobWorkerId, DbType.Decimal);
                parameter.AddParam("@companyMasterId", prodRecAtJobWorker.CompanyMasterId, DbType.Decimal);
                parameter.AddParam("@branchGodownMasterId", prodRecAtJobWorker.BranchGodownMasterId, DbType.Decimal);
                parameter.AddParam("@godownMasterId", prodRecAtJobWorker.GodownMasterId, DbType.Decimal);
                parameter.AddParam("@categoryMasterId", prodRecAtJobWorker.CategoryMasterId, DbType.Decimal);
                parameter.AddParam("@divisionMasterId", prodRecAtJobWorker.DivisionMasterId, DbType.Decimal);
                parameter.AddParam("@partyAccountMasterId", prodRecAtJobWorker.PartyAccountMasterId, DbType.Decimal);
                parameter.AddParam("@locationMasterId", prodRecAtJobWorker.LocationMasterId, DbType.Decimal);
                parameter.AddParam("@palletMasterId", prodRecAtJobWorker.PalletMasterId, DbType.Decimal);
                parameter.AddParam("@documentNo", prodRecAtJobWorker.DocumentNo, DbType.Decimal);
                parameter.AddParam("@yearId", prodRecAtJobWorker.YearId, DbType.Int32);
                parameter.AddParam("@documentDate", prodRecAtJobWorker.DocumentDate.ToDateYYYYMMDD(), DbType.Date);                
                parameter.AddParam("@entryUserMasterId", prodRecAtJobWorker.EntryUserMasterId);
                parameter.AddParam("@entryVersion", prodRecAtJobWorker.EntryVersion);
                parameter.AddParam("@detailsJson", prodRecAtJobWorker.ProdRecAtJobWorkerDetailsJson, DbType.String);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    prodRecAtJobWorker.ProdRecAtJobWorkerId = Convert.ToDecimal(arrayList[0]);
                }
            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);
                throw;

            }
            return prodRecAtJobWorker.ProdRecAtJobWorkerId ;

        }
        public decimal InsertUpdateProdRecAtJobWorkerDetails(ProdRecAtJobWorkerDetails prodRecAtJobWorkerDetails, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_ProdRecAtJobWorkerDetailsInsertUpdate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@prodRecAtJobWorkerDetailsId", prodRecAtJobWorkerDetails.ProdRecAtJobWorkerDetailsId, DbType.Decimal);
                parameter.AddParam("@prodRecAtJobWorkerId", prodRecAtJobWorkerDetails.ProdRecAtJobWorkerId, DbType.Decimal);
                parameter.AddParam("@itemMasterId", prodRecAtJobWorkerDetails.ItemMasterId,DbType.Decimal);             
                parameter.AddParam("@quantity", prodRecAtJobWorkerDetails.Quantity,DbType.Decimal);
                parameter.AddParam("@pendingQuantity", prodRecAtJobWorkerDetails.PendingQuantity, DbType.Decimal);
                parameter.AddParam("@preQuantity", prodRecAtJobWorkerDetails.PreQuantity, DbType.Decimal);
                parameter.AddParam("@unit", prodRecAtJobWorkerDetails.Unit);
                parameter.AddParam("@batchNo", prodRecAtJobWorkerDetails.BatchNo);
                parameter.AddParam("@referanceBatchDetailsStockId", prodRecAtJobWorkerDetails.ReferanceBatchDetailsStockId, DbType.Decimal);
                parameter.AddParam("@referanceType", prodRecAtJobWorkerDetails.ReferanceType);
                parameter.AddParam("@remarks", prodRecAtJobWorkerDetails.Remarks);
                parameter.AddParam("@divisionMasterId", prodRecAtJobWorkerDetails.DivisionMasterId, DbType.Decimal);
                parameter.AddParam("@partyAccountMasterId", prodRecAtJobWorkerDetails.PartyAccountMasterId, DbType.Decimal);
                parameter.AddParam("@palletMasterId", prodRecAtJobWorkerDetails.PalletMasterId, DbType.Decimal);
                parameter.AddParam("@locationMasterId", prodRecAtJobWorkerDetails.LocationMasterId, DbType.Decimal);
                parameter.AddParam("@batchStatus", prodRecAtJobWorkerDetails.BatchStatus);
                parameter.AddParam("@godownMasterId", prodRecAtJobWorkerDetails.GodownMasterId, DbType.Decimal);
                if (actionByUserMasterId.HasValue && actionByUserMasterId.Value > 0)
                    parameter.AddParam("@actionByUserMasterId", actionByUserMasterId.Value, DbType.Int64);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    prodRecAtJobWorkerDetails.ProdRecAtJobWorkerDetailsId = Convert.ToDecimal(arrayList[0]);
                }
            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);
                throw;
            }
            return prodRecAtJobWorkerDetails.ProdRecAtJobWorkerDetailsId;
        }
   }
}
