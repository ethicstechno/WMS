IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationTransferInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_LocationTransferInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_LocationTransferInsertUpdate 
* PURPOSE	: For insert the LocationTransfer records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_LocationTransferInsertUpdate]
(
	@locationTransferId NUMERIC(18,0),
	@companyMasterId NUMERIC(18,0),
	@branchGodownMasterId NUMERIC(18,0),
	@godownMasterId NUMERIC(18,0),
	@currentLocationMasterId NUMERIC(18,0),
	@toLocationMasterId NUMERIC(18,0),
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
	

	IF NOT EXISTS (SELECT 1 FROM locationTransfer WITH(NOLOCK) WHERE locationTransferId = @locationTransferId)
	BEGIN
		INSERT INTO LocationTransfer 
		(	
			CompanyMasterId,
			BranchGodownMasterId,
			GodownMasterId,
			CurrentLocationMasterId,
			ToLocationMasterId,
			PalletMasterId,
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
			@godownMasterId,
			@currentLocationMasterId,
			@toLocationMasterId,
			@palletMasterId,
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
		INSERT INTO LocationTransferHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			LocationTransferId, CompanyMasterId, BranchGodownMasterId, GodownMasterId,
			CurrentLocationMasterId, ToLocationMasterId, PalletMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		)
		SELECT
			ISNULL(@entryUserMasterId, 0), GETDATE(), 'UPDATE', @actionReason,
			LocationTransferId, CompanyMasterId, BranchGodownMasterId, GodownMasterId,
			CurrentLocationMasterId, ToLocationMasterId, PalletMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		FROM LocationTransfer WITH(NOLOCK)
		WHERE LocationTransferId = @locationTransferId;

		SET @historyId = SCOPE_IDENTITY();

		UPDATE locationTransfer 
		SET
			CompanyMasterId=@companyMasterId,
			BranchGodownMasterId = @branchGodownMasterId,
			GodownMasterId= @godownMasterId,
			CurrentLocationMasterId = @currentLocationMasterId,
			ToLocationMasterId = @toLocationMasterId,
			PalletMasterId = @palletMasterId,
			DocumentNo=@documentNo,
			DocumentDate=@documentDate,			
			EditUserMasterId=@entryUserMasterId,
			EditVersion=@entryVersion,
			EditDateTime=GETDATE(),
			YearId = @yearId,
			HistoryId = @historyId
			WHERE locationTransferId=@locationTransferId

			SET @returnValue = @locationTransferId

	END	

	RETURN @returnValue
	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO