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
		public StatusCode InsertUpdate(StockReceipt stockReceipt)
		{
			SqlDbConnection context = new SqlDbConnection();
			StatusCode statusCode = new StatusCode();
			try
			{
                rp_StockReceipt = new RP_StockReceipt(context);
                context.BeginTransaction(connectionString, IsolationLevel.Serializable);
				stockReceipt.StockReceiptId = rp_StockReceipt.InsertUpdateStockReceipt(stockReceipt,connectionString, context);
				if(stockReceipt.StockReceiptDetails!=null && stockReceipt.StockReceiptDetails.Count>0)
                {
                    foreach (var item in stockReceipt.StockReceiptDetails)
                    {
						item.StockReceiptId = stockReceipt.StockReceiptId;
						item.GodownMasterId = stockReceipt.GodownMasterId;
						item.PartyAccountMasterId = stockReceipt.PartyAccountMasterId;
                        item.StockReceiptDetailsId = rp_StockReceipt.InsertUpdateStockReceiptDetails(item,connectionString, context);
                        if(item.Quantity<=0)
                        {
							rp_StockReceipt.DeleteStockReceiptDetails(item.StockReceiptDetailsId, connectionString, context);
						}
					}
                }
				if (stockReceipt.StockReceiptId>0)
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
		public StatusCode DeleteStockReceipt(decimal stockReceiptId = 0)
		{
			StatusCode statusCode = new StatusCode();
            SqlDbConnection context = new SqlDbConnection();
            rp_StockReceipt = new RP_StockReceipt(context);
            RP_StockReceipt rp_StockReceipt2 = new RP_StockReceipt();
            context.BeginTransaction(connectionString, IsolationLevel.Serializable);
            try
			{
				var stockReceipt = rp_StockReceipt2.GetStockReceiptDetails(stockReceiptId, connectionString);
				bool result = rp_StockReceipt.DeleteStockReceipt(stockReceiptId, connectionString, context);
				if (result)
				{
                    context.CommitTransaction();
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
		public StatusCode DeleteStockReceiptDetails(decimal stockReceiptDetailsId = 0)
		{
			StatusCode statusCode = new StatusCode();
            SqlDbConnection context = new SqlDbConnection();
            rp_StockReceipt = new RP_StockReceipt(context);
            context.BeginTransaction(connectionString, IsolationLevel.Serializable);
            try
			{
				bool result = rp_StockReceipt.DeleteStockReceiptDetails(stockReceiptDetailsId, connectionString, context);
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
