using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc.ModelBinding;
using Microsoft.SqlServer.Server;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Net;
using System.Text;
using System.Threading.Tasks;
using WMS.BLL.Master;
using WMS.Helper;
using WMS.Model;
using WMS.Model.Common;
using WMS.Model.Global;
using WMS.Model.Master;
using WMS.Model.Tansaction;
using WMS.Repository.ServiceContracts.Global;
using WMS.Repository.ServiceContracts.Master;
using WMS.Repository.Services.Global;
using WMS.Repository.Services.Master;
using WMS.Repository.Services.Transaction;

namespace WMS.BLL.Common
{
    public class BLLCommonAttribute
    {
        #region Member
        static IRP_GlobalValidation rp_GlobalValidation;
        private static readonly string connectionString = Helpers.ConnectionString;
        public BLLCommonAttribute()
        {
            rp_GlobalValidation= new RP_GlobalValidation();
        }
        #endregion

        #region DropDown
        public static StatusCode GetSearchType(string type,string searchcretiria = "", bool isSelectedAdd = true,short formId = 0,decimal usermasterId = 0)
        {
            StatusCode statusCode = new StatusCode();
            List<DropDownKeyValue> drops = new List<DropDownKeyValue>();
            DropDownType searchType = (DropDownType)Enum.Parse(typeof(DropDownType), type);
            switch (searchType)
            {
                case DropDownType.GodownMaster:
                case DropDownType.BranchGodownMaster:
                case DropDownType.AccountMaster:
                case DropDownType.CompanyMaster:
                case DropDownType.UserRole:
                    drops = GetDropDown(type, searchcretiria, isSelectedAdd, formId, usermasterId);
                    break;

            }
            statusCode.Code = (int)HttpStatusCode.OK;
            statusCode.Data = drops;
            return statusCode;
        }
        public static List<DropDownKeyValue> GetDropDown(string type,string searchcretiria = "", bool isSelectedAdd = true, short formId = 0,decimal userMasterId = 0)
        {
            RP_GlobalValidation rp_GlobalValidation = new RP_GlobalValidation();
            List<DropDownKeyValue> dropDownKeyValue = new List<DropDownKeyValue>();
            if (isSelectedAdd)
            {

                dropDownKeyValue.Add(new DropDownKeyValue
                {
                    DisplayName = "Please Select",
                    DisplayName1 = "",
                    Value = "0",
                });
            }

            if (type == DropDownType.GodownMaster.ToString())
            {
                var result = rp_GlobalValidation.GetDropDown(formId, userMasterId, type, searchcretiria, connectionString);
                if (result != null)
                {
                    var godown = result as List<Dropdown>;
                    dropDownKeyValue.AddRange(godown.Select(o => new DropDownKeyValue { DisplayName = o.Name, Value = o.Id.ToString() }).ToList());
                }
            }
            else if (type == DropDownType.BranchGodownMaster.ToString())
            {
                var result = rp_GlobalValidation.GetDropDown(formId, userMasterId, type, searchcretiria, connectionString);
                if (result != null)
                {
                    var branch = result as List<Dropdown>;
                    dropDownKeyValue.AddRange(branch.Select(o => new DropDownKeyValue { DisplayName = o.Name, Value = o.Id.ToString() }).ToList());
                }
            }
            else if (type == DropDownType.DivisionMaster.ToString())
            {
                var result = rp_GlobalValidation.GetDropDown(formId, userMasterId, type, searchcretiria, connectionString);
                if (result != null)
                {
                    var division = result as List<Dropdown>;
                    dropDownKeyValue.AddRange(division.Select(o => new DropDownKeyValue { DisplayName = o.Name, Value = o.Id.ToString() }).ToList());
                }
            }
            else if (type == DropDownType.BatchStatus.ToString())
            {
                var result = rp_GlobalValidation.GetDropDown(formId, userMasterId, type, searchcretiria, connectionString);
                if (result != null)
                {
                    var batchStatus = result as List<Dropdown>;
                    dropDownKeyValue.AddRange(batchStatus.Select(o => new DropDownKeyValue { DisplayName = o.Name, Value = o.Id.ToString() }).ToList());
                }
            }
            else if (type == DropDownType.AccountMaster.ToString())
            {
                var result = rp_GlobalValidation.GetDropDown(formId, userMasterId, type, searchcretiria, connectionString);
                if (result != null)
                {
                    var account = result as List<Dropdown>;
                    dropDownKeyValue.AddRange(account.Select(o => new DropDownKeyValue { DisplayName = o.Name, Value = o.Id.ToString() }).ToList());
                }

            }
            else if (type == DropDownType.CompanyMaster.ToString())
            {
                var result = rp_GlobalValidation.GetDropDown(formId, userMasterId, type, searchcretiria, connectionString);
                if (result != null)
                {
                    var account = result as List<Dropdown>;
                    dropDownKeyValue.AddRange(account.Select(o => new DropDownKeyValue { DisplayName = o.Name, Value = o.Id.ToString() }).ToList());
                }

            }                     
            else if (type == DropDownType.UserRole.ToString())
            {
                BLLUserRole bLLUserRole = new BLLUserRole();
                var result = bLLUserRole.Get();

                if (result.Code == (int)HttpStatusCode.OK && result.Data != null)
                {
                    var userRoleMaster = result.Data as List<UserRole>;
                    userRoleMaster = userRoleMaster.Where(x => x.DeActivated == false).ToList();
                    dropDownKeyValue.AddRange(userRoleMaster.Select(i => new DropDownKeyValue { DisplayName = i.UserRoleName, Value = i.UserRoleId.ToString() }).ToList());
                }

            }
            else if (type == DropDownType.CategoryMaster.ToString())
            {
                var result = rp_GlobalValidation.GetDropDown(formId, userMasterId, type, searchcretiria, connectionString);
                if (result != null)
                {
                    var category = result as List<Dropdown>;
                    if(result.Count > 1)
                    {
                        dropDownKeyValue.Add(new DropDownKeyValue
                        {
                            DisplayName = "Please Select",
                            DisplayName1 = "",
                            Value = "0",
                        });
                    }
                    dropDownKeyValue.AddRange(category.Select(o => new DropDownKeyValue { DisplayName = o.Name, Value = o.Id.ToString() }).ToList());
                }

            }
            else if (type == DropDownType.SalesAdviceCategoryMaster.ToString())
            {
                var result = rp_GlobalValidation.GetDropDown(formId, userMasterId, type, searchcretiria, connectionString);
                if (result != null)
                {
                    var category = result as List<Dropdown>;
                    dropDownKeyValue.AddRange(category.Select(o => new DropDownKeyValue { DisplayName = o.Name, Value = o.Id.ToString() }).ToList());
                }

            }
            else if (type == DropDownType.PartyAccountMaster.ToString())
            {
                var result = rp_GlobalValidation.GetDropDown(formId, userMasterId, type, searchcretiria, connectionString);
                if (result != null)
                {
                    var category = result as List<Dropdown>;
                    if (result.Count > 1)
                    {
                        dropDownKeyValue.Add(new DropDownKeyValue
                        {
                            DisplayName = "Please Select",
                            DisplayName1 = "",
                            Value = "0",
                        });
                    }
                    dropDownKeyValue.AddRange(category.Select(o => new DropDownKeyValue { DisplayName = o.Name, Value = o.Id.ToString() }).ToList());
                }

            }
            //else if (type == DropDownType.OrderConfirmation.ToString())
            //{
            //    dropDownKeyValue = new List<DropDownKeyValue>
            //    {
            //        new DropDownKeyValue { DisplayName = "Pending", Value = "0" },
            //        new DropDownKeyValue { DisplayName = "Confirm", Value = "1" },
            //        new DropDownKeyValue { DisplayName = "Lost", Value = "2" },
            //    };
            //} 
            return dropDownKeyValue;
        }
        #endregion

