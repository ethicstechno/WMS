using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using WMS.Helper;
using WMS.Model.Master;
using WMS.Repository;
using WMS.Repository.ServiceContracts.Master;
using WMS.Repository.Services.Master;

namespace WMS.BLL.Master
{
    public class BLLFinancialYear
    {
        IRP_FinancialYear rp_FinancialYear;
        private readonly string connectionString = Helpers.ConnectionString;
        public BLLFinancialYear()
        {
            rp_FinancialYear = new RP_FinancialYear();
            connectionString = Helpers.ConnectionString;
        }
        public BLLFinancialYear(SqlDbConnection context)
        {
            rp_FinancialYear = new RP_FinancialYear(context);
        }
        public int? GetFinancialYear()
        {
            SqlDbConnection context = new SqlDbConnection();
            DateTime currentDate = DateTime.Today;
            String StartDate = string.Empty;
            String EndDate = string.Empty;
            int? yearId;
            var financialYear = rp_FinancialYear.Get(connectionString).Where(d => Convert.ToDateTime(d.StartDate) <= currentDate.Date && currentDate.Date <= Convert.ToDateTime(d.EndDate)).FirstOrDefault();
            if (financialYear == null)
            {
                financialYear = new FinancialYear();
                if (currentDate.Month > 3)
                {
                    StartDate = Convert.ToString(currentDate.Year) + "-" + Convert.ToString(4) + "-" + Convert.ToString(1);
                    EndDate = Convert.ToString(currentDate.Year + 1) + "-" + Convert.ToString(3) + "-" + Convert.ToString(31);
                }
                else
                {
                    StartDate = Convert.ToString(currentDate.Year - 1) + "-" + Convert.ToString(4) + "-" + Convert.ToString(1);
                    EndDate = Convert.ToString(currentDate.Year) + "-" + Convert.ToString(3) + "-" + Convert.ToString(31);
                }
                financialYear.StartDate = StartDate;
                financialYear.EndDate = EndDate;
                var financialYear1 = rp_FinancialYear.Get(connectionString);
                if (financialYear1!=null && financialYear1.Count>0)
                {
                    int? tYearId = financialYear1.Max(d => d.YearId);
                    financialYear.YearId = tYearId.HasValue ? +tYearId.Value + 1 : DateTime.Today.Year;
                }
                else
                {
                    financialYear.YearId = DateTime.Today.Year;
                }
                financialYear.EntryUserMasterId = 0;
                rp_FinancialYear = new RP_FinancialYear(context);
                context.BeginTransaction(connectionString, IsolationLevel.Serializable);
                financialYear.FinancialYearId = rp_FinancialYear.InsertUpdate(financialYear, connectionString, context);
                context.CommitTransaction();
                yearId = financialYear.YearId;
            }
            else
            {
                yearId = financialYear.YearId;
            }
            return yearId; 
        }

    }
}
