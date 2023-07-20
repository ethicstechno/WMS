USE [WMS]
GO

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
	@fromDate DATE,
	@toDate DATE,
	@docNo varchar(100),
	@yearId INT,
	@entryUserMasterId NUMERIC(18,0),
	@entryVersion VARCHAR(12),
	@returnValue NUMERIC(18,0) OUT
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	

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
			FromDate,
			ToDate,
			DocNo,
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
			@fromDate,
			@toDate,
			@docNo,
			GETDATE(),
			@entryUserMasterId,
			@entryVersion,
			@yearId
		)

		SET @returnValue = @@IDENTITY
	END
	ELSE
	BEGIN

		UPDATE MaterialLoading 
		SET
			CompanyMasterId=@companyMasterId,
			BranchGodownMasterId = @branchGodownMasterId,
			PartyAccountMasterId= @partyAccountMasterId,
			PalletMasterId = @palletMasterId,
			LocationMasterId = @locationMasterId,
			DocumentNo=@documentNo,
			DocumentDate=@documentDate,		
			FromDate = @fromDate,
			ToDate = @toDate,
			DocNo = @docNo,
			EditUserMasterId=@entryUserMasterId,
			EditVersion=@entryVersion,
			EditDateTime=GETDATE(),
			YearId = @yearId
			WHERE MaterialLoadingId=@materialLoadingId 

			SET @returnValue = @materialLoadingId

	END

	
	RETURN @returnValue
	


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END