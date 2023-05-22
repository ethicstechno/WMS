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
	@itemConvertDetailsId NUMERIC(18,0),
	@itemConvertId NUMERIC(18,0),
	@itemMasterId NUMERIC(18,0),
	@quantity NUMERIC(18,3),
	@unit VARCHAR(10),
	@batchNo VARCHAR(10),	
	@remarks VARCHAR(250)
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
	DECLARE	@godownMasterId NUMERIC(18, 0) = 0 
	DECLARE	@mStockTransferId NUMERIC(18, 0) = 0
	DECLARE	@addNewTransfer BIT = 0
	DECLARE @documentNo NUMERIC(18, 0) = 0	
	DECLARE @yearId NUMERIC(18, 0) = 0 
	DECLARE @transactionCurrencySetupId NUMERIC(18, 0) = 0 	
	DECLARE @condition VARCHAR(2000) = ''
	DECLARE @mStockTransferDetailsId NUMERIC(18, 0)= 0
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
	DECLARE	@transactionType VARCHAR(1) = 'U'
	DECLARE @entryUserMasterId NUMERIC(18,0) = 0
	DECLARE @rateCalculationFormula VARCHAR(20) = '<BR>'
	DECLARE @referanceType VARCHAR(100) = ''
	DECLARE @mStockTransferBatchDetailsStockId NUMERIC(18, 0) = 0 

	-- set value for current WMS database	
	SELECT @companyMasterId = CompanyMasterId,
		@branchGodownMasterId = BranchGodownMasterId,		
		@documentDate = DocumentDate,
		@entryUserMasterId = ISNULL(EntryUserMasterId, 0)
	FROM ItemConvert
	WHERE ItemConvertId = @itemConvertId

	SET @transactionType = 'U' --(SELECT TOP 1 TransactionType FROM ItemConvertDetails WHERE ItemConvertDetailsId = @itemConvertDetailsId )
	SET @referanceType = 'StockReceipt' --(SELECT TOP 1 ReferanceType FROM ItemConvertDetails WHERE ItemConvertDetailsId = @itemConvertDetailsId )
	
	SET @manufacturingDate = @documentDate
	SET	@expiryDate = @documentDate

	-- get transaction currency setup id
	IF EXISTS ( SELECT TOP 1 1 FROM Munim002.dbo.CompanyMaster WHERE CompanyMasterId = @companyMasterId )
	BEGIN
				
		SET @transactionCurrencySetupId = (SELECT TOP 1 CurrencySetupId FROM Munim002.dbo.CompanyMaster WHERE CompanyMasterId = @companyMasterId)
			
	END			
	ELSE
	BEGIN

		SET @transactionCurrencySetupId = 1

	END
	
	-- create table for get year id
	CREATE TABLE #WMS_CompanyWiseYearId 
	(
		[Financial Period] VARCHAR(50),
		OpeningDate VARCHAR(20),
		ClosingDate VARCHAR(20),
		CompanyMasterId NUMERIC(18, 0),
		YearId NUMERIC(18, 0)
	)

	INSERT INTO #WMS_CompanyWiseYearId
	EXEC Munim002..CMSP_GetCompanyWiseYearId
	
	SET @yearId = (SELECT TOP 1 YearId FROM #WMS_CompanyWiseYearId WHERE CompanyMasterId = @companyMasterId AND YearId IS NOT NULL)
		
	-- Start check for Stock Transfer Exists or not
	IF EXISTS ( SELECT TOP 1 1 FROM Munim002.dbo.StockTransfer AS M2SR WHERE M2SR.CompanyMasterId = @companyMasterId 
				AND M2SR.BranchGodownMasterId = @branchGodownMasterId 
				AND M2SR.DocumentDate = @documentDate 
			)
	BEGIN
		
		-- set stock Transfer id
		SET @mStockTransferId = 
				(	SELECT TOP 1 M2SR.StockTransferId 
					FROM Munim002.dbo.StockTransfer AS M2SR 
					WHERE M2SR.CompanyMasterId = @companyMasterId 					
					AND M2SR.BranchGodownMasterId = @branchGodownMasterId 
					AND M2SR.DocumentDate = @documentDate 
					AND M2SR.YearId = @yearId  
					ORDER BY M2SR.StockTransferId DESC
				)
			
	END
	ELSE
	BEGIN
		
		-- set flag for add new record
		SET @addNewTransfer = 1

		-- Get maximum document no
		CREATE TABLE #WMS_MaxDocumentNo 
		(
			DocumentNo int
		)
		
		-- set condition for get maximum document number
		SET @condition = ('CompanyMasterId = ''' + CONVERT(VARCHAR(18), @companyMasterId) + ''' and BranchGodownMasterId = ''' + CONVERT(VARCHAR(18), @branchGodownMasterId) + ''' and YearId = ''' + CONVERT(VARCHAR(18), @yearId) + ''' and SourceFormId = ''274'' ')
		
		INSERT INTO #WMS_MaxDocumentNo
		EXEC Munim002..CMSP_GetMaxDocumentNo @maxNumberColumn = 'DocumentNo', @tableName = 'StockTransfer',@condition = @condition

		SET @documentNo = (SELECT DocumentNo FROM #WMS_MaxDocumentNo)
		
		SET @divisionMasterId = (SELECT TOP 1 DivisionMasterId FROM Munim002.dbo.StockTransfer ORDER BY 1 DESC)
		SET @categoryMasterId = (SELECT TOP 1 CategoryMasterId FROM Munim002.dbo.StockTransfer ORDER BY 1 DESC)

		-- Add new record in Stock Transfer
		INSERT INTO Munim002.dbo.StockTransfer 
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
	IF (@addNewTransfer = 0)	
	BEGIN
		
		IF EXISTS ( SELECT TOP 1 1 FROM Munim002.dbo.StockTransferDetails AS M2SRD 
					INNER JOIN Munim002.dbo.StockTransferBatchDetails AS M2SRBD
					ON M2SRD.StockTransferDetailsId = M2SRBD.StockTransferDetailsId
					AND M2SRD.StockTransferId = @mStockTransferId
					AND M2SRD.ItemMasterId = @itemMasterId
					AND M2SRBD.BatchNo = @batchNo
				)
		BEGIN

			SET @addNewTransfer = 0

		END
		ELSE
		BEGIN
						
			SET @addNewTransfer = 1
			
		END
				
	END
	
	IF ( @transactionType = 'I' )
	BEGIN

		SET @godownMasterId = (	SELECT TOP 1 LM.GodownMasterId FROM WMS..ItemConvert IC
								INNER JOIN WMS..LocationMaster LM ON LM.LocationMasterId = IC.ToLocationMasterId )

	END
	ELSE
	BEGIN

		SET @godownMasterId = (	SELECT TOP 1 LM.GodownMasterId FROM WMS..ItemConvert IC
								INNER JOIN WMS..LocationMaster LM ON LM.LocationMasterId = IC.FromLocationMasterId )
	END

	IF (@addNewTransfer = 1)
	BEGIN
		
		-- set serialno
		SET @mSerialNo = ( SELECT (ISNULL(MAX(SerialNo), 0) + 1) AS SerialNo FROM Munim002.dbo.StockTransferDetails WHERE StockTransferId = @mStockTransferId)
		
		-- set conversionfactor as per itemmaster id wise
		SET @mConversionFactor = (SELECT ConversionFactor FROM Munim002.dbo.ItemMaster WHERE ItemMasterId = @itemMasterId)
		
		IF (@transactionType = 'O')
		BEGIN

			SET @referanceBatchDetailsStockId =	( SELECT TOP 1 StockTransferDetailsId FROM Munim002..StockTransferDetails WHERE StockTransferId = @mStockTransferId AND TransactionType = 'I' ORDER BY 1 DESC)

		END

		-- Add new Details record
		INSERT INTO  Munim002.dbo.StockTransferDetails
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
			@itemMasterId,
			@mSerialNo,
			@quantity,
			(CASE WHEN @transactionType = 'I' THEN 'F' ELSE '' END),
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
			@transactionType,			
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
			@godownMasterId
		)

		-- set add ne Stock Transfer Details Id
		SET @mStockTransferDetailsId = @@IDENTITY

		-- Add new Batch Details record
		INSERT INTO  Munim002.dbo.StockTransferBatchDetails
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
			@godownMasterId,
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

		-- Add new Batch Details Stock record
		INSERT INTO  Munim002.dbo.StockTransferBatchDetailsStock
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
			@godownMasterId,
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
		print @mStockTransferBatchDetailsStockId
		-- Add Udf row for Transfer  if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim002.dbo.StockTransferUDF WHERE StockTransferId = @mStockTransferId)
		BEGIN

			INSERT INTO Munim002.dbo.StockTransferUDF (StockTransferId) VALUES (@mStockTransferId)

		END

		-- Add Udf row for Details Transfer  if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim002.dbo.StockTransferDetailsUDF WHERE StockTransferDetailsId = @mStockTransferDetailsId AND StockTransferId = @mStockTransferId)
		BEGIN

			INSERT INTO Munim002.dbo.StockTransferDetailsUDF (StockTransferDetailsId, StockTransferId) VALUES (@mStockTransferDetailsId, @mStockTransferId)

		END

		-- Add Udf row for batch details Stock Transfer if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim002.dbo.StockTransferBatchDetailsUDF WHERE StockTransferBatchDetailsId = @mStockTransferBatchDetailsId AND StockTransferDetailsId = @mStockTransferDetailsId AND StockTransferId = @mStockTransferId)
		BEGIN

			INSERT INTO Munim002.dbo.StockTransferBatchDetailsUDF (StockTransferBatchDetailsId, StockTransferDetailsId, StockTransferId) VALUES (@mStockTransferBatchDetailsId, @mStockTransferDetailsId, @mStockTransferId)

		END

		print 'successfully add new record'
	END
	ELSE
	BEGIN

		-- UPDATE DATA	
		
		-- set stock Transfer details id
		SET @mStockTransferDetailsId = ( SELECT TOP 1 M2SRD.StockTransferDetailsId 
									FROM Munim002.dbo.StockTransferDetails AS M2SRD 
									INNER JOIN Munim002.dbo.StockTransferBatchDetails AS M2SRBD
									ON M2SRD.StockTransferDetailsId = M2SRBD.StockTransferDetailsId
									AND M2SRD.StockTransferId = @mStockTransferId
									AND M2SRD.ItemMasterId = @itemMasterId
									AND M2SRBD.BatchNo = @batchNo )

		-- set transaction mode
		SET @transactionMode = ( SELECT TOP 1 M2SRD.TransactionMode 
									FROM Munim002.dbo.StockTransferDetails AS M2SRD
									WHERE M2SRD.StockTransferDetailsId = @mStockTransferDetailsId )
		
		-- update stock Transfer batch details record
		UPDATE Munim002.dbo.StockTransferBatchDetails 
		SET Quantity = @quantity,
			UnitQuantity = @quantity,
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * @quantity) ELSE ( @quantity / ConversionFactor) END),
			ItemAmount = (@quantity * Rate)
		WHERE StockTransferDetailsId = @mStockTransferDetailsId
		AND BatchNo = @batchNo

		-- set stock Transfer batch details id
		SET @mStockTransferBatchDetailsId = (SELECT TOP 1 StockTransferBatchDetailsId 
											FROM Munim002.dbo.StockTransferBatchDetails  
											WHERE StockTransferDetailsId = @mStockTransferDetailsId
											AND BatchNo = @batchNo )
		
		-- update stock Transfer batch details stock record
		UPDATE Munim002.dbo.StockTransferBatchDetailsStock 
		SET PassQuantity = @quantity,
			UnitQuantity = @quantity,
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * @quantity) ELSE ( @quantity / ConversionFactor) END)
		WHERE StockTransferBatchDetailsId = @mStockTransferBatchDetailsId
			
		-- set total batch quantity to Transfer details
		SET @mTotalDetailsQuantity =  (SELECT SUM(Quantity) 
											FROM Munim002.dbo.StockTransferBatchDetails  
											WHERE StockTransferDetailsId = @mStockTransferDetailsId
											AND BatchNo = @batchNo)

		-- update Stock Transfer Details
		UPDATE Munim002.dbo.StockTransferDetails 
		SET Quantity = @mTotalDetailsQuantity,
			UnitQuantity = @mTotalDetailsQuantity,
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * @mTotalDetailsQuantity) ELSE ( @mTotalDetailsQuantity / ConversionFactor) END),
			ItemAmount = (@mTotalDetailsQuantity * Rate)
		WHERE StockTransferDetailsId = @mStockTransferDetailsId

		SET @mTotalItemAmount =  (SELECT SUM(ItemAmount) 
											FROM Munim002.dbo.StockTransferDetails  
											WHERE StockTransferDetailsId = @mStockTransferDetailsId)
	
		-- update Stock Transfer data
		UPDATE Munim002.dbo.StockTransfer 
		SET GrossAmount = @mTotalItemAmount
		WHERE StockTransferId = @mStockTransferId

		-- Add Udf row for Transfer  if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim002.dbo.StockTransferUDF WHERE StockTransferId = @mStockTransferId)
		BEGIN

			INSERT INTO Munim002.dbo.StockTransferUDF (StockTransferId) VALUES (@mStockTransferId)

		END

		-- Add Udf row for Details Transfer  if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim002.dbo.StockTransferDetailsUDF WHERE StockTransferDetailsId = @mStockTransferDetailsId AND StockTransferId = @mStockTransferId)
		BEGIN

			INSERT INTO Munim002.dbo.StockTransferDetailsUDF (StockTransferDetailsId, StockTransferId) VALUES (@mStockTransferDetailsId, @mStockTransferId)

		END

		-- Add Udf row for batch details Stock Transfer if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim002.dbo.StockTransferBatchDetailsUDF WHERE StockTransferBatchDetailsId = @mStockTransferBatchDetailsId AND StockTransferDetailsId = @mStockTransferDetailsId AND StockTransferId = @mStockTransferId)
		BEGIN

			INSERT INTO Munim002.dbo.StockTransferBatchDetailsUDF (StockTransferBatchDetailsId, StockTransferDetailsId, StockTransferId) VALUES (@mStockTransferBatchDetailsId, @mStockTransferDetailsId, @mStockTransferId)

		END

		print 'successfully update'
	END
	
	RETURN ISNULL(@mStockTransferBatchDetailsStockId,0)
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
