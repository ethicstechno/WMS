USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MunimProdRecAtJobWorkerInsertUpdate')
BEGIN
	DROP PROCEDURE WMS_MunimProdRecAtJobWorkerInsertUpdate
END
GO
/*******************************************************************
* PROCEDURE	: WMS_MunimProdRecAtJobWorkerInsertUpdate 
* PURPOSE	: For InsertUpdate the ProdRecAtJobWorker recordsin Munim003 database
* REMARKS	: 
* CREATED ON: 13.09.2023
* AUTHOR	: NISARGI PATEL
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_MunimProdRecAtJobWorkerInsertUpdate
(
	@prodRecAtJobWorkerDetailsId NUMERIC(18,0),
	@prodRecAtJobWorkerId NUMERIC(18,0),
	@itemMasterId NUMERIC(18,0),
	@quantity NUMERIC(18,3),
	@unit VARCHAR(10),
	@batchNo VARCHAR(10),	
	@remarks VARCHAR(250),
	@godownMasterId NUMERIC(18,0),
	@partyAccountMasterId NUMERIC(18,0)
)

WITH ENCRYPTION
AS
BEGIN
		
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	-- declare local variable
	DECLARE @companyMasterId NUMERIC(18, 0) = 0
	DECLARE	@divisionMasterId NUMERIC(18, 0) = 0
	DECLARE	@branchGodownMasterId NUMERIC(18, 0) = 0
	DECLARE	@categoryMasterId NUMERIC(18, 0) = 0
	DECLARE	@documentDate date = GETDATE()
	DECLARE	@entryComputer VARCHAR(50) = ''
	--DECLARE	@godownMasterId NUMERIC(18, 0) = 0
	DECLARE	@mProdRecAtJobWorkerId NUMERIC(18, 0) = 0
	DECLARE	@addNewReceipt BIT = 0
	DECLARE @documentNo NUMERIC(18, 0) = 0 
	--DECLARE @partyAccountMasterId NUMERIC(18, 0) = 4411 
	DECLARE @yearId NUMERIC(18, 0) = 0 
	DECLARE @transactionCurrencySetupId NUMERIC(18, 0) = 0 
	DECLARE @rateCalculationFormula VARCHAR(500) = ''
	DECLARE @condition VARCHAR(2000) = ''
	DECLARE @mProdRecAtJobWorkerDetailsId NUMERIC(18, 0)= 0
	DECLARE @transactionMode VARCHAR(2) = ''
	DECLARE @mProdRecAtJobWorkerBatchDetailsId NUMERIC(18, 0)= 0
	DECLARE @mTotalDetailsQuantity NUMERIC(18, 3)= 0
	DECLARE @mTotalItemAmount NUMERIC(18, 2) = 0
	DECLARE @mSerialNo NUMERIC(18, 0) = 0
	DECLARE @mConversionFactor NUMERIC(28, 15) = 0
	DECLARE @mProdRecAtJobWorkerBatchDetailsStockId NUMERIC(18, 0) = 0

	-- set value for current WMS database
	SELECT @companyMasterId = CompanyMasterId,
		@divisionMasterId =DivisionMasterId,
		@branchGodownMasterId = BranchGodownMasterId,
		@categoryMasterId = CategoryMasterId,
		@documentDate = DocumentDate,		
		@entryComputer = 'WMS'
	FROM ProdRecAtJobWorker
	WHERE ProdRecAtJobWorkerId = @prodRecAtJobWorkerId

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
	--EXEC Munim003..CMSP_GetCompanyWiseYearId
	
	SET @yearId = (SELECT TOP 1 YearId FROM #WMS_CompanyWiseYearId WHERE CompanyMasterId = @companyMasterId AND YearId IS NOT NULL)
		
	-- Start check for Stock Receipt Exists or not
	IF EXISTS ( SELECT TOP 1 1 FROM Munim003.dbo.ProdRecAtJobWorker AS M2SR WHERE M2SR.CompanyMasterId = @companyMasterId 
				AND M2SR.DivisionMasterId = @divisionMasterId AND M2SR.BranchGodownMasterId = @branchGodownMasterId 
				AND M2SR.CategoryMasterId = @categoryMasterId AND M2SR.DocumentDate = @documentDate 
			)
	BEGIN
		
		-- set stock receipt id
		SET @mProdRecAtJobWorkerId = 
				(	SELECT 
					TOP 1 M2SR.ProdRecAtJobWorkerId 
					FROM 
					Munim003.dbo.ProdRecAtJobWorker AS M2SR 
					WHERE 
						M2SR.CompanyMasterId = @companyMasterId 
					AND M2SR.DivisionMasterId = @divisionMasterId 
					AND M2SR.BranchGodownMasterId = @branchGodownMasterId 
					AND M2SR.CategoryMasterId = @categoryMasterId 
					AND M2SR.DocumentDate = @documentDate 
					AND M2SR.YearId = @yearId  
					ORDER BY M2SR.ProdRecAtJobWorkerId DESC
				)
			
	END
	ELSE
	BEGIN
		
		-- set flag for add new record
		SET @addNewReceipt = 1

		-- Get maximum document no
		CREATE TABLE #WMS_MaxDocumentNo 
		(
			DocumentNo int
		)
		
		-- set condition for get maximum document number
		SET @condition = ('CompanyMasterId = ''' + CONVERT(VARCHAR(18), @companyMasterId) + ''' and BranchGodownMasterId = ''' + CONVERT(VARCHAR(18), @branchGodownMasterId) + ''' and CategoryMasterId = ''' + CONVERT(VARCHAR(18), @categoryMasterId) + ''' and YearId = ''' + CONVERT(VARCHAR(18), @yearId) + ''' and SourceFormId = ''213'' ')
		
		INSERT INTO #WMS_MaxDocumentNo
		EXEC Munim003..CMSP_GetMaxDocumentNo @maxNumberColumn = 'DocumentNo', @tableName = 'ProdRecAtJobWorker',@condition = @condition

		SET @documentNo = (SELECT DocumentNo FROM #WMS_MaxDocumentNo)
		
		-- Add new record in Stock Receipt
		INSERT INTO Munim003.dbo.ProdRecAtJobWorker 
		(
			CompanyMasterId,
			DivisionMasterId,
			BranchGodownMasterId,
			CategoryMasterId,
			PartyAccountMasterId,
			DocumentDate, 
			DocumentNo, 
			ReferenceDate, 
			ReferenceNo, 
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
			TransactionCurrencySetupId, 
			RateCalculationFormula,  
			SourceFormId--, AuditLevel1Status -- column not in this table tem commet
		)
		VALUES 
		(
			@companyMasterId,
			@divisionMasterId,
			@branchGodownMasterId,
			@categoryMasterId,
			@partyAccountMasterId, 
			@documentDate,
			@documentNo,
			@documentDate,
			'',
			0,
			1,
			1,
			@yearId, 
			0,
			GETDATE(),				
			@entryComputer,
			0,
			0,
			'1.0.0',
			@transactionCurrencySetupId,
			@rateCalculationFormula,
			213--,1
		)

		-- set new id
		SET @mProdRecAtJobWorkerId = @@IDENTITY
		
	END
	
	-- Start check for Stock Receipt Details Exists or not
	IF (@addNewReceipt = 0)	
	BEGIN
		
		IF EXISTS ( SELECT TOP 1 1 FROM Munim003.dbo.ProdRecAtJobWorkerDetails AS M2SRD 
					INNER JOIN Munim003.dbo.ProdRecAtJobWorkerBatchDetails AS M2SRBD
					ON M2SRD.ProdRecAtJobWorkerDetailsId = M2SRBD.ProdRecAtJobWorkerDetailsId
					AND M2SRD.ProdRecAtJobWorkerId = @mProdRecAtJobWorkerId
					AND M2SRD.ItemMasterId = @itemMasterId
					AND M2SRBD.BatchNo = @batchNo
				)
		BEGIN

			SET @addNewReceipt = 0
			-- set munim ProdRecAtJobWorkerbatchdetailsStock id -- If Same ITEM & Batchno exist for same date entry
			If @prodRecAtJobWorkerDetailsId = 0
				Begin
					Select TOP 1 @mprodRecAtJobWorkerBatchDetailsStockId = prodRecAtJobWorkerBatchDetailsStockId 
					FROM Munim003.dbo.ProdRecAtJobWorkerDetails SRD 
					Inner Join Munim003.dbo.ProdRecAtJobWorkerBatchDetails SRBD 
						ON SRD.ProdRecAtJobWorkerDetailsId = SRBD.ProdRecAtJobWorkerDetailsId
					Inner Join Munim003.dbo.ProdRecAtJobWorkerBatchDetailsStock SRBDS 
						ON SRBD.ProdRecAtJobWorkerBatchDetailsId = SRBDS.ProdRecAtJobWorkerBatchDetailsId
						AND SRBDS.ProdRecAtJobWorkerId = @mProdRecAtJobWorkerId
						AND SRD.ItemMasterId = @itemMasterId
						AND SRBD.BatchNo = @batchNo
				END

		END
		ELSE
		BEGIN
						
			SET @addNewReceipt = 1
			
		END
				
	END

	IF (@addNewReceipt = 1)
	BEGIN
		
		-- set serialno
		SET @mSerialNo = ( SELECT (ISNULL(MAX(SerialNo), 0) + 1) AS SerialNo FROM Munim003.dbo.ProdRecAtJobWorkerDetails WHERE ProdRecAtJobWorkerId = @mProdRecAtJobWorkerId)
		
		-- set conversionfactor as per itemmaster id wise
		SET @mConversionFactor = (SELECT ConversionFactor FROM Munim003.dbo.ItemMaster WHERE ItemMasterId = @itemMasterId)
		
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
			@itemMasterId,
			@mSerialNo,
			@quantity,
			@unit,
			@mConversionFactor,
			@quantity,
			(@mConversionFactor * @quantity),
			0,
			0,
			@remarks,
			'U'
		)

		-- set add ne Stock Receipt Details Id
		SET @mProdRecAtJobWorkerDetailsId = @@IDENTITY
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
			Purity

		)
		VALUES
		(			
			@mProdRecAtJobWorkerDetailsId,
			@mProdRecAtJobWorkerId,
			@godownMasterId,
			1,
			@quantity,
			@mConversionFactor,
			@quantity,
			(@mConversionFactor * @quantity),
			0,
			0,
			@batchNo,
			@unit,
			'N',
			@quantity,
			@remarks,
			100
		)

		-- set add ne Stock Receipt Details Id
		SET @mProdRecAtJobWorkerBatchDetailsId = @@IDENTITY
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
			@godownMasterId,
			@documentDate,
			@mConversionFactor,
			@quantity,
			(@mConversionFactor * @quantity),
			'U',
			@quantity,
			@quantity,
			100
		)
		SET @mProdRecAtJobWorkerBatchDetailsStockId = @@IDENTITY
		-- Add Udf row for Receipt  if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.ProdRecAtJobWorkerUDF WHERE ProdRecAtJobWorkerId = @mProdRecAtJobWorkerId)
		BEGIN

			INSERT INTO Munim003.dbo.ProdRecAtJobWorkerUDF (ProdRecAtJobWorkerId) VALUES (@mProdRecAtJobWorkerId)

		END

		-- Add Udf row for Details Receipt  if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.ProdRecAtJobWorkerDetailsUDF WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId AND ProdRecAtJobWorkerId = @mProdRecAtJobWorkerId)
		BEGIN

			INSERT INTO Munim003.dbo.ProdRecAtJobWorkerDetailsUDF (ProdRecAtJobWorkerDetailsId, ProdRecAtJobWorkerId) VALUES (@mProdRecAtJobWorkerDetailsId, @mProdRecAtJobWorkerId)

		END

		-- Add Udf row for batch details Stock Receipt if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.ProdRecAtJobWorkerBatchDetailsUDF WHERE ProdRecAtJobWorkerBatchDetailsId = @mProdRecAtJobWorkerBatchDetailsId AND ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId AND ProdRecAtJobWorkerId = @mProdRecAtJobWorkerId)
		BEGIN

			INSERT INTO Munim003.dbo.ProdRecAtJobWorkerBatchDetailsUDF (ProdRecAtJobWorkerBatchDetailsId, ProdRecAtJobWorkerDetailsId, ProdRecAtJobWorkerId) VALUES (@mProdRecAtJobWorkerBatchDetailsId, @mProdRecAtJobWorkerDetailsId, @mProdRecAtJobWorkerId)

		END

		print 'successfully add new record'
	END
	ELSE
	BEGIN

		-- UPDATE DATA	
		-- set munim ProdRecAtJobWorkerbatchdetailsStock id from WMS
			If @prodRecAtJobWorkerDetailsId > 0
				Begin
					SELECT @mprodRecAtJobWorkerBatchDetailsStockId = ReferanceBatchDetailsStockId 
					FROM WMS..ProdRecAtJobWorkerDetails
					WHERE ProdRecAtJobWorkerDetailsId = @prodRecAtJobWorkerDetailsId
				END
		-- set ProdRecAtJobWorker id -- set ProdRecAtJobWorker details id -- set ProdRecAtJobWorker batchdetails id
			SELECT @mProdRecAtJobWorkerId = ProdRecAtJobWorkerId
			,@mProdRecAtJobWorkerDetailsId = ProdRecAtJobWorkerDetailsId
			,@mProdRecAtJobWorkerBatchDetailsId = ProdRecAtJobWorkerBatchDetailsId
			FROM Munim003..ProdRecAtJobWorkerBatchDetailsStock 
			WHERE ProdRecAtJobWorkerBatchDetailsStockId = @mprodRecAtJobWorkerBatchDetailsStockId

		/*
		-- set stock receipt details id
		SET @mProdRecAtJobWorkerDetailsId = ( SELECT TOP 1 M2SRD.ProdRecAtJobWorkerDetailsId 
									FROM Munim003.dbo.ProdRecAtJobWorkerDetails AS M2SRD 
									INNER JOIN Munim003.dbo.ProdRecAtJobWorkerBatchDetails AS M2SRBD
									ON M2SRD.ProdRecAtJobWorkerDetailsId = M2SRBD.ProdRecAtJobWorkerDetailsId
									AND M2SRD.ProdRecAtJobWorkerId = @mProdRecAtJobWorkerId
									AND M2SRD.ItemMasterId = @itemMasterId
									AND M2SRBD.BatchNo = @batchNo )
		*/
		-- set transaction mode
		SET @transactionMode = ( SELECT TOP 1 M2SRD.TransactionMode 
									FROM Munim003.dbo.ProdRecAtJobWorkerDetails AS M2SRD
									WHERE M2SRD.ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId )
		
		-- update stock receipt batch details record
		UPDATE Munim003.dbo.ProdRecAtJobWorkerBatchDetails 
		SET Quantity = ( Quantity + @quantity ),
			UnitQuantity = ( Quantity + @quantity ),
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * ( Quantity + @quantity )) ELSE ( ( Quantity + @quantity ) / ConversionFactor) END),
			ItemAmount = (( Quantity + @quantity ) * Rate),
			Remarks = @remarks,
			PassQuantity = ( Quantity + @quantity )
			,GodownMasterId = @godownMasterId				-- HV/01.09.2023
		WHERE ProdRecAtJobWorkerBatchDetailsId = @mProdRecAtJobWorkerBatchDetailsId
		AND BatchNo = @batchNo

		/*
		-- set stock receipt batch details id
		SET @mProdRecAtJobWorkerBatchDetailsId = (SELECT TOP 1 ProdRecAtJobWorkerBatchDetailsId 
											FROM Munim003.dbo.ProdRecAtJobWorkerBatchDetails  
											WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId
											AND BatchNo = @batchNo )
		*/
		-- update stock receipt batch details stock record
		UPDATE Munim003.dbo.ProdRecAtJobWorkerBatchDetailsStock 
		SET PassQuantity = ( PassQuantity + @quantity ),
			UnitQuantity = ( PassQuantity + @quantity ),
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * ( PassQuantity + @quantity )) ELSE ( ( PassQuantity + @quantity ) / ConversionFactor) END),
			AvailableQuantity = ( PassQuantity + @quantity )
			,GodownMasterId = @godownMasterId					-- HV/01.09.2023
		WHERE ProdRecAtJobWorkerBatchDetailsStockId = @mProdRecAtJobWorkerBatchDetailsStockId
		/*
		SELECT @mProdRecAtJobWorkerBatchDetailsStockId = ProdRecAtJobWorkerBatchDetailsStockId
		FROM Munim003.dbo.ProdRecAtJobWorkerBatchDetailsStock
		WHERE ProdRecAtJobWorkerBatchDetailsId = @mProdRecAtJobWorkerBatchDetailsId
		*/
		-- set total batch quantity to receipt details
		SET @mTotalDetailsQuantity =  (SELECT IsNull(SUM(Quantity) ,0)
											FROM Munim003.dbo.ProdRecAtJobWorkerBatchDetails  
											WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId
											--AND BatchNo = @batchNo
										)

		-- update Stock Receipt Details
		UPDATE Munim003.dbo.ProdRecAtJobWorkerDetails 
		SET Quantity = @mTotalDetailsQuantity,
			UnitQuantity = @mTotalDetailsQuantity,
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * @mTotalDetailsQuantity) ELSE ( @mTotalDetailsQuantity / ConversionFactor) END),
			ItemAmount = (@mTotalDetailsQuantity * Rate),
			Remarks = @remarks
		WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId

		SET @mTotalItemAmount =  (SELECT IsNull(SUM(ItemAmount) ,0)
											FROM Munim003.dbo.ProdRecAtJobWorkerDetails  
											WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId)
	
		-- update Stock Receipt data
		UPDATE Munim003.dbo.ProdRecAtJobWorker 
		SET GrossAmount = @mTotalItemAmount
		WHERE ProdRecAtJobWorkerId = @mProdRecAtJobWorkerId

		-- Add Udf row for Receipt  if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.ProdRecAtJobWorkerUDF WHERE ProdRecAtJobWorkerId = @mProdRecAtJobWorkerId)
		BEGIN

			INSERT INTO Munim003.dbo.ProdRecAtJobWorkerUDF (ProdRecAtJobWorkerId) VALUES (@mProdRecAtJobWorkerId)

		END

		-- Add Udf row for Details Receipt  if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.ProdRecAtJobWorkerDetailsUDF WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId AND ProdRecAtJobWorkerId = @mProdRecAtJobWorkerId)
		BEGIN

			INSERT INTO Munim003.dbo.ProdRecAtJobWorkerDetailsUDF (ProdRecAtJobWorkerDetailsId, ProdRecAtJobWorkerId) VALUES (@mProdRecAtJobWorkerDetailsId, @mProdRecAtJobWorkerId)

		END

		-- Add Udf row for batch details Stock Receipt if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.ProdRecAtJobWorkerBatchDetailsUDF WHERE ProdRecAtJobWorkerBatchDetailsId = @mProdRecAtJobWorkerBatchDetailsId AND ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId AND ProdRecAtJobWorkerId = @mProdRecAtJobWorkerId)
		BEGIN

			INSERT INTO Munim003.dbo.ProdRecAtJobWorkerBatchDetailsUDF (ProdRecAtJobWorkerBatchDetailsId, ProdRecAtJobWorkerDetailsId, ProdRecAtJobWorkerId) VALUES (@mProdRecAtJobWorkerBatchDetailsId, @mProdRecAtJobWorkerDetailsId, @mProdRecAtJobWorkerId)

		END

		print 'successfully update'
		
	END
	
	RETURN ISNULL(@mProdRecAtJobWorkerBatchDetailsStockId,0)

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
