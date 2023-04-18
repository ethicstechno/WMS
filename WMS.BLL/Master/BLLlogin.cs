using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Text;
using System.Threading.Tasks;
using WMS.Helper;
using WMS.Model;
using WMS.Model.Master;
using WMS.Repository;
using WMS.Repository.ServiceContracts.Master;
using WMS.Repository.Services.Master;

namespace WMS.BLL.Master
{
    public class BLLlogin
    {
        IRP_Login irp_Login;
        private readonly string connectionString = Helpers.ConnectionString;

        public BLLlogin()
        {
            irp_Login = new RP_Login();
            connectionString = Helpers.ConnectionString;
        }
        public BLLlogin(SqlDbConnection context)
        {
            irp_Login = new RP_Login(context);
        }

        public StatusCode CheckUser(string username, string password)
        {
            StatusCode statusCode = new StatusCode();

            try
            {
                var obj = irp_Login.CheckUser(username, password, connectionString);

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

        public StatusCode GetUserID(string userName)
        {
            StatusCode statusCode = new StatusCode();
            try
            {
                var obj = irp_Login.GetUserID(userName, connectionString);
                if (obj != null)
                {
                    statusCode.Message = MessageResources.DataFound;
                    statusCode.Data = obj;
                }
                else
                {
                    statusCode.Message = MessageResources.DataNotFound;
                    statusCode.Data = new UserMasters();
                }
                statusCode.Code = (int)HttpStatusCode.OK;
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Error = new Error();
                statusCode.Data = new UserMasters();
                statusCode.Error.Code = "500";
                statusCode.Error.Message = e.Message;
            }
            return statusCode;
        }


    }
}
