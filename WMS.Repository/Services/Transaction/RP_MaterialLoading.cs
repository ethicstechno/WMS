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
using static QRCoder.PayloadGenerator.SwissQrCode.Reference;

namespace WMS.Repository.Services.Transaction
{
    public class RP_MaterialLoading : IRP_MaterialLoading
    {
        #region Member
        private readonly SqlDbConnection context;
        public RP_MaterialLoading()
        {
            context = new SqlDbConnection();
        }
        public RP_MaterialLoading(SqlDbConnection _context)
        {
            context = _context;
        }
        #endregion
        public bool DeleteMaterialLoading(decimal materialLoadingId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            bool returnValue = false;
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_MaterialLoadingDelete";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@materialLoadingId", materialLoadingId, DbType.Decimal);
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
        public bool DeleteMaterialLoadingDetails(decimal materialLoadingDetailsId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            bool returnValue = false;
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_MaterialLoadingDetailsDelete";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@materialLoadingDetailsId", materialLoadingDetailsId, DbType.Decimal);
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
        public bool DeleteMaterialLoadingAdviceDetails(decimal materialLoadingDetailsPalletLinkId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            bool returnValue = false;
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_MaterialLoadingAdviceDetailsDelete";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@materialLoadingDetailsPalletLinkId", materialLoadingDetailsPalletLinkId, DbType.Decimal);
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
        public List<MaterialLoadingList> GetMaterialLoading(string formdate, string todate, string palletMasterId, string locationMasterId, string partyAccountMasterId, string companyMasterId, string branchGodownMasterId, string connectionString)
        {

            try
            {
                DataTable dtMaterialLoading = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_MaterialLoadingGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@fromdate", Helpers.GetDate(formdate).ToString("yyyy-MM-dd"),DbType.Date);
                parameter.AddParam("@todate", Helpers.GetDate(todate).ToString("yyyy-MM-dd"), DbType.Date);
                parameter.AddParam("@palletMasterId", palletMasterId, DbType.Decimal);
                parameter.AddParam("@locationMasterId", locationMasterId, DbType.Decimal);
                parameter.AddParam("@partyAccountMasterId", partyAccountMasterId, DbType.Decimal);
                parameter.AddParam("@companyMasterId", companyMasterId, DbType.Decimal);
                parameter.AddParam("@branchGodownMasterId", branchGodownMasterId, DbType.Decimal);
                context.FillDataTable(connectionString, dtMaterialLoading, parameter);
                return dtMaterialLoading.ConvertToList<MaterialLoadingList>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                throw;

            }
            return new List<MaterialLoadingList>();
        }
        public List<GlobalDetailList> GetMaterialLoadingDetailsData(string accountMasterId, string docNo, string fromDate, string toDate,string categoryMasterId, string companyMasterId, string branchGodownMasterId, string connectionString)
        {

            try
            {
                DataTable dtLocationTransfer = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_MaterialLoadingDetailsDataGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@accountMasterId", accountMasterId, DbType.Decimal);
                parameter.AddParam("@docNo", docNo);
                parameter.AddParam("@fromDate", Helpers.GetDate(fromDate).ToString("yyyy-MM-dd"), DbType.Date); 
                parameter.AddParam("@toDate", Helpers.GetDate(toDate).ToString("yyyy-MM-dd"), DbType.Date);
                parameter.AddParam("@categoryMasterId", categoryMasterId, DbType.Decimal);
                parameter.AddParam("@companyMasterId", companyMasterId, DbType.Decimal);
                parameter.AddParam("@branchGodownMasterId", branchGodownMasterId, DbType.Decimal);
                context.FillDataTable(connectionString, dtLocationTransfer, parameter);
                return dtLocationTransfer.ConvertToList<GlobalDetailList>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                throw;

            }
            return new List<GlobalDetailList>();
        }
        public List<MaterialAdviceLoadingList> GetMaterialLoadingAdviceDetails(GetPeraMaterialLoadingDetailsPalletLink modelPara, string materialLoadingId, string connectionString)
        {

            try
            {
                DataTable dtLocationTransfer = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_MaterialLoadingAdviceDetailsDataGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@accountMasterId", modelPara.PartyAccountMasterId, DbType.Decimal);
                parameter.AddParam("@docNo", modelPara.DocNo);
                parameter.AddParam("@fromDate", Helpers.GetDate(modelPara.FromDate).ToString("yyyy-MM-dd"), DbType.Date);
                parameter.AddParam("@toDate", Helpers.GetDate(modelPara.ToDate).ToString("yyyy-MM-dd"), DbType.Date);
                parameter.AddParam("@palletMasterId", modelPara.PalletMasterId, DbType.Decimal);
                parameter.AddParam("@batchno", modelPara.BatchNo);
                parameter.AddParam("@itemMasterId", modelPara.ItemMasterId, DbType.Decimal);
                parameter.AddParam("@referanceBatchDetailsStockId", modelPara.ReferanceBatchDetailsStockId, DbType.Decimal);
                parameter.AddParam("@referanceType", modelPara.ReferanceType);
                parameter.AddParam("@materialLoadingId", Convert.ToDecimal(materialLoadingId), DbType.Decimal);
                parameter.AddParam("@materialLoadingDetailsId", modelPara.MaterialLoadingDetailsId, DbType.Decimal);
                parameter.AddParam("@categoryMasterId", modelPara.CategoryMasterId, DbType.Decimal);
                context.FillDataTable(connectionString, dtLocationTransfer, parameter);
                return dtLocationTransfer.ConvertToList<MaterialAdviceLoadingList>();
            } 
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                throw;

            }
            return new List<MaterialAdviceLoadingList>();
        }
        public DataSet GetMaterialLoadingDetails(decimal materialLoadingId, string connectionString)
        {
            try
            {
                DataSet dsMaterialLoadingDetails = new DataSet();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_MaterialLoadingDetailsGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@materialLoadingId", materialLoadingId, DbType.Decimal);
                context.FillDataSet(connectionString, dsMaterialLoadingDetails, parameter);
                return dsMaterialLoadingDetails;
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                throw;
            }
        }
        public decimal InsertUpdateMaterialLoading(MaterialLoading materialLoading, string connectionString, SqlDbConnection dbContext)
        {
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_MaterialLoadingInsertUpdate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@materialLoadingId", materialLoading.MaterialLoadingId, DbType.Decimal);
                parameter.AddParam("@companyMasterId", materialLoading.CompanyMasterId, DbType.Decimal);
                parameter.AddParam("@branchGodownMasterId", materialLoading.BranchGodownMasterId, DbType.Decimal);
                parameter.AddParam("@palletMasterId", materialLoading.PalletMasterId, DbType.Decimal);
                parameter.AddParam("@partyAccountMasterId", materialLoading.PartyAccountMasterId, DbType.Decimal);
                parameter.AddParam("@locationMasterId", materialLoading.LocationMasterId, DbType.Decimal);
                parameter.AddParam("@documentNo", materialLoading.DocumentNo, DbType.Decimal);
                parameter.AddParam("@documentDate", materialLoading.DocumentDate.ToDateYYYYMMDD(), DbType.Date);
                parameter.AddParam("@yearId", materialLoading.YearId, DbType.Int32);
                parameter.AddParam("@entryUserMasterId", materialLoading.EntryUserMasterId);
                parameter.AddParam("@entryVersion", materialLoading.EntryVersion);
                parameter.AddParam("@detailsJson", materialLoading.ItemTransferDetailsJson, DbType.String);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    materialLoading.MaterialLoadingId = Convert.ToDecimal(arrayList[0]);
                }
            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);
                throw;

            }
            return materialLoading.MaterialLoadingId ;

        }
        public decimal InsertUpdateMaterialLoadingDetails(GlobalDetailList materialLoadingDetails, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_MaterialLoadingDetailsInsertUpdate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@materialLoadingDetailsId", materialLoadingDetails.MaterialLoadingDetailsId, DbType.Decimal);
                parameter.AddParam("@materialLoadingId", materialLoadingDetails.MaterialLoadingId, DbType.Decimal);
                parameter.AddParam("@itemMasterId", materialLoadingDetails.ItemMasterId,DbType.Decimal);
                parameter.AddParam("@lodingQty", materialLoadingDetails.LodingQty, DbType.Decimal);
                parameter.AddParam("@breakageQty", materialLoadingDetails.BreakageQty, DbType.Decimal);
                parameter.AddParam("@shortCloseQty", materialLoadingDetails.ShortCloseQty, DbType.Decimal);
                parameter.AddParam("@unit", materialLoadingDetails.Unit);
                parameter.AddParam("@batchNo", materialLoadingDetails.BatchNo);
                parameter.AddParam("@salesAdviceDetailsId", materialLoadingDetails.SalesAdviceDetailsId, DbType.Decimal);
                parameter.AddParam("@salesAdviceDetailsCalculationId", materialLoadingDetails.SalesAdviceDetailsCalculationId, DbType.Decimal);
                parameter.AddParam("@divisionMasterId", materialLoadingDetails.DivisionMasterId, DbType.Decimal);
                if (actionByUserMasterId.HasValue && actionByUserMasterId.Value > 0)
                    parameter.AddParam("@actionByUserMasterId", actionByUserMasterId.Value, DbType.Int64);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    materialLoadingDetails.MaterialLoadingDetailsId = Convert.ToDecimal(arrayList[0]);
                }
            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);
                throw;
            }
            return materialLoadingDetails.MaterialLoadingDetailsId;
        }
        public decimal InsertUpdateMaterialLoadingDetailsPalletLink(MaterialLoadingDetailsPalletLink itemDetailsPalletLink, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_MaterialLoadingDetailsPalletLinkInsertUpdate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@materialLoadingDetailsPalletLinkId", itemDetailsPalletLink.MaterialLoadingDetailsPalletLinkId, DbType.Decimal);
                parameter.AddParam("@materialLoadingDetailsId", itemDetailsPalletLink.MaterialLoadingDetailsId, DbType.Decimal);
                parameter.AddParam("@materialLoadingId", itemDetailsPalletLink.MaterialLoadingId, DbType.Decimal);
                parameter.AddParam("@quantity", itemDetailsPalletLink.Quantity, DbType.Decimal);
				parameter.AddParam("@lodingQty", itemDetailsPalletLink.LodingQty, DbType.Decimal);
				parameter.AddParam("@breakageQty", itemDetailsPalletLink.BreakageQty, DbType.Decimal);
				parameter.AddParam("@preQuantity", itemDetailsPalletLink.PreQuantity, DbType.Decimal);
                parameter.AddParam("@palletMasterId", itemDetailsPalletLink.PalletMasterId, DbType.Decimal);
                parameter.AddParam("@locationMasterId", itemDetailsPalletLink.LocationMasterId, DbType.Decimal);
                parameter.AddParam("@referanceBatchDetailsStockId", itemDetailsPalletLink.ReferanceBatchDetailsStockId, DbType.Decimal);
                parameter.AddParam("@referanceType", itemDetailsPalletLink.ReferanceType);
                parameter.AddParam("@documentDetailsId", itemDetailsPalletLink.DocumentDetailsId, DbType.Decimal);
                parameter.AddParam("@documentType", itemDetailsPalletLink.DocumentType);
                if (actionByUserMasterId.HasValue && actionByUserMasterId.Value > 0)
                    parameter.AddParam("@actionByUserMasterId", actionByUserMasterId.Value, DbType.Int64);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    itemDetailsPalletLink.MaterialLoadingDetailsPalletLinkId = Convert.ToDecimal(arrayList[0]);
                }
            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);
                throw;
            }
            return itemDetailsPalletLink.MaterialLoadingDetailsPalletLinkId;
        }
    }
}
