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
    public class BLLMaterialLoading
    {
        #region Member
        IRP_MaterialLoading rp_MaterialLoading;
        private readonly string connectionString = Helpers.ConnectionString;
        public BLLMaterialLoading()
        {
            rp_MaterialLoading = new RP_MaterialLoading();
			
			connectionString = Helpers.ConnectionString;
        }
        public BLLMaterialLoading(SqlDbConnection context)
        {
            rp_MaterialLoading = new RP_MaterialLoading(context);
			
		}
        #endregion
        public StatusCode InsertUpdate(MaterialLoading itemConvert, decimal formId)
		{
			SqlDbConnection context = new SqlDbConnection();
			StatusCode statusCode = new StatusCode();
			try
			{
                rp_MaterialLoading = new RP_MaterialLoading(context);
                context.BeginTransaction(connectionString, IsolationLevel.Serializable);
                string actionText = itemConvert.MaterialLoadingId > 0 ? "Edit" : "Add";
				itemConvert.MaterialLoadingId = rp_MaterialLoading.InsertUpdateMaterialLoading(itemConvert,connectionString, context);
				if(itemConvert.ItemTransferDetails != null && itemConvert.ItemTransferDetails.Count>0)
                {
                    foreach (var item in itemConvert.ItemTransferDetails)
                    {
						item.MaterialLoadingId = itemConvert.MaterialLoadingId;
						item.MaterialLoadingDetailsId = rp_MaterialLoading.InsertUpdateMaterialLoadingDetails(item,connectionString, context, (long)itemConvert.EntryUserMasterId); 
						if(item.MaterialLoadingDetailsPalletLink != null) 
						{
							foreach (var item1 in item.MaterialLoadingDetailsPalletLink)
							{
								item1.MaterialLoadingId = item.MaterialLoadingId;
								item1.MaterialLoadingDetailsId = item.MaterialLoadingDetailsId;
                                item1.MaterialLoadingDetailsPalletLinkId = rp_MaterialLoading.InsertUpdateMaterialLoadingDetailsPalletLink(item1, connectionString, context, (long)itemConvert.EntryUserMasterId);
                                if (item1.Quantity <= 0)
								{
									rp_MaterialLoading.DeleteMaterialLoadingAdviceDetails(item1.MaterialLoadingDetailsPalletLinkId, connectionString, context, (long)itemConvert.EntryUserMasterId);
								}
								
							}
                        }
                        if (item.LodingQty <= 0 &&  item.BreakageQty <=0 )
                        {
                            rp_MaterialLoading.DeleteMaterialLoadingDetails(item.MaterialLoadingDetailsId, connectionString, context, (long)itemConvert.EntryUserMasterId);
                        }

                    }
                }
				if (itemConvert.MaterialLoadingId>0)
				{ 
					                // UserDefineValidation: Add/Edit (rollback on failure)
					                if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, itemConvert.MaterialLoadingId, actionText, itemConvert.EntryUserMasterId, itemConvert.EntryVersion, out string _udfValMsg))
                {
                    context.RollbackTransaction();
                    statusCode.Code = (int)HttpStatusCode.NotAcceptable;
                    statusCode.Message = _udfValMsg;
                    return statusCode;
                }
                context.CommitTransaction();
                // UserDefineEvent: Add/Edit (post-commit)
                BLLAfterInsertUpdate.RunEvent(connectionString, formId, itemConvert.MaterialLoadingId, actionText, itemConvert.EntryUserMasterId, itemConvert.EntryVersion);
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
		public StatusCode GetMaterialLoading(string formdate, string todate, string palletMasterId, string locationMasterId, string partyAccountMasterId, string companyMasterId, string branchGodownMasterId)

        {
            StatusCode statusCode = new StatusCode();
			try
			{
				statusCode.Code = (int)HttpStatusCode.OK;
				var companyList = rp_MaterialLoading.GetMaterialLoading(formdate, todate, palletMasterId, locationMasterId,partyAccountMasterId, companyMasterId, branchGodownMasterId, connectionString);
				if (companyList?.Count > 0)
				{
					statusCode.Data = companyList;
					statusCode.Message = MessageResources.DataFound;
				}
				else
				{
					statusCode.Message = MessageResources.DataNotFound;
					statusCode.Data = new List<MaterialLoadingList>();
				}
			}
			catch (Exception e)
			{
				ExceptionLog.WriteErrorLog(e);
				statusCode.Code = (int)HttpStatusCode.InternalServerError;
				statusCode.Error = new Error();
				statusCode.Data = new List<MaterialLoadingList>();
				statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
				statusCode.Error.Message = Helpers.GetExceptionMessage(e);
			}
			return statusCode;
		}
		public StatusCode GetMaterialLoadingById(decimal itemConvertId)
        {
			StatusCode statusCode = new StatusCode();
			try
			{
				MaterialLoading order=new MaterialLoading();

				var dsMaterialLoadingDetails = rp_MaterialLoading.GetMaterialLoadingDetails(itemConvertId, connectionString);
				if(dsMaterialLoadingDetails!=null)
                {
					if (dsMaterialLoadingDetails != null && dsMaterialLoadingDetails.Tables.Count > 0)
					{
						if (dsMaterialLoadingDetails.Tables[0].Rows.Count > 0)
						{
							order = dsMaterialLoadingDetails.Tables[0].ConvertToModel<MaterialLoading>();

						}
					}
                    if (dsMaterialLoadingDetails != null && dsMaterialLoadingDetails.Tables.Count > 1)
                    {
                        if (dsMaterialLoadingDetails.Tables[1].Rows.Count > 0)
                        {
                            order.ItemTransferDetails = dsMaterialLoadingDetails.Tables[1].ConvertToList<GlobalDetailList>();
                        }
                    }
					if (dsMaterialLoadingDetails != null && dsMaterialLoadingDetails.Tables.Count > 2 && order.ItemTransferDetails != null)
                    {
                        if (dsMaterialLoadingDetails.Tables[2].Rows.Count > 0)
                        {
							var allLinks = dsMaterialLoadingDetails.Tables[2].ConvertToList<MaterialLoadingDetailsPalletLink>();
							foreach (var detail in order.ItemTransferDetails)
							{
								detail.MaterialLoadingDetailsPalletLink = allLinks
									.Where(l => l.MaterialLoadingDetailsId == detail.MaterialLoadingDetailsId)
									.ToList();
							}
                        }
                    }					
                    if (itemConvertId>0)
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
				statusCode.Data = new MaterialLoading();
				statusCode.Error.Code = "500";
				statusCode.Error.Message = e.Message;
			}
			return statusCode;
		}
        public StatusCode GetMaterialLoadingDetailsData(string accountMasterId, string docNo, string fromDate, string toDate, string categoryMasterId, string companyMasterId, string branchGodownMasterId)
        {
            StatusCode statusCode = new StatusCode();
            try
            {
                statusCode.Code = (int)HttpStatusCode.OK;
                var companyList = rp_MaterialLoading.GetMaterialLoadingDetailsData(accountMasterId, docNo, fromDate, toDate, categoryMasterId,companyMasterId,branchGodownMasterId, connectionString);
                if (companyList?.Count > 0)
                {
                    statusCode.Data = companyList;
                    statusCode.Message = MessageResources.DataFound;
                }
                else
                {
                    statusCode.Message = MessageResources.DataNotFound;
                    statusCode.Data = new List<GlobalDetailList>();
                }
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Error = new Error();
                statusCode.Data = new List<GlobalDetailList>();
                statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
                statusCode.Error.Message = Helpers.GetExceptionMessage(e);
            }
            return statusCode;
        }
        public StatusCode GetMaterialLoadingAdviceDetails(GetPeraMaterialLoadingDetailsPalletLink modelPara,string materialLoadingId)
        {
            StatusCode statusCode = new StatusCode();
            try
            {
                statusCode.Code = (int)HttpStatusCode.OK;
                var companyList = rp_MaterialLoading.GetMaterialLoadingAdviceDetails(modelPara, materialLoadingId, connectionString);
                if (companyList?.Count > 0)
                {
                    statusCode.Data = companyList;
                    statusCode.Message = MessageResources.DataFound;
                }
                else
                {
                    statusCode.Message = MessageResources.DataNotFound;
                    statusCode.Data = new List<MaterialAdviceLoadingList>();
                }
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Error = new Error();
                statusCode.Data = new List<MaterialAdviceLoadingList>();
                statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
                statusCode.Error.Message = Helpers.GetExceptionMessage(e);
            }
            return statusCode;
        }        
        public StatusCode DeleteMaterialLoading(decimal materialLoadingId, long? actionByUserMasterId, decimal formId)
		{
			StatusCode statusCode = new StatusCode();
            SqlDbConnection context = new SqlDbConnection();
            rp_MaterialLoading = new RP_MaterialLoading(context);
            RP_MaterialLoading rp_MaterialLoading2 = new RP_MaterialLoading();
            context.BeginTransaction(connectionString, IsolationLevel.Serializable);
            try
			{
				var materialLoading = rp_MaterialLoading2.GetMaterialLoadingDetails(materialLoadingId, connectionString);
				// UserDefineValidation: BEFORE DELETE (rollback on failure)
				if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, materialLoadingId, "BEFORE DELETE", actionByUserMasterId ?? 0, string.Empty, out string _beforeDelValMsg))
				{
				    context.RollbackTransaction();
				    statusCode.Code = (int)HttpStatusCode.NotAcceptable;
				    statusCode.Message = _beforeDelValMsg;
				    return statusCode;
				}
				// UserDefineEvent: BEFORE DELETE (new connection)
				BLLAfterInsertUpdate.RunEvent(connectionString, formId, materialLoadingId, "BEFORE DELETE", actionByUserMasterId ?? 0, string.Empty);
				bool result = rp_MaterialLoading.DeleteMaterialLoading(materialLoadingId, connectionString, context, actionByUserMasterId);
				if (result)
				{
				    // UserDefineValidation: AFTER DELETE (rollback on failure)
				    if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, materialLoadingId, "AFTER DELETE", actionByUserMasterId ?? 0, string.Empty, out string _afterDelValMsg))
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
				    BLLAfterInsertUpdate.RunEvent(connectionString, formId, materialLoadingId, "AFTER DELETE", actionByUserMasterId ?? 0, string.Empty);
                    statusCode.Code = (int)HttpStatusCode.OK;
					statusCode.Message = MessageResources.Recorddelete;
					ExceptionLog.WriteInfoLog(statusCode.Message + " : " + JsonConvert.SerializeObject(materialLoading), this.ToString(), "Delete");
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
				statusCode.Data = new MaterialLoading();
				statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
				statusCode.Error.Message = e.Message;
			}
			return statusCode;
		}
		public StatusCode DeleteMaterialLoadingDetails(decimal itemConvertDetailsId = 0, long? actionByUserMasterId = null)
		{
			StatusCode statusCode = new StatusCode();
            SqlDbConnection context = new SqlDbConnection();
            rp_MaterialLoading = new RP_MaterialLoading(context);
            context.BeginTransaction(connectionString, IsolationLevel.Serializable);
            try
			{
				bool result = rp_MaterialLoading.DeleteMaterialLoadingDetails(itemConvertDetailsId, connectionString, context, actionByUserMasterId);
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