        #region DeleteCheckValidation
        public static StatusCode CheckMasterValidation(string tableName, string ignoreTablelist, decimal referenceId)
        {
            StatusCode statusCode = new StatusCode();
            try
            {
                RP_GlobalValidation rp_GlobalValidation=new RP_GlobalValidation();
                DeleteValidationModel model = new DeleteValidationModel();
                model.GetView(tableName, ignoreTablelist, referenceId);
                bool result = rp_GlobalValidation.CheckMasterValidation(model, connectionString);
                statusCode.Code = (int)HttpStatusCode.OK;
                statusCode.Data = result;
                if(result)
                {
                    statusCode.Message = MessageResources.RecordAlreadyUse;
                }
                else
                {
                    statusCode.Message = MessageResources.Success;
                }
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Error = new Error();
                statusCode.Data = new UserRoleDetails();
                statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
                statusCode.Error.Message = e.Message;
            }
            return statusCode;
        }
        #endregion

        #region AutoGeneratedCode
        public StatusCode AutoGenerateCode(short formId)
        {
            StatusCode statusCode = new StatusCode();
            try
            {
                RP_GlobalValidation rp_GlobalValidation = new RP_GlobalValidation();              
                DataTable dtNewCode = rp_GlobalValidation.AutoGenerateCode(formId, connectionString);
                if (dtNewCode != null
                    && dtNewCode.Rows.Count > 0)
                {
                    DataRow drCode = dtNewCode.Rows[0];
                    if (Convert.ToBoolean(drCode["Valid"]))
                    {
                        statusCode.Code = (int)HttpStatusCode.OK;
                        statusCode.Data = Convert.ToString(drCode["NewCode"]);
                    }
                    else
                    {
                        statusCode.Code = (int)HttpStatusCode.OK;
                        statusCode.Data = "";
                    }
                }
                else
                {
                    statusCode.Code = (int)HttpStatusCode.BadRequest;
                    statusCode.Data = 0;
                }
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Error = new Error();
                statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
                statusCode.Error.Message = e.Message;
                return statusCode;
            }
            return statusCode;
        }       
        public static StatusCode GetDocumentNo(string tableName, decimal comapnyMasterId, decimal categoryMasterId, int yearId, string documentDate, decimal branchGodownMasterId = 0)
        {
            StatusCode statusCode = new StatusCode();

            try
            {
                if (!string.IsNullOrEmpty(documentDate))
                {
                    yearId = Convert.ToDateTime(documentDate).Month < 4 ? Convert.ToDateTime(documentDate).Year - 1 : Convert.ToDateTime(documentDate).Year;
                }

                RP_GlobalValidation rp_GlobalValidation = new RP_GlobalValidation();
                int docNo = rp_GlobalValidation.GetDocumentNo(tableName, comapnyMasterId, categoryMasterId, yearId, connectionString, branchGodownMasterId);
                if (docNo > 0)
                {
                    statusCode.Code = (int)HttpStatusCode.OK;
                    statusCode.Data = docNo;
                }
                else
                {
                    statusCode.Code = (int)HttpStatusCode.BadRequest;
                    statusCode.Data = 0;
                }
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Error = new Error();
                statusCode.Data = new UserRoleDetails();
                statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
                statusCode.Error.Message = e.Message;
            }
            return statusCode;
        }
        #endregion

