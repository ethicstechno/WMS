using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Text;
using System.Threading.Tasks;
using WMS.Helper;
using WMS.Model;
using WMS.Model.Report;
using WMS.Repository;
using WMS.Repository.ServiceContracts.Report;
using WMS.Repository.Services.Report;

namespace WMS.BLL.Report
{
    public class BLLReport
    {
        IRP_Report rp_Report;
        private readonly string connectionString = Helpers.ConnectionString;

        public BLLReport()
        {
            rp_Report = new RP_Report();
            connectionString = Helpers.ConnectionString;
        }
        public BLLReport(SqlDbConnection context)
        {
            rp_Report = new RP_Report(context);
        }

        public StatusCode GetReport(string type = "")
        {
            StatusCode statusCode = new StatusCode();
            try
            {
                var stockDetails = rp_Report.GetReport(type, connectionString);
                if (stockDetails != null && stockDetails.Count > 0)
                {
                    statusCode.Message = MessageResources.DataFound;
                    statusCode.Data = stockDetails;
                }
                else
                {
                    statusCode.Message = MessageResources.DataNotFound;
                    statusCode.Data = new List<ReportMaster>();
                }
                statusCode.Code = (int)HttpStatusCode.OK;
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Error = new Error();
                statusCode.Data = new List<ReportMaster>();
                statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
                statusCode.Error.Message = Helpers.GetExceptionMessage(e);
            }
            return statusCode;
        }

        public StatusCode GetReportDetails(string type = "")
        {
            StatusCode statusCode = new StatusCode();
            try
            {
                var stockDetails = rp_Report.GetReportDetails(type, connectionString);
                if (stockDetails != null && stockDetails.Count > 0)
                {
                    statusCode.Message = MessageResources.DataFound;
                    statusCode.Data = stockDetails;
                }
                else
                {
                    statusCode.Message = MessageResources.DataNotFound;
                    statusCode.Data = new List<ReportDetails>();
                }
                statusCode.Code = (int)HttpStatusCode.OK;
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Error = new Error();
                statusCode.Data = new List<ReportMaster>();
                statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
                statusCode.Error.Message = Helpers.GetExceptionMessage(e);
            }
            return statusCode;
        }
        public StatusCode GetReportDataTable(string spname, string criteria, decimal userMasterId)
        {
            StatusCode statusCode = new StatusCode();
            try
            {
                var reportDetails = rp_Report.GetReportDataTable(spname, criteria, userMasterId, connectionString);
                if (reportDetails != null && reportDetails.Rows.Count > 0)
                {
                    statusCode.Message = MessageResources.DataFound;
                    statusCode.Data = reportDetails;
                }
                else
                {
                    statusCode.Message = MessageResources.DataNotFound;
                    statusCode.Data = new List<ReportMaster>();
                }
                statusCode.Code = (int)HttpStatusCode.OK;
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Error = new Error();
                statusCode.Data = new List<ReportMaster>();
                statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
                statusCode.Error.Message = Helpers.GetExceptionMessage(e);
            }
            return statusCode;
        }


        public StatusCode GetReportUpdate(string type = "")
        {
            StatusCode statusCode = new StatusCode();
            try
            {
                var stockDetails = rp_Report.GetReportUpdate(type, connectionString);
                if (stockDetails != null && stockDetails.Count > 0)
                {
                    statusCode.Message = MessageResources.DataFound;
                    statusCode.Data = stockDetails;
                }
                else
                {
                    statusCode.Message = MessageResources.DataNotFound;
                    statusCode.Data = new List<ReportMaster>();
                }
                statusCode.Code = (int)HttpStatusCode.OK;
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Error = new Error();
                statusCode.Data = new List<ReportMaster>();
                statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
                statusCode.Error.Message = Helpers.GetExceptionMessage(e);
            }
            return statusCode;
        }

        public StatusCode GetReportUpdateParameterDetails(string type = "")
        {
            StatusCode statusCode = new StatusCode();
            try
            {
                var stockDetails = rp_Report.GetReportUpdateParameterDetails(type, connectionString);
                if (stockDetails != null && stockDetails.Count > 0)
                {
                    statusCode.Message = MessageResources.DataFound;
                    statusCode.Data = stockDetails;
                }
                else
                {
                    statusCode.Message = MessageResources.DataNotFound;
                    statusCode.Data = new List<ReportDetails>();
                }
                statusCode.Code = (int)HttpStatusCode.OK;
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Error = new Error();
                statusCode.Data = new List<ReportMaster>();
                statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
                statusCode.Error.Message = Helpers.GetExceptionMessage(e);
            }
            return statusCode;
        }
        public StatusCode ReportEdit(string spname, string tableName, string id, string criteria, decimal userMasterID)
        {
            StatusCode statusCode = new StatusCode();
            try
            {
                var result = rp_Report.ReportEdit(spname, tableName, id, criteria, userMasterID, connectionString);
                if (result > 0)
                {
                    statusCode.Code = (int)HttpStatusCode.OK;
                    statusCode.Message = MessageResources.Recordsave;
                }
                else
                {
                    statusCode.Code = (int)HttpStatusCode.BadRequest;
                    statusCode.Message = MessageResources.RecordNotSave;
                }
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Message = e.Message;
            }
            return statusCode;
        }
        public StatusCode ReportUpdateView(string spname, string tableName, string id, decimal userMasterID)
        {
            StatusCode statusCode = new StatusCode();
            try
            {
                var reportDetails = rp_Report.ReportUpdateView(spname, tableName, id, userMasterID, connectionString);
                if (reportDetails != null && reportDetails.Rows.Count > 0)
                {
                    statusCode.Message = MessageResources.DataFound;
                    statusCode.Data = reportDetails;
                }
                else
                {
                    statusCode.Message = MessageResources.DataNotFound;
                    statusCode.Data = new List<ReportMaster>();
                }
                statusCode.Code = (int)HttpStatusCode.OK;
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Error = new Error();
                statusCode.Data = new List<ReportMaster>();
                statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
                statusCode.Error.Message = Helpers.GetExceptionMessage(e);
            }
            return statusCode;
        }
    }
}
