SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MunimItemConvertProdRecAtJobWorkerInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_MunimItemConvertProdRecAtJobWorkerInsertUpdate

END
GO

CREATE PROCEDURE WMS_MunimItemConvertProdRecAtJobWorkerInsertUpdate
(	
	@referanceType varchar(100),
	@referanceBatchDetailsStockId NUMERIC(18,0),
	@itemConvertProdRecAtJobWorkerId NUMERIC(18,0),
	@itemConvertProdRecAtJobWorkerDetailsId NUMERIC(18,0),
	@itemMasterIdInward NUMERIC(18,0),
	@itemMasterIdOutaward NUMERIC(18,0),
	@quantity NUMERIC(18,3),
	@inwardQuantity NUMERIC(18,3),
	@previousQuantity NUMERIC(18,3),
	@unit VARCHAR(10),
	@inwardUnit VARCHAR(10),
	@batchNo VARCHAR(10),
	@inwardBatchNo VARCHAR(10),
	@divisionMasterId NUMERIC(18,0),
	@remarks VARCHAR(250),
	@inwardId NUMERIC(18,0),
	@inwardPreviousQty NUMERIC(18,0)
	--@returnValue NUMERIC(18,0) OUT
)

WITH ENCRYPTION
AS
BEGIN
		
	SET NOCOUNT ON;
    SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	---- Changed by Nitin 16/09/23

	Create Table #TempMunimIWRef
	(
	 DivisionMasterId numeric (18,0)
	,GodownMasterId numeric (18,0)
	,CategoryMasterId numeric (18,0)
	,PartyAccountMasterId numeric (18,0)
	)
	
	Declare @SQLQuery varchar (max)
	Set @SQLQuery=(
					'
					Insert Into #TempMunimIWRef
					Select 
						 H.DivisionMasterId
						,BDS.GodownMasterId 
						,H.CategoryMasterId
						,H.PartyAccountMasterId
					From Munim003..'+@referanceType+'BatchDetailsStock BDS
					Inner Join  Munim003..'+@referanceType+' H on BDS.'+@referanceType+'Id=H.'+@referanceType+'Id
				    Where
				    '+@referanceType+'BatchDetailsStockId='+Convert(varchar(20),@referanceBatchDetailsStockId)+''	
				  )
	--Print (@SQLQuery)
	Exec  (@SQLQuery)	

	---- Changed by Nitin 16/09/23
	-- declare local variable
	DECLARE @companyMasterId NUMERIC(18, 0) = 0
	DECLARE	@branchGodownMasterId NUMERIC(18, 0) = 0
	DECLARE	@categoryMasterId NUMERIC(18, 0) = 0 -- Set default at found last entry
	DECLARE	@documentDate date = GETDATE()
	DECLARE	@entryComputer VARCHAR(50) = 'WMS'
	DECLARE	@godownMasterIdInward NUMERIC(18, 0) = 0 
	DECLARE	@godownMasterIdOutward NUMERIC(18, 0) = 0
	DECLARE	@mProdRecAtJobworkerId NUMERIC(18, 0) = 0
	Declare @PartyAccountMasterId numeric (18,0) = 0
	DECLARE	@addNewTransferInward BIT = 0
	DECLARE	@addNewTransferOutward BIT = 0
	DECLARE	@addNewTransferHeader BIT = 0			
	DECLARE @documentNo NUMERIC(18, 0) = 0	
	DECLARE @yearId NUMERIC(18, 0) = 0 
	DECLARE @transactionCurrencySetupId NUMERIC(18, 0) = 0 	
	DECLARE @condition VARCHAR(2000) = ''
	DECLARE @mProdRecAtJobworkerDetailsId NUMERIC(18, 0)= 0
	DECLARE	@mOutwardProdRecAtJobworkerDetailsId NUMERIC(18, 0) = 0
	DECLARE @transactionMode VARCHAR(2) = ''
	DECLARE @mProdRecAtJobworkerBatchDetailsId NUMERIC(18, 0)= 0
	DECLARE @mTotalDetailsQuantity NUMERIC(18, 3)= 0
	DECLARE @mTotalItemAmount NUMERIC(18, 2) = 0
	DECLARE @mSerialNo NUMERIC(18, 0) = 0
	DECLARE @mConversionFactor NUMERIC(28, 15) = 0
	DECLARE @currentDate datetime = GETDATE()
	-- DECLARE @referanceBatchDetailsStockId NUMERIC(18, 0) = 0
	DECLARE @referenceId NUMERIC(18,0) = 0 
	DECLARE	@serialNo NUMERIC(18,0) = 0
	DECLARE	@fromCase NUMERIC(18,0) = 1 
	DECLARE	@toCase NUMERIC(18,0) = 1 
	DECLARE	@manufacturingDate date = null
	DECLARE	@expiryDate date = null 
	--DECLARE @divisionMasterId NUMERIC(18, 0) = 0  -- Set default at found last entry
	DECLARE	@companyCurrencyRate NUMERIC(18, 4) = 1
	DECLARE	@branchCurrencyRate NUMERIC(18, 4) = 1	
	DECLARE @entryUserMasterId NUMERIC(18,0) = 0
	DECLARE @rateCalculationFormula VARCHAR(20) = '<BR>'	
	DECLARE @mProdRecAtJobworkerBatchDetailsStockId NUMERIC(18, 0) = 0 

	DECLARE @inwardStockBatchDetailsStockId NUMERIC(18, 0) = 010101 
	DECLARE @inwardAvailableQty Decimal(18, 3) = 0 
	--DECLARE @inwardPreviousQty Decimal(18, 3) = 0		-- For Edit Mode (Already Saved Qty for Inward ) -- NISARGI  COMMENT
	-- DECLARE @outwardProdRecAtJobworkerBatchDetailsStockId NUMERIC(18, 0) = 0 

		Declare @SqlStr As nvarchar(max) = ''
		
	Declare @referanceProdRecAtJobworkerDetailsId decimal(18,2)		
	Declare @mOutwardProdRecAtJobworkerBatchDetailsId decimal(18,2)		
	-- set value for current WMS database	
	SELECT @companyMasterId = CompanyMasterId,
		@branchGodownMasterId = BranchGodownMasterId,		
		@documentDate = DocumentDate,
		@entryUserMasterId = ISNULL(EntryUserMasterId, 0)
	FROM ItemConvertProdRecAtJobWorker
	WHERE ItemConvertProdRecAtJobWorkerId = @itemConvertProdRecAtJobWorkerId

	SET @manufacturingDate = @documentDate
	SET	@expiryDate = @documentDate

	-- set value for @inwardStockBatchDetailsStockId from WMS database	in edit mode
	If @itemConvertProdRecAtJobWorkerDetailsId = 0  -- Add mode for multiple items
		Begin
			SELECT @inwardStockBatchDetailsStockId = Isnull(Max(ReferanceBatchDetailsStockId),0)
			FROM ItemConvertProdRecAtJobWorkerDetails
			WHERE ItemConvertProdRecAtJobWorkerId = @itemConvertProdRecAtJobWorkerId
			AND TransactionType = 'I'
			AND DivisionMasterId = @DivisionMasterId	----Nitin 18/12/2023
			and ReferanceBatchDetailsStockId>0			----Nitin 18/12/2023
		End
	Else		-- For Edit Mode -- get from WMS DetailsID
		Begin
			SELECT @inwardStockBatchDetailsStockId = ReferanceBatchDetailsStockId
			--,@inwardPreviousQty = Quantity -- NISARGI COMMENT
			FROM ItemConvertProdRecAtJobWorkerDetails
			WHERE ItemConvertProdRecAtJobWorkerId = @itemConvertProdRecAtJobWorkerId
			AND ParentItemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId
			AND TransactionType = 'I'
		End
	
	--print 'InwardStockBatchDetailsStockId : ' + convert(varchar(50), @inwardStockBatchDetailsStockId ) + 'Inward WMS Qty : ' + convert(varchar(50), @inwardPreviousQty ) 

	-- get transaction currency setup id
	IF EXISTS ( SELECT TOP 1 1 FROM Munim003.dbo.CompanyMaster WHERE CompanyMasterId = @companyMasterId )
	BEGIN
				
		SET @transactionCurrencySetupId = (SELECT TOP 1 CurrencySetupId FROM Munim003.dbo.CompanyMaster WHERE CompanyMasterId = @companyMasterId)
			
	END			
	ELSE
	BEGIN

		SET @transactionCurrencySetupId = 1

	END
	
	-- create table for get year id
	CREATE TABLE #WMS_CompanyWiseYearId 
	(
		--[Financial Period] VARCHAR(50),
		OpeningDate VARCHAR(20),
		ClosingDate VARCHAR(20),
		CompanyMasterId NUMERIC(18, 0),
		YearId NUMERIC(18, 0)
	)

	INSERT INTO #WMS_CompanyWiseYearId
	Select OpeningDate,ClosingDate,CompanyMasterId,YearId From Munim003..CompanyGroupChild Where CompanyMasterId = @companyMasterId
	And @documentDate >= OpeningDate AND @documentDate <= ClosingDate 	
	-- EXEC Munim003..CMSP_GetCompanyWiseYearId
	
	SET @yearId = (SELECT TOP 1 YearId FROM #WMS_CompanyWiseYearId WHERE CompanyMasterId = @companyMasterId AND YearId IS NOT NULL)
		
	-- Start check for ProdRecAtJobworker Exists or not (Edit mode & Add mode for Multiple ITems)
	IF EXISTS ( SELECT TOP 1 1 
				FROM Munim003.dbo.ProdRecAtJobworker AS PRJW 
				INNER JOIN Munim003.dbo.ProdRecAtJobworkerBatchDetailsStock AS PRJWBDS 
					ON  PRJW.ProdRecAtJobworkerId = PRJWBDS.ProdRecAtJobworkerId
				WHERE PRJWBDS.ProdRecAtJobworkerBatchDetailsStockId = @inwardStockBatchDetailsStockId
				and PRJW.DivisionMasterId=@divisionMasterId ----Changed by Nitin 16/09/23
			)
	BEGIN
		
		-- set ProdRecAtJobworker id & ProdRecAtJobworkerDetails id (Inward)  from WMS - ReferenceBatchDetailsStockId
		SELECT 
			@mProdRecAtJobworkerBatchDetailsId = PRJWBDS.ProdRecAtJobworkerBatchDetailsId
			FROM Munim003.dbo.ProdRecAtJobworkerBatchDetailsStock AS PRJWBDS 
			WHERE PRJWBDS.ProdRecAtJobworkerBatchDetailsStockId = @inwardStockBatchDetailsStockId
			
			SELECT 
			@mProdRecAtJobworkerDetailsId = M2SRBD.ProdRecAtJobworkerDetailsId
			FROM Munim003.dbo.ProdRecAtJobworkerBatchDetails AS M2SRBD				
			WHERE M2SRBD.ProdRecAtJobworkerBatchDetailsId = @mProdRecAtJobworkerBatchDetailsId

			SELECT 
			@mProdRecAtJobworkerId = PRJWD.ProdRecAtJobworkerId
			FROM Munim003.dbo.ProdRecAtJobworkerDetails AS PRJWD 
			WHERE PRJWD.ProdRecAtJobworkerDetailsId = @mProdRecAtJobworkerDetailsId
		
			If @itemConvertProdRecAtJobWorkerDetailsId = 0		-- In Case Of Multiple Items -- Header only One But In Details add new row every time
				Begin		
					SET @addNewTransferHeader = 0	
					SET @addNewTransferInward = 1
					SET @addNewTransferOutward = 1
					-- For add new Entry In Details Set DetailsID = 0 (In case of Multiple Items )
					Set @mProdRecAtJobworkerDetailsId = 0
					Set @mProdRecAtJobworkerBatchDetailsId = 0
					Set @mProdRecAtJobworkerBatchDetailsStockId = 0	
					Set @inwardStockBatchDetailsStockId = 0
				End
			Else
				Begin	-- set ProdRecAtJobworkerDetails id & ProdRecAtJobworkerBatchDetails id (Outward) -- for Edit 				
					--SELECT 
					--@mOutwardProdRecAtJobworkerDetailsId = PRJWD.ProdRecAtJobworkerDetailsId
					--FROM Munim003.dbo.ProdRecAtJobworkerDetails AS PRJWD				
					--WHERE PRJWD.ReferenceProdRecAtJobworkerDetailsId = @mProdRecAtJobworkerDetailsId	

					--SELECT 
					--@mOutwardProdRecAtJobworkerBatchDetailsId = M2SRBD.ProdRecAtJobworkerBatchDetailsId
					--FROM Munim003.dbo.ProdRecAtJobworkerBatchDetails AS M2SRBD
					--WHERE M2SRBD.ProdRecAtJobworkerDetailsId = @mOutwardProdRecAtJobworkerDetailsId	

					SET @addNewTransferHeader = 0	
					SET @addNewTransferInward = 0
					SET @addNewTransferOutward = 0
					Set @mProdRecAtJobworkerBatchDetailsStockId = @inwardStockBatchDetailsStockId
				END
			
	END
	ELSE
	BEGIN
		
		-- set flag for add new record
		SET @addNewTransferHeader = 1
		SET @addNewTransferOutward = 1
		SET @addNewTransferInward = 1
		
		SELECT TOP 1 @divisionMasterId=DivisionMasterId,@categoryMasterId=CategoryMasterId,@PartyAccountMasterId=PartyAccountMasterId  FROM #TempMunimIWRef   ----Changed by Nitin 16/09/23
		--SET @categoryMasterId = (SELECT TOP 1 CategoryMasterId FROM Munim003.dbo.ProdRecAtJobworker ORDER BY 1 DESC)
		
		-- Get maximum document no
		CREATE TABLE #WMS_MaxDocumentNo 
		(
			DocumentNo int
		)
		
		-- set condition for get maximum document number
		SET @condition = ('CompanyMasterId = ''' + CONVERT(VARCHAR(18), @companyMasterId) + ''' and BranchGodownMasterId = ''' + CONVERT(VARCHAR(18), @branchGodownMasterId) + ''' and CategoryMasterId = ''' + CONVERT(VARCHAR(18), @categoryMasterId) + ''' and YearId = ''' + CONVERT(VARCHAR(18), @yearId) + ''' and SourceFormId = ''375'' ')
		
		INSERT INTO #WMS_MaxDocumentNo
		EXEC Munim003..CMSP_GetMaxDocumentNo @maxNumberColumn = 'DocumentNo', @tableName = 'ProdRecAtJobworker',@condition = @condition

		SET @documentNo = (SELECT DocumentNo FROM #WMS_MaxDocumentNo)
		

	
		-- Add new record in Stock Transfer - Header
		INSERT INTO Munim003.dbo.ProdRecAtJobworker 
		(			
			CompanyMasterId,
			DivisionMasterId,
			BranchGodownMasterId,
			CategoryMasterId,
			PartyAccountMasterId,
			CommonSerialId,
			LoginDetailsTransactionId,
			TransactionCurrencySetupId,
			DocumentDate,
			DocumentNo,
			ReferenceDate,
			ReferenceNo,
			GrossAmount,
			NetAmount,
			LandedAmount,
			SpecialNote,
			AuthorizationRequired,
			CompanyCurrencyRate,
			BranchCurrencyRate,
			YearId,
			AmendNo,			
			EntryDateTime,
			EntryComputer,
			EntryUserMasterId,
			EntryDepartmentMasterId,
			EntryVersion,			
			RateCalculationFormula,
			AllowCarryForwardRate,
			SourceFormId,
			RequiredItemWiseAccountPosting,
			FinancialPostingOption

		)
		VALUES 
		(
			@companyMasterId,
			@divisionMasterId,
			@branchGodownMasterId,
			@categoryMasterId,
			@PartyAccountMasterId,
			0,
			0,
			@transactionCurrencySetupId,
			@documentDate,
			@documentNo,
			@documentDate,
			'',
			0,
			0,
			0,
			'',
			0,
			@companyCurrencyRate,
			@branchCurrencyRate,
			@yearId,
			0,			
			@currentDate,
			@entryComputer,
			@entryUserMasterId,
			1,
			'1.0.0',			
			@rateCalculationFormula,
			1,
			375,
			0,
			0
			
		)

		-- set new id
		SET @mProdRecAtJobworkerId = @@IDENTITY
		
	END
	
	SET @godownMasterIdInward = (	SELECT TOP 1 LM.GodownMasterId FROM WMS..ItemConvertProdRecAtJobWorkerDetails IC
							INNER JOIN WMS..LocationMaster LM ON LM.LocationMasterId = IC.ToLocationMasterId 
							AND IC.ItemConvertProdRecAtJobWorkerDetailsId = @inwardId )

	--SET @godownMasterIdOutward = (	SELECT TOP 1 LM.GodownMasterId FROM WMS..ItemConvertProdRecAtJobWorker IC
	--						INNER JOIN WMS..LocationMaster LM ON LM.LocationMasterId = IC.FromLocationMasterId
	--						AND IC.ItemConvertProdRecAtJobWorkerId = @itemConvertProdRecAtJobWorkerId )
	
	SET @godownMasterIdOutward = (Select Top 1 GodownMasterId From #TempMunimIWRef) ----Changed by Nitin 16/09/23

	--print 'add inward'
	--print 'addNewTransferInward: ' + convert(varchar(15), @addNewTransferInward)
	--print @m
	IF (@addNewTransferInward = 1)
	BEGIN
		
		-- set serialno
		SET @mSerialNo = ( SELECT (ISNULL(MAX(SerialNo), 0) + 1) AS SerialNo FROM Munim003.dbo.ProdRecAtJobworkerDetails WHERE ProdRecAtJobworkerId = @mProdRecAtJobworkerId)
		
		-- set conversionfactor as per itemmaster id wise
		SET @mConversionFactor = (SELECT ConversionFactor FROM Munim003.dbo.ItemMaster WHERE ItemMasterId = @itemMasterIdInward)
		
		-- Add new Details record		
		INSERT INTO  Munim003.dbo.ProdRecAtJobWorkerDetails
		(			
			ProdRecAtJobWorkerId,
			ItemMasterId,
			SerialNo,
			Quantity,
			Unit,
			ConversionFactor,
			UnitQuantity,
			AlternateUnitQuantity,
			Rate,
			ItemAmount,
			Remarks,
			TransactionMode
		)
		VALUES
		(			
			@mProdRecAtJobWorkerId,
			@itemMasterIdInward,
			@mSerialNo,
			@inwardQuantity,
			@inwardUnit,
			@mConversionFactor,
			@inwardQuantity,
			(@mConversionFactor * @inwardQuantity),
			0,
			0,
			@remarks,
			'U'
		)
		-- set add new Stock Transfer Details Id - Inward
		SET @mProdRecAtJobworkerDetailsId = @@IDENTITY
		-- set ReferenceID for outward  Ref.ID Outward = Inward Details Id
		Set @referanceProdRecAtJobworkerDetailsId = @mProdRecAtJobworkerDetailsId
		-- Add new Batch Details record		
		INSERT INTO  Munim003.dbo.ProdRecAtJobWorkerBatchDetails
		(			
			ProdRecAtJobWorkerDetailsId,
			ProdRecAtJobWorkerId,
			GodownMasterId,
			SerialNo,
			Quantity,
			ConversionFactor,
			UnitQuantity,
			AlternateUnitQuantity,
			Rate,
			ItemAmount,
			BatchNo,
			Unit,
			QCRequired,
			PassQuantity,
			Remarks,
			Purity,
			RateperQuantity

		)
		VALUES
		(			
			@mProdRecAtJobWorkerDetailsId,
			@mProdRecAtJobWorkerId,
			@godownMasterIdInward,
			1,
			@inwardQuantity,
			@mConversionFactor,
			@inwardQuantity,
			(@mConversionFactor * @inwardQuantity),
			0,
			0,
			@inwardBatchNo,
			@inwardUnit,
			'N',
			@inwardQuantity,
			@remarks,
			100,
			1
		)
		-- set add ne Stock Transfer Details Id
		SET @mProdRecAtJobworkerBatchDetailsId = @@IDENTITY

		-- Add new Batch Details Stock record
		INSERT INTO  Munim003.dbo.ProdRecAtJobWorkerBatchDetailsStock
		(
			ProdRecAtJobWorkerBatchDetailsId,
			ProdRecAtJobWorkerDetailsId,
			ProdRecAtJobWorkerId,
			GodownMasterId,
			StockAffectedDate,
			ConversionFactor,
			UnitQuantity,
			AlternateUnitQuantity,
			TransactionMode,
			PassQuantity,
			AvailableQuantity,
			Purity
		)
		VALUES
		(			
			@mProdRecAtJobWorkerBatchDetailsId,
			@mProdRecAtJobWorkerDetailsId,
			@mProdRecAtJobWorkerId,
			@godownMasterIdInward,
			@documentDate,
			@mConversionFactor,
			@inwardQuantity,
			(@mConversionFactor * @inwardQuantity),
			'U',
			@inwardQuantity,
			@inwardQuantity,
			100
		)
		SET @mProdRecAtJobworkerBatchDetailsStockId = @@IDENTITY
		SET @inwardStockBatchDetailsStockId = @mProdRecAtJobworkerBatchDetailsStockId

		-- Add Udf row for Transfer  if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.ProdRecAtJobworkerUDF WHERE ProdRecAtJobworkerId = @mProdRecAtJobworkerId)
		BEGIN

			INSERT INTO Munim003.dbo.ProdRecAtJobworkerUDF (ProdRecAtJobworkerId) VALUES (@mProdRecAtJobworkerId)

		END

		-- Add Udf row for Details Transfer  if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.ProdRecAtJobworkerDetailsUDF WHERE ProdRecAtJobworkerDetailsId = @mProdRecAtJobworkerDetailsId AND ProdRecAtJobworkerId = @mProdRecAtJobworkerId)
		BEGIN

			INSERT INTO Munim003.dbo.ProdRecAtJobworkerDetailsUDF (ProdRecAtJobworkerDetailsId, ProdRecAtJobworkerId) VALUES (@mProdRecAtJobworkerDetailsId, @mProdRecAtJobworkerId)

		END

		-- Add Udf row for batch details Stock Transfer if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.ProdRecAtJobworkerBatchDetailsUDF WHERE ProdRecAtJobworkerBatchDetailsId = @mProdRecAtJobworkerBatchDetailsId AND ProdRecAtJobworkerDetailsId = @mProdRecAtJobworkerDetailsId AND ProdRecAtJobworkerId = @mProdRecAtJobworkerId)
		BEGIN

			INSERT INTO Munim003.dbo.ProdRecAtJobworkerBatchDetailsUDF (ProdRecAtJobworkerBatchDetailsId, ProdRecAtJobworkerDetailsId, ProdRecAtJobworkerId) VALUES (@mProdRecAtJobworkerBatchDetailsId, @mProdRecAtJobworkerDetailsId, @mProdRecAtJobworkerId)

		END

		--print 'successfully add new record'
	END
	ELSE
	BEGIN

		-- UPDATE DATA	
		--print convert(varchar(50), @mProdRecAtJobworkerBatchDetailsId) + ' : ProdRecAtJobworkerBatchDetailsId ' +
		--			convert(varchar(50),@mProdRecAtJobworkerDetailsId) + ' : ProdRecAtJobworkerDetailsId ' +
		--			convert(varchar(50),@mProdRecAtJobworkerId) + ' : ProdRecAtJobworkerId '
					
		-- set transaction mode
		SET @transactionMode = ( SELECT TOP 1 PRJWD.TransactionMode 
									FROM Munim003.dbo.ProdRecAtJobworkerDetails AS PRJWD
									WHERE PRJWD.ProdRecAtJobworkerDetailsId = @mProdRecAtJobworkerDetailsId )
		
		-- update stock Transfer batch details stock record -- Inward
		UPDATE Munim003.dbo.ProdRecAtJobworkerBatchDetailsStock 
		SET PassQuantity = PassQuantity - @inwardPreviousQty + @inwardQuantity,
			UnitQuantity = UnitQuantity - @inwardPreviousQty + @inwardQuantity,
			AlternateUnitQuantity = AlternateUnitQuantity + (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * ( @inwardQuantity - @inwardPreviousQty) ) ELSE ( (@inwardQuantity - @inwardPreviousQty) / ConversionFactor) END),
			ExamineQuantity = ExamineQuantity - @inwardPreviousQty + @inwardQuantity, 
			AvailableQuantity = AvailableQuantity - @inwardPreviousQty + @inwardQuantity  
			,GodownMasterId = @godownMasterIdInward
		WHERE ProdRecAtJobworkerBatchDetailsStockId = @mProdRecAtJobworkerBatchDetailsStockId  
		
		-- update stock Transfer batch details record
		UPDATE Munim003.dbo.ProdRecAtJobworkerBatchDetails 
		SET Quantity = Quantity - @inwardPreviousQty + @inwardQuantity, 
			UnitQuantity = UnitQuantity - @inwardPreviousQty + @inwardQuantity, 
			AlternateUnitQuantity = AlternateUnitQuantity + (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor *  (@inwardQuantity - @inwardPreviousQty) ) ELSE ( ( @inwardQuantity - @inwardPreviousQty ) / ConversionFactor) END),
			ItemAmount = ItemAmount - ( @inwardPreviousQty * Rate ) + (@inwardQuantity * Rate), 
			PassQuantity = PassQuantity - @inwardPreviousQty + @inwardQuantity, 
			ExamineQuantity = ExamineQuantity - @inwardPreviousQty + @inwardQuantity, 
			Remarks = @remarks,
			BatchNo = @inwardBatchNo
			,GodownMasterId = @godownMasterIdInward
		WHERE ProdRecAtJobworkerBatchDetailsId = @mProdRecAtJobworkerBatchDetailsId
		
		-- set total batch quantity to Transfer details
		SET @mTotalDetailsQuantity =  (SELECT ISNull(SUM(Quantity) ,0) As Quantity
										FROM Munim003.dbo.ProdRecAtJobworkerBatchDetails  
										WHERE ProdRecAtJobworkerDetailsId = @mProdRecAtJobworkerDetailsId
										)
		--print 'TotalDetailsQuantity : ' + convert(varchar(50), @mTotalDetailsQuantity)
		
		-- update Stock Transfer Details
		UPDATE Munim003.dbo.ProdRecAtJobworkerDetails 
		SET Quantity = @mTotalDetailsQuantity,
			UnitQuantity = @mTotalDetailsQuantity,
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * @mTotalDetailsQuantity) ELSE ( @mTotalDetailsQuantity / ConversionFactor) END),
			ItemAmount = (@mTotalDetailsQuantity * Rate),
			Remarks = @remarks,
			-- ItemMasterId = @itemMasterIdInward,				-- Update ItemmasterID in case of Edit - if Change Item in edit mode
			Unit = @inwardUnit
			-- ,GodownMasterId  = @godownMasterIdInward
		WHERE ProdRecAtJobworkerDetailsId = @mProdRecAtJobworkerDetailsId

		SET @mTotalItemAmount =  (SELECT IsNull(SUM(ItemAmount) ,0) As ItemAmount
											FROM Munim003.dbo.ProdRecAtJobworkerDetails  
											WHERE ProdRecAtJobworkerId = @mProdRecAtJobworkerId)
	
		-- update Stock Transfer data
		UPDATE Munim003.dbo.ProdRecAtJobworker 
		SET GrossAmount = @mTotalItemAmount
		WHERE ProdRecAtJobworkerId = @mProdRecAtJobworkerId

		-- Add Udf row for Transfer  if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.ProdRecAtJobworkerUDF WHERE ProdRecAtJobworkerId = @mProdRecAtJobworkerId)
		BEGIN

			INSERT INTO Munim003.dbo.ProdRecAtJobworkerUDF (ProdRecAtJobworkerId) VALUES (@mProdRecAtJobworkerId)

		END

		-- Add Udf row for Details Transfer  if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.ProdRecAtJobworkerDetailsUDF WHERE ProdRecAtJobworkerDetailsId = @mProdRecAtJobworkerDetailsId AND ProdRecAtJobworkerId = @mProdRecAtJobworkerId)
		BEGIN

			INSERT INTO Munim003.dbo.ProdRecAtJobworkerDetailsUDF (ProdRecAtJobworkerDetailsId, ProdRecAtJobworkerId) VALUES (@mProdRecAtJobworkerDetailsId, @mProdRecAtJobworkerId)

		END

		-- Add Udf row for batch details Stock Transfer if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.ProdRecAtJobworkerBatchDetailsUDF WHERE ProdRecAtJobworkerBatchDetailsId = @mProdRecAtJobworkerBatchDetailsId AND ProdRecAtJobworkerDetailsId = @mProdRecAtJobworkerDetailsId AND ProdRecAtJobworkerId = @mProdRecAtJobworkerId)
		BEGIN

			INSERT INTO Munim003.dbo.ProdRecAtJobworkerBatchDetailsUDF (ProdRecAtJobworkerBatchDetailsId, ProdRecAtJobworkerDetailsId, ProdRecAtJobworkerId) VALUES (@mProdRecAtJobworkerBatchDetailsId, @mProdRecAtJobworkerDetailsId, @mProdRecAtJobworkerId)

		END

		--print 'successfully update'
		
	END

	--print 'add outward'
	IF (@addNewTransferOutward = 1)
	BEGIN
		
		-- set serialno
		SET @mSerialNo = ( SELECT (ISNULL(MAX(SerialNo), 0) + 1) AS SerialNo FROM Munim003.dbo.ProdRecAtJobworkerDetails WHERE ProdRecAtJobworkerId = @mProdRecAtJobworkerId)
		
		-- set conversionfactor as per itemmaster id wise
		SET @mConversionFactor = (SELECT ConversionFactor FROM Munim003.dbo.ItemMaster WHERE ItemMasterId = @itemMasterIdOutaward)
		-- Only Update availableQty for - Outward item -- No new row insert for outward
		
		---- Update Available Qty
		Set @SqlStr =
			'UPDATE Munim003.dbo.' + @referanceType + 'BatchDetailsStock
			SET AvailableQuantity = (AvailableQuantity - ' + convert(varchar(50), @quantity) + ' )
			WHERE ' + + @referanceType + 'BatchDetailsStockId = ' + Convert(varchar(50), @referanceBatchDetailsStockId )

			--Print (@SqlStr)
			Exec  (@SqlStr)
		
		--print 'successfully updated record outward in case of  add mode'
	END
	ELSE
	BEGIN

		-- UPDATE DATA	
		
		-- Update AvailableQty -- for Outward Item -- In Edit mode -- AvailableQty = AvlQty + Prev.Qty - Qty
		Set @SqlStr =
			'UPDATE Munim003.dbo.' + @referanceType + 'BatchDetailsStock
			SET AvailableQuantity = (AvailableQuantity - ' + convert(varchar(50), @quantity) + ' + ' + convert(varchar(50), @previousQuantity) + ')
			WHERE ' + @referanceType + 'BatchDetailsStockId = ' + Convert(varchar(50), @referanceBatchDetailsStockId )

			--Print (@SqlStr)
			Exec  (@SqlStr)
		/* -- Entry Not Done for Outward in prod.Rec.Jobworker table
		   -- Update only Avl.Qty
		*/
		--print 'successfully update outward in Edit mode'
	END

	
	RETURN ISNULL(@inwardStockBatchDetailsStockId,0)

	IF OBJECT_ID(N'tempdb..#WMS_CompanyWiseYearId') IS NOT NULL
	BEGIN

		DROP TABLE #WMS_CompanyWiseYearId

	END

	IF OBJECT_ID(N'tempdb..#WMS_MaxDocumentNo') IS NOT NULL
	BEGIN

		DROP TABLE #WMS_MaxDocumentNo

	END

	SET NOCOUNT OFF
    SET XACT_ABORT OFF

END
GO
