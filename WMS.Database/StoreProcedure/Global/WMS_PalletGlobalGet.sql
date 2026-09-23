IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_PalletGlobalGet')
BEGIN
	
	DROP PROCEDURE WMS_PalletGlobalGet

END
GO

/*******************************************************************
* PROCEDURE	: WMS_PalletGlobalGet '',1,0
* PURPOSE	: For gets the Pallet records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE WMS_PalletGlobalGet
(
	@palletName NVARCHAR(100)='',
	@type INT = 0, -- 0 all data, 1 activedata , 2 inactive
	@dataFlag int = 0, -- 0 from master, 1 logic wise
	@itemmasterid decimal(18,0) = 0,
	@batchno NVARCHAR(50)='',
	@companyMasterId NUMERIC(18,0),
	@branchGodownMasterId NUMERIC(18,0),
	@topRecord smallint = 20

)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	
	DECLARE @sqlQuery VARCHAR(MAX)=''
	DECLARE @conditionQuery VARCHAR(MAX)=''

	Declare @l_Start int
	Declare @l_End int

	Declare @referenceId numeric(18,0)
	Declare @referenceTable varchar(50)
	Declare @palletId numeric(18,0)
	Declare @PrevLFieldName varchar(100)

	IF(len(@palletName)>0)
	BEGIN
		set @palletName = ''''+@palletName+'%'''
	END
	ELSE 
	BEGIN
		set @palletName='''%'''
	END

	--IF(len(@batchno)>0)
	--BEGIN
	--	set @batchno = ''''+@batchno+'%'''
	--END
	--ELSE 
	--BEGIN
	--	set @batchno='''%'''
	--END

	if(@type=1)
	BEGIN
		SET @conditionQuery = ' AND PM.DeActivated = 0'
	END
	ELSE if(@type=2)
	BEGIN
		SET @conditionQuery = ' AND PM.DeActivated = 1'
	END
	
	Create Table #tmpPallet
	(
		SrNo numeric(18,0),
		PalletMasterId numeric(18,0),
		LocationMasterId numeric(18,0),
		ReferenceId numeric(18,0),
		ReferenceTable varchar(50),
		EntryDateTime datetime,
		PrevLocationMasterId numeric(18,0) default 0
	)

	Create Table #tmpPrevL
	(
		AutoId int IDENTITY(1, 1),
		ReferenceId numeric(18,0),
		ReferenceTable varchar(50),
		PalletMasterId numeric(18,0),
	)
	
	--------------------pallet transfer in selected item in header than only that item data comes so else item delete
	
		-- Select * From #tmpPallet T order by PalletMasterId,SrNo
	-------- Insert Into #tmpPallet  
	-- From StockReceipt/Location/Pallet/ItemConvert
	--print(len(@batchno))
	Insert Into #tmpPallet
		Select Distinct 0,SD.PalletMasterId,SD.LocationMasterId,SD.StockReceiptDetailsId As ReferenceId, 
		'StockReceiptDetails' As ReferenceTable,s.EntryDateTime, 0 
		From StockReceipt S
		Inner Join StockReceiptDetails Sd on s.StockReceiptId = sd.StockReceiptId 
		AND (ItemMasterId = @itemmasterid  OR 1 = (Case when @itemmasterid=0 then 1 Else 0 End)) 
		AND (BatchNo = @batchno  OR 1 = (Case when len(@batchno)=0 then 1 Else 0 End)) 
		AND S.CompanyMasterId = @companyMasterId
		AND S.BranchGodownMasterId = @branchGodownMasterId
		AND Sd.PendingQuantity > 0

	Insert Into #tmpPallet
		Select Distinct 0,L.PalletMasterId,L.ToLocationMasterId,L.LocationTransferId As ReferenceId, 
		'LocationTransfer' As ReferenceTable,L.EntryDateTime, 0  
		From LocationTransfer L
		Inner Join LocationTransferDetails Ld on L.LocationTransferId = Ld.LocationTransferId 
		AND (ItemMasterId = @itemmasterid  OR 1 = (Case when @itemmasterid=0 then 1 Else 0 End))  
		AND (BatchNo = @batchno  OR 1 = (Case when len(@batchno)=0 then 1 Else 0 End)) 
		AND L.CompanyMasterId = @companyMasterId
		AND L.BranchGodownMasterId = @branchGodownMasterId
		AND  Ld.PendingQuantity > 0
	Insert Into #tmpPallet
		select Distinct 0,P.ToPalletMasterId,P.ToLocationMasterId,P.PalletTransferId As ReferenceId,
		'PalletTransfer' As ReferenceTable, p.EntryDateTime, 0 
		from PalletTransfer P
		Inner Join PalletTransferDetails Pd on P.PalletTransferId = Pd.PalletTransferId 
		AND (ItemMasterId = @itemmasterid  OR 1 = (Case when @itemmasterid=0 then 1 Else 0 End))  
		AND (BatchNo = @batchno  OR 1 = (Case when len(@batchno)=0 then 1 Else 0 End)) 
		AND P.CompanyMasterId = @companyMasterId
		AND P.BranchGodownMasterId = @branchGodownMasterId
		AND  Pd.PendingQuantity > 0
	Insert Into #tmpPallet
		select Distinct 0,Id.ToPalletMasterId,Id.ToLocationMasterId,I.ItemConvertId As ReferenceId,
		'ItemConvert' As ReferenceTable, i.EntryDateTime, 0 
		from ItemConvert I
		Inner Join ItemConvertDetails Id on i.ItemConvertId = Id.ItemConvertId 
		AND (ItemMasterId = @itemmasterid  OR 1 = (Case when @itemmasterid=0 then 1 Else 0 End))  
		AND (BatchNo = @batchno  OR 1 = (Case when len(@batchno)=0 then 1 Else 0 End)) 
		AND I.CompanyMasterId = @companyMasterId
		AND I.BranchGodownMasterId = @branchGodownMasterId
		AND  Id.PendingQuantity > 0 and id.TransactionType = 'I'

	Insert Into #tmpPallet
		Select Distinct 0,SD.PalletMasterId,SD.LocationMasterId,SD.ProdRecAtJobWorkerDetailsId As ReferenceId, 
		'ProdRecAtJobWorkerDetails' As ReferenceTable,s.EntryDateTime, 0 
		From ProdRecAtJobWorker S
		Inner Join ProdRecAtJobWorkerDetails Sd on s.ProdRecAtJobWorkerId = sd.ProdRecAtJobWorkerId  
		AND (ItemMasterId = @itemmasterid  OR 1 = (Case when @itemmasterid=0 then 1 Else 0 End)) 
		AND (BatchNo = @batchno  OR 1 = (Case when len(@batchno)=0 then 1 Else 0 End)) 
		AND S.CompanyMasterId = @companyMasterId
		AND S.BranchGodownMasterId = @branchGodownMasterId
		AND Sd.PendingQuantity > 0

		Insert Into #tmpPallet
		select Distinct 0,Id.ToPalletMasterId,Id.ToLocationMasterId,I.ItemConvertProdRecAtJobWorkerId As ReferenceId,
		'ItemConvertProdRecAtJobWorker' As ReferenceTable, i.EntryDateTime, 0 
		from ItemConvertProdRecAtJobWorker I
		Inner Join ItemConvertProdRecAtJobWorkerDetails Id on i.ItemConvertProdRecAtJobWorkerId = Id.ItemConvertProdRecAtJobWorkerId 
		AND (ItemMasterId = @itemmasterid  OR 1 = (Case when @itemmasterid=0 then 1 Else 0 End))  
		AND (BatchNo = @batchno  OR 1 = (Case when len(@batchno)=0 then 1 Else 0 End)) 
		AND I.CompanyMasterId = @companyMasterId
		AND I.BranchGodownMasterId = @branchGodownMasterId
		AND  Id.PendingQuantity > 0 and id.TransactionType = 'I'
	
	
	--select * from #tmpPallet
	--ORDER BY PalletMasterId
	-------- Update the SrNo -- for Get Last Entry of Pallet
	Update T
	Set Srno = P.PSrNo
	From #tmpPallet T
	Inner Join
	(Select  ROW_NUMBER() OVER (
		PARTITION BY palletmasterid
		ORDER BY EntryDateTime DESC 
		) PSrNo, *
	from #tmpPallet ) P On P.PalletMasterId = t.PalletMasterId
	And P.ReferenceId = t.ReferenceId

	--Select * From #tmpPallet T order by PalletMasterId,SrNo

	--- InsertInto 	#tmpPrevL  -- For Prev.Location
	INSERT Into #tmpPrevL
		SELECT ReferenceId,ReferenceTable,PalletMasterId
		FROM #tmpPallet T Where SrNo = 1
	------ Delete Duplicate Pallet from #tmpPallet table
	Delete From  #tmpPallet Where SrNo > 1
	----- Update Prev.Location in #tmpPallet -- Loop
	SET @l_Start = 1
		SET @l_End = ( SELECT COUNT(1) FROM #tmpPrevL ) 
		WHILE(@l_Start<=@l_End)     -- For Loop -- TM
			BEGIN
				Select @referenceId = ReferenceId
				,@referenceTable = ReferenceTable
				,@palletId = PalletMasterId
				From #tmpPrevL Where AutoId=@l_Start	
		
				If @referenceTable = 'PalletMaster'
					Begin
						Set @PrevLFieldName = ''
					End
				If @referenceTable = 'StockReceiptDetails'
					Begin
						Set @PrevLFieldName = 'LocationMasterId'
					End
				Else If @referenceTable = 'LocationTransfer'
					Begin
						Set @PrevLFieldName = 'CurrentLocationMasterId'
					End
				Else If @referenceTable = 'PalletTransfer'
					Begin
						Set @PrevLFieldName = 'FromLocationMasterId'
					End
				Else If @referenceTable = 'ItemConvert'
					Begin
						Set @PrevLFieldName = 'FromLocationMasterId'
					End
				Else If @referenceTable = 'ProdRecAtJobWorkerDetails'
					Begin
						Set @PrevLFieldName = 'LocationMasterId'
					End
				Else If @referenceTable = 'ItemConvertProdRecAtJobWorker'
					Begin
						Set @PrevLFieldName = 'FromLocationMasterId'
					End

				Set @sqlQuery = 
				'Update #tmpPallet
				Set PrevLocationMasterId = P.PrevLocName
				From  
				(Select ' + @PrevLFieldName + ' As PrevLocName From ' + @referenceTable + 
											' Where '+ @referenceTable + 'Id = ' + CONVERT(varchar(50),  @referenceId ) +
				' ) P 
				Where PalletMasterId = ' + CONVERT(varchar(50),  @palletId ) 

					
					Exec (@sqlQuery)

				SET @l_Start = @l_Start + 1
			END -- For Loop 

	-------------
	declare @topfilter varchar(500) = ''
	if(@topRecord > 0)
	begin

		Set @topfilter = ' top ' + convert(varchar(20), @topRecord)

	end

	Set @sqlQuery = 
	'Select ' + @topfilter + ' PM.PalletMasterId,
	ISNUll(T.LocationMasterId,0) As LocationMasterId, 
	ISNULL(T.PrevLocationMasterId,0) As PrevLocationMasterId, 
	ISNULL(LM.LocationName,'''') AS LocationName,ISNULL(LM1.LocationName,'''') AS PrevLocationName,
	ISNULL(GM.GodownName,'''') As GodownName,
	ISNULL(GM.GodownMasterId,0) As GodownMasterId ,PM.* '

	IF @dataFlag = 0
		Begin
			Set @sqlQuery = @sqlQuery + 'From PalletMaster PM 
			Left Join #tmpPallet T On PM.PalletMasterId = t.PalletMasterId 			
			Left JOIN LocationMaster LM ON T.LocationMasterId = LM.LocationMasterId '
		End
	Else
		Begin
			Set @sqlQuery = @sqlQuery + 'From #tmpPallet T 
			Inner Join PalletMaster PM On PM.PalletMasterId = t.PalletMasterId
			AND (PM.PalletName like  '+ @palletName +' OR
			PM.PalletCode like  '+ @palletName +')  ' +	@conditionQuery + '			
			INNER JOIN LocationMaster LM ON T.LocationMasterId = LM.LocationMasterId '
		END
	
	Set @sqlQuery = @sqlQuery + '
	LEFT JOIN LocationMaster LM1 ON T.PrevLocationMasterId = LM1.LocationMasterId
	LEFT JOIN Munim003..GodownMaster AS GM ON LM.GodownMasterId = GM.GodownMasterId '

	IF @dataFlag = 0
		Begin
			Set @sqlQuery = @sqlQuery + ' Where (PM.PalletName like  '+ @palletName +' OR
				PM.PalletCode like  '+ @palletName +')  ' +	@conditionQuery + ''
		END
	
	Set @sqlQuery = @sqlQuery + ' Order by T.PalletMasterId '

	
	Exec (@sqlQuery)
	
	drop table #tmpPallet
	drop table #tmpPrevL

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO