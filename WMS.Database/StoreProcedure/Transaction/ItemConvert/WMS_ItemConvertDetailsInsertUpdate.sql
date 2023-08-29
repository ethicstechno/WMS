USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertDetailsInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_ItemConvertDetailsInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertDetailsInsertUpdate 
* PURPOSE	: For insert the ItemConvert records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertDetailsInsertUpdate]
(
	@itemConvertDetailsId NUMERIC(18,0),
	@itemConvertId NUMERIC(18,0),
	@itemMasterId NUMERIC(18,0),
	@toItemMasterId NUMERIC(18,0),
	@quantity NUMERIC(18,3),
	@inwardQuantity NUMERIC(18,3),
	@preQuantity NUMERIC(18,3),
	@pendingQuantity NUMERIC(18,3),
	@unit VARCHAR(10),
	@inwardUnit VARCHAR(10),
	@batchNo VARCHAR(10), 
	@inwardBatchNo VARCHAR(10),
	@referanceBatchDetailsStockId  NUMERIC(18,0),
	@referanceType VARCHAR(100),
	@remarks  VARCHAR(250),
	@documentDetailsId NUMERIC(18,0),
	@documentType VARCHAR(100),
	@divisionMasterId NUMERIC(18,0),
	@iReferanceBatchDetailsStockId NUMERIC(18,0),
	@returnValue NUMERIC(18,0) OUT
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE	@return_value NUMERIC(18,0)
	DECLARE @InwardId NUMERIC(18,0) = 0
	DECLARE @itemConvertDetailsId1  NUMERIC(18,0) = 0
	IF NOT EXISTS (SELECT 1 FROM ItemConvertDetails WITH(NOLOCK) WHERE ItemConvertDetailsId = @itemConvertDetailsId)
	BEGIN

		INSERT INTO ItemConvertDetails 
		(
		ItemConvertId,
		ItemMasterId,
		Quantity,
		PendingQuantity,
		Unit,
		BatchNo,
		ReferanceBatchDetailsStockId,
		ReferanceType,
		TransactionType,
		ParentItemConvertDetailsId,
		Remarks,
		DocumentDetailsId,
		DocumentType,
		DivisionMasterId
		)
		VALUES
		(
		@itemConvertId,
		@itemMasterId,
		@quantity,
		@quantity,
		@unit,
		@batchNo,
		@referanceBatchDetailsStockId,
		@referanceType,
		'O',
		0,
		@remarks,
		@documentDetailsId,
		@documentType,
		@divisionMasterId
		)

		SET @returnValue = @@IDENTITY


		INSERT INTO ItemConvertDetails 
		(
		ItemConvertId,
		ItemMasterId,
		Quantity,
		PendingQuantity,
		Unit,
		BatchNo,
		ReferanceBatchDetailsStockId,
		ReferanceType,
		TransactionType,
		ParentItemConvertDetailsId,
		Remarks,
		DocumentDetailsId,
		DocumentType,
		DivisionMasterId
		)
		VALUES
		(
		@itemConvertId,
		@toItemMasterId,
		@inwardQuantity,
		@inwardQuantity,
		@inwardUnit,
		@inwardBatchNo,
		@iReferanceBatchDetailsStockId,
		'StockTransfer',
		'I',
		@returnValue,
		@remarks,
		@documentDetailsId,
		@documentType,
		@divisionMasterId
		)
		SET @InwardId = @@IDENTITY
		
	END
	ELSE
	BEGIN
	print 'else';
	print @inwardQuantity
	UPDATE itemConvertDetails
		SET
			Quantity = @quantity,
			PendingQuantity = @quantity - (quantity - PendingQuantity),
			Unit= @unit,
			BatchNo = @batchNo,
			ReferanceBatchDetailsStockId = @referanceBatchDetailsStockId,
			ReferanceType = @referanceType,
			Remarks = @remarks
			--DocumentDetailsId = @documentDetailsId,
			--DocumentType = @documentType,
			--DivisionMasterId = @divisionMasterId
			WHERE itemConvertDetailsId=@itemConvertDetailsId  	

		UPDATE itemConvertDetails
		SET
			Quantity = @inwardQuantity,
			PendingQuantity = @inwardQuantity - (quantity - PendingQuantity),
			Unit= @inwardUnit,
			BatchNo = @inwardBatchNo,
			ReferanceBatchDetailsStockId = @iReferanceBatchDetailsStockId,
			ReferanceType = 'StockTransfer',			-- @referanceType,
			Remarks = @remarks
			--DocumentDetailsId = @documentDetailsId,
			--DocumentType = @documentType,
			--DivisionMasterId = @divisionMasterId
			WHERE  ParentItemConvertDetailsId = @itemConvertDetailsId	
			set @returnValue = @itemConvertDetailsId
			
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
				WHERE ItemConvertDetailsId = @documentDetailsId -- OR ParentItemConvertDetailsId = @itemConvertDetailsId
				IF @itemConvertDetailsId > 0
					Begin
						UPDATE ItemConvertDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
						WHERE ParentItemConvertDetailsId = @documentDetailsId				
					End
			END
		END

	RETURN @returnValue



	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END