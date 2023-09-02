using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using WMS.Helper;
using WMS.Model.Report;
using WMS.Repository.ServiceContracts.Report;

namespace WMS.Repository.Services.Report
{
    public class RP_Report : IRP_Report
    {
        private readonly SqlDbConnection context;
        public RP_Report()
        {
            context = new SqlDbConnection();
        }
        public RP_Report(SqlDbConnection _context)
        {
            context = _context;
        }

        public DataTable GetReportDataTable(string spname, string criteria, decimal userMasterId, string connectionString)
        {
            DataTable dtReport = new DataTable();
            try
            {
                Parameter parameter = new Parameter();
                parameter.CommandText = spname;
                parameter.CommandType = CommandType.StoredProcedure;
                if (!string.IsNullOrEmpty(criteria))
                {
                    parameter.AddParam("@criteria", criteria ?? "%", DbType.String);
                }
                parameter.AddParam("@userMasterId", userMasterId, DbType.Decimal);
                context.FillDataTable(connectionString, dtReport, parameter);
            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);
                throw;
            }
            return dtReport;
        }

        public List<ReportMaster> GetReport(string type, string connectionString)
        {
            try
            {
                DataTable dtReport = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_ReportGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@type", type ?? "%", DbType.String);
                context.FillDataTable(connectionString, dtReport, parameter);
                return dtReport.ConvertToList<ReportMaster>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return new List<ReportMaster>();
        }

        public List<ReportDetails> GetReportDetails(string type, string connectionString)
        {
            try
            {
                DataTable dtReportDetails = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_ReportParameterDetailsByReportGET";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@type", type, DbType.String);
                context.FillDataTable(connectionString, dtReportDetails, parameter);
                return dtReportDetails.ConvertToList<ReportDetails>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return new List<ReportDetails>();
        }


        public List<ReportMaster> GetReportUpdate(string type, string connectionString)
        {
            try
            {
                DataTable dtReport = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_ReportUpdateGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@type", type ?? "%", DbType.String);
                context.FillDataTable(connectionString, dtReport, parameter);
                return dtReport.ConvertToList<ReportMaster>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return new List<ReportMaster>();
        }

        public List<ReportDetails> GetReportUpdateParameterDetails(string type, string connectionString)
        {
            try
            {
                DataTable dtReportDetails = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "WMS_ReportUpdateParameterGet";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@type", type, DbType.String);
                context.FillDataTable(connectionString, dtReportDetails, parameter);
                return dtReportDetails.ConvertToList<ReportDetails>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return new List<ReportDetails>();
        }

        public decimal ReportEdit(string spname, string tableName, string id, string criteria, decimal userMasterID, string connectionString)
        {
            DataTable dtReport = new DataTable();
            try
            {
                Parameter parameter = new Parameter();
                parameter.CommandText = spname;
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@tablename", tableName);
                parameter.AddParam("@uniquekey", id);
                parameter.AddParam("@userMasterId", userMasterID, DbType.Decimal);
                if (!string.IsNullOrEmpty(criteria))
                {
                    parameter.AddParam("@criteria", criteria ?? "%", DbType.String);
                }
                context.ExecuteNonQuery(connectionString, parameter);
                return 1;

            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);
                throw;
                return 0;
            }
            return 0;
        }

        public DataTable ReportUpdateView(string spname, string tableName, string id, decimal userMasterID, string connectionString)
        {
            DataTable dtReport = new DataTable();
            try
            {
                Parameter parameter = new Parameter();
                parameter.CommandText = spname;
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@tablename", tableName);
                parameter.AddParam("@uniquekey", id);
                parameter.AddParam("@userMasterId", userMasterID, DbType.Decimal);
                context.FillDataTable(connectionString, dtReport, parameter);
            }
            catch (Exception ex)
            {
                ExceptionLog.WriteErrorLog(ex);
                throw;
            }
            return dtReport;
        }
    }
}
