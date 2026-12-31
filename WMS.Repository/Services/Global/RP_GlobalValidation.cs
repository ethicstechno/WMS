using System;
using System.Collections;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using WMS.Helper;
using WMS.Model.Common;
using WMS.Model.Global;
using WMS.Model.Master;
using WMS.Model.Tansaction;
using WMS.Repository.ServiceContracts.Global;

namespace WMS.Repository.Services.Global
{
    public class RP_GlobalValidation : IRP_GlobalValidation
    {
        private readonly SqlDbConnection context;
        public RP_GlobalValidation()
        {
            context = new SqlDbConnection();
        }
        public RP_GlobalValidation(SqlDbConnection _context)
        {
            context = _context;
        }
        public bool CheckMasterValidation(DeleteValidationModel model, string connectionString)
        {
            bool returnValue = false;
            try
            {
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_CheckMasterDeleteValidation";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@tableName", model.TableName);
                parameter.AddParam("@ignoreTablelist", model.IgnoreTablelist);
                parameter.AddParam("@referenceId", model.ReferenceId, DbType.Decimal);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = context.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    returnValue = arrayList[0].ToBool();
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
        public int GetDocumentNo(string tableName, decimal companyMasterId, decimal categoryMasterId, int yearId, string connectionString, decimal branchGodownMasterId = 0)
        {
            try
            {
                int documentNo = 0;
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_GetMaxDocumentNo";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@tableName", tableName);
                parameter.AddParam("@companyMasterId", companyMasterId, DbType.Decimal);
                parameter.AddParam("@categoryMasterId", categoryMasterId, DbType.Decimal);
                parameter.AddParam("@yearId", yearId, DbType.Decimal);
                parameter.AddParam("@maxNo",  0.ToLong() ,DbType.Int64,ParameterDirection.Output);
                parameter.AddParam("@branchGodownMasterId", branchGodownMasterId, DbType.Decimal);
                ArrayList arrayList = context.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    documentNo = Convert.ToInt32(arrayList[0]);
                }
                return documentNo;
            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);
                throw;
            }
            return 0;
        }
        public int DuplicateRecordFound(string desc, string type, string connectionString)
        {
            try
            {
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_FindDuplicateCountry";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@name", desc.ToLower());
                parameter.AddParam("@type", type);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = context.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    return Convert.ToInt32(arrayList[0]);
                }
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return 0;
        }
        public DataTable DuplicateFound(string desc, string type, string connectionString)
        {
            try
            {
                DataTable dataTable = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_FindDuplicate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@name", desc.ToLower());
                parameter.AddParam("@type", type);
                context.FillDataTable(connectionString, dataTable, parameter);
                return dataTable;
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return new DataTable();
        }
        public List<Dropdown> GetDropDown(short formId,decimal userMasterId, string type, string searchcretiria, string connectionString)
        {
            try
            {
                DataTable dtDatatable = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_GetDropDown";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@formId", formId, DbType.Int16);
                parameter.AddParam("@userMasterId", userMasterId);
                parameter.AddParam("@type", type);
                parameter.AddParam("@searchcretiria", searchcretiria);
                context.FillDataTable(connectionString, dtDatatable, parameter);
                return dtDatatable.ConvertToList<Dropdown>();
            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);
            }
            return new List<Dropdown>();
        }
        public DataTable AutoGenerateCode(short formId, string connectionString)
        {
            try
            {
                DataTable dtCode = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_AutoGenerateCode";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@formId", formId, DbType.Int16);
                context.FillDataTable(connectionString, dtCode, parameter);
                return dtCode;
            }
            catch (Exception)
            {
                throw;
            }
        }
        public void MasterCodeInsertUpdate(short formId, string code, string connectionString, SqlDbConnection dbContext)
        {
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_MasterCodeInsertUpdate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@formId", formId, DbType.Int16);
                parameter.AddParam("@code", code);
                dbContext.ExecuteNonQuery(connectionString, parameter);
            }
            catch (Exception)
            {
                throw;
            }
        }
        public List<ItemMaster> GetItem(string itemname, int type, string connectionString)
        {
            try
            {
                DataTable dtItemMaster = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_ItemGlobalGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@itemname", itemname);
                parameter.AddParam("@type", type);
                context.FillDataTable(connectionString, dtItemMaster, parameter);
                return dtItemMaster.ConvertToList<ItemMaster>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return new List<ItemMaster>();
        }
        public List<LocationMaster> GetLocation(LocationMaster locationMaster, string connectionString)
        {
            try
            {
                DataTable dtLocationMaster = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_LocationGlobalGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@locationName", locationMaster.LocationName);
                parameter.AddParam("@type", locationMaster.Type);
                parameter.AddParam("@godownMasterId", locationMaster.GodownMasterId);
                parameter.AddParam("@branchGodownMasterId", locationMaster.BranchGodownMasterId);
                parameter.AddParam("@palletMasterId", locationMaster.PalletMasterId);
                context.FillDataTable(connectionString, dtLocationMaster, parameter);
                return dtLocationMaster.ConvertToList<LocationMaster>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return new List<LocationMaster>();
        }
        public List<PalletMaster> GetPallet(string palletName, int type, int dataFlag,decimal itemmasterid,string batchno, string companyMasterId, string branchGodownMasterId, string connectionString)
        {
            try
            {
                DataTable dtPalletMaster = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_PalletGlobalGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@palletName", palletName);
                parameter.AddParam("@type", type);
                parameter.AddParam("@dataFlag", dataFlag);
                parameter.AddParam("@itemmasterid", itemmasterid);
                parameter.AddParam("@batchno", batchno);
                parameter.AddParam("@companyMasterId", companyMasterId, DbType.Decimal);
                parameter.AddParam("@branchGodownMasterId", branchGodownMasterId, DbType.Decimal);
                context.FillDataTable(connectionString, dtPalletMaster, parameter);
                return dtPalletMaster.ConvertToList<PalletMaster>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return new List<PalletMaster>();
        }
        public List<AccountMaster> GetPartyName(string partyAccountName, int type, string connectionString)
        {
            try
            {
                DataTable dtPalletMaster = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_PartyAccountGlobalGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@partyAccountName", partyAccountName);
                parameter.AddParam("@type", type);
                context.FillDataTable(connectionString, dtPalletMaster, parameter);
                return dtPalletMaster.ConvertToList<AccountMaster>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return new List<AccountMaster>();
        }

		public List<GlobalDetailList> GetGlobalDetailsData(short formId, string palletMasterId, string itemName, int distinct, string companyMasterId, string branchGodownMasterId, decimal usermasterid, string fromdate, string batchno, string connectionString)
		{

			try
			{
				DataTable dtGlobalDetailList = new DataTable();
				Parameter parameter = new Parameter();
				parameter.CommandText = "WMS_GlobalDetailsDataGet";
				parameter.CommandType = CommandType.StoredProcedure;
				parameter.AddParam("@formId", formId, DbType.Int16);
				parameter.AddParam("@palletMasterId", palletMasterId, DbType.Decimal);
				parameter.AddParam("@itemName", itemName);
				parameter.AddParam("@distinct", distinct);
				parameter.AddParam("@companyMasterId", companyMasterId, DbType.Decimal);
				parameter.AddParam("@branchGodownMasterId", branchGodownMasterId, DbType.Decimal);
                parameter.AddParam("@usermasterid", usermasterid, DbType.Decimal);
                parameter.AddParam("@fromdate", Helpers.GetDate(fromdate).ToString("yyyy-MM-dd"));
				parameter.AddParam("@batchno", batchno);
				context.FillDataTable(connectionString, dtGlobalDetailList, parameter);
				return dtGlobalDetailList.ConvertToList<GlobalDetailList>();
			}
			catch (Exception e)
			{
				ExceptionLog.WriteErrorLog(e);
				throw;

			}
			return new List<GlobalDetailList>();
		}

	}
}
