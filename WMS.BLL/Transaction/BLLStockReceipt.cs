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
    public class BLLStockReceipt
    {
		
        IRP_StockReceipt rp_StockReceipt;
        private readonly string connectionString = Helpers.ConnectionString;
        public BLLStockReceipt()
        {
            rp_StockReceipt = new RP_StockReceipt();
			
			connectionString = Helpers.ConnectionString;
        }
        public BLLStockReceipt(SqlDbConnection context)
        {
            rp_StockReceipt = new RP_StockReceipt(context);
			
		}
		public StatusCode InsertUpdate(StockReceipt stockReceipt, decimal formId)
		{
			SqlDbConnection context = new SqlDbConnection();
			StatusCode statusCode = new StatusCode();
			try
			{
                rp_StockReceipt = new RP_StockReceipt(context);
                context.BeginTransaction(connectionString, IsolationLevel.Serializable);
                string actionText = stockReceipt.StockReceiptId > 0 ? "Edit" : "Add";
				stockReceipt.StockReceiptId = rp_StockReceipt.InsertUpdateStockReceipt(stockReceipt,connectionString, context);
				if(stockReceipt.StockReceiptDetails!=null && stockReceipt.StockReceiptDetails.Count>0)
                {
                    foreach (var item in stockReceipt.StockReceiptDetails)
                    {
						item.StockReceiptId = stockReceipt.StockReceiptId;
						item.GodownMasterId = stockReceipt.GodownMasterId;
						item.PartyAccountMasterId = stockReceipt.PartyAccountMasterId;
                        item.StockReceiptDetailsId = rp_StockReceipt.InsertUpdateStockReceiptDetails(item,connectionString, context, (long)stockReceipt.EntryUserMasterId);
                        if(item.Quantity<=0)
                        {
							rp_StockReceipt.DeleteStockReceiptDetails(item.StockReceiptDetailsId, connectionString, context, (long)stockReceipt.EntryUserMasterId);
						}
					}
                }
				if (stockReceipt.StockReceiptId>0)
				{ 
					                // UserDefineValidation: Add/Edit (rollback on failure)
					                if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, stockReceipt.StockReceiptId, actionText, stockReceipt.EntryUserMasterId, stockReceipt.EntryVersion, out string _udfValMsg))
                {
                    context.RollbackTransaction();
                    statusCode.Code = (int)HttpStatusCode.NotAcceptable;
                    statusCode.Message = _udfValMsg;
                    return statusCode;
                }
                context.CommitTransaction();
                // UserDefineEvent: Add/Edit (post-commit)
                BLLAfterInsertUpdate.RunEvent(connectionString, formId, stockReceipt.StockReceiptId, actionText, stockReceipt.EntryUserMasterId, stockReceipt.EntryVersion);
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
		public StatusCode GetStockReceipt(StockReceipt stockReceipt)
        {
			StatusCode statusCode = new StatusCode();
			try
			{
				statusCode.Code = (int)HttpStatusCode.OK;
				var companyList = rp_StockReceipt.GetStockReceipt(stockReceipt, connectionString);
				if (companyList?.Count > 0)
				{
					statusCode.Data = companyList;
					statusCode.Message = MessageResources.DataFound;
				}
				else
				{
					statusCode.Message = MessageResources.DataNotFound;
					statusCode.Data = new List<StockReceiptList>();
				}
			}
			catch (Exception e)
			{
				ExceptionLog.WriteErrorLog(e);
				statusCode.Code = (int)HttpStatusCode.InternalServerError;
				statusCode.Error = new Error();
				statusCode.Data = new List<StockReceiptList>();
				statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
				statusCode.Error.Message = Helpers.GetExceptionMessage(e);
			}
			return statusCode;
		}
		public StatusCode GetStockReceiptById(decimal stockReceiptId)
        {
			StatusCode statusCode = new StatusCode();
			try
			{
				StockReceipt order=new StockReceipt();

				var dsStockReceiptDetails = rp_StockReceipt.GetStockReceiptDetails(stockReceiptId, connectionString);
				if(dsStockReceiptDetails!=null)
                {
					if (dsStockReceiptDetails != null && dsStockReceiptDetails.Tables.Count > 0)
					{
						if (dsStockReceiptDetails.Tables[0].Rows.Count > 0)
						{
							order = dsStockReceiptDetails.Tables[0].ConvertToModel<StockReceipt>();

						}
					}
					if (dsStockReceiptDetails != null && dsStockReceiptDetails.Tables.Count > 1)
					{
						if (dsStockReceiptDetails.Tables[1].Rows.Count>0)
                        {
							order.StockReceiptDetails = dsStockReceiptDetails.Tables[1].ConvertToList<StockReceiptDetails>();
                        }
					}
					if(stockReceiptId>0)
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
				statusCode.Data = new StockReceipt();
				statusCode.Error.Code = "500";
				statusCode.Error.Message = e.Message;
			}
			return statusCode;
		}
		public StatusCode DeleteStockReceipt(decimal stockReceiptId, long? actionByUserMasterId, decimal formId)
		{
			StatusCode statusCode = new StatusCode();
            SqlDbConnection context = new SqlDbConnection();
            rp_StockReceipt = new RP_StockReceipt(context);
            RP_StockReceipt rp_StockReceipt2 = new RP_StockReceipt();
            context.BeginTransaction(connectionString, IsolationLevel.Serializable);
            try
			{
				var stockReceipt = rp_StockReceipt2.GetStockReceiptDetails(stockReceiptId, connectionString);
				// UserDefineValidation: BEFORE DELETE (rollback on failure)
				if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, stockReceiptId, "BEFORE DELETE", actionByUserMasterId ?? 0, string.Empty, out string _beforeDelValMsg))
				{
				    context.RollbackTransaction();
				    statusCode.Code = (int)HttpStatusCode.NotAcceptable;
				    statusCode.Message = _beforeDelValMsg;
				    return statusCode;
				}
				// UserDefineEvent: BEFORE DELETE (new connection)
				BLLAfterInsertUpdate.RunEvent(connectionString, formId, stockReceiptId, "BEFORE DELETE", actionByUserMasterId ?? 0, string.Empty);
				bool result = rp_StockReceipt.DeleteStockReceipt(stockReceiptId, connectionString, context, actionByUserMasterId);
				if (result)
				{
				    // UserDefineValidation: AFTER DELETE (rollback on failure)
				    if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, stockReceiptId, "AFTER DELETE", actionByUserMasterId ?? 0, string.Empty, out string _afterDelValMsg))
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
				    BLLAfterInsertUpdate.RunEvent(connectionString, formId, stockReceiptId, "AFTER DELETE", actionByUserMasterId ?? 0, string.Empty);
                    statusCode.Code = (int)HttpStatusCode.OK;
					statusCode.Message = MessageResources.Recorddelete;
					ExceptionLog.WriteInfoLog(statusCode.Message + " : " + JsonConvert.SerializeObject(stockReceipt), this.ToString(), "Delete");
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
				statusCode.Data = new StockReceipt();
				statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
				statusCode.Error.Message = e.Message;
			}
			return statusCode;
		}
		public StatusCode DeleteStockReceiptDetails(decimal stockReceiptDetailsId = 0, long? actionByUserMasterId = null)
		{
			StatusCode statusCode = new StatusCode();
            SqlDbConnection context = new SqlDbConnection();
            rp_StockReceipt = new RP_StockReceipt(context);
            context.BeginTransaction(connectionString, IsolationLevel.Serializable);
            try
			{
				bool result = rp_StockReceipt.DeleteStockReceiptDetails(stockReceiptDetailsId, connectionString, context, actionByUserMasterId);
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
