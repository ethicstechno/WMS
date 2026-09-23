IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MunimStockReceiptInsertUpdate')
BEGIN
	DROP PROCEDURE WMS_MunimStockReceiptInsertUpdate
END
GO
/*******************************************************************
* PROCEDURE	: WMS_MunimStockReceiptInsertUpdate 
* PURPOSE	: For InsertUpdate the StockReceipt recordsin Munim003 database
* REMARKS	: 
* CREATED ON: 15.05.2023
* AUTHOR	:Nikunj
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_MunimStockReceiptInsertUpdate
(
	@stockReceiptDetailsId NUMERIC(18,0),
	@stockReceiptId NUMERIC(18,0),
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
		
	SET NOCOUNT ON;
    SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	-- declare local variable
	DECLARE @companyMasterId NUMERIC(18, 0) = 0
	DECLARE	@divisionMasterId NUMERIC(18, 0) = 0
	DECLARE	@branchGodownMasterId NUMERIC(18, 0) = 0
	DECLARE	@categoryMasterId NUMERIC(18, 0) = 0
	DECLARE	@documentDate date = GETDATE()
	DECLARE	@entryComputer VARCHAR(50) = ''
	--DECLARE	@godownMasterId NUMERIC(18, 0) = 0
	DECLARE	@mStockReceiptId NUMERIC(18, 0) = 0
	DECLARE	@addNewReceipt BIT = 0
	DECLARE @documentNo NUMERIC(18, 0) = 0 
	--DECLARE @partyAccountMasterId NUMERIC(18, 0) = 4411 
	DECLARE @yearId NUMERIC(18, 0) = 0 
	DECLARE @transactionCurrencySetupId NUMERIC(18, 0) = 0 
	DECLARE @rateCalculationFormula VARCHAR(500) = ''
	DECLARE @condition VARCHAR(2000) = ''
	DECLARE @mStockReceiptDetailsId NUMERIC(18, 0)= 0
	DECLARE @transactionMode VARCHAR(2) = ''
	DECLARE @mStockReceiptBatchDetailsId NUMERIC(18, 0)= 0
	DECLARE @mTotalDetailsQuantity NUMERIC(18, 3)= 0
	DECLARE @mTotalItemAmount NUMERIC(18, 2) = 0
	DECLARE @mSerialNo NUMERIC(18, 0) = 0
	DECLARE @mConversionFactor NUMERIC(28, 15) = 0
	DECLARE @mStockReceiptBatchDetailsStockId NUMERIC(18, 0) = 0
	Declare @HOLDStatus varchar (50)
	
	Select @HOLDStatus=BatchStatus From StockReceiptDetails where StockReceiptDetailsId=@stockReceiptDetailsId

	-- set value for current WMS database
	SELECT 
	    @companyMasterId = CompanyMasterId,
		@divisionMasterId = DivisionMasterId,
		@branchGodownMasterId = BranchGodownMasterId,
		@categoryMasterId = CategoryMasterId,
		@documentDate = DocumentDate,		
		@entryComputer = 'WMS',
		@partyAccountMasterId = PartyAccountMasterId
	FROM StockReceipt
	WHERE StockReceiptId = @stockReceiptId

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
	IF EXISTS ( SELECT TOP 1 1 FROM Munim003.dbo.StockReceipt AS M2SR WHERE M2SR.CompanyMasterId = @companyMasterId 
				AND M2SR.DivisionMasterId = @divisionMasterId AND M2SR.BranchGodownMasterId = @branchGodownMasterId 
				AND M2SR.CategoryMasterId = @categoryMasterId AND M2SR.DocumentDate = @documentDate
				AND M2SR.PartyAccountMasterId = @partyAccountMasterId 
			)
	BEGIN
		
		-- set stock receipt id
		SET @mStockReceiptId = 
				(	SELECT 
					TOP 1 M2SR.StockReceiptId 
					FROM 
					Munim003.dbo.StockReceipt AS M2SR 
					WHERE 
						M2SR.CompanyMasterId = @companyMasterId 
					AND M2SR.DivisionMasterId = @divisionMasterId 
					AND M2SR.BranchGodownMasterId = @branchGodownMasterId 
					AND M2SR.CategoryMasterId = @categoryMasterId 
					AND M2SR.DocumentDate = @documentDate 
					AND M2SR.YearId = @yearId  
					AND M2SR.PartyAccountMasterId = @partyAccountMasterId
					ORDER BY M2SR.StockReceiptId DESC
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
		EXEC Munim003..CMSP_GetMaxDocumentNo @maxNumberColumn = 'DocumentNo', @tableName = 'StockReceipt',@condition = @condition

		SET @documentNo = (SELECT DocumentNo FROM #WMS_MaxDocumentNo)
		
		-- Add new record in Stock Receipt
		INSERT INTO Munim003.dbo.StockReceipt 
		(
			CompanyMasterId,--
			DivisionMasterId,--
			BranchGodownMasterId,--
			CategoryMasterId,--
			PartyAccountMasterId,--
			DocumentDate, --
			DocumentNo, --
			ReferenceDate, --
			ReferenceNo, --
			AuthorizationRequired, --
			CompanyCurrencyRate,--
			BranchCurrencyRate,--
			YearId,--
			AmendNo, --					
			EntryDateTime, --
			EntryComputer, --
			EntryUserMasterId, -- ??
			EntryDepartmentMasterId, --
			EntryVersion, --
			TransactionCurrencySetupId, --
			RateCalculationFormula, -- ??
			SourceFormId, --
			AuditLevel1Status --
		)
		VALUES 
		(
			@companyMasterId,--
			@divisionMasterId,--
			@branchGodownMasterId,--
			@categoryMasterId,--
			@partyAccountMasterId, ---
			@documentDate,--
			@documentNo,--
			@documentDate,--
			'',--
			0,--
			1,--
			1,--
			@yearId, --
			0,
			GETDATE(),				
			@entryComputer,
			0,
			0,
			'1.0.0',
			@transactionCurrencySetupId,
			@rateCalculationFormula,
			213,
			1
		)

		-- set new id
		SET @mStockReceiptId = @@IDENTITY
		
	END
	
	-- Start check for Stock Receipt Details Exists or not
	IF (@addNewReceipt = 0)	
	BEGIN
		
		IF EXISTS ( SELECT TOP 1 1 FROM Munim003.dbo.StockReceiptDetails AS M2SRD 
					INNER JOIN Munim003.dbo.StockReceiptBatchDetails AS M2SRBD
					ON M2SRD.StockReceiptDetailsId = M2SRBD.StockReceiptDetailsId
					AND M2SRD.StockReceiptId = @mStockReceiptId
					AND M2SRD.ItemMasterId = @itemMasterId
					AND M2SRBD.BatchNo = @batchNo
				)
		BEGIN

			SET @addNewReceipt = 0
			-- set munim stockreceiptbatchdetailsStock id -- If Same ITEM & Batchno exist for same date entry
			If @stockReceiptDetailsId = 0
				Begin
					Select TOP 1 @mstockReceiptBatchDetailsStockId = stockReceiptBatchDetailsStockId 
					FROM Munim003.dbo.StockReceiptDetails SRD 
					Inner Join Munim003.dbo.StockReceiptBatchDetails SRBD 
						ON SRD.StockReceiptDetailsId = SRBD.StockReceiptDetailsId
					Inner Join Munim003.dbo.StockReceiptBatchDetailsStock SRBDS 
						ON SRBD.StockReceiptBatchDetailsId = SRBDS.StockReceiptBatchDetailsId
						AND SRBDS.StockReceiptId = @mStockReceiptId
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
		SET @mSerialNo = ( SELECT (ISNULL(MAX(SerialNo), 0) + 1) AS SerialNo FROM Munim003.dbo.StockReceiptDetails WHERE StockReceiptId = @mStockReceiptId)
		
		-- set conversionfactor as per itemmaster id wise
		SET @mConversionFactor = (SELECT ConversionFactor FROM Munim003.dbo.ItemMaster WHERE ItemMasterId = @itemMasterId)
		
		-- Add new Details record
		INSERT INTO  Munim003.dbo.StockReceiptDetails
		(			
			StockReceiptId,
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
			@mStockReceiptId,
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
		SET @mStockReceiptDetailsId = @@IDENTITY
		-- Add new Batch Details record
		INSERT INTO  Munim003.dbo.StockReceiptBatchDetails
		(			
			StockReceiptDetailsId,
			StockReceiptId,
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
			@mStockReceiptDetailsId,
			@mStockReceiptId,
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
		SET @mStockReceiptBatchDetailsId = @@IDENTITY
		-- Add new Batch Details Stock record
		INSERT INTO  Munim003.dbo.StockReceiptBatchDetailsStock
		(
			StockReceiptBatchDetailsId,
			StockReceiptDetailsId,
			StockReceiptId,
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
			@mStockReceiptBatchDetailsId,
			@mStockReceiptDetailsId,
			@mStockReceiptId,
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
		SET @mStockReceiptBatchDetailsStockId = @@IDENTITY
		-- Add Udf row for Receipt  if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.StockReceiptUDF WHERE StockReceiptId = @mStockReceiptId)
		BEGIN

			INSERT INTO Munim003.dbo.StockReceiptUDF (StockReceiptId) VALUES (@mStockReceiptId)

		END

		-- Add Udf row for Details Receipt  if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.StockReceiptDetailsUDF WHERE StockReceiptDetailsId = @mStockReceiptDetailsId AND StockReceiptId = @mStockReceiptId)
		BEGIN

			INSERT INTO Munim003.dbo.StockReceiptDetailsUDF (StockReceiptDetailsId, StockReceiptId) VALUES (@mStockReceiptDetailsId, @mStockReceiptId)

		END

		-- Add Udf row for batch details Stock Receipt if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.StockReceiptBatchDetailsUDF WHERE StockReceiptBatchDetailsId = @mStockReceiptBatchDetailsId AND StockReceiptDetailsId = @mStockReceiptDetailsId AND StockReceiptId = @mStockReceiptId)
		BEGIN

			INSERT INTO Munim003.dbo.StockReceiptBatchDetailsUDF (StockReceiptBatchDetailsId, StockReceiptDetailsId, StockReceiptId,UDF_Hold_213) VALUES (@mStockReceiptBatchDetailsId, @mStockReceiptDetailsId, @mStockReceiptId, isnull(@HOLDStatus,''))

		END

		--print 'successfully add new record'
	END
	ELSE
	BEGIN

		-- UPDATE DATA	
		-- set munim stockreceiptbatchdetailsStock id from WMS
			If @stockReceiptDetailsId > 0
				Begin
					SELECT @mstockReceiptBatchDetailsStockId = ReferanceBatchDetailsStockId 
					FROM WMS..StockReceiptDetails
					WHERE StockReceiptDetailsId = @stockReceiptDetailsId
				END
		-- set stockreceipt id -- set stockreceiptdetails id -- set stockreceiptbatchdetails id
			SELECT @mStockReceiptId = StockReceiptId
			,@mStockReceiptDetailsId = StockReceiptDetailsId
			,@mStockReceiptBatchDetailsId = StockReceiptBatchDetailsId
			FROM Munim003..StockReceiptBatchDetailsStock 
			WHERE StockReceiptBatchDetailsStockId = @mstockReceiptBatchDetailsStockId

		/*
		-- set stock receipt details id
		SET @mStockReceiptDetailsId = ( SELECT TOP 1 M2SRD.StockReceiptDetailsId 
									FROM Munim003.dbo.StockReceiptDetails AS M2SRD 
									INNER JOIN Munim003.dbo.StockReceiptBatchDetails AS M2SRBD
									ON M2SRD.StockReceiptDetailsId = M2SRBD.StockReceiptDetailsId
									AND M2SRD.StockReceiptId = @mStockReceiptId
									AND M2SRD.ItemMasterId = @itemMasterId
									AND M2SRBD.BatchNo = @batchNo )
		*/
		-- set transaction mode
		SET @transactionMode = ( SELECT TOP 1 M2SRD.TransactionMode 
									FROM Munim003.dbo.StockReceiptDetails AS M2SRD
									WHERE M2SRD.StockReceiptDetailsId = @mStockReceiptDetailsId )
		
		-- update stock receipt batch details record
		UPDATE Munim003.dbo.StockReceiptBatchDetails 
		SET Quantity = ( Quantity + @quantity ),
			UnitQuantity = ( Quantity + @quantity ),
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * ( Quantity + @quantity )) ELSE ( ( Quantity + @quantity ) / ConversionFactor) END),
			ItemAmount = (( Quantity + @quantity ) * Rate),
			Remarks = @remarks,
			PassQuantity = ( Quantity + @quantity )
			,GodownMasterId = @godownMasterId				-- HV/01.09.2023
		WHERE StockReceiptBatchDetailsId = @mStockReceiptBatchDetailsId
		AND BatchNo = @batchNo
		
		UPDATE Munim003.dbo.StockReceiptBatchDetailsUDF set UDF_Hold_213=isnull(@HOLDStatus,'') where  StockReceiptBatchDetailsId = @mStockReceiptBatchDetailsId


		/*
		-- set stock receipt batch details id
		SET @mStockReceiptBatchDetailsId = (SELECT TOP 1 StockReceiptBatchDetailsId 
											FROM Munim003.dbo.StockReceiptBatchDetails  
											WHERE StockReceiptDetailsId = @mStockReceiptDetailsId
											AND BatchNo = @batchNo )
		*/
		-- update stock receipt batch details stock record
		UPDATE Munim003.dbo.StockReceiptBatchDetailsStock 
		SET PassQuantity = ( PassQuantity + @quantity ),
			UnitQuantity = ( PassQuantity + @quantity ),
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * ( PassQuantity + @quantity )) ELSE ( ( PassQuantity + @quantity ) / ConversionFactor) END),
			AvailableQuantity = ( AvailableQuantity + @quantity )
			,GodownMasterId = @godownMasterId					-- HV/01.09.2023
		WHERE StockReceiptBatchDetailsStockId = @mStockReceiptBatchDetailsStockId
		/*
		SELECT @mStockReceiptBatchDetailsStockId = StockReceiptBatchDetailsStockId
		FROM Munim003.dbo.StockReceiptBatchDetailsStock
		WHERE StockReceiptBatchDetailsId = @mStockReceiptBatchDetailsId
		*/
		-- set total batch quantity to receipt details
		SET @mTotalDetailsQuantity =  (SELECT IsNull(SUM(Quantity) ,0)
											FROM Munim003.dbo.StockReceiptBatchDetails  
											WHERE StockReceiptDetailsId = @mStockReceiptDetailsId
											--AND BatchNo = @batchNo
										)

		-- update Stock Receipt Details
		UPDATE Munim003.dbo.StockReceiptDetails 
		SET Quantity = @mTotalDetailsQuantity,
			UnitQuantity = @mTotalDetailsQuantity,
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * @mTotalDetailsQuantity) ELSE ( @mTotalDetailsQuantity / ConversionFactor) END),
			ItemAmount = (@mTotalDetailsQuantity * Rate),
			Remarks = @remarks
		WHERE StockReceiptDetailsId = @mStockReceiptDetailsId

		SET @mTotalItemAmount =  (SELECT IsNull(SUM(ItemAmount) ,0)
											FROM Munim003.dbo.StockReceiptDetails  
											WHERE StockReceiptDetailsId = @mStockReceiptDetailsId)
	
		-- update Stock Receipt data
		UPDATE Munim003.dbo.StockReceipt 
		SET GrossAmount = @mTotalItemAmount
		WHERE StockReceiptId = @mStockReceiptId

		-- Add Udf row for Receipt  if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.StockReceiptUDF WHERE StockReceiptId = @mStockReceiptId)
		BEGIN

			INSERT INTO Munim003.dbo.StockReceiptUDF (StockReceiptId) VALUES (@mStockReceiptId)

		END

		-- Add Udf row for Details Receipt  if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.StockReceiptDetailsUDF WHERE StockReceiptDetailsId = @mStockReceiptDetailsId AND StockReceiptId = @mStockReceiptId)
		BEGIN

			INSERT INTO Munim003.dbo.StockReceiptDetailsUDF (StockReceiptDetailsId, StockReceiptId) VALUES (@mStockReceiptDetailsId, @mStockReceiptId)

		END

		-- Add Udf row for batch details Stock Receipt if not exists
		IF NOT EXISTS (SELECT TOP 1 1 FROM Munim003.dbo.StockReceiptBatchDetailsUDF WHERE StockReceiptBatchDetailsId = @mStockReceiptBatchDetailsId AND StockReceiptDetailsId = @mStockReceiptDetailsId AND StockReceiptId = @mStockReceiptId)
		BEGIN

			INSERT INTO Munim003.dbo.StockReceiptBatchDetailsUDF (StockReceiptBatchDetailsId, StockReceiptDetailsId, StockReceiptId,UDF_Hold_213) VALUES (@mStockReceiptBatchDetailsId, @mStockReceiptDetailsId, @mStockReceiptId,ISNULL(@HoldStatus,''))

		END

		--print 'successfully update'
		
	END
	
	RETURN ISNULL(@mStockReceiptBatchDetailsStockId,0)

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
