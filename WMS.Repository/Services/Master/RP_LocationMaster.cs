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
    public class RP_LocationMaster : IRP_LocationMaster
    {
        private readonly SqlDbConnection context;
        public RP_LocationMaster()
        {
            context = new SqlDbConnection();
        }
        public RP_LocationMaster(SqlDbConnection _context)
        {
            context = _context;
        }
        public List<LocationMaster> Get(string connectionString)
        {
            try
            {
                DataTable dtLocationMaster = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_LocationMasterGet";               
                parameter.CommandType = CommandType.StoredProcedure;
                context.FillDataTable(connectionString, dtLocationMaster, parameter);
                return dtLocationMaster.ConvertToList<LocationMaster>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return new List<LocationMaster>();
        }
        public LocationMaster GetLocationObj(decimal locationMasterId, string connecionString)
        {
            try
            {
                DataTable dtLocation = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_LocationMasterObj";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@locationMasterId", locationMasterId, DbType.Decimal);
                context.FillDataTable(connecionString, dtLocation, parameter);
                return dtLocation.ConvertToModel<LocationMaster>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return new LocationMaster();
        }
        public decimal InsertUpdate(LocationMaster locationMaster, string connectionString, SqlDbConnection dbContext)
        {
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_LocationMasterInsertUpdate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@locationMasterId", locationMaster.LocationMasterId, DbType.Decimal);
                parameter.AddParam("@locationName", locationMaster.LocationName.ToUpper());
                parameter.AddParam("@locationCode", locationMaster.LocationCode.ToUpper());
                parameter.AddParam("@godownMasterId", locationMaster.GodownMasterId);
                parameter.AddParam("@entryUserMasterId", locationMaster.EntryUserMasterId, DbType.Decimal);
                parameter.AddParam("@entryVersion", locationMaster.EntryVersion);
                parameter.AddParam("@deActivated", locationMaster.DeActivated);
                parameter.AddParam("@qrCodeURL", locationMaster.QRCodeUrl);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    locationMaster.LocationMasterId = Convert.ToDecimal(arrayList[0]);
                }
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return locationMaster.LocationMasterId;
        }
        public bool Delete(decimal locationMasterId, string connectionString, SqlDbConnection dbContext, long? actionByUserMasterId = null)
        {
            if (dbContext == null)
            {
                dbContext = context;
            }
            bool returnValue = false;
            try
            {
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_LocationMasterDelete";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@locationMasterId", locationMasterId, DbType.Decimal);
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
            }
            return returnValue;
        }

    }
}
