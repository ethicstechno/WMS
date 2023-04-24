USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationTransferDetailsInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_LocationTransferDetailsInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_LocationTransferDetailsInsertUpdate 
* PURPOSE	: For insert the LocationTransfer records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_LocationTransferDetailsInsertUpdate]
(
	@locationTransferDetailsId numeric(18,0),
	@locationTransferId numeric(18,0),
	@itemMasterId numeric(18,0),
	@quantity numeric(18,3),
	@pendingQuantity numeric(18,3),
	@unit varchar(10),
	@batchNo varchar(10),
	@stockReceiptBatchDetailsStockId  numeric(18,0),
	@remarks  varchar(250),
	@documentDetailsId  numeric(18,0),
	@documentType  varchar(100),
	@returnValue numeric(18,0) out
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	
	
	IF NOT EXISTS (SELECT 1 FROM LocationTransferDetails WITH(NOLOCK) WHERE LocationTransferDetailsId = @locationTransferDetailsId)
	BEGIN
		INSERT INTO LocationTransferDetails 
		(
		LocationTransferId,
		ItemMasterId,
		Quantity,
		PendingQuantity,
		Unit,
		BatchNo,
		StockReceiptBatchDetailsStockId,
		Remarks,
		DocumentDetailsId,
		DocumentType
		)
		VALUES
		(
		@locationTransferId,
		@itemMasterId,
		@quantity,
		@pendingQuantity,
		@unit,
		@batchNo,
		@stockReceiptBatchDetailsStockId,
		@remarks,
		@documentDetailsId,
		@documentType
		)
		SET @returnValue = @@IDENTITY
	END
	ELSE
	BEGIN

		UPDATE LocationTransferDetails
		SET
			LocationTransferId = @locationTransferId,
			ItemMasterId = @itemMasterId,
			Quantity = @quantity,
			PendingQuantity = @pendingQuantity,
			Unit = @unit,
			BatchNo = @batchNo,
			StockReceiptBatchDetailsStockId = @stockReceiptBatchDetailsStockId,
			Remarks = @remarks,
			DocumentDetailsId = @documentDetailsId,
			DocumentType = @documentType
			WHERE LocationTransferDetailsId=@locationTransferDetailsId			

			set @returnValue = @locationTransferDetailsId
	END


	RETURN @returnValue



	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END