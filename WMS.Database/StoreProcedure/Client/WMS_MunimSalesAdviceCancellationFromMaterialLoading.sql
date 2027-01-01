SET ANSI_NULLS, QUOTED_IDENTIFIER ON
GO
Create Proc [dbo].[WMS_MunimSalesAdviceCancellationFromMaterialLoading]
(
 @MaterialLoadingId numeric (18,0)
,@MaterialLoadingDetailsId numeric (18,0)
)
As
Begin
	
	SET NOCOUNT ON;
    SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--Begin Tran 
	--rollback
	--Declare @MaterialLoadingId numeric (18,0)=1357
	--Declare @MaterialLoadingDetailsId numeric (18,0)=8954
	Declare @SalesAdviceDetailsCalculationId numeric (18,0)
	Declare @SalesAdviceDetailsId numeric (18,0)
	Declare @SalesOrderDetailsId numeric (18,0)
	Declare @ShortCloseQuantity numeric (18,3)
	Declare @InwardTableName varchar (100)
	Declare @InwardBatchDetailsStockId numeric (18,0)
	Declare @CompanyMasterId numeric (18,0)
	Declare @BranchGodownMasterId numeric (18,0)
	Declare @DivisionMasterId numeric (18,0)
	Declare @CategoryMasterId numeric (18,0)
	Declare @PartyAccountMasterId numeric (18,0)
	Declare @EntryDateTime datetime
	Declare @EntryComputer varchar (25)
	Declare @EntryUserMasterId numeric (18,0)
	Declare @EntryDepartmentMasterId numeric (18,0)
	Declare @EntryVersion varchar (25)
	Declare @SalesAdviceCancellationId numeric (18,0)
	Declare @SalesAdviceCancellationDetailsId numeric (18,0)
	Declare @SalesAdviceCancellationBatchWiseDetailsId numeric (18,0)
	Declare @Inward_UpdateQuery varchar (max)
	Declare @SADC_UpdateQuery varchar (max)
	Declare @SAD_UpdateQuery varchar (max)
	Declare @SOD_UpdateQuery varchar (max)


	Declare @DocumentDate date
	Declare @YearId int
	Declare @DocumentNo int 
	Declare @l_Condition varchar (Max)



	CREATE TABLE #TempMaxDocumentNo
	(
		DocumentNo int
	)


	Select 
		 @SalesAdviceDetailsCalculationId=MLD.SalesAdviceDetailsCalculationId
		,@SalesAdviceCancellationBatchWiseDetailsId=ISNULL(SACBWD.SalesAdviceCancellationBatchWiseDetailsId,0)
		,@ShortCloseQuantity=MLD.ShortCloseQty
		,@CompanyMasterId=ML.CompanyMasterId
		,@BranchGodownMasterId=ML.BranchGodownMasterId
		,@DivisionMasterId=MLD.DivisionMasterId
		,@DocumentDate=ML.DocumentDate 
		,@EntryComputer='WMS'
		,@EntryDateTime=ML.EntryDateTime
		,@EntryUserMasterId=ML.EntryUserMasterId
	From WMS..MaterialLoadingDetails MLD
	Inner Join WMS..MaterialLoading ML on MLD.MaterialLoadingId=ML.MaterialLoadingId
	Left Join Munim003..SalesAdviceCancellationBatchWiseDetails SACBWD on MLD.SalesAdviceCancellationBatchWiseDetailsId=SACBWD.SalesAdviceCancellationBatchWiseDetailsId
	Where 
	MaterialLoadingDetailsId=@MaterialLoadingDetailsId

	Select 
		 @InwardTableName=SADC.TableName
		,@InwardBatchDetailsStockId=SADC.ReferenceId 
		,@SalesAdviceDetailsId=SAD.SalesAdviceDetailsId
		,@SalesOrderDetailsId=SAD.SalesOrderDetailsId
		,@EntryDepartmentMasterId=SA.EntryDepartmentMasterId
		,@EntryVersion=SA.EntryVersion
		,@PartyAccountMasterId=SA.PartyAccountMasterId
	From Munim003..SalesAdviceDetailsCalculation SADC
	Inner Join Munim003..SalesAdviceDetails SAD on SADC.SalesAdviceDetailsId=SAD.SalesAdviceDetailsId
	Inner Join Munim003..SalesAdvice SA on SADC.SalesAdviceId=SA.SalesAdviceId
	Where 
	SalesAdviceDetailsCalculationId=@SalesAdviceDetailsCalculationId

	Select 
		 @SalesAdviceCancellationId=SACBWD.SalesAdviceCancellationId
		,@SalesAdviceCancellationDetailsId=Max(Case when SACD.SalesAdviceDetailsId=@SalesAdviceDetailsId Then SACBWD.SalesAdviceCancellationDetailsId Else 0 End)
	From MaterialLoadingDetails MLD
	Inner Join Munim003..SalesAdviceCancellationBatchWiseDetails SACBWD on MLD.SalesAdviceCancellationBatchWiseDetailsId=SACBWD.SalesAdviceCancellationBatchWiseDetailsId
	Inner Join Munim003..SalesAdviceCancellationDetails SACD on SACBWD.SalesAdviceCancellationDetailsId=SACD.SalesAdviceCancellationDetailsId
	Where 
	MLD.MaterialLoadingId=@MaterialLoadingId
	Group by
	SACBWD.SalesAdviceCancellationId

	Set @CategoryMasterId=(Select CategoryMasterId From Munim003..CategoryMaster Where ApplicableFormId=369 and CategoryName ='Auto Delink')		

	Set @YearId=(Select MAX(YearId) From Munim003..CompanyGroupChild Where CompanyMasterId=@CompanyMasterId and OpeningDate<=@DocumentDate and ClosingDate>=@DocumentDate)

	SET @l_Condition = ('CompanyMasterId = '+ convert (varchar(20),@CompanyMasterId) + ' AND BranchGodownMasterId = ' + convert (varchar(20),@BranchGodownMasterId ) + ' AND CategoryMasterId = '+convert (varchar(20),@CategoryMasterId )+' AND YearID ='+convert (varchar(20),@YearId )+'')

				
	--Print (@CompanyMasterId)
	--Print (@BranchGodownMasterId)
	--Print (@DocumentDate)
	--Print (@CategoryMasterId)
	--Print (@YearId)
	--Print (@l_Condition)

	TrunCate Table #TempMaxDocumentNo

	INSERT INTO #TempMaxDocumentNo		
	EXEC Munim003..CMSP_GetorSetDocumentNo 1,'SalesAdviceCancellation',@l_Condition,0,0,1

	Set @DocumentNo=(Select DocumentNo From #TempMaxDocumentNo)

DECLARE @tranStarted BIT = 0;
IF @@TRANCOUNT = 0
BEGIN
	Begin Tran
	SET @tranStarted = 1;
END
Begin Try
	
	If @SalesAdviceCancellationBatchWiseDetailsId=0 and @ShortCloseQuantity>0
	Begin
	
		
		If ISNULL(@SalesAdviceCancellationId,0)=0 
		Begin 
			
			--Print('Header Insert')
			
			Insert into Munim003..SalesAdviceCancellation
			(
				 CompanyMasterId
				,DivisionMasterId
				,BranchGodownMasterId
				,CategoryMasterId
				,PartyAccountMasterId
				,LoginDetailsTransactionId
				,SourceFormId
				,DocumentDate
				,DocumentNo
				,ReferenceDate
				,ReferenceNo
				,AuthorizationRequired
				,SpecialNote
				,YearId
				,AmendNo
				,AmendDate
				,AmendReason
				,EntryDateTime
				,EntryComputer
				,EntryUserMasterId
				,EntryDepartmentMasterId
				,EntryVersion
				,EditDateTime
				,EditComputer
				,EditUserMasterId
				,EditDepartmentMasterId
				,EditVersion
				,CommonSerialId
				,isDigitalSignatureRequired
			)
			Select 
				 @CompanyMasterId
				,@DivisionMasterId
				,@BranchGodownMasterId
				,@CategoryMasterId as CategoryMasterId
				,@PartyAccountMasterId
				,0 as LoginDetailsTransactionId
				,369 as SourceFormId
				,Convert(Date,GetDate()) as DocumentDate
				,@DocumentNo as DocumentNo
				,Convert(Date,GetDate()) as ReferenceDate
				,'' as ReferenceNo
				,0 as AuthorizationRequired
				,'' as SpecialNote
				,@YearId as YearId
				,0 as AmendNo
				,null as AmendDate
				,'' as AmendReason
				,@EntryDateTime as EntryDateTime
				,@EntryComputer as EntryComputer
				,@EntryUserMasterId as EntryUserMasterId
				,@EntryDepartmentMasterId as EntryDepartmentMasterId
				,@EntryVersion as EntryVersion
				,null as EditDateTime
				,'' as EditComputer
				,0 as EditUserMasterId
				,0 as EditDepartmentMasterId
				,'' as EditVersion
				,0 as CommonSerialId 
				,0 as isDigitalSignatureRequired

			SET @SalesAdviceCancellationId = ( SELECT SCOPE_IDENTITY() AS [SCOPE_IDENTITY()] )
			
			Insert into Munim003..SalesAdviceCancellationTerms values (@SalesAdviceCancellationId,'','')
		
		End 

		
		If Isnull(@SalesAdviceCancellationDetailsId,0)=0
		Begin
		
			--Print('Details Insert')
			--Print(@SalesAdviceCancellationDetailsId)
			
			Insert Into Munim003..SalesAdviceCancellationDetails 
			(
				 SalesAdviceCancellationId
				,SalesAdviceDetailsId
				,SalesOrderDetailsId
				,SerialNo
				,AdviceCancelledQuantity
				,CancelledFreeQuantity
				,CancelledAdditionalFreeQuantity
				,CancelledClaimQuantity
				,CancellationReason
				,Remarks
				,AmendNo
				,TransactionMode
				,Unit
				,ExcessCancelQuantity
			)
			
			Select 
				 @SalesAdviceCancellationId as SalesAdviceCancellationId
				,@SalesAdviceDetailsId
				,@SalesOrderDetailsId
				,0 as SerialNo
				,@ShortCloseQuantity as AdviceCancelledQuantity
				,0 as CancelledFreeQuantity
				,0 as CancelledAdditionalFreeQuantity
				,0 as CancelledClaimQuantity
				,'Auto Delink and Cancelled From WMS' as CancellationReason
				,'' as Remarks
				,SA.AmendNo
				,SADC.TransactionMode
				,SADC.Unit
				,0 as ExcessCancelQuantity 
			From Munim003..SalesAdviceDetailsCalculation SADC
			Inner Join Munim003..SalesAdvice SA on SADC.SalesAdviceId=SA.SalesAdviceId
			Where SalesAdviceDetailsCalculationId=@SalesAdviceDetailsCalculationId
			

			SET @SalesAdviceCancellationDetailsId = ( SELECT SCOPE_IDENTITY() AS [SCOPE_IDENTITY()] ) 
			
			----Print ('06_SalesAdviceCancellationDetails Insert End')
			
		End
		Else
		Begin
		
			--Print('Details Update')
			--Print(@SalesAdviceCancellationDetailsId)
			Update SADC Set SADC.AdviceCancelledQuantity=SADC.AdviceCancelledQuantity+@ShortCloseQuantity From  Munim003..SalesAdviceCancellationDetails  SADC  Where SalesAdviceCancellationDetailsId=@SalesAdviceCancellationDetailsId
		

		End
		
		
		----Batch Details Insert
		Insert into Munim003..SalesAdviceCancellationBatchWiseDetails	
		(
			 SalesAdviceCancellationDetailsId
			,SalesAdviceCancellationId
			,SalesAdviceDetailsCalculationId
			,SerialNo
			,AdviceCancelledQuantity
			,CancelledFreeQuantity
			,CancelledAdditionalFreeQuantity
			,CancelledClaimQuantity
			,TransactionMode
			,Unit
			,Remarks
		)		
		Select 
			 @SalesAdviceCancellationDetailsId
			,@SalesAdviceCancellationId
			,SADC.SalesAdviceDetailsCalculationId
			,0 as SerialNo
			,@ShortCloseQuantity as AdviceCancelledQuantity
			,0 as CancelledFreeQuantity
			,0 as CancelledAdditionalFreeQuantity
			,0 as CancelledClaimQuantity
			,SADC.TransactionMode
			,SADC.Unit
			,'MaterialLoadingDetailsId='+CONVERT(varchar(20),@MaterialLoadingDetailsId) as Remarks 
		From Munim003..SalesAdviceDetailsCalculation SADC
		Inner Join Munim003..SalesAdvice SA on SADC.SalesAdviceId=SA.SalesAdviceId
		Where SalesAdviceDetailsCalculationId=@SalesAdviceDetailsCalculationId

		SET @SalesAdviceCancellationBatchWiseDetailsId = ( SELECT SCOPE_IDENTITY() AS [SCOPE_IDENTITY()] ) 

		Set @Inward_UpdateQuery='Update BDS Set BDS.AllotedAvailableQuantity=AllotedAvailableQuantity-'+CONVERT(varchar(20),@ShortCloseQuantity)+' From Munim003..'+@InwardTableName+'Stock as BDS Where BDS.'+@InwardTableName+'StockId='+CONVERT(varchar(20),@InwardBatchDetailsStockId)+''

		Set @SADC_UpdateQuery='Update SADC Set SADC.PendingQuantity=SADC.PendingQuantity-'+CONVERT(varchar(20),@ShortCloseQuantity)+',SADC.CancelledQuantity=SADC.CancelledQuantity+'+CONVERT(varchar(20),@ShortCloseQuantity)+' From Munim003..SalesAdviceDetailsCalculation SADC Where SADC.SalesAdviceDetailsCalculationId='+CONVERT(varchar(20),@SalesAdviceDetailsCalculationId)+''

		Set @SAD_UpdateQuery='Update SAD Set SAD.PendingQuantity=SAD.PendingQuantity-'+CONVERT(varchar(20),@ShortCloseQuantity)+',SAD.CancelledQuantity=SAD.CancelledQuantity+'+CONVERT(varchar(20),@ShortCloseQuantity)+' From Munim003..SalesAdviceDetails SAD Where SAD.SalesAdviceDetailsId='+CONVERT(varchar(20),@SalesAdviceDetailsId)+''

		Set @SOD_UpdateQuery='Update SOD Set SOD.PendingQuantity=SOD.PendingQuantity+'+CONVERT(varchar(20),@ShortCloseQuantity)+' From Munim003..SalesOrderDetails SOD Where SOD.SalesOrderDetailsId='+CONVERT(varchar(20),@SalesOrderDetailsId)+''
		
		Update WMS..MaterialLoadingDetails Set SalesAdviceCancellationBatchWiseDetailsId=@SalesAdviceCancellationBatchWiseDetailsId Where MaterialLoadingDetailsId=@MaterialLoadingDetailsId
		
		--Print (@Inward_UpdateQuery)
		--Print (@SADC_UpdateQuery)
		--Print (@SAD_UpdateQuery)
		--Print (@SOD_UpdateQuery)

		Exec (@Inward_UpdateQuery)
		Exec (@SADC_UpdateQuery)
		Exec (@SAD_UpdateQuery)
		Exec (@SOD_UpdateQuery)

	End

	IF @tranStarted = 1
		Commit

	--Print ('Commit')
	
End Try

Begin Catch

	IF @tranStarted = 1 AND @@TRANCOUNT > 0
		rollback

	--Print ('rollback')
	;THROW

End Catch	

IF OBJECT_ID('tempdb..#TempMaxDocumentNo') IS NOT NULL
	Drop Table #TempMaxDocumentNo

    SET NOCOUNT OFF
    SET XACT_ABORT OFF


End
GO