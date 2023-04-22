using System;
using System.Collections;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using WMS.Helper;
using WMS.Model.Master;
using WMS.Repository.ServiceContracts.Master;

namespace WMS.Repository.Services.Master
{
    public class RP_PalletMaster : IRP_PalletMaster
    {
        private readonly SqlDbConnection context;
        public RP_PalletMaster()
        {
            context = new SqlDbConnection();
        }
        public RP_PalletMaster(SqlDbConnection _context)
        {
            context = _context;
        }

        public List<PalletMaster> Get(string palletName, int type,string connectionString)
        {
            try
            {
                DataTable dtPalletMaster = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_PalletMasterGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@palletName", palletName);
                parameter.AddParam("@type", type);
                context.FillDataTable(connectionString, dtPalletMaster, parameter);
                return dtPalletMaster.ConvertToList<PalletMaster>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return new List<PalletMaster>();
        }

        public PalletMaster GetPalletObj(decimal palletMasterId, string connecionString)
        {
            try
            {
                DataTable dtPallet = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_PalletMasterObj";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@palletMasterId", palletMasterId, DbType.Decimal);
                context.FillDataTable(connecionString, dtPallet, parameter);
                return dtPallet.ConvertToModel<PalletMaster>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return new PalletMaster();
        }

        public decimal InsertUpdate(PalletMaster palletMaster, string connectionString)
        {
            try
            {
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_PalletMasterInsertUpdate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@palletMasterId", palletMaster.PalletMasterId, DbType.Decimal);
                parameter.AddParam("@palletName", palletMaster.PalletName);
                parameter.AddParam("@palletCode", palletMaster.PalletCode);
                parameter.AddParam("@entryPalletMasterId", palletMaster.EntryUserMasterId, DbType.Decimal);
                parameter.AddParam("@entryVersion", palletMaster.EntryVersion);
                parameter.AddParam("@deActivated", palletMaster.DeActivated);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = context.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    palletMaster.PalletMasterId = Convert.ToDecimal(arrayList[0]);
                }
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return palletMaster.PalletMasterId;
        }

        public bool Delete(decimal palletMasterId, string connectionString)
        {
            bool returnValue = false;
            try
            {
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_PalletMasterDelete";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@palletMasterId", palletMasterId, DbType.Decimal);
                parameter.AddParam("@returnValue", 0, DbType.Boolean, ParameterDirection.Output);
                ArrayList arrayList = context.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    returnValue = Convert.ToBoolean(arrayList[0]);
                }
            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);
                returnValue = false;
            }
            return returnValue;
        }

    }
}
