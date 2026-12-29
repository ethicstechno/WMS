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
using WMS.Model.Master;
using WMS.Repository;
using WMS.Repository.ServiceContracts.Master;
using WMS.Repository.Services.Master;
using WMS.Repository.Services.Transaction;

namespace WMS.BLL.Master
{
    public class BLLUserRole
    {
        IRP_UserRole rp_UserRole;
		IRP_MenuMaster rp_MenuMaster;

		private readonly string connectionString = Helpers.ConnectionString;

        public BLLUserRole()
        {
            rp_UserRole = new RP_UserRole();
			rp_MenuMaster = new RP_MenuMaster();
			connectionString = Helpers.ConnectionString;
        }
        public BLLUserRole(SqlDbConnection context)
        {
            rp_UserRole = new RP_UserRole(context);
			rp_MenuMaster = new RP_MenuMaster(context);
		}
		public StatusCode Get()
		{
			StatusCode statusCode = new StatusCode();
			try
			{
				statusCode.Code = (int)HttpStatusCode.OK;
				var companyList = rp_UserRole.Get( connectionString);
				if (companyList?.Count > 0)
				{
					statusCode.Data = companyList;
					statusCode.Message = MessageResources.DataFound;
				}
				else
				{
					statusCode.Message = MessageResources.DataNotFound;
					statusCode.Data = new List<UserRole>();
				}
			}
			catch (Exception e)
			{
				ExceptionLog.WriteErrorLog(e);
				statusCode.Code = (int)HttpStatusCode.InternalServerError;
				statusCode.Error = new Error();
				statusCode.Data = new List<UserRole>();
				statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
				statusCode.Error.Message = Helpers.GetExceptionMessage(e);
			}
			return statusCode;
		}
		public StatusCode InsertUpdate(UserRole userRole, decimal formId)
		{
			SqlDbConnection context = new SqlDbConnection();
			StatusCode statusCode = new StatusCode();
			try
			{
				rp_UserRole = new RP_UserRole(context);
				context.BeginTransaction(connectionString, IsolationLevel.Serializable);
                string actionText = userRole.UserRoleId > 0 ? "Edit" : "Add";
				
				userRole.UserRoleId = rp_UserRole.InsertUpdate(userRole, connectionString, context);
				if(userRole.UserRoleDetails.Count>0)
                {
					rp_UserRole.DeleteAllUserRoleDetails(userRole.UserRoleId, connectionString, context, (long)userRole.EntryUserMasterId);
                    foreach (var item in userRole.UserRoleDetails.Where(o=>o.AllowView || o.AllowDelete || o.AllowRights || o.AllowAdd || o.AllowEdit).ToList())
                    {
						if(item.ParentId == 0 || item.ParentId == 1)
                        {
							var childAllow = userRole.UserRoleDetails.Where(o =>  (o.AllowView || o.AllowDelete || o.AllowRights || o.AllowAdd || o.AllowEdit) && o.ParentId == item.FormId).Any();
							if (!childAllow)
								continue;
                        }
						item.UserRoleId = userRole.UserRoleId;
						item.UserRoleDetailsId = rp_UserRole.InsertUpdate(item,connectionString, context, (long)userRole.EntryUserMasterId);
                    }
                }
				                // UserDefineValidation: Add/Edit (rollback on failure)
				                if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, userRole.UserRoleId, actionText, userRole.EntryUserMasterId, userRole.EntryVersion, out string _udfValMsg))
                {
                    context.RollbackTransaction();
                    statusCode.Code = (int)HttpStatusCode.NotAcceptable;
                    statusCode.Message = _udfValMsg;
                    return statusCode;
                }
                context.CommitTransaction();
                // UserDefineEvent: Add/Edit (post-commit)
                BLLAfterInsertUpdate.RunEvent(connectionString, formId, userRole.UserRoleId, actionText, userRole.EntryUserMasterId, userRole.EntryVersion);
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
		public StatusCode GetUserRoleById(decimal userRoleId)
		{
			StatusCode statusCode = new StatusCode();
			try
			{
				var userRoleMaster = new UserRole();
				var menuMaster = rp_MenuMaster.GetByUserRight(userRoleId,connectionString);
				var obj = rp_UserRole.GetUserRoleById(userRoleId, connectionString);
				if (obj != null)
				{
					obj.UserRoleDetails = menuMaster.Where(o=>o.ParentId>0).ToList() ;
					statusCode.Message = MessageResources.DataFound;
					statusCode.Data = obj;
				}
				else
				{
					statusCode.Message = MessageResources.DataNotFound;
					userRoleMaster.UserRoleDetails = menuMaster.Where(o => o.ParentId > 0).ToList();
					statusCode.Data = userRoleMaster;
				}

				statusCode.Code = (int)HttpStatusCode.OK;
			}
			catch (Exception e)
			{
				ExceptionLog.WriteErrorLog(e);
				statusCode.Code = (int)HttpStatusCode.InternalServerError;
				statusCode.Error = new Error();
				statusCode.Data = new UserRoleDetails();
				statusCode.Error.Code = "500";
				statusCode.Error.Message = e.Message;
			}
			return statusCode;
		}
		public StatusCode Delete(decimal userRoleId, long? actionByUserMasterId, decimal formId)
		{
			StatusCode statusCode = new StatusCode();
            SqlDbConnection context = new SqlDbConnection();
            rp_UserRole = new RP_UserRole(context);
            RP_UserRole rp_UserRole2 = new RP_UserRole();
            context.BeginTransaction(connectionString, IsolationLevel.Serializable);
            try
			{
				var userRole = rp_UserRole2.GetUserRoleById(userRoleId, connectionString);
				// UserDefineValidation: BEFORE DELETE (rollback on failure)
				if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, userRoleId, "BEFORE DELETE", actionByUserMasterId ?? 0, string.Empty, out string _beforeDelValMsg))
				{
				    context.RollbackTransaction();
				    statusCode.Code = (int)HttpStatusCode.NotAcceptable;
				    statusCode.Message = _beforeDelValMsg;
				    return statusCode;
				}
				// UserDefineEvent: BEFORE DELETE (new connection)
				BLLAfterInsertUpdate.RunEvent(connectionString, formId, userRoleId, "BEFORE DELETE", actionByUserMasterId ?? 0, string.Empty);
				bool result = rp_UserRole.Delete(userRoleId, connectionString, context, actionByUserMasterId);
				if (result)
				{
				    // UserDefineValidation: AFTER DELETE (rollback on failure)
				    if (!BLLAfterInsertUpdate.RunValidation(context, connectionString, formId, userRoleId, "AFTER DELETE", actionByUserMasterId ?? 0, string.Empty, out string _afterDelValMsg))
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
				    BLLAfterInsertUpdate.RunEvent(connectionString, formId, userRoleId, "AFTER DELETE", actionByUserMasterId ?? 0, string.Empty);
					statusCode.Code = (int)HttpStatusCode.OK;
					statusCode.Message = MessageResources.Recorddelete;
					ExceptionLog.WriteInfoLog(statusCode.Message + " : " + JsonConvert.SerializeObject(userRole), this.ToString(), "Delete");
				}
				else
				{
					statusCode.Code = (int)HttpStatusCode.BadRequest;
					statusCode.Message = MessageResources.DataNotFound;
				}
			}
			catch (Exception e)
			{
				statusCode.Code = (int)HttpStatusCode.InternalServerError;
				statusCode.Error = new Error();
				statusCode.Data = new UserRoleDetails();
				statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
				statusCode.Error.Message = e.Message;
			}
			return statusCode;
		}
	}
}
