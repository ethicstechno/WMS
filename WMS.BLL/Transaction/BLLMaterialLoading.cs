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
        public StatusCode InsertUpdate(MaterialLoading itemConvert)
		{
			SqlDbConnection context = new SqlDbConnection();
			StatusCode statusCode = new StatusCode();
			try
			{
                rp_MaterialLoading = new RP_MaterialLoading(context);
                context.BeginTransaction(connectionString, IsolationLevel.Serializable);
				itemConvert.MaterialLoadingId = rp_MaterialLoading.InsertUpdateMaterialLoading(itemConvert,connectionString, context);
				if(itemConvert.ItemTransferDetails != null && itemConvert.ItemTransferDetails.Count>0)
                {
                    foreach (var item in itemConvert.ItemTransferDetails)
                    {
						item.MaterialLoadingId = itemConvert.MaterialLoadingId;
						item.MaterialLoadingDetailsId = rp_MaterialLoading.InsertUpdateMaterialLoadingDetails(item,connectionString, context); 
						if(item.MaterialLoadingDetailsPalletLink != null) 
						{ 
							foreach (var item1 in item.MaterialLoadingDetailsPalletLink)
							{
								item1.MaterialLoadingId = item.MaterialLoadingId;
								item1.MaterialLoadingDetailsId = item.MaterialLoadingDetailsId;
                                item1.MaterialLoadingDetailsPalletLinkId = rp_MaterialLoading.InsertUpdateMaterialLoadingDetailsPalletLink(item1, connectionString, context);
                                if (item1.Quantity <= 0)
								{
									rp_MaterialLoading.DeleteMaterialLoadingAdviceDetails(item1.MaterialLoadingDetailsPalletLinkId, connectionString, context);
								}
								
							}
                        }
                        if (item.LodingQty <= 0 &&  item.BreakageQty <=0 )
                        {
                            rp_MaterialLoading.DeleteMaterialLoadingDetails(item.MaterialLoadingDetailsId, connectionString, context);
                        }

                    }
                }
				if (itemConvert.MaterialLoadingId>0)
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
							order.ItemTransferDetails[0].MaterialLoadingDetailsPalletLink = dsMaterialLoadingDetails.Tables[2].ConvertToList<MaterialLoadingDetailsPalletLink>();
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
        public StatusCode DeleteMaterialLoading(decimal materialLoadingId = 0)
		{
			StatusCode statusCode = new StatusCode();
            SqlDbConnection context = new SqlDbConnection();
            rp_MaterialLoading = new RP_MaterialLoading(context);
            RP_MaterialLoading rp_MaterialLoading2 = new RP_MaterialLoading();
            context.BeginTransaction(connectionString, IsolationLevel.Serializable);
            try
			{
				var materialLoading = rp_MaterialLoading2.GetMaterialLoadingDetails(materialLoadingId, connectionString);
				bool result = rp_MaterialLoading.DeleteMaterialLoading(materialLoadingId, connectionString, context);
				if (result)
				{
                    context.CommitTransaction();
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
		public StatusCode DeleteMaterialLoadingDetails(decimal itemConvertDetailsId = 0)
		{
			StatusCode statusCode = new StatusCode();
            SqlDbConnection context = new SqlDbConnection();
            rp_MaterialLoading = new RP_MaterialLoading(context);
            context.BeginTransaction(connectionString, IsolationLevel.Serializable);
            try
			{
				bool result = rp_MaterialLoading.DeleteMaterialLoadingDetails(itemConvertDetailsId, connectionString, context);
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
