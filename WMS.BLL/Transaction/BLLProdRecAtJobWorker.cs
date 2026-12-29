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
    public class BLLProdRecAtJobWorker
    {
		
        IRP_ProdRecAtJobWorker rp_ProdRecAtJobWorker;
        private readonly string connectionString = Helpers.ConnectionString;
        public BLLProdRecAtJobWorker()
        {
            rp_ProdRecAtJobWorker = new RP_ProdRecAtJobWorker();
			
			connectionString = Helpers.ConnectionString;
        }
        public BLLProdRecAtJobWorker(SqlDbConnection context)
        {
            rp_ProdRecAtJobWorker = new RP_ProdRecAtJobWorker(context);
			
		}
		public StatusCode InsertUpdate(ProdRecAtJobWorker prodRecAtJobWorker, decimal formId)
		{
			SqlDbConnection context = new SqlDbConnection();
			StatusCode statusCode = new StatusCode();
			try
			{
                rp_ProdRecAtJobWorker = new RP_ProdRecAtJobWorker(context);
                context.BeginTransaction(connectionString, IsolationLevel.Serializable);
                string actionText = prodRecAtJobWorker.ProdRecAtJobWorkerId > 0 ? "Edit" : "Add";
				prodRecAtJobWorker.ProdRecAtJobWorkerId = rp_ProdRecAtJobWorker.InsertUpdateProdRecAtJobWorker(prodRecAtJobWorker,connectionString, context);
				if(prodRecAtJobWorker.ProdRecAtJobWorkerDetails!=null && prodRecAtJobWorker.ProdRecAtJobWorkerDetails.Count>0)
                {
                    foreach (var item in prodRecAtJobWorker.ProdRecAtJobWorkerDetails)
                    {
						item.ProdRecAtJobWorkerId = prodRecAtJobWorker.ProdRecAtJobWorkerId;
						item.GodownMasterId = prodRecAtJobWorker.GodownMasterId;
						item.PartyAccountMasterId = prodRecAtJobWorker.PartyAccountMasterId;
                        item.ProdRecAtJobWorkerDetailsId = rp_ProdRecAtJobWorker.InsertUpdateProdRecAtJobWorkerDetails(item,connectionString, context, (long)prodRecAtJobWorker.EntryUserMasterId);
                        if(item.Quantity<=0)
                        {
							rp_ProdRecAtJobWorker.DeleteProdRecAtJobWorkerDetails(item.ProdRecAtJobWorkerDetailsId, connectionString, context, (long)prodRecAtJobWorker.EntryUserMasterId);
						}
					}
                }
				if (prodRecAtJobWorker.ProdRecAtJobWorkerId>0)
				{ 
					                // UserDefineValidation: Add/Edit (rollback on failure)
					                if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, prodRecAtJobWorker.ProdRecAtJobWorkerId, actionText, prodRecAtJobWorker.EntryUserMasterId, prodRecAtJobWorker.EntryVersion, out string _udfValMsg))
                {
                    context.RollbackTransaction();
                    statusCode.Code = (int)HttpStatusCode.NotAcceptable;
                    statusCode.Message = _udfValMsg;
                    return statusCode;
                }
                context.CommitTransaction();
                // UserDefineEvent: Add/Edit (post-commit)
                BLLAfterInsertUpdate.RunEvent(connectionString, formId, prodRecAtJobWorker.ProdRecAtJobWorkerId, actionText, prodRecAtJobWorker.EntryUserMasterId, prodRecAtJobWorker.EntryVersion);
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
		public StatusCode GetProdRecAtJobWorker(ProdRecAtJobWorker prodRecAtJobWorker)
        {
			StatusCode statusCode = new StatusCode();
			try
			{
				statusCode.Code = (int)HttpStatusCode.OK;
				var companyList = rp_ProdRecAtJobWorker.GetProdRecAtJobWorker(prodRecAtJobWorker, connectionString);
				if (companyList?.Count > 0)
				{
					statusCode.Data = companyList;
					statusCode.Message = MessageResources.DataFound;
				}
				else
				{
					statusCode.Message = MessageResources.DataNotFound;
					statusCode.Data = new List<ProdRecAtJobWorkerList>();
				}
			}
			catch (Exception e)
			{
				ExceptionLog.WriteErrorLog(e);
				statusCode.Code = (int)HttpStatusCode.InternalServerError;
				statusCode.Error = new Error();
				statusCode.Data = new List<ProdRecAtJobWorkerList>();
				statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
				statusCode.Error.Message = Helpers.GetExceptionMessage(e);
			}
			return statusCode;
		}
		public StatusCode GetProdRecAtJobWorkerById(decimal prodRecAtJobWorkerId)
        {
			StatusCode statusCode = new StatusCode();
			try
			{
				ProdRecAtJobWorker order=new ProdRecAtJobWorker();

				var dsProdRecAtJobWorkerDetails = rp_ProdRecAtJobWorker.GetProdRecAtJobWorkerDetails(prodRecAtJobWorkerId, connectionString);
				if(dsProdRecAtJobWorkerDetails!=null)
                {
					if (dsProdRecAtJobWorkerDetails != null && dsProdRecAtJobWorkerDetails.Tables.Count > 0)
					{
						if (dsProdRecAtJobWorkerDetails.Tables[0].Rows.Count > 0)
						{
							order = dsProdRecAtJobWorkerDetails.Tables[0].ConvertToModel<ProdRecAtJobWorker>();

						}
					}
					if (dsProdRecAtJobWorkerDetails != null && dsProdRecAtJobWorkerDetails.Tables.Count > 1)
					{
						if (dsProdRecAtJobWorkerDetails.Tables[1].Rows.Count>0)
                        {
							order.ProdRecAtJobWorkerDetails = dsProdRecAtJobWorkerDetails.Tables[1].ConvertToList<ProdRecAtJobWorkerDetails>();
                        }
					}
					if(prodRecAtJobWorkerId>0)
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
				statusCode.Data = new ProdRecAtJobWorker();
				statusCode.Error.Code = "500";
				statusCode.Error.Message = e.Message;
			}
			return statusCode;
		}
		public StatusCode DeleteProdRecAtJobWorker(decimal prodRecAtJobWorkerId, long? actionByUserMasterId, decimal formId)
		{
			StatusCode statusCode = new StatusCode();
            SqlDbConnection context = new SqlDbConnection();
            rp_ProdRecAtJobWorker = new RP_ProdRecAtJobWorker(context);
            RP_ProdRecAtJobWorker rp_ProdRecAtJobWorker2 = new RP_ProdRecAtJobWorker();
            context.BeginTransaction(connectionString, IsolationLevel.Serializable);
            try
			{
				var prodRecAtJobWorker = rp_ProdRecAtJobWorker2.GetProdRecAtJobWorkerDetails(prodRecAtJobWorkerId, connectionString);
				// UserDefineValidation: BEFORE DELETE (rollback on failure)
				if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, prodRecAtJobWorkerId, "BEFORE DELETE", actionByUserMasterId ?? 0, string.Empty, out string _beforeDelValMsg))
				{
				    context.RollbackTransaction();
				    statusCode.Code = (int)HttpStatusCode.NotAcceptable;
				    statusCode.Message = _beforeDelValMsg;
				    return statusCode;
				}
				// UserDefineEvent: BEFORE DELETE (new connection)
				BLLAfterInsertUpdate.RunEvent(connectionString, formId, prodRecAtJobWorkerId, "BEFORE DELETE", actionByUserMasterId ?? 0, string.Empty);
				bool result = rp_ProdRecAtJobWorker.DeleteProdRecAtJobWorker(prodRecAtJobWorkerId, connectionString, context, actionByUserMasterId);
				if (result)
				{
				    // UserDefineValidation: AFTER DELETE (rollback on failure)
				    if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, prodRecAtJobWorkerId, "AFTER DELETE", actionByUserMasterId ?? 0, string.Empty, out string _afterDelValMsg))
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
				    BLLAfterInsertUpdate.RunEvent(connectionString, formId, prodRecAtJobWorkerId, "AFTER DELETE", actionByUserMasterId ?? 0, string.Empty);
					statusCode.Code = (int)HttpStatusCode.OK;
					statusCode.Message = MessageResources.Recorddelete;
					ExceptionLog.WriteInfoLog(statusCode.Message + " : " + JsonConvert.SerializeObject(prodRecAtJobWorker), this.ToString(), "Delete");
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
				statusCode.Data = new ProdRecAtJobWorker();
				statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
				statusCode.Error.Message = e.Message;
			}
			return statusCode;
		}
		public StatusCode DeleteProdRecAtJobWorkerDetails(decimal prodRecAtJobWorkerDetailsId = 0, long? actionByUserMasterId = null)
		{
			StatusCode statusCode = new StatusCode();
            SqlDbConnection context = new SqlDbConnection();
            rp_ProdRecAtJobWorker = new RP_ProdRecAtJobWorker(context);
            context.BeginTransaction(connectionString, IsolationLevel.Serializable);
            try
			{
				bool result = rp_ProdRecAtJobWorker.DeleteProdRecAtJobWorkerDetails(prodRecAtJobWorkerDetailsId, connectionString, context, actionByUserMasterId);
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
