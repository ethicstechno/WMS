use wms
go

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
	@itemConvertId NUMERIC(18,0),
	@itemMasterIdInward NUMERIC(18,0),
	@itemMasterIdOutaward NUMERIC(18,0),
	@quantity NUMERIC(18,3),
	@inwardQuantity NUMERIC(18,3),
	@previousQuantity NUMERIC(18,3),
	@unit VARCHAR(10),
	@inwardUnit VARCHAR(10),
	@batchNo VARCHAR(10),
	@inwardBatchNo VARCHAR(10),
	@remarks VARCHAR(250),
	@returnValue NUMERIC(18,0) OUT
)

WITH ENCRYPTION
AS
BEGIN
		
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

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
	DECLARE @documentNo NUMERIC(18, 0) = 0	
	DECLARE @yearId NUMERIC(18, 0) = 0 
	DECLARE @transactionCurrencySetupId NUMERIC(18, 0) = 0 	
	DECLARE @condition VARCHAR(2000) = ''
	DECLARE @mStockTransferDetailsId NUMERIC(18, 0)= 0
	DECLARE	@mStockTransferDetailsIdOutward NUMERIC(18, 0) = 0
	DECLARE @transactionMode VARCHAR(2) = ''
	DECLARE @mStockTransferBatchDetailsId NUMERIC(18, 0)= 0
	DECLARE @mTotalDetailsQuantity NUMERIC(18, 3)= 0
	DECLARE @mTotalItemAmount NUMERIC(18, 2) = 0
	DECLARE @mSerialNo NUMERIC(18, 0) = 0
	DECLARE @mConversionFactor NUMERIC(28, 15) = 0
	DECLARE @currentDate datetime = GETDATE()
	DECLARE @referanceBatchDetailsStockId NUMERIC(18, 0) = 0
	DECLARE @referenceId NUMERIC(18,0) = 0 
	DECLARE	@serialNo NUMERIC(18,0) = 0
	DECLARE	@fromCase NUMERIC(18,0) = 1 
	DECLARE	@toCase NUMERIC(18,0) = 1 
	DECLARE	@manufacturingDate date = @documentDate 
	DECLARE	@expiryDate date = @documentDate  
	DECLARE @divisionMasterId NUMERIC(18, 0) = 0  -- Set default at found last entry
	DECLARE	@companyCurrencyRate NUMERIC(18, 4) = 1
	DECLARE	@branchCurrencyRate NUMERIC(18, 4) = 1	
	DECLARE @entryUserMasterId NUMERIC(18,0) = 0
	DECLARE @rateCalculationFormula VARCHAR(20) = '<BR>'	
	DECLARE @mStockTransferBatchDetailsStockId NUMERIC(18, 0) = 0 

	DECLARE @inwardStockTransferBatchDetailsStockId NUMERIC(18, 0) = 0 
	DECLARE @outwardStockTransferBatchDetailsStockId NUMERIC(18, 0) = 0 

	-- set value for current WMS database	
	SELECT @companyMasterId = CompanyMasterId,
		@branchGodownMasterId = BranchGodownMasterId,		
		@documentDate = DocumentDate,
		@entryUserMasterId = ISNULL(EntryUserMasterId, 0)
	FROM ItemConvert
	WHERE ItemConvertId = @itemConvertId

	SET @manufacturingDate = @documentDate
	SET	@expiryDate = @documentDate

	-- set value for @inwardStockTransferBatchDetailsStockId from WMS database	in edit mode
	SELECT @inwardStockTransferBatchDetailsStockId = ReferanceBatchDetailsStockId
	FROM ItemConvertDetails
	WHERE ItemConvertId = @itemConvertId
	AND TransactionType = 'I'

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
		
	-- Start check for Stock Transfer Exists or not (Edit mode)
	IF EXISTS ( SELECT TOP 1 1 
				FROM Munim003.dbo.StockTransfer AS M2SR 
				INNER JOIN Munim003.dbo.StockTransferBatchDetailsStock AS M2SRBDS 
					ON  M2SR.StockTransferId = M2SRBDS.StockTransferId
				WHERE M2SRBDS.StockTransferBatchDetailsStockId = @inwardStockTransferBatchDetailsStockId
			)
	BEGIN
		
		-- set stockTransfer id & stockTransferDetails id (Inward)  from WMS - ReferenceBatchDetailsStockId
			SELECT TOP 1 @mStockTransferId = M2SR.StockTransferId,
			@mStockTransferDetailsId = M2SRD.StockTransferDetailsId
			FROM Munim003.dbo.StockTransfer AS M2SR 
			INNER JOIN Munim003.dbo.StockTransferDetails AS M2SRD
				ON  M2SR.StockTransferId = M2SRD.StockTransferId
			INNER JOIN Munim003.dbo.StockTransferBatchDetailsStock AS M2SRBDS 
				ON  M2SR.StockTransferId = M2SRBDS.StockTransferId
			WHERE M2SRBDS.StockTransferBatchDetailsStockId = @inwardStockTransferBatchDetailsStockId
			ORDER BY M2SR.StockTransferId DESC				
		
		-- set stockTransferDetails id (Outward)  
			SELECT TOP 1 
			@mStockTransferDetailsIdOutward = M2SRD.StockTransferDetailsId
			FROM Munim003.dbo.StockTransferDetails AS M2SRD				
			WHERE M2SRD.ReferenceStockTransferDetailsId = @mStockTransferDetailsId	
			
	END
	ELSE
	BEGIN
		
		-- set flag for add new record
		SET @addNewTransferOutward = 1
		SET @addNewTransferInward = 1
		-- Get maximum document no
		CREATE TABLE #WMS_MaxDocumentNo 
		(
			DocumentNo int
		)
		
		-- set condition for get maximum document number
		SET @condition = ('CompanyMasterId = ''' + CONVERT(VARCHAR(18), @companyMasterId) + ''' and BranchGodownMasterId = ''' + CONVERT(VARCHAR(18), @branchGodownMasterId) + ''' and YearId = ''' + CONVERT(VARCHAR(18), @yearId) + ''' and SourceFormId = ''274'' ')
		
		INSERT INTO #WMS_MaxDocumentNo
		EXEC Munim003..CMSP_GetMaxDocumentNo @maxNumberColumn = 'DocumentNo', @tableName = 'StockTransfer',@condition = @condition

		SET @documentNo = (SELECT DocumentNo FROM #WMS_MaxDocumentNo)
		
		SET @divisionMasterId = (SELECT TOP 1 DivisionMasterId FROM Munim003.dbo.StockTransfer ORDER BY 1 DESC)
		SET @categoryMasterId = (SELECT TOP 1 CategoryMasterId FROM Munim003.dbo.StockTransfer ORDER BY 1 DESC)

		-- Add new record in Stock Transfer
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
	
	-- Start check for Stock Transfer Details Exists or not
	IF (@addNewTransferInward = 0)	
	BEGIN
		
		IF EXISTS ( SELECT TOP 1 1 FROM Munim003.dbo.StockTransferDetails AS M2SRD 
					INNER JOIN Munim003.dbo.StockTransferBatchDetails AS M2SRBD
					ON M2SRD.StockTransferDetailsId = M2SRBD.StockTransferDetailsId
					AND M2SRD.StockTransferId = @mStockTransferId
					--AND M2SRD.ItemMasterId = @itemMasterIdInward
					--AND M2SRBD.BatchNo = @inwardBatchNo
				)
		BEGIN

			SET @addNewTransferInward = 0

		END
		ELSE
		BEGIN
						
			SET @addNewTransferInward = 1
			
		END
				
	END

	IF (@addNewTransferOutward = 0)	
	BEGIN
		
		IF EXISTS ( SELECT TOP 1 1 FROM Munim003.dbo.StockTransferDetails AS M2SRD 
					INNER JOIN Munim003.dbo.StockTransferBatchDetails AS M2SRBD
					ON M2SRD.StockTransferDetailsId = M2SRBD.StockTransferDetailsId
					AND M2SRD.StockTransferId = @mStockTransferId
					AND M2SRD.ItemMasterId = @itemMasterIdOutaward
					--AND M2SRBD.BatchNo = @batchNo
				)
		BEGIN

			SET @addNewTransferOutward = 0

		END
		ELSE
		BEGIN
						
			SET @addNewTransferOutward = 1
			
		END
	
	END
	
	SET @godownMasterIdInward = (	SELECT TOP 1 LM.GodownMasterId FROM WMS..ItemConvert IC
							INNER JOIN WMS..LocationMaster LM ON LM.LocationMasterId = IC.ToLocationMasterId )

	SET @godownMasterIdOutward = (	SELECT TOP 1 LM.GodownMasterId FROM WMS..ItemConvert IC
							INNER JOIN WMS..LocationMaster LM ON LM.LocationMasterId = IC.FromLocationMasterId )
	print 'add inward'
	print 'addNewTransferInward: ' + convert(varchar(15), @addNewTransferInward)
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

		-- set add ne Stock Transfer Details Id
		SET @mStockTransferDetailsId = @@IDENTITY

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
			@referenceId,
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

		print 'successfully add new record'
	END
	ELSE
	BEGIN

		-- UPDATE DATA	
		/*
		-- set stock Transfer details id
		SET @mStockTransferDetailsId = ( SELECT TOP 1 M2SRD.StockTransferDetailsId 
									FROM Munim003.dbo.StockTransferDetails AS M2SRD 
									INNER JOIN Munim003.dbo.StockTransferBatchDetails AS M2SRBD
									ON M2SRD.StockTransferDetailsId = M2SRBD.StockTransferDetailsId
									AND M2SRD.StockTransferId = @mStockTransferId
									AND M2SRD.ItemMasterId = @itemMasterIdInward
									AND M2SRBD.BatchNo = @inwardBatchNo )
		*/
		SET @mStockTransferBatchDetailsStockId = @inwardStockTransferBatchDetailsStockId
		SELECT TOP 1 @mStockTransferBatchDetailsId = StockTransferBatchDetailsId
					,@mStockTransferDetailsId = StockTransferDetailsId
					,@mStockTransferId = StockTransferId
					FROM Munim003.dbo.StockTransferBatchDetailsStock
					Where StockTransferBatchDetailsStockId = @mStockTransferBatchDetailsStockId
		
		print convert(varchar(50), @mStockTransferBatchDetailsId) + ' : StockTransferBatchDetailsId ' +
					convert(varchar(50),@mStockTransferDetailsId) + ' : StockTransferDetailsId ' +
					convert(varchar(50),@mStockTransferId) + ' : StockTransferId '
					
		-- set transaction mode
		SET @transactionMode = ( SELECT TOP 1 M2SRD.TransactionMode 
									FROM Munim003.dbo.StockTransferDetails AS M2SRD
									WHERE M2SRD.StockTransferDetailsId = @mStockTransferDetailsId )
		
		-- update stock Transfer batch details record
		UPDATE Munim003.dbo.StockTransferBatchDetails 
		SET Quantity = @inwardQuantity, -- ( Quantity + ( @inwardQuantity - @previousQuantity )),
			UnitQuantity = @inwardQuantity, -- ( Quantity + ( @inwardQuantity - @previousQuantity)),
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * ( Quantity + ( @inwardQuantity - @previousQuantity))) ELSE ( ( Quantity + ( @inwardQuantity - @previousQuantity)) / ConversionFactor) END),
			ItemAmount = (@inwardQuantity * Rate), -- (( Quantity + ( @inwardQuantity - @previousQuantity)) * Rate),
			PassQuantity = @inwardQuantity, --( PassQuantity + ( @inwardQuantity - @previousQuantity)),
			ExamineQuantity = @inwardQuantity, -- ( ExamineQuantity + ( @inwardQuantity - @previousQuantity)),
			Remarks = @remarks,
			BatchNo = @inwardBatchNo
		WHERE StockTransferBatchDetailsId = @mStockTransferBatchDetailsId
		
		-- update stock Transfer batch details stock record
		UPDATE Munim003.dbo.StockTransferBatchDetailsStock 
		SET PassQuantity = @inwardQuantity, --( PassQuantity + ( @inwardQuantity - @previousQuantity)),
			UnitQuantity = @inwardQuantity, --( PassQuantity + ( @inwardQuantity - @previousQuantity)),
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * ( PassQuantity + ( @inwardQuantity - @previousQuantity))) ELSE ( ( PassQuantity + ( @inwardQuantity - @previousQuantity)) / ConversionFactor) END),
			ExamineQuantity = @inwardQuantity, -- ( ExamineQuantity + ( @inwardQuantity - @previousQuantity)),
			AvailableQuantity = @inwardQuantity  -- ( AvailableQuantity + ( @inwardQuantity - @previousQuantity))
		WHERE StockTransferBatchDetailsStockId = @mStockTransferBatchDetailsStockId  --@mStockTransferBatchDetailsId
		
		--SET @mStockTransferBatchDetailsStockId = (SELECT TOP 1 StockTransferBatchDetailsStockId FROM Munim003.dbo.StockTransferBatchDetailsStock WHERE StockTransferBatchDetailsId = @mStockTransferBatchDetailsId)
		--SET @inwardStockTransferBatchDetailsStockId = @mStockTransferBatchDetailsStockId

		-- set total batch quantity to Transfer details
		SET @mTotalDetailsQuantity =  (SELECT ISNull(SUM(Quantity) ,0) As Quantity
											FROM Munim003.dbo.StockTransferBatchDetails  
											WHERE StockTransferDetailsId = @mStockTransferDetailsId
											)

		-- update Stock Transfer Details
		UPDATE Munim003.dbo.StockTransferDetails 
		SET Quantity = @mTotalDetailsQuantity,
			UnitQuantity = @mTotalDetailsQuantity,
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * @mTotalDetailsQuantity) ELSE ( @mTotalDetailsQuantity / ConversionFactor) END),
			ItemAmount = (@mTotalDetailsQuantity * Rate),
			Remarks = @remarks,
			ItemMasterId = @itemMasterIdInward,
			Unit = @inwardUnit
		WHERE StockTransferDetailsId = @mStockTransferDetailsId

		SET @mTotalItemAmount =  (SELECT SUM(ItemAmount) 
											FROM Munim003.dbo.StockTransferDetails  
											WHERE StockTransferDetailsId = @mStockTransferDetailsId)
	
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

		print 'successfully update'
	END

	print 'add outward'
	IF (@addNewTransferOutward = 1)
	BEGIN
		
		-- set serialno
		SET @mSerialNo = ( SELECT (ISNULL(MAX(SerialNo), 0) + 1) AS SerialNo FROM Munim003.dbo.StockTransferDetails WHERE StockTransferId = @mStockTransferId)
		
		-- set conversionfactor as per itemmaster id wise
		SET @mConversionFactor = (SELECT ConversionFactor FROM Munim003.dbo.ItemMaster WHERE ItemMasterId = @itemMasterIdOutaward)
		
		
		SET @referanceBatchDetailsStockId =	( SELECT TOP 1 StockTransferDetailsId FROM Munim003..StockTransferDetails WHERE StockTransferId = @mStockTransferId AND TransactionType = 'I' ORDER BY 1 DESC)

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
			@referanceBatchDetailsStockId,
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

		-- set add ne Stock Transfer Details Id
		SET @mStockTransferDetailsId = @@IDENTITY

		SET @referanceType = @referanceType + 'BatchDetails'
		SET @referenceId = 0

		IF EXISTS ( SELECT TOP 1 1 FROM Munim003.dbo.StockReceiptBatchDetails SRBD
					INNER JOIN Munim003.dbo.StockReceiptDetails SRD
					ON SRD.StockReceiptDetailsId = SRBD.StockReceiptDetailsId
					AND SRD.ItemMasterId = @itemMasterIdOutaward
					AND SRBD.BatchNo = @batchNo
					INNER JOIN Munim003.dbo.StockReceipt SR
					ON SRD.StockReceiptId = SR.StockReceiptId
					AND SR.CompanyMasterId	= @companyMasterId 					
					AND SR.BranchGodownMasterId = @branchGodownMasterId
					INNER JOIN Munim003.dbo.StockReceiptBatchDetailsStock SRBDS
					ON SRBDS.StockReceiptBatchDetailsId = SRBD.StockReceiptBatchDetailsId)
		BEGIN

			SET @referenceId = ( SELECT TOP 1 SRBDS.StockReceiptBatchDetailsStockId 
								FROM Munim003.dbo.StockReceiptBatchDetails SRBD
								INNER JOIN Munim003.dbo.StockReceiptDetails SRD
								ON SRD.StockReceiptDetailsId = SRBD.StockReceiptDetailsId
								AND SRD.ItemMasterId = @itemMasterIdOutaward
								AND SRBD.BatchNo = @batchNo
								INNER JOIN Munim003.dbo.StockReceipt SR
								ON SRD.StockReceiptId = SR.StockReceiptId
								AND SR.CompanyMasterId	= @companyMasterId 
								AND SR.BranchGodownMasterId = @branchGodownMasterId
								INNER JOIN Munim003.dbo.StockReceiptBatchDetailsStock SRBDS
								ON SRBDS.StockReceiptBatchDetailsId = SRBD.StockReceiptBatchDetailsId )

		END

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
			@godownMasterIdOutward,
			@referenceId,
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
			@referanceType,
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

		-- set add ne Stock Transfer Details Id
		SET @mStockTransferBatchDetailsId = @@IDENTITY

		IF (@mStockTransferBatchDetailsId > 0 AND @referenceId > 0)
		BEGIN

			UPDATE Munim003.dbo.StockReceiptBatchDetailsStock
			SET AvailableQuantity = (AvailableQuantity - @quantity)
			WHERE StockReceiptBatchDetailsStockId = @referenceId

		END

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
		SET @outwardStockTransferBatchDetailsStockId = @mStockTransferBatchDetailsStockId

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

		print 'successfully add new record'
	END
	ELSE
	BEGIN

		-- UPDATE DATA	
		
		-- set stock Transfer details id
		SET @mStockTransferDetailsId = ( SELECT TOP 1 M2SRD.StockTransferDetailsId 
									FROM Munim003.dbo.StockTransferDetails AS M2SRD 
									INNER JOIN Munim003.dbo.StockTransferBatchDetails AS M2SRBD
									ON M2SRD.StockTransferDetailsId = M2SRBD.StockTransferDetailsId
									AND M2SRD.StockTransferId = @mStockTransferId
									AND M2SRD.ItemMasterId = @itemMasterIdOutaward
									AND M2SRBD.BatchNo = @batchNo )

		-- set transaction mode
		SET @transactionMode = ( SELECT TOP 1 M2SRD.TransactionMode 
									FROM Munim003.dbo.StockTransferDetails AS M2SRD
									WHERE M2SRD.StockTransferDetailsId = @mStockTransferDetailsId )
		
		-- update stock Transfer batch details record
		UPDATE Munim003.dbo.StockTransferBatchDetails 
		SET Quantity = ( Quantity + ( @quantity - @previousQuantity)),
			UnitQuantity = ( Quantity + ( @quantity - @previousQuantity)),
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * ( Quantity + ( @quantity - @previousQuantity))) ELSE ( ( Quantity + ( @quantity - @previousQuantity)) / ConversionFactor) END),
			ItemAmount = (( Quantity + ( @quantity - @previousQuantity)) * Rate),
			PassQuantity = ( PassQuantity + ( @quantity - @previousQuantity)),
			ExamineQuantity = ( ExamineQuantity + ( @quantity - @previousQuantity)),
			Remarks = @remarks
		WHERE StockTransferDetailsId = @mStockTransferDetailsId
		AND BatchNo = @batchNo

		-- set stock Transfer batch details id
		SET @mStockTransferBatchDetailsId = (SELECT TOP 1 StockTransferBatchDetailsId 
											FROM Munim003.dbo.StockTransferBatchDetails  
											WHERE StockTransferDetailsId = @mStockTransferDetailsId
											AND BatchNo = @batchNo )
		
		SET @referanceType = @referanceType + 'BatchDetails'
		SET @referenceId = 0

		
		IF EXISTS ( SELECT TOP 1 1 FROM Munim003.dbo.StockReceiptBatchDetails SRBD
					INNER JOIN Munim003.dbo.StockReceiptDetails SRD
					ON SRD.StockReceiptDetailsId = SRBD.StockReceiptDetailsId
					AND SRD.ItemMasterId = @itemMasterIdOutaward
					AND SRBD.BatchNo = @batchNo
					INNER JOIN Munim003.dbo.StockReceipt SR
					ON SRD.StockReceiptId = SR.StockReceiptId
					AND SR.CompanyMasterId	= @companyMasterId 					
					AND SR.BranchGodownMasterId = @branchGodownMasterId
					INNER JOIN Munim003.dbo.StockReceiptBatchDetailsStock SRBDS
					ON SRBDS.StockReceiptBatchDetailsId = SRBD.StockReceiptBatchDetailsId)
		BEGIN

			SET @referenceId = ( SELECT TOP 1 SRBDS.StockReceiptBatchDetailsStockId 
								FROM Munim003.dbo.StockReceiptBatchDetails SRBD
								INNER JOIN Munim003.dbo.StockReceiptDetails SRD
								ON SRD.StockReceiptDetailsId = SRBD.StockReceiptDetailsId
								AND SRD.ItemMasterId = @itemMasterIdOutaward
								AND SRBD.BatchNo = @batchNo
								INNER JOIN Munim003.dbo.StockReceipt SR
								ON SRD.StockReceiptId = SR.StockReceiptId
								AND SR.CompanyMasterId	= @companyMasterId 								
								AND SR.BranchGodownMasterId = @branchGodownMasterId
								INNER JOIN Munim003.dbo.StockReceiptBatchDetailsStock SRBDS
								ON SRBDS.StockReceiptBatchDetailsId = SRBD.StockReceiptBatchDetailsId )

		END

		IF (@mStockTransferBatchDetailsId > 0 AND @referenceId > 0)
		BEGIN

			UPDATE Munim003.dbo.StockReceiptBatchDetailsStock
			SET AvailableQuantity = (AvailableQuantity - ( @quantity - @previousQuantity))
			WHERE StockReceiptBatchDetailsStockId = @referenceId

		END

		-- update stock Transfer batch details stock record
		UPDATE Munim003.dbo.StockTransferBatchDetailsStock 
		SET PassQuantity = ( PassQuantity + ( @quantity - @previousQuantity)),
			UnitQuantity = ( PassQuantity + ( @quantity - @previousQuantity)),
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * ( PassQuantity + ( @quantity - @previousQuantity))) ELSE ( ( PassQuantity + ( @quantity - @previousQuantity)) / ConversionFactor) END),
			ExamineQuantity = ( ExamineQuantity + ( @quantity - @previousQuantity)),
			AvailableQuantity = ( AvailableQuantity + ( @quantity - @previousQuantity))
		WHERE StockTransferBatchDetailsId = @mStockTransferBatchDetailsId
		
		SET @mStockTransferBatchDetailsStockId = (SELECT TOP 1 StockTransferBatchDetailsStockId FROM Munim003.dbo.StockTransferBatchDetailsStock WHERE StockTransferBatchDetailsId = @mStockTransferBatchDetailsId)
		SET @outwardStockTransferBatchDetailsStockId = @mStockTransferBatchDetailsStockId

		-- set total batch quantity to Transfer details
		SET @mTotalDetailsQuantity =  (SELECT SUM(Quantity) 
											FROM Munim003.dbo.StockTransferBatchDetails  
											WHERE StockTransferDetailsId = @mStockTransferDetailsId
											AND BatchNo = @batchNo)

		-- update Stock Transfer Details
		UPDATE Munim003.dbo.StockTransferDetails 
		SET Quantity = @mTotalDetailsQuantity,
			UnitQuantity = @mTotalDetailsQuantity,
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * @mTotalDetailsQuantity) ELSE ( @mTotalDetailsQuantity / ConversionFactor) END),
			ItemAmount = (@mTotalDetailsQuantity * Rate),
			Remarks = @remarks
		WHERE StockTransferDetailsId = @mStockTransferDetailsId

		SET @mTotalItemAmount =  (SELECT SUM(ItemAmount) 
											FROM Munim003.dbo.StockTransferDetails  
											WHERE StockTransferDetailsId = @mStockTransferDetailsId)
	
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

		print 'successfully update'
	END
	
	SET @returnValue =  ISNULL(@inwardStockTransferBatchDetailsStockId,0)

	IF OBJECT_ID(N'tempdb..#WMS_CompanyWiseYearId') IS NOT NULL
	BEGIN

		DROP TABLE #WMS_CompanyWiseYearId

	END

	IF OBJECT_ID(N'tempdb..#WMS_MaxDocumentNo') IS NOT NULL
	BEGIN

		DROP TABLE #WMS_MaxDocumentNo

	END

END
GO
