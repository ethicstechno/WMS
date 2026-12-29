IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_ItemConvertInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertInsertUpdate 
* PURPOSE	: For insert the ItemConvert records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertInsertUpdate]
(
	@itemConvertId NUMERIC(18,0),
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
	

	IF NOT EXISTS (SELECT 1 FROM ItemConvert WITH(NOLOCK) WHERE ItemConvertId = @itemConvertId)
	BEGIN
		INSERT INTO ItemConvert 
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
		INSERT INTO ItemConvertHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			ItemConvertId, CompanyMasterId, BranchGodownMasterId, FromPalletMasterId, ToPalletMasterId,
			FromLocationMasterId, ToLocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		)
		SELECT
			ISNULL(@entryUserMasterId, 0), GETDATE(), 'UPDATE', @actionReason,
			ItemConvertId, CompanyMasterId, BranchGodownMasterId, FromPalletMasterId, ToPalletMasterId,
			FromLocationMasterId, ToLocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		FROM ItemConvert WITH(NOLOCK)
		WHERE ItemConvertId = @itemConvertId;

		SET @historyId = SCOPE_IDENTITY();

		UPDATE ItemConvert 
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
			WHERE ItemConvertId=@itemConvertId

			SET @returnValue = @itemConvertId

	END

	
	RETURN @returnValue
	


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO