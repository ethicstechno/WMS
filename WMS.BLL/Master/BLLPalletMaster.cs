using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Net;
using System.Text;
using System.Threading.Tasks;
using WMS.BLL.Common;
using WMS.Helper;
using WMS.Model;
using WMS.Model.Master;
using WMS.Repository;
using WMS.Repository.ServiceContracts.Global;
using WMS.Repository.ServiceContracts.Master;
using WMS.Repository.Services.Global;
using WMS.Repository.Services.Master;
using WMS.Repository.Services.Transaction;

namespace WMS.BLL.Master
{
    public class BLLPalletMaster
    {
        IRP_PalletMaster irp_PalletMaster;
        IRP_GlobalValidation iRP_GlobalValidation;
        private readonly string connectionString = Helpers.ConnectionString;
        public BLLPalletMaster()
        {
            irp_PalletMaster = new RP_PalletMaster();
            iRP_GlobalValidation = new RP_GlobalValidation();
            connectionString = Helpers.ConnectionString;
        }
        public BLLPalletMaster(SqlDbConnection context)
        {
            irp_PalletMaster = new RP_PalletMaster(context);
            iRP_GlobalValidation = new RP_GlobalValidation(context);
        }

		public StatusCode Get()
		{
			StatusCode statusCode = new StatusCode();
			try
			{
				statusCode.Code = (int)HttpStatusCode.OK;
				var palletList = irp_PalletMaster.Get(connectionString);
				if (palletList?.Count > 0)
				{
					statusCode.Data = palletList;
					statusCode.Message = MessageResources.DataFound;
				}
				else
				{
					statusCode.Message = MessageResources.DataNotFound;
					statusCode.Data = new List<PalletMaster>();
				}
			}
			catch (Exception e)
			{
				ExceptionLog.WriteErrorLog(e);
				statusCode.Code = (int)HttpStatusCode.InternalServerError;
				statusCode.Error = new Error();
				statusCode.Data = new List<PalletMaster>();
				statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
				statusCode.Error.Message = Helpers.GetExceptionMessage(e);
			}
			return statusCode;
		}

        public StatusCode GetPalletObj(int palletMasterId)
        {
            StatusCode statusCode = new StatusCode();

            try
            {
                var obj = irp_PalletMaster.GetPalletObj(palletMasterId, connectionString);

                if (obj != null)
                {
                    statusCode.Code = (int)HttpStatusCode.OK;
                    statusCode.Message = MessageResources.DataFound;
                    statusCode.Data = obj;
                }
                else
                {
                    statusCode.Code = (int)HttpStatusCode.NotFound;
                    statusCode.Message = MessageResources.DataNotFound;
                    statusCode.Data = new PalletMaster();
                }
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Error = new Error();
                statusCode.Data = new PalletMaster();
                statusCode.Error.Code = "500";
                statusCode.Error.Message = e.Message;
            }

            return statusCode;
        }

        public StatusCode InsertUpdate(PalletMaster palletMaster)
        {
            SqlDbConnection context = new SqlDbConnection();
            StatusCode statusCode = new StatusCode();

            try
            {
                var palletDuplicateFound = iRP_GlobalValidation.DuplicateFound(palletMaster.PalletName, "PalletMaster", connectionString);
                if (palletDuplicateFound.Rows.Count > 0)
                {
                    var records = palletDuplicateFound.ConvertToList<PalletMaster>();
                    var found = records.Where(x => x.PalletMasterId != palletMaster.PalletMasterId).Any();
                    if (found)
                    {
                        statusCode.Code = (int)HttpStatusCode.Found;
                        statusCode.Message = MessageResources.DataFound;
                        return statusCode;
                    }
                }
                irp_PalletMaster = new RP_PalletMaster(context);
                context.BeginTransaction(connectionString, IsolationLevel.Serializable);
                if (!string.IsNullOrEmpty(palletMaster.PalletCode))
                {
                    palletMaster.QRCodeUrl = Helpers.QRCodeGenerate(palletMaster.PalletCode, palletMaster.PalletName, "QRCode.png", FloderName.PalletMaster.ToString(), palletMaster.PalletCode, false);
                }
                palletMaster.PalletMasterId = irp_PalletMaster.InsertUpdate(palletMaster, connectionString, context);
                if (palletMaster.PalletMasterId > 0)
                {
                    iRP_GlobalValidation.MasterCodeInsertUpdate(palletMaster.FormId, palletMaster.PalletCode,connectionString, context);
                }
                context.CommitTransaction();
                statusCode.Code = (int)HttpStatusCode.OK;
                statusCode.Message = MessageResources.Recordsave;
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

        public StatusCode Delete(decimal palletMasterId)
        {
            StatusCode statusCode = new StatusCode();
            SqlDbConnection context = new SqlDbConnection();
            irp_PalletMaster = new RP_PalletMaster(context);
            RP_PalletMaster irp_PalletMaster2 = new RP_PalletMaster();
            context.BeginTransaction(connectionString, IsolationLevel.Serializable);
            try
            {
                var checkDeleteValidation = BLLCommonAttribute.CheckMasterValidation("PalletMaster", "PalletMaster", palletMasterId);
                if (checkDeleteValidation.Code == (int)HttpStatusCode.OK && checkDeleteValidation.Data.ToBool())
                {
                    statusCode.Code = (int)HttpStatusCode.BadRequest;
                    statusCode.Message = checkDeleteValidation.Message;
                    return statusCode;
                }

                var palletMaster = irp_PalletMaster2.GetPalletObj(palletMasterId, connectionString);
                bool response = irp_PalletMaster.Delete(palletMasterId, connectionString, context);
                if (response)
                {
                    context.CommitTransaction();
                    statusCode.Code = (int)HttpStatusCode.OK;
                    statusCode.Message = MessageResources.Recorddelete;
                    ExceptionLog.WriteInfoLog(statusCode.Message + " : " + JsonConvert.SerializeObject(palletMaster), this.ToString(), "Delete");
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
                statusCode.Data = new PalletMaster();
                statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
                statusCode.Error.Message = e.Message;
            }
            return statusCode;
        }
    }
}
