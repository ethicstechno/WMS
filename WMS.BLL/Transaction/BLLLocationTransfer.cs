using Microsoft.SqlServer.Server;
using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Net;
using System.Text;
using System.Threading.Tasks;
using WMS.Helper;
using WMS.Model;
using WMS.Model.Global;
using WMS.Model.Tansaction;
using WMS.Repository;
using WMS.Repository.ServiceContracts.Master;
using WMS.Repository.ServiceContracts.Transaction;
using WMS.Repository.Services.Master;
using WMS.Repository.Services.Transaction;

namespace WMS.BLL.Transaction
{
    public class BLLLocationTransfer
    {
		
        IRP_LocationTransfer rp_LocationTransfer;
        private readonly string connectionString = Helpers.ConnectionString;
        public BLLLocationTransfer()
        {
            rp_LocationTransfer = new RP_LocationTransfer();
			
			connectionString = Helpers.ConnectionString;
        }
        public BLLLocationTransfer(SqlDbConnection context)
        {
            rp_LocationTransfer = new RP_LocationTransfer(context);
			
		}
		public StatusCode InsertUpdate(LocationTransfer locationTransfer)
		{
			SqlDbConnection context = new SqlDbConnection();
			StatusCode statusCode = new StatusCode();
			try
			{
				context.BeginTransaction(connectionString, IsolationLevel.Serializable);
				locationTransfer.LocationTransferId = rp_LocationTransfer.InsertUpdateLocationTransfer(locationTransfer,connectionString);
				if(locationTransfer.ItemTransferDetails != null && locationTransfer.ItemTransferDetails.Count>0)
                {
                    foreach (var item in locationTransfer.ItemTransferDetails)
                    {
						item.LocationTransferId = locationTransfer.LocationTransferId;
						item.LocationTransferDetailsId = rp_LocationTransfer.InsertUpdateLocationTransferDetails(item,connectionString);
                        if(item.Quantity<=0)
                        {
							rp_LocationTransfer.DeleteLocationTransferDetails(item.LocationTransferDetailsId, connectionString);
						}
					}
                }
				if (locationTransfer.LocationTransferId>0)
				{ 
					context.CommitTransaction();
					statusCode.Code = (int)HttpStatusCode.OK;
					statusCode.Message = MessageResources.Recordsave;
				}
				else
                {
					context.RollbackTransaction();
					statusCode.Code = (int)HttpStatusCode.BadRequest;
					statusCode.Message = MessageResources.RecordNotSave;
				}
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
		public StatusCode GetLocationTransfer(string formdate, string todate, string currentLocationMasterId, string tolocationMasterId, string palletMasterId, string itemMasterId,string companyMasterId, string branchGodownMasterId)
        {
			StatusCode statusCode = new StatusCode();
			try
			{
				statusCode.Code = (int)HttpStatusCode.OK;
				var companyList = rp_LocationTransfer.GetLocationTransfer(formdate, todate, currentLocationMasterId, tolocationMasterId, palletMasterId, itemMasterId, companyMasterId, branchGodownMasterId, connectionString);
				if (companyList?.Count > 0)
				{
					statusCode.Data = companyList;
					statusCode.Message = MessageResources.DataFound;
				}
				else
				{
					statusCode.Message = MessageResources.DataNotFound;
					statusCode.Data = new List<LocationTransferList>();
				}
			}
			catch (Exception e)
			{
				ExceptionLog.WriteErrorLog(e);
				statusCode.Code = (int)HttpStatusCode.InternalServerError;
				statusCode.Error = new Error();
				statusCode.Data = new List<LocationTransferList>();
				statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
				statusCode.Error.Message = Helpers.GetExceptionMessage(e);
			}
			return statusCode;
		}
        public StatusCode GetLocationTransferDetailsData(string palletMasterId,string itemName = "",int distinct =0, string companyMasterId = "0", string branchGodownMasterId="0",string fromdate = "",string batchno = "")
        {
            StatusCode statusCode = new StatusCode();
            try
            {
                statusCode.Code = (int)HttpStatusCode.OK;
                var companyList = rp_LocationTransfer.GetLocationTransferDetailsData(palletMasterId, itemName, distinct,companyMasterId,branchGodownMasterId, fromdate, batchno ,connectionString);
                if (companyList?.Count > 0)
                {
                    statusCode.Data = companyList;
                    statusCode.Message = MessageResources.DataFound;
                }
                else
                {
                    statusCode.Message = MessageResources.DataNotFound;
                    statusCode.Data = new List<ItemTransferDetails>();
                }
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Error = new Error();
                statusCode.Data = new List<ItemTransferDetails>();
                statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
                statusCode.Error.Message = Helpers.GetExceptionMessage(e);
            }
            return statusCode;
        }
        public StatusCode GetLocationTransferById(decimal locationTransferId)
        {
			StatusCode statusCode = new StatusCode();
			try
			{
				LocationTransfer order=new LocationTransfer();

				var dsLocationTransferDetails = rp_LocationTransfer.GetLocationTransferDetails(locationTransferId, connectionString);
				if(dsLocationTransferDetails!=null)
                {
					if (dsLocationTransferDetails != null && dsLocationTransferDetails.Tables.Count > 0)
					{
						if (dsLocationTransferDetails.Tables[0].Rows.Count > 0)
						{
							order = dsLocationTransferDetails.Tables[0].ConvertToModel<LocationTransfer>();

						}
					}
					if (dsLocationTransferDetails != null && dsLocationTransferDetails.Tables.Count > 1)
					{
						if (dsLocationTransferDetails.Tables[1].Rows.Count>0)
                        {
							order.ItemTransferDetails = dsLocationTransferDetails.Tables[1].ConvertToList<ItemTransferDetails>();
                        }
					}
					if(locationTransferId>0)
                    {
						order.EditMode = true;
                    }
				}
				statusCode.Data = order;
				statusCode.Code = (int)HttpStatusCode.OK;
			}
			catch (Exception e)
			{
				ExceptionLog.WriteErrorLog(e);
				statusCode.Code = (int)HttpStatusCode.InternalServerError;
				statusCode.Error = new Error();
				statusCode.Data = new LocationTransfer();
				statusCode.Error.Code = "500";
				statusCode.Error.Message = e.Message;
			}
			return statusCode;
		}
		public StatusCode DeleteLocationTransfer(decimal locationTransferId = 0)
		{
			StatusCode statusCode = new StatusCode();
			try
			{
				var locationTransfer = rp_LocationTransfer.GetLocationTransferDetails(locationTransferId, connectionString);
				bool result = rp_LocationTransfer.DeleteLocationTransfer(locationTransferId, connectionString);
				if (result)
				{
					statusCode.Code = (int)HttpStatusCode.OK;
					statusCode.Message = MessageResources.Recorddelete;
					ExceptionLog.WriteInfoLog(statusCode.Message + " : " + JsonConvert.SerializeObject(locationTransfer), this.ToString(), "Delete");
				}
				else
				{
					statusCode.Code = (int)HttpStatusCode.BadRequest;
					statusCode.Message = MessageResources.DataNotFound;
				}
			}
			catch (Exception e)
			{
				statusCode.Code = (int)HttpStatusCode.InternalServerError;
				statusCode.Error = new Error();
				statusCode.Data = new LocationTransfer();
				statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
				statusCode.Error.Message = e.Message;
			}
			return statusCode;
		}
		public StatusCode DeleteLocationTransferDetails(decimal locationTransferDetailsId = 0)
		{
			StatusCode statusCode = new StatusCode();
			try
			{
				bool result = rp_LocationTransfer.DeleteLocationTransferDetails(locationTransferDetailsId, connectionString);
				if (result)
				{
					statusCode.Code = (int)HttpStatusCode.OK;
					statusCode.Message = MessageResources.Recorddelete;
				}
				else
				{
					statusCode.Code = (int)HttpStatusCode.BadRequest;
					statusCode.Message = MessageResources.DataNotFound;
				}
			}
			catch (Exception e)
			{
				statusCode.Code = (int)HttpStatusCode.InternalServerError;
				statusCode.Error = new Error();
				statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
				statusCode.Error.Message = e.Message;
			}
			return statusCode;
		}
	}
}
