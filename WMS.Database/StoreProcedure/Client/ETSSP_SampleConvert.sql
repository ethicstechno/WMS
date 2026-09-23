SET ANSI_NULLS, QUOTED_IDENTIFIER ON
GO

CREATE Proc [dbo].[ETSSP_SampleConvert]
(
	@criteria varchar(max)='%',
	@userMasterId decimal = 0
)
AS
Begin

    SET NOCOUNT ON;   
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

create table #user(UserMasterId numeric(18,0),BranchGodownMasterId numeric(18,0))
insert into #user(UserMasterId,BranchGodownMasterId)
(select distinct UserMasterId,BranchGodownMasterId from UserMaster where UserMasterId=@userMasterId)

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

	--Declare @ItemMasterIdWhere varchar (100)
	--Set @ItemMasterIdWhere=(Select Isnull(Max(Parameter),'ItemMasterId<>-111') From RptFC_SplitParameterString (@criteria) Where Parameter like 'ItemMasterId = %')

	--Declare @ReportTypeWhere varchar (100)
	--Set @ReportTypeWhere=(Select Isnull(Max(Parameter),'ReportType = 1') From RptFC_SplitParameterString (@criteria) Where Parameter like 'ReportType = %')
	
	
	Declare @SqlQuery varchar (max)
	Set @SqlQuery='
	select distinct 
 '' ''+Convert(varchar(20),H.DocumentNo) as [WMS_Doc. No]
		,Convert(varchar(10),H.DocumentDate,103) as [WMS_Doc. Date]
		,ow.ItemName [FromItem Name],ow.Quantity [FromItem Qty],ow.BatchNo [FromItem BatchNo]
		,iw.ItemName [ToItem Name],iw.Quantity [ToItem Qty],iw.BatchNo [ToItem BatchNo]
		,ow.LocationName as [LocationName]
		from  ItemConvert h
	left join (Select distinct 
	a.ItemConvertId,Im.ItemCode,Im.ItemName ,a.Quantity ,a.BatchNo,p.PalletName,C.LocationName,a.ItemConvertDetailsId
	From ItemConvertDetails a
	LEFT JOIN WMS..LocationMaster C  With (Nolock) on C.LocationMasterId = a.FromLocationMasterId
	LEFT JOIN WMS..PalletMaster P With (Nolock) on P.PalletMasterId = a.FromPalletMasterId
	INNER JOIN Munim003..ItemMaster Im With (Nolock) on Im.ItemMasterId = a.ItemMasterId 
	where a.TransactionType=''o'' )Ow on ow.ItemConvertId=h.ItemConvertId
	
	inner join (Select distinct a.ItemConvertId,Im.ItemCode,Im.ItemName ,a.Quantity ,a.BatchNo,a.ItemConvertDetailsId
	From ItemConvertDetails a
	INNER JOIN Munim003..ItemMaster Im With (Nolock) on Im.ItemMasterId = a.ItemMasterId 
	where a.TransactionType=''I'' and im.Unit=''NOS'')IW on IW.ItemConvertId=h.ItemConvertId
	INNER JOIN Munim003..GodownMaster BRM With (Nolock) on h.BranchGodownMasterId = BRM.GodownMasterId
	inner join #user um on um.BranchGodownMasterId=h.BranchGodownMasterId
	
	Where 
	H.'+@FromDateWhere+' and 
	H.'+@ToDateWhere+' '
	
	
	Exec  (@SqlQuery)
	
	drop table #user

	SET NOCOUNT OFF

end
GO