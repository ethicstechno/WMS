USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_PalletTransferDetailsInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_PalletTransferDetailsInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_PalletTransferDetailsInsertUpdate 
* PURPOSE	: For insert the PalletTransfer records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_PalletTransferDetailsInsertUpdate]
(
	@palletTransferDetailsId numeric(18,0),
	@palletTransferId numeric(18,0),
	@itemMasterId numeric(18,0),
	@quantity numeric(18,3),
	@pendingQuantity numeric(18,3),
	@unit varchar(10),
	@batchNo varchar(10),
	@stockReceiptBatchDetailsStockId numeric(18,0),
	@remarks  varchar(250),
	@documentDetailsId numeric(18,0),
	@documentType varchar(100),
	@returnValue numeric(18,0) out
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	
	
	IF NOT EXISTS (SELECT 1 FROM PalletTransferDetails WITH(NOLOCK) WHERE PalletTransferDetailsId = @palletTransferDetailsId)
	BEGIN
		INSERT INTO PalletTransferDetails 
		(
		PalletTransferId,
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
		@palletTransferId,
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

		UPDATE palletTransferDetails
		SET
			PalletTransferId = @palletTransferId,
			ItemMasterId = @itemMasterId,
			Quantity = @quantity,
			PendingQuantity = @pendingQuantity,
			Unit= @unit,
			BatchNo = @batchNo,
			StockReceiptBatchDetailsStockId = @stockReceiptBatchDetailsStockId,
			Remarks = @remarks,
			DocumentDetailsId = @documentDetailsId,
			DocumentType = @documentType
			WHERE palletTransferDetailsId=@palletTransferDetailsId			

			set @returnValue = @palletTransferDetailsId
	END


	RETURN @returnValue



	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END