        #region Extra Method
        public static ModelStateDictionary ValidateModel(ModelStateDictionary modelState, List<string> removeAttr)
        {

            for (int i = 0; i < removeAttr.Count; i++)
            {
                modelState.Remove(removeAttr[i]);
            }

            return modelState;
        }
        public static string ProcessPassword(string stringToProcess, CryptographicMode processMode)
        {
            string strResultString = string.Empty;
            try
            {

                Encoding encoding1250 = Encoding.GetEncoding(1252);
                switch (processMode)
                {
                    case CryptographicMode.Decrypt:

                        for (int i = 0; i < stringToProcess.Length; i++)
                        {
                            strResultString += encoding1250.GetString(new byte[] { (byte)((((int)(stringToProcess[i])) / 2) + ((stringToProcess.Length - (i + 1)) * 3) - ((i + 1) * 2)) });
                        }
                        break;
                    case CryptographicMode.Encrypt:

                        for (int i = 0; i < stringToProcess.Length; i++)
                        {
                            strResultString += (char)(((int)(stringToProcess[i]) - ((stringToProcess.Length - (i + 1)) * 3) + ((i + 1) * 2)) * 2);
                        }
                        break;
                    default:
                        break;
                }
                return strResultString;
            }
            catch (Exception ex)
            {
                throw new Exception(ex.Message, ex);
            }
        }
        #endregion

