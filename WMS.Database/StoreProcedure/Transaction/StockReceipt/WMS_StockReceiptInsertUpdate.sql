IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_StockReceiptInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_StockReceiptInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_StockReceiptInsertUpdate 
* PURPOSE	: For insert the StockReceipt records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_StockReceiptInsertUpdate]
(
	@stockReceiptId NUMERIC(18,0),
	@companyMasterId NUMERIC(18,0),
	@branchGodownMasterId NUMERIC(18,0),
	@godownMasterId NUMERIC(18,0),
	@categoryMasterId NUMERIC(18,0),
	@divisionMasterId NUMERIC(18,0),
	@partyAccountMasterId NUMERIC(18,0),
	@locationMasterId NUMERIC(18,0),
	@palletMasterId NUMERIC(18,0),	
	@documentNo NUMERIC(18,0),
	@documentDate DATE,	
	@yearId INT,
	@entryUserMasterId NUMERIC(18,0),
	@entryVersion VARCHAR(12),
	@returnValue NUMERIC(18,0) OUT,
	@actionReason VARCHAR(1000) = NULL
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @historyId BIGINT = NULL;
	

	IF NOT EXISTS (SELECT 1 FROM stockReceipt WITH(NOLOCK) WHERE stockReceiptId = @stockReceiptId)
	BEGIN
		INSERT INTO stockReceipt 
		(	
			CompanyMasterId,
			BranchGodownMasterId,
			GodownMasterId,
			CategoryMasterId,
			DivisionMasterId,
			LocationMasterId,
			PalletMasterId,
			DocumentDate,
			DocumentNo,
			EntryDateTime,
			EntryUserMasterId,
			EntryVersion,
			YearId,
			PartyAccountMasterId
		)
		VALUES
		(	
			@companyMasterId,
			@branchGodownMasterId,
			@godownMasterId,
			@categoryMasterId ,
			@divisionMasterId,
			@locationMasterId,
			@palletMasterId,
			@documentDate,
			@documentNo,			
			GETDATE(),
			@entryUserMasterId,
			@entryVersion,
			@yearId,
			@partyAccountMasterId
		)

		SET @returnValue = @@IDENTITY
	END
	ELSE
	BEGIN
		INSERT INTO StockReceiptHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			StockReceiptId, CompanyMasterId, BranchGodownMasterId, GodownMasterId, CategoryMasterId,
			DivisionMasterId, LocationMasterId, PalletMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			PartyAccountMasterId, HistoryId
		)
		SELECT
			ISNULL(@entryUserMasterId, 0), GETDATE(), 'UPDATE', @actionReason,
			StockReceiptId, CompanyMasterId, BranchGodownMasterId, GodownMasterId, CategoryMasterId,
			DivisionMasterId, LocationMasterId, PalletMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			PartyAccountMasterId, HistoryId
		FROM StockReceipt WITH(NOLOCK)
		WHERE StockReceiptId = @stockReceiptId;

		SET @historyId = SCOPE_IDENTITY();

		UPDATE stockReceipt 
		SET
			CompanyMasterId=@companyMasterId,
			BranchGodownMasterId = @branchGodownMasterId,
			GodownMasterId= @godownMasterId,
			DivisionMasterId = @divisionMasterId,
			LocationMasterId = @locationMasterId,
			PalletMasterId = @palletMasterId,
			CategoryMasterId=@categoryMasterId,
			DocumentNo=@documentNo,
			DocumentDate=@documentDate,			
			EditUserMasterId=@entryUserMasterId,
			EditVersion=@entryVersion,
			EditDateTime=GETDATE(),
			YearId = @yearId,
			PartyAccountMasterId = @partyAccountMasterId,
			HistoryId = @historyId
			WHERE stockReceiptId=@stockReceiptId

			set @returnValue = @stockReceiptId

	END

	
	RETURN @returnValue
	


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO