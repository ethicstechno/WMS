SET ANSI_NULLS, QUOTED_IDENTIFIER ON
GO
CREATE Proc [dbo].[ETSSP_StockDetailsDetails]
(
	@criteria varchar(max)='%',
	@userMasterId decimal = 0
)
AS
Begin

    SET NOCOUNT ON;  
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED


	Declare @UserRole varchar (100)

	Select @UserRole=UR.UserRoleName from UserMaster UM
	Inner Join UserRole UR on UM.UserRoleId=UR.UserRoleId
	Where UserMasterId=@userMasterId

	Declare @FromDateWhere varchar (100)
	Set @FromDateWhere=(Select Parameter From RptFC_SplitParameterString (@criteria) Where Parameter like 'DocumentDate >=%')

	Declare @ToDateWhere varchar (100)
	Set @ToDateWhere=(Select Parameter From RptFC_SplitParameterString (@criteria) Where Parameter like 'DocumentDate <=%')

	--Declare @ItemGroupMasterIdWhere varchar (100)
	--Set @ItemGroupMasterIdWhere=(Select Isnull(Max(Parameter),'ItemGroupMasterId<>-111') From RptFC_SplitParameterString (@criteria) Where Parameter like 'ItemGroupMasterId = %')

	Declare @ItemMasterIdWhere varchar (100)
	Set @ItemMasterIdWhere=(Select Isnull(Max(Parameter),'ItemMasterId<>-111') From RptFC_SplitParameterString (@criteria) Where Parameter like 'ItemMasterId = %')

	--Declare @ReportTypeWhere varchar (100)
	--Set @ReportTypeWhere=(Select Isnull(Max(Parameter),'ReportType = 1') From RptFC_SplitParameterString (@criteria) Where Parameter like 'ReportType = %')
	
	
	Declare @SqlQuery varchar (max)
	Set @SqlQuery='
	Select 
	    
	     '' ''+Convert(varchar(20),H.DocumentNo) as [WMS_Doc. No]
		,Convert(varchar(10),H.DocumentDate,103) as [WMS_Doc. Date]
		,Im.ItemCode as [Item Code]
		,Im.ItemName as [Item Name]
		,impd.Itg_Size as [Size]
		,impd.Itg_Grade as [Grade],impd.Itg_Finishing as [Finish]
		,a.Quantity  
		,a.BatchNo
		,p.PalletName as  [Pallet Name]
		,C.LocationName	 as [Location Name]
		,DM.DivisionName as [Division Name]
		,BRM.GodownName as [Branch Name]
		,a.BatchStatus as [Batch Status]
		,a.Remarks as [Remarks]
	From StockReceiptDetails a
	INNER JOIN StockReceipt H on a.StockReceiptId=H.StockReceiptId
	LEFT JOIN WMS..LocationMaster C  With (Nolock) on C.LocationMasterId = a.LocationMasterId
	LEFT JOIN WMS..PalletMaster P With (Nolock) on P.PalletMasterId = a.PalletMasterId
	INNER JOIN Munim003..DivisionMaster DM With (Nolock) on DM.DivisionMasterId = H.DivisionMasterId
	INNER JOIN Munim003..ItemMaster Im With (Nolock) on Im.ItemMasterId = a.ItemMasterId
	INNER JOIN Munim003..GodownMaster BRM With (Nolock) on H.BranchGodownMasterId = BRM.GodownMasterId
	left join munim003..ItemMasterParameterizedDetails impd on impd.ItemMasterId=im.ItemMasterId
	Where 
	H.'+@FromDateWhere+' and 
	H.'+@ToDateWhere+'
	and im.'+@ItemMasterIdWhere+''
	
	
	Exec  (@SqlQuery)

	SET NOCOUNT OFF

end
GO