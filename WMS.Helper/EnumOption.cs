using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace WMS.Helper
{
    internal class EnumOption
    {
    }
    public enum FloderName
    {
        ProfilePic
    }
    public enum ErrorType
    {
        [Description("Sucess")]
        S,
        [Description("Error")]
        E,
        [Description("Warning")]
        W,
        [Description("Info")]
        I

    }
    public enum DropDownType
    {
        GodownMaster = 1,
        BranchGodownMaster = 2,
        AccountMaster = 3,
        CompanyMaster = 4,
        UserRole = 5
    }
    public enum AccountType
    {
        [Description("Customer")]
        C,
        [Description("Supplier")]
        S,
        [Description("Transporter")]
        T,
        [Description("Employee")]
        E,
        [Description("Prospect")]
        P,
        [Description("Sales Executive")]
        O
    }
    public enum ReportName
    {
        OrderSummary=1,
        StockReport=2,
        AccountLedger= 10001,
        PendingProduction= 10002,
        CuttingReport= 20001,
        OrderTracking= 20002
    }
    public enum FormModeId
    {

        UserMaster = 1,
        UserRole = 2,
        PalletMaster = 3,
        LocationMaster = 4,
    }
    public enum FormMode
    {
        None,
        AllowAdd,
        AllowEdit,
        AllowDelete,
        AllowView,
        AllowRights
    }

    public enum CryptographicMode
    {
        Decrypt,
        Encrypt
    }
    
}

