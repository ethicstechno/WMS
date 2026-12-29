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
	@returnValue NUMERIC(18,0) OUT,
	@actionByUserMasterId BIGINT = NULL,
	@actionReason VARCHAR(1000) = NULL
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @parentHistoryId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;
	
	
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
		SELECT @parentHistoryId = LT.HistoryId,
		       @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM LocationTransfer LT WITH(NOLOCK)
		WHERE LT.LocationTransferId = @locationTransferId;

		INSERT INTO LocationTransferDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			LocationTransferDetailsId, LocationTransferId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DocumentDetailsId, DocumentType, DivisionMasterId, LocationTransferHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'UPDATE', @actionReason,
			LocationTransferDetailsId, LocationTransferId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DocumentDetailsId, DocumentType, DivisionMasterId, @parentHistoryId
		FROM LocationTransferDetails WITH(NOLOCK)
		WHERE LocationTransferDetailsId = @locationTransferDetailsId;

		UPDATE LocationTransferDetails
		SET
			LocationTransferId = @locationTransferId,
			ItemMasterId = @itemMasterId,
			Quantity = @quantity,
			PendingQuantity = @quantity - (quantity - PendingQuantity),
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
			
			IF  @documentType = 'ItemConvertProdRecAtJobWorker'
			BEGIN
				UPDATE ItemConvertProdRecAtJobWorkerDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
				WHERE ItemConvertProdRecAtJobWorkerDetailsId = @documentDetailsId 
				OR ParentItemConvertProdRecAtJobWorkerDetailsId = @documentDetailsId				
				
				IF (SELECT PendingQuantity From ItemConvertProdRecAtJobWorkerDetails where ItemConvertProdRecAtJobWorkerDetailsId=@documentDetailsId)<0
				BEGIN 					
					RAISERROR('Pallet stock is used by other users please reselect it!',16,3);				
				END

			END
			ELSE IF  @documentType = 'ItemConvert'
			BEGIN
				UPDATE ItemConvertDetails SET  pendingQuantity = (pendingQuantity + @preQuantity) - (@quantity)
				WHERE ItemConvertDetailsId = @documentDetailsId OR ParentItemConvertDetailsId = @documentDetailsId
				
				IF (SELECT PendingQuantity From ItemConvertDetails where ItemConvertDetailsId=@documentDetailsId)<0
				BEGIN 					
					RAISERROR('Pallet stock is used by other users please reselect it!',16,3);				
				END
			END
			ELSE
			BEGIN
				IF @documentType<>'' ---CHANGE BY NISARGI 09102023
				BEGIN

					DECLARE @sqlString NVARCHAR(max) =''
					SET @sqlString = '
					UPDATE  '+@documentType+'Details 
					SET PendingQuantity = (PendingQuantity + ' + CONVERT(VARCHAR(18), @preQuantity) + ') - ' + CONVERT(VARCHAR(18), @quantity) + '
					WHERE '+@documentType+'DetailsId =' + CONVERT(VARCHAR(18), @documentDetailsId)
					
					EXEC (@sqlString)

					DECLARE @tmpPndQty DECIMAL(18,3) = 0			
					DECLARE @XX INT = 0

					SET @sqlString = 'Select @tmpPndQty = PendingQuantity From ' +@documentType+'Details where ' + @documentType + 'DetailsId =' + CONVERT(VARCHAR(18), @documentDetailsId)

					EXEC sp_executesql @sqlString, N'@tmpPndQty int out', @tmpPndQty OUT

					IF(@tmpPndQty)<0
					BEGIN 					
						RAISERROR('stock is used by other users please reselect it!',16,3);				
					END	
				END
			END
			--IF @documentType = 'StockReceipt'
			--BEGIN
			--	UPDATE StockReceiptDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
			--	WHERE StockReceiptDetailsId = @documentDetailsId
			--END
			--ELSE IF @documentType = 'LocationTransfer'
			--BEGIN
			--	UPDATE LocationTransferDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
			--	WHERE LocationTransferDetailsId = @documentDetailsId
			--END
			--ELSE IF  @documentType = 'PalletTransfer'
			--BEGIN
			--	UPDATE PalletTransferDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
			--	WHERE PalletTransferDetailsId = @documentDetailsId
			--END
			--ELSE IF  @documentType = 'ItemConvert'
			--BEGIN
			--	UPDATE ItemConvertDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
			--	WHERE ItemConvertDetailsId = @documentDetailsId OR ParentItemConvertDetailsId = @documentDetailsId
			--END
		END

	RETURN @returnValue



	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO