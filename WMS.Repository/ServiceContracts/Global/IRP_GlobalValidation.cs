using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using WMS.Model.Common;
using WMS.Model.Global;
using WMS.Model.Master;
using WMS.Model.Tansaction;

namespace WMS.Repository.ServiceContracts.Global
{
    public interface IRP_GlobalValidation
    {
        List<PalletMaster> GetPallet(string palletName, int type, int dataFlag,decimal itemmasterid, string batchno, string companyMasterId, string branchGodownMasterId, string connectionString);
        public List<AccountMaster> GetPartyName(string partyAccountName, int type, string connectionString);
        List<ItemMaster> GetItem(string itemname, int type, string connectionString);
        List<LocationMaster> GetLocation(LocationMaster locationMaster, string connectionString);
        bool CheckMasterValidation(DeleteValidationModel model, string connectionString);
        int GetDocumentNo(string tableName, decimal companyMasterId, decimal categoryMasterId, int yearId, string connectionString, decimal branchGodownMasterId = 0);
        int DuplicateRecordFound(string desc, string type, string connectionString);
        DataTable DuplicateFound(string desc, string type, string connectionString);
        public List<Dropdown> GetDropDown(short formId,decimal userMasterId, string type, string searchcretiria, string connectionString);
        public DataTable AutoGenerateCode(short formId, string connectionString);
        public void MasterCodeInsertUpdate(short formId, string code, string connectionString, SqlDbConnection dbContext);

		List<GlobalDetailList> GetGlobalDetailsData(short formId, string palletMasterId, string itemName, int distinct, string companyMasterId, string branchGodownMasterId, decimal usermasterid, string fromdate, string batchno, string connectionString);
	}
}