        #region Data Get
        public StatusCode GetItem(string itemname, int type)
        {
            StatusCode statusCode = new StatusCode();
            try
            {
                statusCode.Code = (int)HttpStatusCode.OK;
                var itemList = rp_GlobalValidation.GetItem(itemname, type, connectionString);
                if (itemList?.Count > 0)
                {
                    statusCode.Data = itemList;
                    statusCode.Message = MessageResources.DataFound;
                }
                else
                {
                    statusCode.Message = MessageResources.DataNotFound;
                    statusCode.Data = new List<ItemMaster>();
                }
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Error = new Error();
                statusCode.Data = new List<ItemMaster>();
                statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
                statusCode.Error.Message = Helpers.GetExceptionMessage(e);
            }
            return statusCode;
        }
        public StatusCode GetLocation(LocationMaster locationMaster)
        {
            StatusCode statusCode = new StatusCode();
            try
            {
                statusCode.Code = (int)HttpStatusCode.OK;
                var locationList = rp_GlobalValidation.GetLocation(locationMaster, connectionString);
                if (locationList?.Count > 0)
                {
                    statusCode.Data = locationList;
                    statusCode.Message = MessageResources.DataFound;
                }
                else
                {
                    statusCode.Message = MessageResources.DataNotFound;
                    statusCode.Data = new List<LocationMaster>();
                }
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Error = new Error();
                statusCode.Data = new List<ItemMaster>();
                statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
                statusCode.Error.Message = Helpers.GetExceptionMessage(e);
            }
            return statusCode;
        }
        public StatusCode GetPallet(string palletName, int type, int dataFlag, int Unallocated, decimal itemmasterid, string batchno, string companyMasterId, string branchGodownMasterId)
        {
            StatusCode statusCode = new StatusCode();
            try
            {
                statusCode.Code = (int)HttpStatusCode.OK;
                var palletList = rp_GlobalValidation.GetPallet(palletName, type, dataFlag, itemmasterid, batchno, companyMasterId, branchGodownMasterId, connectionString);
                if (Unallocated == 1)
                {
                    PalletMaster oPalletMaster = new PalletMaster();
                    oPalletMaster.PalletMasterId = -1;
                    oPalletMaster.PalletName = "Unalloted";
                    oPalletMaster.LocationName = "Unalloted";
                    oPalletMaster.LocationMasterId = -1;
                    oPalletMaster.PrevLocationName = "";
                    palletList.Add(oPalletMaster);
                }

                if (palletList?.Count > 0)
                {
                    statusCode.Data = palletList;
                    statusCode.Message = MessageResources.DataFound;
                }
                else
                {
                    statusCode.Message = MessageResources.DataNotFound;
                    statusCode.Data = new List<PalletMaster>();
                }
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Error = new Error();
                statusCode.Data = new List<PalletMaster>();
                statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
                statusCode.Error.Message = Helpers.GetExceptionMessage(e);
            }
            return statusCode;
        }
        public StatusCode GetPartyName(string partyAccountName, int type)
        {
            StatusCode statusCode = new StatusCode();
            try
            {
                statusCode.Code = (int)HttpStatusCode.OK;
                var palletList = rp_GlobalValidation.GetPartyName(partyAccountName, type, connectionString);
                if (palletList?.Count > 0)
                {
                    statusCode.Data = palletList;
                    statusCode.Message = MessageResources.DataFound;
                }
                else
                {
                    statusCode.Message = MessageResources.DataNotFound;
                    statusCode.Data = new List<AccountMaster>();
                }
            }
            catch (Exception e)
            {
                ExceptionLog.WriteErrorLog(e);
                statusCode.Code = (int)HttpStatusCode.InternalServerError;
                statusCode.Error = new Error();
                statusCode.Data = new List<AccountMaster>();
                statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
                statusCode.Error.Message = Helpers.GetExceptionMessage(e);
            }
            return statusCode;
        }
        public StatusCode GetGlobalDetailsData(short formId, string palletMasterId, string itemName = "", int distinct = 0, string companyMasterId = "0", string branchGodownMasterId = "0",decimal usermasterid = 0, string fromdate = "", string batchno = "")
		{
			StatusCode statusCode = new StatusCode();
			try
			{
				statusCode.Code = (int)HttpStatusCode.OK;
				var globalList = rp_GlobalValidation.GetGlobalDetailsData(formId,palletMasterId, itemName, distinct, companyMasterId, branchGodownMasterId, usermasterid, fromdate, batchno, connectionString);
				if (globalList?.Count > 0)
				{
					statusCode.Data = globalList;
					statusCode.Message = MessageResources.DataFound;
				}
				else
				{
					statusCode.Message = MessageResources.DataNotFound;
					statusCode.Data = new List<GlobalDetailList>();
				}
			}
			catch (Exception e)
			{
				ExceptionLog.WriteErrorLog(e);
				statusCode.Code = (int)HttpStatusCode.InternalServerError;
				statusCode.Error = new Error();
				statusCode.Data = new List<GlobalDetailList>();
				statusCode.Error.Code = ((int)HttpStatusCode.InternalServerError).ToString();
				statusCode.Error.Message = Helpers.GetExceptionMessage(e);
			}
			return statusCode;
		}
        #endregion

    }
}
