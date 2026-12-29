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

        public StatusCode InsertUpdate(PalletMaster palletMaster, decimal formId)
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
                string actionText = palletMaster.PalletMasterId > 0 ? "Edit" : "Add";
                if (!string.IsNullOrEmpty(palletMaster.PalletCode))
                {
                    palletMaster.QRCodeUrl = Helpers.QRCodeGenerate(palletMaster.PalletCode, palletMaster.PalletName, "QRCode.png", FloderName.PalletMaster.ToString(), palletMaster.PalletCode, false);
                }
                palletMaster.PalletMasterId = irp_PalletMaster.InsertUpdate(palletMaster, connectionString, context);
                if (palletMaster.PalletMasterId > 0)
                {
                    iRP_GlobalValidation.MasterCodeInsertUpdate(palletMaster.FormId, palletMaster.PalletCode,connectionString, context);
                }
                                // UserDefineValidation: Add/Edit (rollback on failure)
                                if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, palletMaster.PalletMasterId, actionText, palletMaster.EntryUserMasterId, palletMaster.EntryVersion, out string _udfValMsg))
                {
                    context.RollbackTransaction();
                    statusCode.Code = (int)HttpStatusCode.NotAcceptable;
                    statusCode.Message = _udfValMsg;
                    return statusCode;
                }
                context.CommitTransaction();
                // UserDefineEvent: Add/Edit (post-commit)
                BLLAfterInsertUpdate.RunEvent(connectionString, formId, palletMaster.PalletMasterId, actionText, palletMaster.EntryUserMasterId, palletMaster.EntryVersion);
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

        public StatusCode Delete(decimal palletMasterId, long? actionByUserMasterId, decimal formId)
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
                // UserDefineValidation: BEFORE DELETE (rollback on failure)
                if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, palletMasterId, "BEFORE DELETE", actionByUserMasterId ?? 0, string.Empty, out string _beforeDelValMsg))
                {
                    context.RollbackTransaction();
                    statusCode.Code = (int)HttpStatusCode.NotAcceptable;
                    statusCode.Message = _beforeDelValMsg;
                    return statusCode;
                }
                // UserDefineEvent: BEFORE DELETE (new connection)
                BLLAfterInsertUpdate.RunEvent(connectionString, formId, palletMasterId, "BEFORE DELETE", actionByUserMasterId ?? 0, string.Empty);
                bool response = irp_PalletMaster.Delete(palletMasterId, connectionString, context, actionByUserMasterId);
                if (response)
                {
                    // UserDefineValidation: AFTER DELETE (rollback on failure)
                    if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, palletMasterId, "AFTER DELETE", actionByUserMasterId ?? 0, string.Empty, out string _afterDelValMsg))
                    {
                        context.RollbackTransaction();
                        statusCode.Code = (int)HttpStatusCode.NotAcceptable;
                        statusCode.Message = _afterDelValMsg;
                        return statusCode;
                    }
                }
                if (response)
                {
                    context.CommitTransaction();
                    // UserDefineEvent: AFTER DELETE (post-commit)
                    BLLAfterInsertUpdate.RunEvent(connectionString, formId, palletMasterId, "AFTER DELETE", actionByUserMasterId ?? 0, string.Empty);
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
