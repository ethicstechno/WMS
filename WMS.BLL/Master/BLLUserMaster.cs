using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Net;
using System.Reflection;
using System.Text;
using System.Threading.Tasks;
using WMS.Helper;
using WMS.BLL.Common;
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
    public class BLLUserMaster
    {
        IRP_UserMaster irp_UserMaster;
        IRP_GlobalValidation iRP_GlobalValidation;
        private readonly string connectionString = Helpers.ConnectionString;
        public BLLUserMaster()
        {
            irp_UserMaster = new RP_UserMaster();
            iRP_GlobalValidation = new RP_GlobalValidation();
            connectionString = Helpers.ConnectionString;
        }
        public BLLUserMaster(SqlDbConnection context)
        {
            irp_UserMaster = new RP_UserMaster(context);
            iRP_GlobalValidation = new RP_GlobalValidation(context);
        }

		public StatusCode Get()
		{
			StatusCode statusCode = new StatusCode();
			try
			{
				statusCode.Code = (int)HttpStatusCode.OK;
				var userList = irp_UserMaster.Get(connectionString);
				if (userList?.Count > 0)
				{
					statusCode.Data = userList;
					statusCode.Message = MessageResources.DataFound;
				}
				else
				{
					statusCode.Message = MessageResources.DataNotFound;
					statusCode.Data = new List<UserMaster>();
				}
			}
			catch (Exception e)
			{
				ExceptionLog.WriteErrorLog(e);
				statusCode.Code = (int)HttpStatusCode.InternalServerError;
				statusCode.Error = new Error();
				statusCode.Data = new List<UserMaster>();
				statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
				statusCode.Error.Message = Helpers.GetExceptionMessage(e);
			}
			return statusCode;
		}

        public StatusCode GetUserObj(int userMasterId)
        {
            StatusCode statusCode = new StatusCode();

            try
            {
                var obj = irp_UserMaster.GetUserObj(userMasterId, connectionString);
                List<int> DivisionMasterId = new List<int>();
                if (obj != null)
                {
                    string s = obj.RestrictedDivisionMasterId;
                    string[] DivisionMaster = s.Split(',');
                    for (int i = 0; i < DivisionMaster.Length; i++)
                    {
                        DivisionMaster[i] = DivisionMaster[i].Trim();
                        DivisionMasterId.Add(Convert.ToInt32(DivisionMaster[i]));
                    }
                    obj.DivisionMasterId = DivisionMasterId;
                    statusCode.Code = (int)HttpStatusCode.OK;
                    statusCode.Message = MessageResources.DataFound;
                    statusCode.Data = obj;
                }
                else
                {
                    statusCode.Code = (int)HttpStatusCode.NotFound;
                    statusCode.Message = MessageResources.DataNotFound;
                    statusCode.Data = new UserMaster();
                }
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Error = new Error();
                statusCode.Data = new UserMaster();
                statusCode.Error.Code = "500";
                statusCode.Error.Message = e.Message;
            }

            return statusCode;
        }

        public StatusCode InsertUpdate(UserMaster userMaster, decimal formId)
        {
            SqlDbConnection context = new SqlDbConnection();
            StatusCode statusCode = new StatusCode();

            try
            {
                var userDuplicateFound = iRP_GlobalValidation.DuplicateFound(userMaster.UserName, "UserMaster", connectionString);
                if (userDuplicateFound.Rows.Count > 0)
                {
                    var records = userDuplicateFound.ConvertToList<UserMaster>();

                    var found = records.Where(x => x.UserMasterId != userMaster.UserMasterId).Any();

                    if (found)
                    {
                        statusCode.Code = (int)HttpStatusCode.Found;
                        statusCode.Message = MessageResources.DataFound;
                        return statusCode;
                    }
                }
                irp_UserMaster = new RP_UserMaster(context);
                context.BeginTransaction(connectionString, IsolationLevel.Serializable);
                string actionText = userMaster.UserMasterId > 0 ? "Edit" : "Add";
                string divisionmasterid = "";
                for (int i = 0; i < userMaster.DivisionMasterId.Count; i++)
                {
                    if (userMaster.DivisionMasterId[i].ToString() != "0")
                    { 
                        if (divisionmasterid == "")
                        {
                            divisionmasterid = userMaster.DivisionMasterId[i].ToString();
                        }
                        else
                        {            
                            divisionmasterid = divisionmasterid + "," + userMaster.DivisionMasterId[i].ToString();
                        }
                    }
                }
                userMaster.RestrictedDivisionMasterId = divisionmasterid;
                userMaster.UserMasterId = irp_UserMaster.InsertUpdate(userMaster, connectionString, context);
                                // UserDefineValidation: Add/Edit (rollback on failure)
                                if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, userMaster.UserMasterId, actionText, userMaster.EntryUserMasterId, userMaster.EntryVersion, out string _udfValMsg))
                {
                    context.RollbackTransaction();
                    statusCode.Code = (int)HttpStatusCode.NotAcceptable;
                    statusCode.Message = _udfValMsg;
                    return statusCode;
                }
                context.CommitTransaction();
                // UserDefineEvent: Add/Edit (post-commit)
                BLLAfterInsertUpdate.RunEvent(connectionString, formId, userMaster.UserMasterId, actionText, userMaster.EntryUserMasterId, userMaster.EntryVersion);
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

        public StatusCode Delete(decimal userMasterId, long? actionByUserMasterId, decimal formId)
        {
            StatusCode statusCode = new StatusCode();
            SqlDbConnection context = new SqlDbConnection();
            irp_UserMaster = new RP_UserMaster(context);
            RP_UserMaster irp_UserMaster2 = new RP_UserMaster();
            context.BeginTransaction(connectionString, IsolationLevel.Serializable);
            try
            {
                var userMaster = irp_UserMaster2.GetUserObj(userMasterId, connectionString);
                // UserDefineValidation: BEFORE DELETE (rollback on failure)
                if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, userMasterId, "BEFORE DELETE", actionByUserMasterId ?? 0, string.Empty, out string _beforeDelValMsg))
                {
                    context.RollbackTransaction();
                    statusCode.Code = (int)HttpStatusCode.NotAcceptable;
                    statusCode.Message = _beforeDelValMsg;
                    return statusCode;
                }
                // UserDefineEvent: BEFORE DELETE (new connection)
                BLLAfterInsertUpdate.RunEvent(connectionString, formId, userMasterId, "BEFORE DELETE", actionByUserMasterId ?? 0, string.Empty);
                bool response = irp_UserMaster.Delete(userMasterId, connectionString,context, actionByUserMasterId);
                if (response)
                {
                    // UserDefineValidation: AFTER DELETE (rollback on failure)
                    if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, userMasterId, "AFTER DELETE", actionByUserMasterId ?? 0, string.Empty, out string _afterDelValMsg))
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
                    BLLAfterInsertUpdate.RunEvent(connectionString, formId, userMasterId, "AFTER DELETE", actionByUserMasterId ?? 0, string.Empty);
                    statusCode.Code = (int)HttpStatusCode.OK;
                    statusCode.Message = MessageResources.Recorddelete;
                    ExceptionLog.WriteInfoLog(statusCode.Message + " : " + JsonConvert.SerializeObject(userMaster), this.ToString(), "Delete");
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
                statusCode.Data = new UserMaster();
                statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
                statusCode.Error.Message = e.Message;
            }
            return statusCode;
        }

        public StatusCode ChangePassword(decimal userMasterId, string newPassword, string oldPassword, long? actionByUserMasterId = null)
        {
            StatusCode statusCode = new StatusCode();
            SqlDbConnection context = new SqlDbConnection();
            irp_UserMaster = new RP_UserMaster(context);
            bool txStarted = false;
            try
            {
                var readRepo = new RP_UserMaster();
                var userMaster = readRepo.GetUserObj(userMasterId, connectionString);
                if (userMaster != null && userMaster.UserMasterId > 0)
                {
                    if (userMaster.Password == oldPassword)
                    {
                        context.BeginTransaction(connectionString, IsolationLevel.Serializable);
                        txStarted = true;
                        bool response = irp_UserMaster.ChangePassword(userMasterId, newPassword, connectionString, context, actionByUserMasterId);
                        if (response)
                        {
                            context.CommitTransaction();
                            txStarted = false;
                            statusCode.Code = (int)HttpStatusCode.OK;
                            statusCode.Message = "SUCCESS";
                        }
                        else
                        {
                            context.RollbackTransaction();
                            txStarted = false;
                            statusCode.Code = (int)HttpStatusCode.BadRequest;
                            statusCode.Message = "NOTSUCCESS";
                        }
                    }
                    else
                    {
                        statusCode.Code = (int)HttpStatusCode.OK;
                        statusCode.Message = "PASSWORDNOTMATCH";
                    }
                }
                else
                {
                    statusCode.Code = (int)HttpStatusCode.OK;
                    statusCode.Message = "USERNOTEXIST";
                }
            }
            catch (Exception e)
            {
                if (txStarted)
                {
                    try { context.RollbackTransaction(); } catch { }
                }
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Message = e.Message;
                statusCode.Error = new Error();
                statusCode.Data = new UserMaster();
                statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
                statusCode.Error.Message = e.Message;
            }
            return statusCode;
        }

        public StatusCode ChangeProfile(decimal userMasterId, string attachmentData,string attachmentFileName, long? actionByUserMasterId = null)
        {
            StatusCode statusCode = new StatusCode();
            SqlDbConnection context = new SqlDbConnection();
            irp_UserMaster = new RP_UserMaster(context);
            context.BeginTransaction(connectionString, IsolationLevel.Serializable);
            try
            {
                string profilePic = "";
                if (!string.IsNullOrEmpty(attachmentData) && !string.IsNullOrEmpty(attachmentFileName))
                {
                    profilePic = Helpers.UploadAttachment(attachmentData, attachmentFileName, FloderName.ProfilePic.ToString(),string.Empty, false, "");
                }
                bool response = irp_UserMaster.ChangeProfile(userMasterId,profilePic, connectionString, context, actionByUserMasterId);
                if (response)
                {
                    context.CommitTransaction();
                    statusCode.Code = (int)HttpStatusCode.OK;
                    statusCode.Message = MessageResources.Success;
                    statusCode.Data = new { profilePic };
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
                statusCode.Data = new UserMaster();
                statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
                statusCode.Error.Message = e.Message;
            }
            return statusCode;
        }

    }
}
