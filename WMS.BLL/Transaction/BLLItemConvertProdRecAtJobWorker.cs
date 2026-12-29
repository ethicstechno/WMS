using Microsoft.SqlServer.Server;
using Newtonsoft.Json;
using System;
using System.Collections;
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
    public class BLLItemConvertProdRecAtJobWorker
    {
        #region Member
        IRP_ItemConvertProdRecAtJobWorker rp_ItemConvertProdRecAtJobWorker;
        private readonly string connectionString = Helpers.ConnectionString;
        public BLLItemConvertProdRecAtJobWorker()
        {
            rp_ItemConvertProdRecAtJobWorker = new RP_ItemConvertProdRecAtJobWorker();			
			connectionString = Helpers.ConnectionString;
        }
        public BLLItemConvertProdRecAtJobWorker(SqlDbConnection context)
        {
            rp_ItemConvertProdRecAtJobWorker = new RP_ItemConvertProdRecAtJobWorker(context);			
		}
        #endregion
        public StatusCode InsertUpdate(ItemConvertProdRecAtJobWorker itemConvertProdRecAtJobWorker, decimal formId)
		{
            int TransID;
            TransID = 0;
            SqlDbConnection context = new SqlDbConnection();
			StatusCode statusCode = new StatusCode();
			try
			{
                rp_ItemConvertProdRecAtJobWorker = new RP_ItemConvertProdRecAtJobWorker(context);
                //context.BeginTransaction(connectionString,ref TransID, IsolationLevel.ReadUncommitted);
                string actionText = itemConvertProdRecAtJobWorker.ItemConvertProdRecAtJobWorkerId > 0 ? "Edit" : "Add";
                context.BeginTransaction(connectionString, IsolationLevel.Serializable);
                itemConvertProdRecAtJobWorker.ItemConvertProdRecAtJobWorkerId = rp_ItemConvertProdRecAtJobWorker.InsertUpdateItemConvertProdRecAtJobWorker(itemConvertProdRecAtJobWorker,TransID, connectionString, context);
				if(itemConvertProdRecAtJobWorker.ItemTransferDetails != null && itemConvertProdRecAtJobWorker.ItemTransferDetails.Count>0)
                {
                    foreach (var item in itemConvertProdRecAtJobWorker.ItemTransferDetails)
                    {
                        ArrayList arrayList = new ArrayList();
                        item.ItemConvertProdRecAtJobWorkerId = itemConvertProdRecAtJobWorker.ItemConvertProdRecAtJobWorkerId;
                        
							item.ItemConvertProdRecAtJobWorkerDetailsId = rp_ItemConvertProdRecAtJobWorker.InsertUpdateItemConvertProdRecAtJobWorkerDetails(item, TransID, connectionString, context, (long)itemConvertProdRecAtJobWorker.EntryUserMasterId);
							if (item.Quantity<=0)
							{
								rp_ItemConvertProdRecAtJobWorker.DeleteItemConvertProdRecAtJobWorkerDetails(item.ItemConvertProdRecAtJobWorkerDetailsId, connectionString, context, (long)itemConvertProdRecAtJobWorker.EntryUserMasterId);
							}
                      
                    }
                }
				if (itemConvertProdRecAtJobWorker.ItemConvertProdRecAtJobWorkerId>0)
				{
                                    // UserDefineValidation: Add/Edit (rollback on failure)
                                    if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, itemConvertProdRecAtJobWorker.ItemConvertProdRecAtJobWorkerId, actionText, itemConvertProdRecAtJobWorker.EntryUserMasterId, itemConvertProdRecAtJobWorker.EntryVersion, out string _udfValMsg))
                {
                    context.RollbackTransaction();
                    statusCode.Code = (int)HttpStatusCode.NotAcceptable;
                    statusCode.Message = _udfValMsg;
                    return statusCode;
                }
                context.CommitTransaction();
                // UserDefineEvent: Add/Edit (post-commit)
                BLLAfterInsertUpdate.RunEvent(connectionString, formId, itemConvertProdRecAtJobWorker.ItemConvertProdRecAtJobWorkerId, actionText, itemConvertProdRecAtJobWorker.EntryUserMasterId, itemConvertProdRecAtJobWorker.EntryVersion);
                    //context.CommitTransaction(ref TransID);
                    statusCode.Code = (int)HttpStatusCode.OK;
					statusCode.Message = MessageResources.Recordsave;
				}
				else
                {
                    context.RollbackTransaction();
                    //context.RollbackTransaction(ref TransID);
                    statusCode.Code = (int)HttpStatusCode.BadRequest;
					statusCode.Message = MessageResources.RecordNotSave;
				}
                return statusCode;
            }
			catch (Exception e)
			{
                context.RollbackTransaction();
                //context.RollbackTransaction(ref TransID);
                ExceptionLog.WriteErrorLog(e);
				statusCode.Code = (int)HttpStatusCode.InternalServerError;
				statusCode.Message = e.Message;
                throw;
            }
            finally
            {
                context.Disconnect();
            }
            
        }
		public StatusCode GetItemConvertProdRecAtJobWorker(string formdate, string todate, string fromPalletMasterId, string toPalletMasterId, string fromItemMasterId, string toItemMasterId, string companyMasterId, string branchGodownMasterId)

        {
            StatusCode statusCode = new StatusCode();
			try
			{
				statusCode.Code = (int)HttpStatusCode.OK;
				var companyList = rp_ItemConvertProdRecAtJobWorker.GetItemConvertProdRecAtJobWorker(formdate, todate, fromPalletMasterId, toPalletMasterId, fromItemMasterId,toItemMasterId, companyMasterId, branchGodownMasterId, connectionString);
				if (companyList?.Count > 0)
				{
					statusCode.Data = companyList;
					statusCode.Message = MessageResources.DataFound;
				}
				else
				{
					statusCode.Message = MessageResources.DataNotFound;
					statusCode.Data = new List<ItemConvertProdRecAtJobWorkerList>();
				}
			}
			catch (Exception e)
			{
				ExceptionLog.WriteErrorLog(e);
				statusCode.Code = (int)HttpStatusCode.InternalServerError;
				statusCode.Error = new Error();
				statusCode.Data = new List<ItemConvertProdRecAtJobWorkerList>();
				statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
				statusCode.Error.Message = Helpers.GetExceptionMessage(e);
			}
			return statusCode;
		}
		public StatusCode GetItemConvertProdRecAtJobWorkerById(decimal itemConvertProdRecAtJobWorkerId)
        {
			StatusCode statusCode = new StatusCode();
			try
			{
				ItemConvertProdRecAtJobWorker order=new ItemConvertProdRecAtJobWorker();

				var dsItemConvertProdRecAtJobWorkerDetails = rp_ItemConvertProdRecAtJobWorker.GetItemConvertProdRecAtJobWorkerDetails(itemConvertProdRecAtJobWorkerId, connectionString);
				if(dsItemConvertProdRecAtJobWorkerDetails!=null)
                {
					if (dsItemConvertProdRecAtJobWorkerDetails != null && dsItemConvertProdRecAtJobWorkerDetails.Tables.Count > 0)
					{
						if (dsItemConvertProdRecAtJobWorkerDetails.Tables[0].Rows.Count > 0)
						{
							order = dsItemConvertProdRecAtJobWorkerDetails.Tables[0].ConvertToModel<ItemConvertProdRecAtJobWorker>();

						}
					}
					if (dsItemConvertProdRecAtJobWorkerDetails != null && dsItemConvertProdRecAtJobWorkerDetails.Tables.Count > 1)
					{
						if (dsItemConvertProdRecAtJobWorkerDetails.Tables[1].Rows.Count>0)
                        {
							order.ItemTransferDetails = dsItemConvertProdRecAtJobWorkerDetails.Tables[1].ConvertToList<GlobalDetailList>();
                        }
					}
					if(itemConvertProdRecAtJobWorkerId>0)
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
				statusCode.Data = new ItemConvertProdRecAtJobWorker();
				statusCode.Error.Code = "500";
				statusCode.Error.Message = e.Message;
			}
			return statusCode;
		}
		public StatusCode DeleteItemConvertProdRecAtJobWorker(decimal itemConvertProdRecAtJobWorkerId, long? actionByUserMasterId, decimal formId)
		{
			StatusCode statusCode = new StatusCode();
            SqlDbConnection context = new SqlDbConnection();
            rp_ItemConvertProdRecAtJobWorker = new RP_ItemConvertProdRecAtJobWorker(context);
            RP_ItemConvertProdRecAtJobWorker rp_ItemConvertProdRecAtJobWorker2 = new RP_ItemConvertProdRecAtJobWorker();
            context.BeginTransaction(connectionString, IsolationLevel.Serializable);
            try
			{
				var itemConvertProdRecAtJobWorker = rp_ItemConvertProdRecAtJobWorker2.GetItemConvertProdRecAtJobWorkerDetails(itemConvertProdRecAtJobWorkerId, connectionString);
				// UserDefineValidation: BEFORE DELETE (rollback on failure)
				if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, itemConvertProdRecAtJobWorkerId, "BEFORE DELETE", actionByUserMasterId ?? 0, string.Empty, out string _beforeDelValMsg))
				{
				    context.RollbackTransaction();
				    statusCode.Code = (int)HttpStatusCode.NotAcceptable;
				    statusCode.Message = _beforeDelValMsg;
				    return statusCode;
				}
				// UserDefineEvent: BEFORE DELETE (new connection)
				BLLAfterInsertUpdate.RunEvent(connectionString, formId, itemConvertProdRecAtJobWorkerId, "BEFORE DELETE", actionByUserMasterId ?? 0, string.Empty);
				bool result = rp_ItemConvertProdRecAtJobWorker.DeleteItemConvertProdRecAtJobWorker(itemConvertProdRecAtJobWorkerId, connectionString, context, actionByUserMasterId);
				if (result)
				{
				    // UserDefineValidation: AFTER DELETE (rollback on failure)
				    if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, itemConvertProdRecAtJobWorkerId, "AFTER DELETE", actionByUserMasterId ?? 0, string.Empty, out string _afterDelValMsg))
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
				    BLLAfterInsertUpdate.RunEvent(connectionString, formId, itemConvertProdRecAtJobWorkerId, "AFTER DELETE", actionByUserMasterId ?? 0, string.Empty);
                    statusCode.Code = (int)HttpStatusCode.OK;
					statusCode.Message = MessageResources.Recorddelete;
					ExceptionLog.WriteInfoLog(statusCode.Message + " : " + JsonConvert.SerializeObject(itemConvertProdRecAtJobWorker), this.ToString(), "Delete");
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
				statusCode.Data = new ItemConvertProdRecAtJobWorker();
				statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
				statusCode.Error.Message = e.Message;
			}
			return statusCode;
		}
		public StatusCode DeleteItemConvertProdRecAtJobWorkerDetails(decimal itemConvertProdRecAtJobWorkerDetailsId = 0, long? actionByUserMasterId = null)
		{
			StatusCode statusCode = new StatusCode();
            SqlDbConnection context = new SqlDbConnection();
            rp_ItemConvertProdRecAtJobWorker = new RP_ItemConvertProdRecAtJobWorker(context);
            context.BeginTransaction(connectionString, IsolationLevel.Serializable);
            try
			{
				bool result = rp_ItemConvertProdRecAtJobWorker.DeleteItemConvertProdRecAtJobWorkerDetails(itemConvertProdRecAtJobWorkerDetailsId, connectionString, context, actionByUserMasterId);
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
