using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Net;
using System.Text;
using System.Threading.Tasks;
using WMS.BLL.Common;
using WMS.Helper;
using WMS.Model;
using WMS.Model.Master;
using WMS.Repository;
using WMS.Repository.ServiceContracts.Global;
using WMS.Repository.ServiceContracts.Master;
using WMS.Repository.Services.Global;
using WMS.Repository.Services.Master;
using WMS.Repository.Services.Transaction;

namespace WMS.BLL.Master
{
    public class BLLLocationMaster
    {
        IRP_LocationMaster irp_LocationMaster;
        IRP_GlobalValidation iRP_GlobalValidation;
        private readonly string connectionString = Helpers.ConnectionString;
        public BLLLocationMaster()
        {
            irp_LocationMaster = new RP_LocationMaster();
            iRP_GlobalValidation = new RP_GlobalValidation();
            connectionString = Helpers.ConnectionString;
        }
        public BLLLocationMaster(SqlDbConnection context)
        {
            irp_LocationMaster = new RP_LocationMaster(context);
            iRP_GlobalValidation = new RP_GlobalValidation(context);
        }

		public StatusCode Get()
		{
			StatusCode statusCode = new StatusCode();
			try
			{
				statusCode.Code = (int)HttpStatusCode.OK;
				var locationList = irp_LocationMaster.Get(connectionString);
				if (locationList?.Count > 0)
				{
					statusCode.Data = locationList;
					statusCode.Message = MessageResources.DataFound;
				}
				else
				{
					statusCode.Message = MessageResources.DataNotFound;
					statusCode.Data = new List<LocationMaster>();
				}
			}
			catch (Exception e)
			{
				ExceptionLog.WriteErrorLog(e);
				statusCode.Code = (int)HttpStatusCode.InternalServerError;
				statusCode.Error = new Error();
				statusCode.Data = new List<LocationMaster>();
				statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
				statusCode.Error.Message = Helpers.GetExceptionMessage(e);
			}
			return statusCode;
		}

        public StatusCode GetLocationObj(int locationMasterId)
        {
            StatusCode statusCode = new StatusCode();

            try
            {
                var obj = irp_LocationMaster.GetLocationObj(locationMasterId, connectionString);

                if (obj != null)
                {
                    statusCode.Code = (int)HttpStatusCode.OK;
                    statusCode.Message = MessageResources.DataFound;
                    statusCode.Data = obj;
                }
                else
                {
                    statusCode.Code = (int)HttpStatusCode.NotFound;
                    statusCode.Message = MessageResources.DataNotFound;
                    statusCode.Data = new LocationMaster();
                }
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Error = new Error();
                statusCode.Data = new LocationMaster();
                statusCode.Error.Code = "500";
                statusCode.Error.Message = e.Message;
            }

            return statusCode;
        }

        public StatusCode InsertUpdate(LocationMaster locationMaster)
        {
            SqlDbConnection context = new SqlDbConnection();
            StatusCode statusCode = new StatusCode();

            try
            {
                var locationDuplicateFound = iRP_GlobalValidation.DuplicateFound(locationMaster.LocationName, "LocationMaster", connectionString);

                if (locationDuplicateFound.Rows.Count > 0)
                {
                    var records = locationDuplicateFound.ConvertToList<LocationMaster>();

                    var found = records.Where(x => x.LocationMasterId != locationMaster.LocationMasterId).Any();

                    if (found)
                    {
                        statusCode.Code = (int)HttpStatusCode.Found;
                        statusCode.Message = MessageResources.DataFound;
                        return statusCode;
                    }
                }

                irp_LocationMaster = new RP_LocationMaster(context);
                context.BeginTransaction(connectionString, IsolationLevel.Serializable);
                string qrCode = string.Empty;
                if(!string.IsNullOrEmpty(locationMaster.LocationCode))
                {
                    locationMaster.QRCodeUrl = Helpers.QRCodeGenerate(locationMaster.LocationCode,locationMaster.LocationName,"QRCode.png", FloderName.LocationMaster.ToString(), locationMaster.LocationCode, false);
                }
                locationMaster.LocationMasterId = irp_LocationMaster.InsertUpdate(locationMaster, connectionString,context);
                if(locationMaster.LocationMasterId > 0)
                {
                    iRP_GlobalValidation.MasterCodeInsertUpdate(locationMaster.FormId, locationMaster.LocationCode, connectionString, context) ;
                }
                context.CommitTransaction();
                statusCode.Code = (int)HttpStatusCode.OK;
                statusCode.Message = MessageResources.Recordsave;
            }
            catch (Exception e)
            {
                context.RollbackTransaction();
                ExceptionLog.WriteErrorLog(e);
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Message = e.Message;
            }

            return statusCode;
        }

        public StatusCode Delete(decimal locationMasterId)
        {
            StatusCode statusCode = new StatusCode();
            SqlDbConnection context = new SqlDbConnection();
            irp_LocationMaster = new RP_LocationMaster(context);
            RP_LocationMaster irp_LocationMaster2 = new RP_LocationMaster();
            context.BeginTransaction(connectionString, IsolationLevel.Serializable);
            try
            {
                var checkDeleteValidation = BLLCommonAttribute.CheckMasterValidation("LocationMaster", "LocationMaster", locationMasterId);
                if (checkDeleteValidation.Code == (int)HttpStatusCode.OK && checkDeleteValidation.Data.ToBool())
                {
                    statusCode.Code = (int)HttpStatusCode.BadRequest;
                    statusCode.Message = checkDeleteValidation.Message;
                    return statusCode;
                }

                var locationMaster = irp_LocationMaster2.GetLocationObj(locationMasterId, connectionString);
                bool response = irp_LocationMaster.Delete(locationMasterId, connectionString, context);
                if (response)
                {
                    context.CommitTransaction();
                    statusCode.Code = (int)HttpStatusCode.OK;
                    statusCode.Message = MessageResources.Recorddelete;
                    ExceptionLog.WriteInfoLog(statusCode.Message + " : " + JsonConvert.SerializeObject(locationMaster), this.ToString(), "Delete");
                }
                else
                {
                    context.RollbackTransaction();
                    statusCode.Code = (int)HttpStatusCode.BadRequest;
                    statusCode.Message = MessageResources.DataNotFound;
                }
            }
            catch (Exception e)
            {
                context.RollbackTransaction();
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Error = new Error();
                statusCode.Data = new LocationMaster();
                statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
                statusCode.Error.Message = e.Message;
            }
            return statusCode;
        }

      
    }
}
