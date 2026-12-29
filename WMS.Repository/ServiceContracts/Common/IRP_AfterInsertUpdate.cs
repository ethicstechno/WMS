using WMS.Model.Global;

namespace WMS.Repository.ServiceContracts.Common
{
    public interface IRP_AfterInsertUpdate
    {
        bool UserDefineValidation(UserDefineRequest request, string connectionString, SqlDbConnection context, out string errorMessage);
        bool UserDefineEvent(UserDefineRequest request, string connectionString, SqlDbConnection context, out string errorMessage);
    }
}
