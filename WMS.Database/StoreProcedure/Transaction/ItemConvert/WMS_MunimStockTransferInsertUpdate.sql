SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MunimStockTransferInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_MunimStockTransferInsertUpdate

END
GO

CREATE PROCEDURE WMS_MunimStockTransferInsertUpdate
(	
	@referanceType varchar(100),
	@referanceBatchDetailsStockId NUMERIC(18,0),
	@itemConvertId NUMERIC(18,0),
	@itemConvertDetailsId NUMERIC(18,0),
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
	)
	
	Declare @SQLQuery varchar (max)
	Set @SQLQuery=(
					'
					Insert Into #TempMunimIWRef
					Select 
						 H.DivisionMasterId
						,BDS.GodownMasterId 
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
	DECLARE	@mStockTransferId NUMERIC(18, 0) = 0
	DECLARE	@addNewTransferInward BIT = 0
	DECLARE	@addNewTransferOutward BIT = 0
	DECLARE	@addNewTransferHeader BIT = 0			-- HV/26.08.2023
	DECLARE @documentNo NUMERIC(18, 0) = 0	
	DECLARE @yearId NUMERIC(18, 0) = 0 
	DECLARE @transactionCurrencySetupId NUMERIC(18, 0) = 0 	
	DECLARE @condition VARCHAR(2000) = ''
	DECLARE @mStockTransferDetailsId NUMERIC(18, 0)= 0
	DECLARE	@mOutwardStockTransferDetailsId NUMERIC(18, 0) = 0
	DECLARE @transactionMode VARCHAR(2) = ''
	DECLARE @mStockTransferBatchDetailsId NUMERIC(18, 0)= 0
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
	DECLARE @mStockTransferBatchDetailsStockId NUMERIC(18, 0) = 0 

	DECLARE @inwardStockTransferBatchDetailsStockId NUMERIC(18, 0) = 0 
	DECLARE @inwardAvailableQty Decimal(18, 3) = 0 
--	DECLARE @inwardPreviousQty Decimal(18, 3) = 0		-- For Edit Mode (Already Saved Qty for Inward )
	-- DECLARE @outwardStockTransferBatchDetailsStockId NUMERIC(18, 0) = 0 

	Declare @SqlStr As nvarchar(max) = ''
		
	Declare @referanceStockTransferDetailsId decimal(18,2)		-- HV/26.08.2023
	Declare @mOutwardStockTransferBatchDetailsId decimal(18,2)		-- HV/26.08.2023
	-- set value for current WMS database	
	SELECT @companyMasterId = CompanyMasterId,
		@branchGodownMasterId = BranchGodownMasterId,		
		@documentDate = DocumentDate,
		@entryUserMasterId = ISNULL(EntryUserMasterId, 0)
	FROM ItemConvert
	WHERE ItemConvertId = @itemConvertId

	SET @manufacturingDate = null
	SET	@expiryDate = null
	
	-- set value for @inwardStockTransferBatchDetailsStockId from WMS database	in edit mode
	If @itemConvertDetailsId = 0  -- Add mode for multiple items
		Begin
			SELECT @inwardStockTransferBatchDetailsStockId = Isnull(Max(ReferanceBatchDetailsStockId),0)
			FROM ItemConvertDetails
			WHERE 
			ItemConvertId = @itemConvertId
			AND TransactionType = 'I'
			AND DivisionMasterId = @DivisionMasterId	----Nitin 18/12/2023
			and ReferanceBatchDetailsStockId>0			----Nitin 18/12/2023

		End
	Else		-- For Edit Mode -- get from WMS DetailsID
		Begin
			SELECT @inwardStockTransferBatchDetailsStockId = ReferanceBatchDetailsStockId
			--,@inwardPreviousQty = Quantity
			FROM ItemConvertDetails
			WHERE ItemConvertId = @itemConvertId
			AND ParentItemConvertDetailsId = @itemConvertDetailsId
			AND TransactionType = 'I'
		End
	
	--Print 'InwardStockTransferBatchDetailsStockId : ' + convert(varchar(50), @inwardStockTransferBatchDetailsStockId ) + 'Inward WMS Qty : ' + convert(varchar(50), @inwardPreviousQty ) 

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
	
	-- Start check for Stock Transfer Exists or not (Edit mode & Add mode for Multiple ITems)
	IF EXISTS ( SELECT TOP 1 1 
				FROM Munim003.dbo.StockTransfer AS M2SR 
				INNER JOIN Munim003.dbo.StockTransferBatchDetailsStock AS M2SRBDS 
				ON  M2SR.StockTransferId = M2SRBDS.StockTransferId
				WHERE M2SRBDS.StockTransferBatchDetailsStockId = @inwardStockTransferBatchDetailsStockId
				AND M2SR.DivisionMasterId=@divisionMasterId
			  )
	BEGIN
		
		-- set stockTransfer id & stockTransferDetails id (Inward)  from WMS - ReferenceBatchDetailsStockId
		SELECT 
			@mStockTransferBatchDetailsId = M2SRBDS.StockTransferBatchDetailsId
			FROM Munim003.dbo.StockTransferBatchDetailsStock AS M2SRBDS 
			WHERE M2SRBDS.StockTransferBatchDetailsStockId = @inwardStockTransferBatchDetailsStockId
			
			SELECT 
			@mStockTransferDetailsId = M2SRBD.StockTransferDetailsId
			FROM Munim003.dbo.StockTransferBatchDetails AS M2SRBD				
			WHERE M2SRBD.StockTransferBatchDetailsID = @mStockTransferBatchDetailsId

			SELECT 
			@mStockTransferId = M2SRD.StockTransferId
			FROM Munim003.dbo.StockTransferDetails AS M2SRD 
			WHERE M2SRD.StockTransferDetailsId = @mStockTransferDetailsId
		
			If @itemConvertDetailsId = 0		-- In Case Of Multiple Items -- Header only One But In Details add new row every time
				Begin		
					SET @addNewTransferHeader = 0	
					SET @addNewTransferInward = 1
					SET @addNewTransferOutward = 1
					-- For add new Entry In Details Set DetailsID = 0 (In case of Multiple Items )
					Set @mStockTransferDetailsId = 0
					Set @mStockTransferBatchDetailsId = 0
					Set @mStockTransferBatchDetailsStockId = 0	
					Set @inwardStockTransferBatchDetailsStockId = 0
				End
			Else
				Begin	-- set stockTransferDetails id & stockTransferBatchDetails id (Outward) -- for Edit 				
					SELECT 
					@mOutwardStockTransferDetailsId = M2SRD.StockTransferDetailsId
					FROM Munim003.dbo.StockTransferDetails AS M2SRD				
					WHERE M2SRD.ReferenceStockTransferDetailsId = @mStockTransferDetailsId	

					SELECT 
					@mOutwardStockTransferBatchDetailsId = M2SRBD.StockTransferBatchDetailsId
					FROM Munim003.dbo.StockTransferBatchDetails AS M2SRBD
					WHERE M2SRBD.StockTransferDetailsId = @mOutwardStockTransferDetailsId	

					SET @addNewTransferHeader = 0	
					SET @addNewTransferInward = 0
					SET @addNewTransferOutward = 0
					Set @mStockTransferBatchDetailsStockId = @inwardStockTransferBatchDetailsStockId
				END
			
	END
	ELSE
	BEGIN
		
		-- set flag for add new record
		SET @addNewTransferHeader = 1
		SET @addNewTransferOutward = 1
		SET @addNewTransferInward = 1
		-- Get maximum document no
		CREATE TABLE #WMS_MaxDocumentNo 
		(
			DocumentNo int
		)
		
		-- set condition for get maximum document number
		--SET @condition = ('CompanyMasterId = ''' + CONVERT(VARCHAR(18), @companyMasterId) + ''' and BranchGodownMasterId = ''' + CONVERT(VARCHAR(18), @branchGodownMasterId) + ''' and YearId = ''' + CONVERT(VARCHAR(18), @yearId) + ''' and SourceFormId = ''274'' ')
		
		SET @categoryMasterId = (SELECT TOP 1 CategoryMasterId FROM Munim003.dbo.StockTransfer ORDER BY 1 DESC)
				-- set condition for get maximum document number
		SET @condition = ('CompanyMasterId = ''' + CONVERT(VARCHAR(18), @companyMasterId) + ''' and BranchGodownMasterId = ''' + CONVERT(VARCHAR(18), @branchGodownMasterId) + ''' and CategoryMasterId = ''' + CONVERT(VARCHAR(18), @categoryMasterId) + ''' and YearId = ''' + CONVERT(VARCHAR(18), @yearId) + ''' and SourceFormId = ''274'' ')

		INSERT INTO #WMS_MaxDocumentNo
		EXEC Munim003..CMSP_GetMaxDocumentNo @maxNumberColumn = 'DocumentNo', @tableName = 'StockTransfer',@condition = @condition

		SET @documentNo = (SELECT DocumentNo FROM #WMS_MaxDocumentNo)
		
		--SET @divisionMasterId = (SELECT TOP 1 DivisionMasterId FROM Munim003.dbo.StockTransfer ORDER BY 1 DESC)

		-- Add new record in Stock Transfer - Header
		INSERT INTO Munim003.dbo.StockTransfer 
		(			
			CompanyMasterId,
			DivisionMasterId,
			BranchGodownMasterId,
			CategoryMasterId,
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
			FinancialPostingOption,
			AuditLevel1Status,
			AuditLevel2Status,
			AllowCarryForwardWeight

		)
		VALUES 
		(
			@companyMasterId,
			@divisionMasterId,
			@branchGodownMasterId,
			@categoryMasterId,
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
			274,
			0,
			0,
			1,
			0,
			0
		)

		-- set new id
		SET @mStockTransferId = @@IDENTITY
		
	END
	
	SET @godownMasterIdInward = (	SELECT TOP 1 LM.GodownMasterId FROM WMS..ItemConvertDetails IC
									INNER JOIN WMS..LocationMaster LM ON LM.LocationMasterId = IC.ToLocationMasterId 
									AND IC.ItemConvertDetailsId = @inwardId )

	SET @godownMasterIdOutward = (Select Top 1 GodownMasterId From #TempMunimIWRef)
	
	--print 'add inward'
	--print 'addNewTransferInward: ' + convert(varchar(15), @addNewTransferInward)	
	--print @m
	
	IF (@addNewTransferInward = 1)
	BEGIN
		
		-- set serialno
		SET @mSerialNo = ( SELECT (ISNULL(MAX(SerialNo), 0) + 1) AS SerialNo FROM Munim003.dbo.StockTransferDetails WHERE StockTransferId = @mStockTransferId)
		
		-- set conversionfactor as per itemmaster id wise
		SET @mConversionFactor = (SELECT ConversionFactor FROM Munim003.dbo.ItemMaster WHERE ItemMasterId = @itemMasterIdInward)
		
		-- Add new Details record
		INSERT INTO  Munim003.dbo.StockTransferDetails
		(			
			StockTransferId,
			CostGroupMasterId,
			ItemMasterId,
			SerialNo,
			Quantity,
			ProductType,
			Unit,
			ConversionFactor,
			UnitQuantity,
			AlternateUnitQuantity,
			Rate,
			ItemAmount,
			Remarks,
			DetailDescription,
			TransactionMode,
			StockOption,
			LandedAmount,
			AdditionalAdjustedAmount,
			AccountMasterId,
			TransactionType,
			ReferenceStockTransferDetailsId,
			ConsumptionMasterId,
			ConsumptionMasterAmendNo,
			MRP,
			LoginDetailsTransactionId,
			EquipmentMasterId,
			WorkOrderId,
			WorkOrderDetailsId,
			WorkOrderRaisedDetailsId,
			ExcessQuantity,
			FileName,
			SupervisorAccountMasterId,
			OperatorAccountMasterId,
			Identification,
			WeightBridgeSetupId,
			GodownMasterId

		)
		VALUES
		(			
			@mStockTransferId,
			0,
			@itemMasterIdInward,
			@mSerialNo,
			@inwardQuantity,
			(CASE WHEN 'I' = 'I' THEN 'F' ELSE '' END),
			@inwardUnit,
			@mConversionFactor,
			@inwardQuantity,
			(@mConversionFactor * @inwardQuantity),
			0,
			0,
			@remarks,
			'',
			'U',
			0,
			0,
			0,
			0,
			'I',			
			0,--@referanceBatchDetailsStockId,
			0,
			0,
			0,
			0,
			0,
			0,
			0,
			0,
			0,
			'',
			0,
			0,
			'',
			0,
			@godownMasterIdInward
		)

		-- set add new Stock Transfer Details Id - Inward
		SET @mStockTransferDetailsId = @@IDENTITY
		-- HV/26.08.2023 set ReferenceID for outward  Ref.ID Outward = Inward Details Id
		Set @referanceStockTransferDetailsId = @mStockTransferDetailsId
		-- Add new Batch Details record
		INSERT INTO  Munim003.dbo.StockTransferBatchDetails
		(			
			StockTransferDetailsId,
			StockTransferId,
			GodownMasterId,
			ReferenceId,
			SerialNo,
			Quantity,
			ConversionFactor,
			UnitQuantity,
			AlternateUnitQuantity,
			Rate,
			MRP,
			ReferenceRate,
			DiscountRate,
			DiscountAmount,
			ItemAmount,
			BatchNo,
			PackingNo,
			ManufacturingDate,
			ExpiryDate,
			ATRNo,
			PackingDetails,
			FromCase,
			ToCase,
			NetWeight,
			GrossWeight,
			QCRequired,
			PassQuantity,
			ExamineQuantity,
			NumberofRetestDone,
			LastQcResult,
			TableName,
			TransactionMode,
			Unit,
			QualifiedOption,
			Remarks,
			LoginDetailsTransactionId,
			LandedRate,
			DesignNo,
			Purity,
			RateperQuantity,			
			TareWeight
		)
		VALUES
		(			
			@mStockTransferDetailsId,
			@mStockTransferId,
			@godownMasterIdInward,
			0,  -- @referenceId, pass RefId = 0 for Inward
			@serialNo,
			@inwardQuantity,
			@mConversionFactor,
			@inwardQuantity,
			(@mConversionFactor * @inwardQuantity),
			0,
			0,
			0,
			0,
			0,
			0,
			@inwardBatchNo,
			'',
			@manufacturingDate,
			@expiryDate,
			'',
			'',
			@fromCase,
			@toCase,
			0,
			0,
			'N',
			@inwardQuantity,
			@inwardQuantity,
			0,
			0,
			'',--@referanceType,
			'U',
			@inwardUnit,
			0,
			@remarks,
			0,
			0,
			'',
			100,
			1,			
			0			
		)

		-- set add ne Stock Transfer Details Id
		SET @mStockTransferBatchDetailsId = @@IDENTITY

		-- Add new Batch Details Stock record
		INSERT INTO  Munim003.dbo.StockTransferBatchDetailsStock
		(
			StockTransferBatchDetailsId,
			StockTransferDetailsId,
			StockTransferId,
			GodownMasterId,
			SalvageGodownMasterId,
			RejectedGodownMasterId,
			LoginDetailsTransactionId,
			StockAffectedDate,
			ConversionFactor,
			UnitQuantity,
			AlternateUnitQuantity,
			TransactionMode,
			ExamineQuantity,
			PassQuantity,
			AvailableQuantity,
			AllotedAvailableQuantity,
			AllotedSalvageQuantity,
			AllotedRejectedQuantity,
			RejectedQuantity,
			AvailableRejectedQuantity,
			SalvageQuantity,
			UsableSalvageQuantity,
			ATRNo,			
			NetWeight,
			GrossWeight,
			DesignNo,
			Purity,
			QCProductionId,
			QCReTestId

		)
		VALUES
		(			
			@mStockTransferBatchDetailsId,
			@mStockTransferDetailsId,
			@mStockTransferId,
			@godownMasterIdInward,
			0,
			0,
			0,
			@documentDate,
			@mConversionFactor,
			@inwardQuantity,
			(@mConversionFactor * @inwardQuantity),
			'U',
			@inwardQuantity,
			@inwardQuantity,
			@inwardQuantity,				
			0,
			0,
			0,
			0,
			0,
			0,
			0,
			'',
			0,
			0,
			'',
			100,
			0,
			0
		)
		SET @mStockTransferBatchDetailsStockId = @@IDENTITY
		SET @inwardStockTransferBatchDetailsStockId = @mStockTransferBatchDetailsStockId

		-- Add Udf row for Transfer  if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.StockTransferUDF WHERE StockTransferId = @mStockTransferId)
		BEGIN

			INSERT INTO Munim003.dbo.StockTransferUDF (StockTransferId) VALUES (@mStockTransferId)

		END

		-- Add Udf row for Details Transfer  if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.StockTransferDetailsUDF WHERE StockTransferDetailsId = @mStockTransferDetailsId AND StockTransferId = @mStockTransferId)
		BEGIN

			INSERT INTO Munim003.dbo.StockTransferDetailsUDF (StockTransferDetailsId, StockTransferId) VALUES (@mStockTransferDetailsId, @mStockTransferId)

		END

		-- Add Udf row for batch details Stock Transfer if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.StockTransferBatchDetailsUDF WHERE StockTransferBatchDetailsId = @mStockTransferBatchDetailsId AND StockTransferDetailsId = @mStockTransferDetailsId AND StockTransferId = @mStockTransferId)
		BEGIN

			INSERT INTO Munim003.dbo.StockTransferBatchDetailsUDF (StockTransferBatchDetailsId, StockTransferDetailsId, StockTransferId) VALUES (@mStockTransferBatchDetailsId, @mStockTransferDetailsId, @mStockTransferId)

		END

		--print 'successfully add new record'
	END
	ELSE
	BEGIN
		-- UPDATE DATA	
		--print convert(varchar(50), @mStockTransferBatchDetailsId) + ' : StockTransferBatchDetailsId ' +
		--			convert(varchar(50),@mStockTransferDetailsId) + ' : StockTransferDetailsId ' +
		--			convert(varchar(50),@mStockTransferId) + ' : StockTransferId '
					
		-- set transaction mode
		SET @transactionMode = ( SELECT TOP 1 M2SRD.TransactionMode 
									FROM Munim003.dbo.StockTransferDetails AS M2SRD
									WHERE M2SRD.StockTransferDetailsId = @mStockTransferDetailsId )
		
		-- update stock Transfer batch details stock record -- Inward
		UPDATE Munim003.dbo.StockTransferBatchDetailsStock 
		SET PassQuantity = PassQuantity - @inwardPreviousQty + @inwardQuantity,
			UnitQuantity = UnitQuantity - @inwardPreviousQty + @inwardQuantity,
			AlternateUnitQuantity = AlternateUnitQuantity + (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * ( @inwardQuantity - @inwardPreviousQty) ) ELSE ( (@inwardQuantity - @inwardPreviousQty) / ConversionFactor) END),
			ExamineQuantity = ExamineQuantity - @inwardPreviousQty + @inwardQuantity, 
			AvailableQuantity = AvailableQuantity - @inwardPreviousQty + @inwardQuantity  
			,GodownMasterId = @godownMasterIdInward
		WHERE StockTransferBatchDetailsStockId = @mStockTransferBatchDetailsStockId  
		
		-- update stock Transfer batch details record
		UPDATE Munim003.dbo.StockTransferBatchDetails 
		SET Quantity = Quantity - @inwardPreviousQty + @inwardQuantity, 
			UnitQuantity = UnitQuantity - @inwardPreviousQty + @inwardQuantity, 
			AlternateUnitQuantity = AlternateUnitQuantity + (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor *  (@inwardQuantity - @inwardPreviousQty) ) ELSE ( ( @inwardQuantity - @inwardPreviousQty ) / ConversionFactor) END),
			ItemAmount = ItemAmount - ( @inwardPreviousQty * Rate ) + (@inwardQuantity * Rate), 
			PassQuantity = PassQuantity - @inwardPreviousQty + @inwardQuantity, 
			ExamineQuantity = ExamineQuantity - @inwardPreviousQty + @inwardQuantity, 
			Remarks = @remarks,
			BatchNo = @inwardBatchNo
			,GodownMasterId = @godownMasterIdInward
		WHERE StockTransferBatchDetailsId = @mStockTransferBatchDetailsId
		
		-- set total batch quantity to Transfer details
		SET @mTotalDetailsQuantity =  (SELECT ISNull(SUM(Quantity) ,0) As Quantity
										FROM Munim003.dbo.StockTransferBatchDetails  
										WHERE StockTransferDetailsId = @mStockTransferDetailsId
										)
		--print 'TotalDetailsQuantity : ' + convert(varchar(50), @mTotalDetailsQuantity)
		-- update Stock Transfer Details
		UPDATE Munim003.dbo.StockTransferDetails 
		SET Quantity = @mTotalDetailsQuantity,
			UnitQuantity = @mTotalDetailsQuantity,
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * @mTotalDetailsQuantity) ELSE ( @mTotalDetailsQuantity / ConversionFactor) END),
			ItemAmount = (@mTotalDetailsQuantity * Rate),
			Remarks = @remarks,
			-- ItemMasterId = @itemMasterIdInward,				-- Update ItemmasterID in case of Edit - if Change Item in edit mode
			Unit = @inwardUnit
			,GodownMasterId  = @godownMasterIdInward
		WHERE StockTransferDetailsId = @mStockTransferDetailsId

		SET @mTotalItemAmount =  (SELECT IsNull(SUM(ItemAmount) ,0) As ItemAmount
											FROM Munim003.dbo.StockTransferDetails  
											WHERE StockTransferId = @mStockTransferId)
	
		-- update Stock Transfer data
		UPDATE Munim003.dbo.StockTransfer 
		SET GrossAmount = @mTotalItemAmount
		WHERE StockTransferId = @mStockTransferId

		-- Add Udf row for Transfer  if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.StockTransferUDF WHERE StockTransferId = @mStockTransferId)
		BEGIN

			INSERT INTO Munim003.dbo.StockTransferUDF (StockTransferId) VALUES (@mStockTransferId)

		END

		-- Add Udf row for Details Transfer  if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.StockTransferDetailsUDF WHERE StockTransferDetailsId = @mStockTransferDetailsId AND StockTransferId = @mStockTransferId)
		BEGIN

			INSERT INTO Munim003.dbo.StockTransferDetailsUDF (StockTransferDetailsId, StockTransferId) VALUES (@mStockTransferDetailsId, @mStockTransferId)

		END

		-- Add Udf row for batch details Stock Transfer if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.StockTransferBatchDetailsUDF WHERE StockTransferBatchDetailsId = @mStockTransferBatchDetailsId AND StockTransferDetailsId = @mStockTransferDetailsId AND StockTransferId = @mStockTransferId)
		BEGIN

			INSERT INTO Munim003.dbo.StockTransferBatchDetailsUDF (StockTransferBatchDetailsId, StockTransferDetailsId, StockTransferId) VALUES (@mStockTransferBatchDetailsId, @mStockTransferDetailsId, @mStockTransferId)

		END

		--print 'successfully update'
	END

	--print 'add outward'
	IF (@addNewTransferOutward = 1)
	BEGIN
		
		-- set serialno
		SET @mSerialNo = ( SELECT (ISNULL(MAX(SerialNo), 0) + 1) AS SerialNo FROM Munim003.dbo.StockTransferDetails WHERE StockTransferId = @mStockTransferId)
		
		-- set conversionfactor as per itemmaster id wise
		SET @mConversionFactor = (SELECT ConversionFactor FROM Munim003.dbo.ItemMaster WHERE ItemMasterId = @itemMasterIdOutaward)
		-- Add new Details record - Outward
		INSERT INTO  Munim003.dbo.StockTransferDetails
		(			
			StockTransferId,
			CostGroupMasterId,
			ItemMasterId,
			SerialNo,
			Quantity,
			ProductType,
			Unit,
			ConversionFactor,
			UnitQuantity,
			AlternateUnitQuantity,
			Rate,
			ItemAmount,
			Remarks,
			DetailDescription,
			TransactionMode,
			StockOption,
			LandedAmount,
			AdditionalAdjustedAmount,
			AccountMasterId,
			TransactionType,
			ReferenceStockTransferDetailsId,
			ConsumptionMasterId,
			ConsumptionMasterAmendNo,
			MRP,
			LoginDetailsTransactionId,
			EquipmentMasterId,
			WorkOrderId,
			WorkOrderDetailsId,
			WorkOrderRaisedDetailsId,
			ExcessQuantity,
			FileName,
			SupervisorAccountMasterId,
			OperatorAccountMasterId,
			Identification,
			WeightBridgeSetupId,
			GodownMasterId

		)
		VALUES
		(			
			@mStockTransferId,
			0,
			@itemMasterIdOutaward,
			@mSerialNo,
			@quantity,
			(CASE WHEN 'O' = 'I' THEN 'F' ELSE '' END),
			@unit,
			@mConversionFactor,
			@quantity,
			(@mConversionFactor * @quantity),
			0,
			0,
			@remarks,
			'',
			'U',
			0,
			0,
			0,
			0,
			'O',			
			@referanceStockTransferDetailsId, --- StockTransferDetailsID of Inward --@referanceBatchDetailsStockId,
			0,
			0,
			0,
			0,
			0,
			0,
			0,
			0,
			0,
			'',
			0,
			0,
			'',
			0,
			@godownMasterIdOutward
		)

		-- set add new Stock Transfer Details Id - Outward
		SET @mStockTransferDetailsId = @@IDENTITY

		-- Add new Batch Details record - Outward
		INSERT INTO  Munim003.dbo.StockTransferBatchDetails
		(			
			StockTransferDetailsId,
			StockTransferId,
			GodownMasterId,
			ReferenceId,
			SerialNo,
			Quantity,
			ConversionFactor,
			UnitQuantity,
			AlternateUnitQuantity,
			Rate,
			MRP,
			ReferenceRate,
			DiscountRate,
			DiscountAmount,
			ItemAmount,
			BatchNo,
			PackingNo,
			ManufacturingDate,
			ExpiryDate,
			ATRNo,
			PackingDetails,
			FromCase,
			ToCase,
			NetWeight,
			GrossWeight,
			QCRequired,
			PassQuantity,
			ExamineQuantity,
			NumberofRetestDone,
			LastQcResult,
			TableName,
			TransactionMode,
			Unit,
			QualifiedOption,
			Remarks,
			LoginDetailsTransactionId,
			LandedRate,
			DesignNo,
			Purity,
			RateperQuantity,			
			TareWeight
		)
		VALUES
		(			
			@mStockTransferDetailsId,
			@mStockTransferId,
			@godownMasterIdOutward,
			@referanceBatchDetailsStockId,				-- coming from WMS - ReferenceBatchDetailsStockId field for Stock updation after outward
			@serialNo,
			@quantity,
			@mConversionFactor,
			@quantity,
			(@mConversionFactor * @quantity),
			0,
			0,
			0,
			0,
			0,
			0,
			@batchNo,
			'',
			@manufacturingDate,
			@expiryDate,
			'',
			'',
			@fromCase,
			@toCase,
			0,
			0,
			'N',
			@quantity,
			@quantity,
			0,
			0,
			@referanceType + 'BatchDetails',			-- coming from WMS - ReferenceBatchDetailsStockId field for Stock updation after outward
			'U',
			@unit,
			0,
			@remarks,
			0,
			0,
			'',
			100,
			1,			
			0			
		)

		-- set add new Stock Transfer Batch Details Id - Outward
		SET @mStockTransferBatchDetailsId = @@IDENTITY

		---- Update Available Qty
		Set @SqlStr =
			'UPDATE Munim003.dbo.' + @referanceType + 'BatchDetailsStock
			SET AvailableQuantity = (AvailableQuantity - ' + convert(varchar(50), @quantity) + ' )
			WHERE ' + + @referanceType + 'BatchDetailsStockId = ' + Convert(varchar(50), @referanceBatchDetailsStockId )

			--Print (@SqlStr)
			Exec  (@SqlStr)
		
		-- Do not Entry for Outward In Batch Details Stock record - Outward
		/*
		INSERT INTO  Munim003.dbo.StockTransferBatchDetailsStock
		(
			StockTransferBatchDetailsId,
			StockTransferDetailsId,
			StockTransferId,
			GodownMasterId,
			SalvageGodownMasterId,
			RejectedGodownMasterId,
			LoginDetailsTransactionId,
			StockAffectedDate,
			ConversionFactor,
			UnitQuantity,
			AlternateUnitQuantity,
			TransactionMode,
			ExamineQuantity,
			PassQuantity,
			AvailableQuantity,
			AllotedAvailableQuantity,
			AllotedSalvageQuantity,
			AllotedRejectedQuantity,
			RejectedQuantity,
			AvailableRejectedQuantity,
			SalvageQuantity,
			UsableSalvageQuantity,
			ATRNo,			
			NetWeight,
			GrossWeight,
			DesignNo,
			Purity,
			QCProductionId,
			QCReTestId

		)
		VALUES
		(			
			@mStockTransferBatchDetailsId,
			@mStockTransferDetailsId,
			@mStockTransferId,
			@godownMasterIdOutward,
			0,
			0,
			0,
			@documentDate,
			@mConversionFactor,
			@quantity,
			(@mConversionFactor * @quantity),
			'U',
			@quantity,
			@quantity,
			@quantity,				
			0,
			0,
			0,
			0,
			0,
			0,
			0,
			'',
			0,
			0,
			'',
			100,
			0,
			0
		)
		SET @mStockTransferBatchDetailsStockId = @@IDENTITY
		*/
		-- SET @outwardStockTransferBatchDetailsStockId = @mStockTransferBatchDetailsStockId

		-- Add Udf row for Transfer  if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.StockTransferUDF WHERE StockTransferId = @mStockTransferId)
		BEGIN

			INSERT INTO Munim003.dbo.StockTransferUDF (StockTransferId) VALUES (@mStockTransferId)

		END

		-- Add Udf row for Details Transfer  if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.StockTransferDetailsUDF WHERE StockTransferDetailsId = @mStockTransferDetailsId AND StockTransferId = @mStockTransferId)
		BEGIN

			INSERT INTO Munim003.dbo.StockTransferDetailsUDF (StockTransferDetailsId, StockTransferId) VALUES (@mStockTransferDetailsId, @mStockTransferId)

		END

		-- Add Udf row for batch details Stock Transfer if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.StockTransferBatchDetailsUDF WHERE StockTransferBatchDetailsId = @mStockTransferBatchDetailsId AND StockTransferDetailsId = @mStockTransferDetailsId AND StockTransferId = @mStockTransferId)
		BEGIN

			INSERT INTO Munim003.dbo.StockTransferBatchDetailsUDF (StockTransferBatchDetailsId, StockTransferDetailsId, StockTransferId) VALUES (@mStockTransferBatchDetailsId, @mStockTransferDetailsId, @mStockTransferId)

		END

		--print 'successfully add new record outward'
	END
	ELSE
	BEGIN

		-- UPDATE DATA	
		
		-- set stockTransfer details id (Outward)
		

		-- set transaction mode
		SET @transactionMode = ( SELECT TOP 1 M2SRD.TransactionMode 
									FROM Munim003.dbo.StockTransferDetails AS M2SRD
									WHERE M2SRD.StockTransferDetailsId = @mOutwardStockTransferDetailsId )
		
		-- update stock Transfer batch details record
		UPDATE Munim003.dbo.StockTransferBatchDetails 
		SET Quantity = Quantity - @previousQuantity +  @quantity,
			UnitQuantity = UnitQuantity - @previousQuantity + @quantity,
			AlternateUnitQuantity = AlternateUnitQuantity + (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * ( @quantity - @previousQuantity )) ELSE (( @quantity - @previousQuantity )/ ConversionFactor) END),
			ItemAmount = ItemAmount - (@previousQuantity * Rate) + (@quantity * Rate),
			PassQuantity = PassQuantity - @previousQuantity + @quantity,
			ExamineQuantity = ExamineQuantity - @previousQuantity + @quantity,
			Remarks = @remarks
			,GodownMasterId = @godownMasterIdOutward
		WHERE StockTransferBatchDetailsId = @mOutwardStockTransferBatchDetailsId
		/*
		-- set stock Transfer batch details id
		SET @mStockTransferBatchDetailsId = (SELECT TOP 1 StockTransferBatchDetailsId 
											FROM Munim003.dbo.StockTransferBatchDetails  
											WHERE StockTransferDetailsId = @mStockTransferDetailsId
											AND BatchNo = @batchNo )
		*/
		-- Update AvailableQty -- for Outward Item -- In Edit mode -- AvailableQty = AvlQty + Prev.Qty - Qty
		Set @SqlStr =
			'UPDATE Munim003.dbo.' + @referanceType + 'BatchDetailsStock
			SET AvailableQuantity = (AvailableQuantity - ' + convert(varchar(50), @quantity) + ' + ' + convert(varchar(50), @previousQuantity) + ')
			WHERE ' + @referanceType + 'BatchDetailsStockId = ' + Convert(varchar(50), @referanceBatchDetailsStockId )

			--Print (@SqlStr)
			Exec  (@SqlStr)
		/* -- Entry Not Done for Outward in stock Transfer batch details stock 
		   So Update not Required For Outward in StockTransferBatchDetailsStock   Table
		*/
		-- set total batch quantity to Transfer details
		SET @mTotalDetailsQuantity =  (SELECT IsNull(SUM(Quantity) ,0) As Quantity
										FROM Munim003.dbo.StockTransferBatchDetails  
										WHERE StockTransferDetailsId = @mOutwardStockTransferDetailsId
										)
	    --print 'munim OutwardStockTransferDetailsId : ' + convert(varchar(50), @mOutwardStockTransferDetailsId)

		-- update Stock Transfer Details
		UPDATE Munim003.dbo.StockTransferDetails 
		SET Quantity = @mTotalDetailsQuantity,
			UnitQuantity = @mTotalDetailsQuantity,
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * @mTotalDetailsQuantity) ELSE ( @mTotalDetailsQuantity / ConversionFactor) END),
			ItemAmount = (@mTotalDetailsQuantity * Rate),
			Remarks = @remarks
			,GodownMasterId = @godownMasterIdOutward
		WHERE StockTransferDetailsId = @mOutwardStockTransferDetailsId

		SET @mTotalItemAmount =  (SELECT IsNull(SUM(ItemAmount) ,0) As ItemAmount
											FROM Munim003.dbo.StockTransferDetails  
											WHERE StockTransferId = @mStockTransferId)
	
		-- update Stock Transfer data
		UPDATE Munim003.dbo.StockTransfer 
		SET GrossAmount = @mTotalItemAmount
		WHERE StockTransferId = @mStockTransferId

		-- Add Udf row for Transfer  if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.StockTransferUDF WHERE StockTransferId = @mStockTransferId)
		BEGIN

			INSERT INTO Munim003.dbo.StockTransferUDF (StockTransferId) VALUES (@mStockTransferId)

		END

		-- Add Udf row for Details Transfer  if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.StockTransferDetailsUDF WHERE StockTransferDetailsId = @mStockTransferDetailsId AND StockTransferId = @mStockTransferId)
		BEGIN

			INSERT INTO Munim003.dbo.StockTransferDetailsUDF (StockTransferDetailsId, StockTransferId) VALUES (@mStockTransferDetailsId, @mStockTransferId)

		END

		-- Add Udf row for batch details Stock Transfer if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.StockTransferBatchDetailsUDF WHERE StockTransferBatchDetailsId = @mOutwardStockTransferBatchDetailsId AND StockTransferDetailsId = @mOutwardStockTransferDetailsId AND StockTransferId = @mStockTransferId)
		BEGIN

			INSERT INTO Munim003.dbo.StockTransferBatchDetailsUDF (StockTransferBatchDetailsId, StockTransferDetailsId, StockTransferId) VALUES (@mOutwardStockTransferBatchDetailsId, @mOutwardStockTransferDetailsId, @mStockTransferId)

		END

		--print 'successfully update outward'
	END
	
	RETURN ISNULL(@inwardStockTransferBatchDetailsStockId,0)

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
