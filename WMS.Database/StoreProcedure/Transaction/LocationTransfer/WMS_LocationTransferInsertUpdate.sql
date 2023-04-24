USE [WMS]
GO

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
	@locationTransferId numeric(18,0),
	@companyMasterId numeric(18,0),
	@branchGodownMasterId numeric(18,0),
	@godownMasterId numeric(18,0),
	@currentLocationMasterId numeric(18,0),
	@toLocationMasterId numeric(18,0),
	@palletMasterId numeric(18,0),	
	@documentNo numeric(18,0),
	@documentDate date,	
	@yearId int,
	@entryUserMasterId numeric(18,0),
	@entryVersion varchar(12),
	@returnValue numeric(18,0) out
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	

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
			YearId = @yearId
			WHERE locationTransferId=@locationTransferId

			set @returnValue = @locationTransferId

	END

	
	RETURN @returnValue
	


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END