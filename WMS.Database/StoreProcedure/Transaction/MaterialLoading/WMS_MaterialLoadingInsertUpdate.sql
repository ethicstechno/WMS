IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MaterialLoadingInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_MaterialLoadingInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_MaterialLoadingInsertUpdate 
* PURPOSE	: For insert the MaterialLoading records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_MaterialLoadingInsertUpdate]
(
	@materialLoadingId NUMERIC(18,0),
	@companyMasterId NUMERIC(18,0),
	@branchGodownMasterId NUMERIC(18,0),
	@palletMasterId NUMERIC(18,0),
	@partyAccountMasterId NUMERIC(18,0),
	@locationMasterId NUMERIC(18,0),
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
	

	IF NOT EXISTS (SELECT 1 FROM MaterialLoading WITH(NOLOCK) WHERE MaterialLoadingId = @materialLoadingId)
	BEGIN
		INSERT INTO MaterialLoading 
		(	
			CompanyMasterId,
			BranchGodownMasterId,
			PartyAccountMasterId,
			PalletMasterId,
			LocationMasterId,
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
			@partyAccountMasterId,
			@palletMasterId,
			@locationMasterId,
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
		INSERT INTO MaterialLoadingHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			MaterialLoadingId, CompanyMasterId, BranchGodownMasterId, PartyAccountMasterId,
			PalletMasterId, LocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			FromDate, ToDate, DocNo, HistoryId
		)
		SELECT
			ISNULL(@entryUserMasterId, 0), GETDATE(), 'UPDATE', @actionReason,
			MaterialLoadingId, CompanyMasterId, BranchGodownMasterId, PartyAccountMasterId,
			PalletMasterId, LocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			FromDate, ToDate, DocNo, HistoryId
		FROM MaterialLoading WITH(NOLOCK)
		WHERE MaterialLoadingId = @materialLoadingId;

		SET @historyId = SCOPE_IDENTITY();

		UPDATE MaterialLoading 
		SET
			CompanyMasterId=@companyMasterId,
			BranchGodownMasterId = @branchGodownMasterId,
			PartyAccountMasterId= @partyAccountMasterId,
			PalletMasterId = @palletMasterId,
			LocationMasterId = @locationMasterId,
			DocumentNo=@documentNo,
			DocumentDate=@documentDate,	
			EditUserMasterId=@entryUserMasterId,
			EditVersion=@entryVersion,
			EditDateTime=GETDATE(),
			YearId = @yearId,
			HistoryId = @historyId
			WHERE MaterialLoadingId=@materialLoadingId 

			SET @returnValue = @materialLoadingId

	END

	
	RETURN @returnValue
	


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO
