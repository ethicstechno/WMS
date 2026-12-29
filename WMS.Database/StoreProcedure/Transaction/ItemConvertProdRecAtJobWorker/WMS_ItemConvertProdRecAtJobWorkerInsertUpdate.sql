IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertProdRecAtJobWorkerInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_ItemConvertProdRecAtJobWorkerInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertProdRecAtJobWorkerInsertUpdate 
* PURPOSE	: For insert the ItemConvertProdRecAtJobWorker records 
* REMARKS	: 
* CREATED ON: 13.09.2023
* AUTHOR	: NISARGI PATEL
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertProdRecAtJobWorkerInsertUpdate]
(
	@itemConvertProdRecAtJobWorkerId NUMERIC(18,0),
	@companyMasterId NUMERIC(18,0),
	@branchGodownMasterId NUMERIC(18,0),
	@FromPalletMasterId NUMERIC(18,0),
	@toPalletMasterId NUMERIC(18,0),
	@fromLocationMasterId NUMERIC(18,0),
	@toLocationMasterId NUMERIC(18,0),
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
	

	IF NOT EXISTS (SELECT 1 FROM ItemConvertProdRecAtJobWorker WITH(NOLOCK) WHERE ItemConvertProdRecAtJobWorkerId = @itemConvertProdRecAtJobWorkerId)
	BEGIN
		INSERT INTO ItemConvertProdRecAtJobWorker 
		(	
			CompanyMasterId,
			BranchGodownMasterId,
			FromPalletMasterId,
			ToPalletMasterId,
			FromLocationMasterId,
			ToLocationMasterId,
			DocumentDate,
			DocumentNo,
			EntryDateTime,
			EntryUserMasterId,
			EntryVersion,
			YearId
		)
		VALUES
		(	
			@companyMasterId,
			@branchGodownMasterId,
			@FromPalletMasterId,
			@toPalletMasterId,
			@fromLocationMasterId,
			@toLocationMasterId,
			@documentDate,
			@documentNo,			
			GETDATE(),
			@entryUserMasterId,
			@entryVersion,
			@yearId
		)

		SET @returnValue = @@IDENTITY
	END
	ELSE
	BEGIN
		INSERT INTO ItemConvertProdRecAtJobWorkerHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			ItemConvertProdRecAtJobWorkerId, CompanyMasterId, BranchGodownMasterId, FromPalletMasterId, ToPalletMasterId,
			FromLocationMasterId, ToLocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		)
		SELECT
			ISNULL(@entryUserMasterId, 0), GETDATE(), 'UPDATE', @actionReason,
			ItemConvertProdRecAtJobWorkerId, CompanyMasterId, BranchGodownMasterId, FromPalletMasterId, ToPalletMasterId,
			FromLocationMasterId, ToLocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		FROM ItemConvertProdRecAtJobWorker WITH(NOLOCK)
		WHERE ItemConvertProdRecAtJobWorkerId = @itemConvertProdRecAtJobWorkerId;

		SET @historyId = SCOPE_IDENTITY();

		UPDATE ItemConvertProdRecAtJobWorker 
		SET
			CompanyMasterId=@companyMasterId,
			BranchGodownMasterId = @branchGodownMasterId,
			FROMPalletMasterId= @FromPalletMasterId,
			ToPalletMasterId = @toPalletMasterId,
			FromLocationMasterId = @fromLocationMasterId,
			ToLocationMasterId = @toLocationMasterId,
			DocumentNo=@documentNo,
			DocumentDate=@documentDate,			
			EditUserMasterId=@entryUserMasterId,
			EditVersion=@entryVersion,
			EditDateTime=GETDATE(),
			YearId = @yearId,
			HistoryId = @historyId
			WHERE ItemConvertProdRecAtJobWorkerId=@itemConvertProdRecAtJobWorkerId 

			SET @returnValue = @itemConvertProdRecAtJobWorkerId

	END

	
	RETURN @returnValue
	


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO