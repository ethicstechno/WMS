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
	@locationTransferDetailsId NUMERIC(18,0),
	@locationTransferId NUMERIC(18,0),
	@itemMasterId NUMERIC(18,0),
	@quantity NUMERIC(18,3),
	@preQuantity NUMERIC(18,3),
	@pendingQuantity NUMERIC(18,3),
	@unit VARCHAR(10),
	@batchNo VARCHAR(10),
	@referanceBatchDetailsStockId  NUMERIC(18,0),
	@referanceType VARCHAR(100),
	@remarks  VARCHAR(250),
	@documentDetailsId  NUMERIC(18,0),
	@documentType  VARCHAR(100),
	@divisionMasterId NUMERIC(18,0),
	@returnValue NUMERIC(18,0) OUT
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
		ReferanceBatchDetailsStockId,
		ReferanceType,
		Remarks,
		DocumentDetailsId,
		DocumentType,
		DivisionMasterId
		)
		VALUES
		(
		@locationTransferId,
		@itemMasterId,
		@quantity,
		@quantity,
		@unit,
		@batchNo,
		@referanceBatchDetailsStockId,
		@referanceType,
		@remarks,
		@documentDetailsId,
		@documentType,
		@divisionMasterId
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
			PendingQuantity = @pendingQuantity + (@quantity - @preQuantity),
			Unit = @unit,
			BatchNo = @batchNo,
			ReferanceBatchDetailsStockId = @referanceBatchDetailsStockId,
			ReferanceType = @referanceType,
			Remarks = @remarks,
			DocumentDetailsId = @documentDetailsId,
			DocumentType = @documentType,
			DivisionMasterId = @divisionMasterId
			WHERE LocationTransferDetailsId=@locationTransferDetailsId			

			set @returnValue = @locationTransferDetailsId
	END

	IF @returnValue > 0
		BEGIN  
			IF @documentType = 'StockReceipt'
			BEGIN
				UPDATE StockReceiptDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
				WHERE StockReceiptDetailsId = @documentDetailsId
			END
			ELSE IF @documentType = 'LocationTransfer'
			BEGIN
				UPDATE LocationTransferDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
				WHERE LocationTransferDetailsId = @documentDetailsId
			END
			ELSE IF  @documentType = 'PalletTransfer'
			BEGIN
				UPDATE PalletTransferDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
				WHERE PalletTransferDetailsId = @documentDetailsId
			END
			ELSE IF  @documentType = 'ItemConvert'
			BEGIN
				UPDATE ItemConvertDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
				WHERE ItemConvertDetailsId = @documentDetailsId OR ParentItemConvertDetailsId = @documentDetailsId
			END
		END

	RETURN @returnValue



	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END