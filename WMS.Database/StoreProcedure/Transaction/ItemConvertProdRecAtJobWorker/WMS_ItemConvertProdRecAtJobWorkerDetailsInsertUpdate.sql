USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertProdRecAtJobWorkerDetailsInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_ItemConvertProdRecAtJobWorkerDetailsInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertProdRecAtJobWorkerDetailsInsertUpdate 
* PURPOSE	: For insert the ItemConvertProdRecAtJobWorker records 
* REMARKS	: 
* CREATED ON: 13.09.2023
* AUTHOR	: NISARGI PATEL
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertProdRecAtJobWorkerDetailsInsertUpdate]
(
	@itemConvertProdRecAtJobWorkerDetailsId NUMERIC(18,0),
	@itemConvertProdRecAtJobWorkerId NUMERIC(18,0),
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
	DECLARE @itemConvertProdRecAtJobWorkerDetailsId1  NUMERIC(18,0) = 0
	IF NOT EXISTS (SELECT 1 FROM ItemConvertProdRecAtJobWorkerDetails WITH(NOLOCK) WHERE ItemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId)
	BEGIN

		INSERT INTO ItemConvertProdRecAtJobWorkerDetails 
		(
		ItemConvertProdRecAtJobWorkerId,
		ItemMasterId,
		Quantity,
		PendingQuantity,
		Unit,
		BatchNo,
		ReferanceBatchDetailsStockId,
		ReferanceType,
		TransactionType,
		ParentItemConvertProdRecAtJobWorkerDetailsId,
		Remarks,
		DocumentDetailsId,
		DocumentType,
		DivisionMasterId
		)
		VALUES
		(
		@itemConvertProdRecAtJobWorkerId,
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


		INSERT INTO ItemConvertProdRecAtJobWorkerDetails 
		(
		ItemConvertProdRecAtJobWorkerId,
		ItemMasterId,
		Quantity,
		PendingQuantity,
		Unit,
		BatchNo,
		ReferanceBatchDetailsStockId,
		ReferanceType,
		TransactionType,
		ParentItemConvertProdRecAtJobWorkerDetailsId,
		Remarks,
		DocumentDetailsId,
		DocumentType,
		DivisionMasterId
		)
		VALUES
		(
		@itemConvertProdRecAtJobWorkerId,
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
	UPDATE itemConvertProdRecAtJobWorkerDetails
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
			WHERE itemConvertProdRecAtJobWorkerDetailsId=@itemConvertProdRecAtJobWorkerDetailsId  	

		UPDATE itemConvertProdRecAtJobWorkerDetails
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
			WHERE  ParentItemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId	
			set @returnValue = @itemConvertProdRecAtJobWorkerDetailsId
			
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
			ELSE IF  @documentType = 'ItemConvertProdRecAtJobWorker'
			BEGIN
				UPDATE ItemConvertProdRecAtJobWorkerDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
				WHERE ItemConvertProdRecAtJobWorkerDetailsId = @documentDetailsId -- OR ParentItemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId
				IF @itemConvertProdRecAtJobWorkerDetailsId > 0
					Begin
						UPDATE ItemConvertProdRecAtJobWorkerDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
						WHERE ParentItemConvertProdRecAtJobWorkerDetailsId = @documentDetailsId				
					End
			END
		END

	RETURN @returnValue



	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END