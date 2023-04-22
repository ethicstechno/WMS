USE [WMS]
GO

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
	@stockReceiptId numeric(18,0),
	@companyMasterId numeric(18,0),
	@branchGodownMasterId numeric(18,0),
	@godownMasterId numeric(18,0),
	@categoryMasterId numeric(18,0),
	@divisionMasterId numeric(18,0),
	@locationMasterId numeric(18,0),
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
			YearId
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
			@yearId
		)

		SET @returnValue = @@IDENTITY
	END
	ELSE
	BEGIN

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
			YearId = @yearId
			WHERE stockReceiptId=@stockReceiptId

			set @returnValue = @stockReceiptId

	END

	
	RETURN @returnValue
	


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END