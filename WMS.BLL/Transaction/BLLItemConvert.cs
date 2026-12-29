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
    public class BLLItemConvert
    {
        #region Member
        IRP_ItemConvert rp_ItemConvert;
        private readonly string connectionString = Helpers.ConnectionString;
        public BLLItemConvert()
        {
            rp_ItemConvert = new RP_ItemConvert();			
			connectionString = Helpers.ConnectionString;
        }
        public BLLItemConvert(SqlDbConnection context)
        {
            rp_ItemConvert = new RP_ItemConvert(context);			
		}
        #endregion 
        public StatusCode InsertUpdate(ItemConvert itemConvert, decimal formId)
		{
            int TransID;
            TransID = 0;
            SqlDbConnection context = new SqlDbConnection();
			StatusCode statusCode = new StatusCode();
			try
			{
				 rp_ItemConvert = new RP_ItemConvert(context);
                context.BeginTransaction(connectionString, IsolationLevel.Serializable);
                string actionText = itemConvert.ItemConvertId > 0 ? "Edit" : "Add";
               // context.BeginTransaction(connectionString,ref TransID, IsolationLevel.ReadUncommitted);
                itemConvert.ItemConvertId = rp_ItemConvert.InsertUpdateItemConvert(itemConvert,TransID, connectionString, context);
				if(itemConvert.ItemTransferDetails != null && itemConvert.ItemTransferDetails.Count>0)
                {
                    foreach (var item in itemConvert.ItemTransferDetails)
                    {
                        ArrayList arrayList = new ArrayList();
                        item.ItemConvertId = itemConvert.ItemConvertId;
                       item.ItemConvertDetailsId = rp_ItemConvert.InsertUpdateItemConvertDetails(item, TransID, connectionString, context, (long)itemConvert.EntryUserMasterId);
						if (item.Quantity<=0)
						{
							rp_ItemConvert.DeleteItemConvertDetails(item.ItemConvertDetailsId, connectionString, context, (long)itemConvert.EntryUserMasterId);
						}
                    }
                }
				if (itemConvert.ItemConvertId>0)
				{
                                    // UserDefineValidation: Add/Edit (rollback on failure)
                                    if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, itemConvert.ItemConvertId, actionText, itemConvert.EntryUserMasterId, itemConvert.EntryVersion, out string _udfValMsg))
                {
                    context.RollbackTransaction();
                    statusCode.Code = (int)HttpStatusCode.NotAcceptable;
                    statusCode.Message = _udfValMsg;
                    return statusCode;
                }
                context.CommitTransaction();
                // UserDefineEvent: Add/Edit (post-commit)
                BLLAfterInsertUpdate.RunEvent(connectionString, formId, itemConvert.ItemConvertId, actionText, itemConvert.EntryUserMasterId, itemConvert.EntryVersion);
                    // context.CommitTransaction(ref TransID);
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
            //finally
            //{
            //    context.Disconnect();
            //}
            
        }
		public StatusCode GetItemConvert(string formdate, string todate, string fromPalletMasterId, string toPalletMasterId, string fromItemMasterId, string toItemMasterId, string companyMasterId, string branchGodownMasterId)

        {
            StatusCode statusCode = new StatusCode();
			try
			{
				statusCode.Code = (int)HttpStatusCode.OK;
				var companyList = rp_ItemConvert.GetItemConvert(formdate, todate, fromPalletMasterId, toPalletMasterId, fromItemMasterId,toItemMasterId, companyMasterId, branchGodownMasterId, connectionString);
				if (companyList?.Count > 0)
				{
					statusCode.Data = companyList;
					statusCode.Message = MessageResources.DataFound;
				}
				else
				{
					statusCode.Message = MessageResources.DataNotFound;
					statusCode.Data = new List<ItemConvertList>();
				}
			}
			catch (Exception e)
			{
				ExceptionLog.WriteErrorLog(e);
				statusCode.Code = (int)HttpStatusCode.InternalServerError;
				statusCode.Error = new Error();
				statusCode.Data = new List<ItemConvertList>();
				statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
				statusCode.Error.Message = Helpers.GetExceptionMessage(e);
			}
			return statusCode;
		}
		public StatusCode GetItemConvertById(decimal itemConvertId)
        {
			StatusCode statusCode = new StatusCode();
			try
			{
				ItemConvert order=new ItemConvert();

				var dsItemConvertDetails = rp_ItemConvert.GetItemConvertDetails(itemConvertId, connectionString);
				if(dsItemConvertDetails!=null)
                {
					if (dsItemConvertDetails != null && dsItemConvertDetails.Tables.Count > 0)
					{
						if (dsItemConvertDetails.Tables[0].Rows.Count > 0)
						{
							order = dsItemConvertDetails.Tables[0].ConvertToModel<ItemConvert>();

						}
					}
					if (dsItemConvertDetails != null && dsItemConvertDetails.Tables.Count > 1)
					{
						if (dsItemConvertDetails.Tables[1].Rows.Count>0)
                        {
							order.ItemTransferDetails = dsItemConvertDetails.Tables[1].ConvertToList<GlobalDetailList>();
                        }
					}
					if(itemConvertId>0)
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
				statusCode.Data = new ItemConvert();
				statusCode.Error.Code = "500";
				statusCode.Error.Message = e.Message;
			}
			return statusCode;
		}
		public StatusCode DeleteItemConvert(decimal itemConvertId, long? actionByUserMasterId, decimal formId)
		{
			StatusCode statusCode = new StatusCode();
            SqlDbConnection context = new SqlDbConnection();
            rp_ItemConvert = new RP_ItemConvert(context);
            RP_ItemConvert rp_ItemConvert2 = new RP_ItemConvert();
            context.BeginTransaction(connectionString, IsolationLevel.Serializable);
            try
			{
				var itemConvert = rp_ItemConvert2.GetItemConvertDetails(itemConvertId, connectionString);
				// UserDefineValidation: BEFORE DELETE (rollback on failure)
				if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, itemConvertId, "BEFORE DELETE", actionByUserMasterId ?? 0, string.Empty, out string _beforeDelValMsg))
				{
				    context.RollbackTransaction();
				    statusCode.Code = (int)HttpStatusCode.NotAcceptable;
				    statusCode.Message = _beforeDelValMsg;
				    return statusCode;
				}
				// UserDefineEvent: BEFORE DELETE (new connection)
				BLLAfterInsertUpdate.RunEvent(connectionString, formId, itemConvertId, "BEFORE DELETE", actionByUserMasterId ?? 0, string.Empty);
				bool result = rp_ItemConvert.DeleteItemConvert(itemConvertId, connectionString, context, actionByUserMasterId);
				if (result)
				{
				    // UserDefineValidation: AFTER DELETE (rollback on failure)
				    if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, itemConvertId, "AFTER DELETE", actionByUserMasterId ?? 0, string.Empty, out string _afterDelValMsg))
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
				    BLLAfterInsertUpdate.RunEvent(connectionString, formId, itemConvertId, "AFTER DELETE", actionByUserMasterId ?? 0, string.Empty);
                    statusCode.Code = (int)HttpStatusCode.OK;
					statusCode.Message = MessageResources.Recorddelete;
					ExceptionLog.WriteInfoLog(statusCode.Message + " : " + JsonConvert.SerializeObject(itemConvert), this.ToString(), "Delete");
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
				statusCode.Data = new ItemConvert();
				statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
				statusCode.Error.Message = e.Message;
			}
			return statusCode;
		}
		public StatusCode DeleteItemConvertDetails(decimal itemConvertDetailsId = 0, long? actionByUserMasterId = null)
		{
			StatusCode statusCode = new StatusCode();
            SqlDbConnection context = new SqlDbConnection();
            rp_ItemConvert = new RP_ItemConvert(context);
            context.BeginTransaction(connectionString, IsolationLevel.Serializable);
            try
			{
				bool result = rp_ItemConvert.DeleteItemConvertDetails(itemConvertDetailsId, connectionString, context, actionByUserMasterId);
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
