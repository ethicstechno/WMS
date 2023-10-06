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
        ProfilePic,
        PalletMaster,
        LocationMaster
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
        UserRole = 5,
        CategoryMaster = 6,
        DivisionMaster = 7,
        SalesAdviceCategoryMaster = 8,
        PartyAccountMaster = 9,
        BatchStatus= 10,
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

        UserMaster = 3,
        UserRole = 4,
        PalletMaster = 5,
        LocationMaster = 6,
        StockReceipt = 8,
        LocationTransfer = 9,
        PalletTransfer = 10, 
        ItemConvert = 11,
        MaterialLoading = 12,
        ProdRecAtJobWorker = 15,
        ItemConvertProdRecAtJobWorker= 16,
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

