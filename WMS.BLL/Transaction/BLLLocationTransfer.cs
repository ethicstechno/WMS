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
using WMS.BLL.Common;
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
        #region Member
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
        #endregion
        public StatusCode InsertUpdate(LocationTransfer locationTransfer, decimal formId)
		{
			SqlDbConnection context = new SqlDbConnection();
			StatusCode statusCode = new StatusCode();
			try
			{
                rp_LocationTransfer = new RP_LocationTransfer(context);
                context.BeginTransaction(connectionString, IsolationLevel.Serializable);
                string actionText = locationTransfer.LocationTransferId > 0 ? "Edit" : "Add";
				locationTransfer.LocationTransferId = rp_LocationTransfer.InsertUpdateLocationTransfer(locationTransfer,connectionString, context);
				if(locationTransfer.ItemTransferDetails != null && locationTransfer.ItemTransferDetails.Count>0)
                {
                    foreach (var item in locationTransfer.ItemTransferDetails)
                    {
						item.LocationTransferId = locationTransfer.LocationTransferId;
						item.LocationTransferDetailsId = rp_LocationTransfer.InsertUpdateLocationTransferDetails(item,connectionString, context, (long)locationTransfer.EntryUserMasterId);
                        if(item.Quantity<=0)
                        {
							rp_LocationTransfer.DeleteLocationTransferDetails(item.LocationTransferDetailsId, connectionString, context, (long)locationTransfer.EntryUserMasterId);
						}
					}
                }
				if (locationTransfer.LocationTransferId>0)
				{ 
					                // UserDefineValidation: Add/Edit (rollback on failure)
					                if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, locationTransfer.LocationTransferId, actionText, locationTransfer.EntryUserMasterId, locationTransfer.EntryVersion, out string _udfValMsg))
                {
                    context.RollbackTransaction();
                    statusCode.Code = (int)HttpStatusCode.NotAcceptable;
                    statusCode.Message = _udfValMsg;
                    return statusCode;
                }
                context.CommitTransaction();
                // UserDefineEvent: Add/Edit (post-commit)
                BLLAfterInsertUpdate.RunEvent(connectionString, formId, locationTransfer.LocationTransferId, actionText, locationTransfer.EntryUserMasterId, locationTransfer.EntryVersion);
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
                throw;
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
							order.ItemTransferDetails = dsLocationTransferDetails.Tables[1].ConvertToList<GlobalDetailList>();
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
		public StatusCode DeleteLocationTransfer(decimal locationTransferId, long? actionByUserMasterId, decimal formId)
		{
			StatusCode statusCode = new StatusCode();
            SqlDbConnection context = new SqlDbConnection();
            rp_LocationTransfer = new RP_LocationTransfer(context);
            RP_LocationTransfer rp_LocationTransfer2 = new RP_LocationTransfer();
            context.BeginTransaction(connectionString, IsolationLevel.Serializable);
            try
			{
				var locationTransfer = rp_LocationTransfer2.GetLocationTransferDetails(locationTransferId, connectionString);
				// UserDefineValidation: BEFORE DELETE (rollback on failure)
				if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, locationTransferId, "BEFORE DELETE", actionByUserMasterId ?? 0, string.Empty, out string _beforeDelValMsg))
				{
				    context.RollbackTransaction();
				    statusCode.Code = (int)HttpStatusCode.NotAcceptable;
				    statusCode.Message = _beforeDelValMsg;
				    return statusCode;
				}
				// UserDefineEvent: BEFORE DELETE (new connection)
				BLLAfterInsertUpdate.RunEvent(connectionString, formId, locationTransferId, "BEFORE DELETE", actionByUserMasterId ?? 0, string.Empty);
				bool result = rp_LocationTransfer.DeleteLocationTransfer(locationTransferId, connectionString, context, actionByUserMasterId);
				if (result)
				{
				    // UserDefineValidation: AFTER DELETE (rollback on failure)
				    if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, locationTransferId, "AFTER DELETE", actionByUserMasterId ?? 0, string.Empty, out string _afterDelValMsg))
				    {
				        context.RollbackTransaction();
				        statusCode.Code = (int)HttpStatusCode.NotAcceptable;
				        statusCode.Message = _afterDelValMsg;
				        return statusCode;
				    }
				}
				if (result)
				{
                    context.CommitTransaction();
				    // UserDefineEvent: AFTER DELETE (post-commit)
				    BLLAfterInsertUpdate.RunEvent(connectionString, formId, locationTransferId, "AFTER DELETE", actionByUserMasterId ?? 0, string.Empty);
                    statusCode.Code = (int)HttpStatusCode.OK;
					statusCode.Message = MessageResources.Recorddelete;
					ExceptionLog.WriteInfoLog(statusCode.Message + " : " + JsonConvert.SerializeObject(locationTransfer), this.ToString(), "Delete");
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
				statusCode.Data = new LocationTransfer();
				statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
				statusCode.Error.Message = e.Message;
			}
			return statusCode;
		}
		public StatusCode DeleteLocationTransferDetails(decimal locationTransferDetailsId = 0, long? actionByUserMasterId = null)
		{
			StatusCode statusCode = new StatusCode();
            SqlDbConnection context = new SqlDbConnection();
            rp_LocationTransfer = new RP_LocationTransfer(context);
            context.BeginTransaction(connectionString, IsolationLevel.Serializable);
            try
			{
				bool result = rp_LocationTransfer.DeleteLocationTransferDetails(locationTransferDetailsId, connectionString, context, actionByUserMasterId);
				if (result)
				{
                    context.CommitTransaction();
                    statusCode.Code = (int)HttpStatusCode.OK;
					statusCode.Message = MessageResources.Recorddelete;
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
				statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
				statusCode.Error.Message = e.Message;
			}
			return statusCode;
		}
	}
}
