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
    public class BLLPalletTransfer
    {
        #region Member
        IRP_PalletTransfer rp_PalletTransfer;
        private readonly string connectionString = Helpers.ConnectionString;
        public BLLPalletTransfer()
        {
            rp_PalletTransfer = new RP_PalletTransfer();			
			connectionString = Helpers.ConnectionString;
        }
        public BLLPalletTransfer(SqlDbConnection context)
        {
            rp_PalletTransfer = new RP_PalletTransfer(context);
			
		}
        #endregion
        public StatusCode InsertUpdate(PalletTransfer palletTransfer, decimal formId)
		{
			SqlDbConnection context = new SqlDbConnection();
			StatusCode statusCode = new StatusCode();
			try
			{
                rp_PalletTransfer = new RP_PalletTransfer(context);
                context.BeginTransaction(connectionString, IsolationLevel.Serializable);
                string actionText = palletTransfer.PalletTransferId > 0 ? "Edit" : "Add";
				palletTransfer.PalletTransferId = rp_PalletTransfer.InsertUpdatePalletTransfer(palletTransfer,connectionString, context);
				if(palletTransfer.ItemTransferDetails != null && palletTransfer.ItemTransferDetails.Count>0)
                {
                    foreach (var item in palletTransfer.ItemTransferDetails)
                    {
						item.PalletTransferId = palletTransfer.PalletTransferId;
						item.PalletTransferDetailsId = rp_PalletTransfer.InsertUpdatePalletTransferDetails(item,connectionString, context, (long)palletTransfer.EntryUserMasterId);
                        if(item.Quantity<=0)
                        {
							rp_PalletTransfer.DeletePalletTransferDetails(item.PalletTransferDetailsId, connectionString, context, (long)palletTransfer.EntryUserMasterId);
						}
					}
                }
				if (palletTransfer.PalletTransferId>0)
				{ 
					                // UserDefineValidation: Add/Edit (rollback on failure)
					                if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, palletTransfer.PalletTransferId, actionText, palletTransfer.EntryUserMasterId, palletTransfer.EntryVersion, out string _udfValMsg))
                {
                    context.RollbackTransaction();
                    statusCode.Code = (int)HttpStatusCode.NotAcceptable;
                    statusCode.Message = _udfValMsg;
                    return statusCode;
                }
                context.CommitTransaction();
                // UserDefineEvent: Add/Edit (post-commit)
                BLLAfterInsertUpdate.RunEvent(connectionString, formId, palletTransfer.PalletTransferId, actionText, palletTransfer.EntryUserMasterId, palletTransfer.EntryVersion);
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
		public StatusCode GetPalletTransfer(string formdate, string todate, string fromPalletMasterId, string toPalletMasterId, string fromLocationMasterId, string toLocationMasterId, string itemMasterId, string companyMasterId, string branchGodownMasterId)

        {
            StatusCode statusCode = new StatusCode();
			try
			{
				statusCode.Code = (int)HttpStatusCode.OK;
				var companyList = rp_PalletTransfer.GetPalletTransfer(formdate, todate, fromPalletMasterId, toPalletMasterId, fromLocationMasterId,toLocationMasterId, itemMasterId, companyMasterId, branchGodownMasterId, connectionString);
				if (companyList?.Count > 0)
				{
					statusCode.Data = companyList;
					statusCode.Message = MessageResources.DataFound;
				}
				else
				{
					statusCode.Message = MessageResources.DataNotFound;
					statusCode.Data = new List<PalletTransferList>();
				}
			}
			catch (Exception e)
			{
				ExceptionLog.WriteErrorLog(e);
				statusCode.Code = (int)HttpStatusCode.InternalServerError;
				statusCode.Error = new Error();
				statusCode.Data = new List<PalletTransferList>();
				statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
				statusCode.Error.Message = Helpers.GetExceptionMessage(e);
			}
			return statusCode;
		}
		public StatusCode GetPalletTransferById(decimal palletTransferId)
        {
			StatusCode statusCode = new StatusCode();
			try
			{
				PalletTransfer order=new PalletTransfer();

				var dsPalletTransferDetails = rp_PalletTransfer.GetPalletTransferDetails(palletTransferId, connectionString);
				if(dsPalletTransferDetails!=null)
                {
					if (dsPalletTransferDetails != null && dsPalletTransferDetails.Tables.Count > 0)
					{
						if (dsPalletTransferDetails.Tables[0].Rows.Count > 0)
						{
							order = dsPalletTransferDetails.Tables[0].ConvertToModel<PalletTransfer>();

						}
					}
					if (dsPalletTransferDetails != null && dsPalletTransferDetails.Tables.Count > 1)
					{
						if (dsPalletTransferDetails.Tables[1].Rows.Count>0)
                        {
							order.ItemTransferDetails = dsPalletTransferDetails.Tables[1].ConvertToList<GlobalDetailList>();
                        }
					}
					if(palletTransferId>0)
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
				statusCode.Data = new PalletTransfer();
				statusCode.Error.Code = "500";
				statusCode.Error.Message = e.Message;
			}
			return statusCode;
		}
		public StatusCode DeletePalletTransfer(decimal palletTransferId, long? actionByUserMasterId, decimal formId)
		{
			StatusCode statusCode = new StatusCode();
            SqlDbConnection context = new SqlDbConnection();
            rp_PalletTransfer = new RP_PalletTransfer(context);
            RP_PalletTransfer rp_PalletTransfer2 = new RP_PalletTransfer(context);
            context.BeginTransaction(connectionString, IsolationLevel.Serializable);
            try
			{
				var palletTransfer = rp_PalletTransfer2.GetPalletTransferDetails(palletTransferId, connectionString);
				// UserDefineValidation: BEFORE DELETE (rollback on failure)
				if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, palletTransferId, "BEFORE DELETE", actionByUserMasterId ?? 0, string.Empty, out string _beforeDelValMsg))
				{
				    context.RollbackTransaction();
				    statusCode.Code = (int)HttpStatusCode.NotAcceptable;
				    statusCode.Message = _beforeDelValMsg;
				    return statusCode;
				}
				// UserDefineEvent: BEFORE DELETE (new connection)
				BLLAfterInsertUpdate.RunEvent(connectionString, formId, palletTransferId, "BEFORE DELETE", actionByUserMasterId ?? 0, string.Empty);
				bool result = rp_PalletTransfer.DeletePalletTransfer(palletTransferId, connectionString, context, actionByUserMasterId);
				if (result)
				{
				    // UserDefineValidation: AFTER DELETE (rollback on failure)
				    if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, palletTransferId, "AFTER DELETE", actionByUserMasterId ?? 0, string.Empty, out string _afterDelValMsg))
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
				    BLLAfterInsertUpdate.RunEvent(connectionString, formId, palletTransferId, "AFTER DELETE", actionByUserMasterId ?? 0, string.Empty);
                    statusCode.Code = (int)HttpStatusCode.OK;
					statusCode.Message = MessageResources.Recorddelete;
					ExceptionLog.WriteInfoLog(statusCode.Message + " : " + JsonConvert.SerializeObject(palletTransfer), this.ToString(), "Delete");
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
				statusCode.Data = new PalletTransfer();
				statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
				statusCode.Error.Message = e.Message;
			}
			return statusCode;
		}
		public StatusCode DeletePalletTransferDetails(decimal palletTransferDetailsId = 0, long? actionByUserMasterId = null)
		{
			StatusCode statusCode = new StatusCode();
            SqlDbConnection context = new SqlDbConnection();
            rp_PalletTransfer = new RP_PalletTransfer(context);
            context.BeginTransaction(connectionString, IsolationLevel.Serializable);
            try
			{
				bool result = rp_PalletTransfer.DeletePalletTransferDetails(palletTransferDetailsId, connectionString, context, actionByUserMasterId);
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
