IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_PalletTransferInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_PalletTransferInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_PalletTransferInsertUpdate 
* PURPOSE	: For insert the PalletTransfer records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_PalletTransferInsertUpdate]
(
	@palletTransferId NUMERIC(18,0),
	@companyMasterId NUMERIC(18,0),
	@branchGodownMasterId NUMERIC(18,0),
	@FROMPalletMasterId NUMERIC(18,0),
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
	

	IF NOT EXISTS (SELECT 1 FROM PalletTransfer WITH(NOLOCK) WHERE PalletTransferId = @palletTransferId)
	BEGIN
		INSERT INTO PalletTransfer 
		(	
			CompanyMasterId,
			BranchGodownMasterId,
			FROMPalletMasterId,
			ToPalletMasterId,
			FROMLocationMasterId,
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
			@FROMPalletMasterId,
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
		INSERT INTO PalletTransferHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			PalletTransferId, CompanyMasterId, BranchGodownMasterId, FromPalletMasterId, ToPalletMasterId,
			FromLocationMasterId, ToLocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		)
		SELECT
			ISNULL(@entryUserMasterId, 0), GETDATE(), 'UPDATE', @actionReason,
			PalletTransferId, CompanyMasterId, BranchGodownMasterId, FromPalletMasterId, ToPalletMasterId,
			FromLocationMasterId, ToLocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		FROM PalletTransfer WITH(NOLOCK)
		WHERE PalletTransferId = @palletTransferId;

		SET @historyId = SCOPE_IDENTITY();

		UPDATE PalletTransfer 
		SET
			CompanyMasterId=@companyMasterId,
			BranchGodownMasterId = @branchGodownMasterId,
			FROMPalletMasterId= @FROMPalletMasterId,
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
			WHERE PalletTransferId=@palletTransferId

			SET @returnValue = @palletTransferId

	END

	
	RETURN @returnValue
	


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO