using System;
using System.Collections;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using WMS.Helper;
using WMS.Model.Master;
using WMS.Repository.ServiceContracts.Master;

namespace WMS.Repository.Services.Master
{
    public class RP_FinancialYear : IRP_FinancialYear
    {
        private readonly SqlDbConnection context;
        public RP_FinancialYear()
        {
            context = new SqlDbConnection();
        }
        public RP_FinancialYear(SqlDbConnection _context)
        {
            context = _context;
        }
        public List<FinancialYear> Get(string connectionString)
        {
            try
            {
                DataTable dtFinancialYear = new DataTable();
                Parameter parameter = new Parameter();
                parameter.CommandText = "ERP_FinancialYearGet";
                parameter.CommandType = CommandType.StoredProcedure;
                context.FillDataTable(connectionString, dtFinancialYear, parameter);
                return dtFinancialYear.ConvertToList<FinancialYear>();
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return new List<FinancialYear>();
        }
        public decimal InsertUpdate(FinancialYear financial, string connectionString, SqlDbConnection dbContext)
        {
            try
            {
                if (dbContext == null)
                {
                    dbContext = context;
                }
                Parameter parameter = new Parameter();
                parameter.CommandText = "ERP_FinancialYearInsertUpdate";
                parameter.CommandType = CommandType.StoredProcedure;
                parameter.AddParam("@financialYearId", financial.FinancialYearId , DbType.Decimal);
                parameter.AddParam("@startDate", financial.StartDate, DbType.DateTime);
                parameter.AddParam("@endDate", financial.EndDate, DbType.DateTime);
                parameter.AddParam("@yearId", financial.YearId, DbType.Int32);
                parameter.AddParam("@entryUserMasterId", financial.EntryUserMasterId, DbType.Decimal);
                parameter.AddParam("@entryVersion", financial.EntryVersion);
                parameter.AddParam("@returnValue", 0, DbType.Decimal, ParameterDirection.Output);
                ArrayList arrayList = dbContext.ExecuteNonQuery(connectionString, parameter);
                if (arrayList != null && arrayList.Count > 0)
                {
                    financial.FinancialYearId = Convert.ToDecimal(arrayList[0]);
                }
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
            }
            return financial.FinancialYearId;
        }
    }
}
