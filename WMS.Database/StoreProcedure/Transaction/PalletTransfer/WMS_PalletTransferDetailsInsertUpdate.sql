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
	@palletTransferDetailsId NUMERIC(18,0),
	@palletTransferId NUMERIC(18,0),
	@itemMasterId NUMERIC(18,0),
	@quantity NUMERIC(18,3),
	@pendingQuantity NUMERIC(18,3),
	@unit VARCHAR(10),
	@batchNo VARCHAR(10),
	@referanceBatchDetailsStockId  NUMERIC(18,0),
	@referanceType VARCHAR(100),
	@remarks  VARCHAR(250),
	@documentDetailsId NUMERIC(18,0),
	@documentType VARCHAR(100),
	@returnValue NUMERIC(18,0) OUT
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
		ReferanceBatchDetailsStockId,
		ReferanceType,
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
		@referanceBatchDetailsStockId,
		@referanceType,
		@remarks,
		@documentDetailsId,
		@documentType
		)

		SET @returnValue = @@IDENTITY

		IF @returnValue > 0
		BEGIN  
			IF @documentType = 'StockReceipt'
			BEGIN
				UPDATE StockReceiptDetails SET pendingQuantity = pendingQuantity - @quantity
				WHERE StockReceiptDetailsId = @documentDetailsId
			END
			ELSE IF @documentType = 'LocationTransfer'
			BEGIN
				UPDATE LocationTransferDetails SET pendingQuantity = pendingQuantity - @quantity
				WHERE LocationTransferDetailsId = @documentDetailsId
			END
			ELSE IF  @documentType = 'PalletTransfer'
			BEGIN
				UPDATE PalletTransferDetails SET pendingQuantity = pendingQuantity - @quantity
				WHERE PalletTransferDetailsId = @documentDetailsId
			END
			ELSE IF  @documentType = 'ItemConvert'
			BEGIN
				UPDATE ItemConvertDetails SET pendingQuantity = pendingQuantity - @quantity
				WHERE ItemConvertDetailsId = @documentDetailsId
			END
		END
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
			ReferanceBatchDetailsStockId = @referanceBatchDetailsStockId,
			ReferanceType = @referanceType,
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