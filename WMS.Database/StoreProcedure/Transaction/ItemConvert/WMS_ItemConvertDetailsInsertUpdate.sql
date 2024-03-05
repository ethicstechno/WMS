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
	@palletMasterId NUMERIC(18,0),
	@locationMasterId NUMERIC(18,0),
	@toPalletMasterId NUMERIC(18,0),
	@toLocationMasterId NUMERIC(18,0),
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
	DECLARE @inwardPreviousQty Decimal(18, 3) = 0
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
			DivisionMasterId,
			FromPalletMasterId,
			FromLocationMasterId,
			ToPalletMasterId,
			ToLocationMasterId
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
			@divisionMasterId,
			@palletMasterId,
			@locationMasterId,
			@toPalletMasterId,
			@toLocationMasterId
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
			DivisionMasterId,
			FromPalletMasterId,
			FromLocationMasterId,
			ToPalletMasterId,
			ToLocationMasterId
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
			@divisionMasterId,
			@palletMasterId,
			@locationMasterId,
			@toPalletMasterId,
			@toLocationMasterId
		)
		SET @InwardId = @@IDENTITY

		EXEC @return_value = [WMS_MunimStockTransferInsertUpdate]
		@referanceType = @referanceType,
		@referanceBatchDetailsStockId = @referanceBatchDetailsStockId,
		@itemConvertId = @itemConvertId,
		@itemConvertDetailsId = @itemConvertDetailsId,
		@itemMasterIdInward = @toItemMasterId,
		@itemMasterIdOutaward = @itemMasterId,
		@quantity = @quantity,
		@inwardQuantity = @inwardQuantity,
		@previousQuantity = @preQuantity,
		@unit = @unit,
		@inwardUnit =@inwardUnit,
		@batchNo = @batchNo,
		@inwardBatchNo = @inwardBatchNo,
		@divisionMasterId =@divisionMasterId,
		@remarks = @remarks,
		@inwardId = @InwardId,
		@inwardPreviousQty = @inwardPreviousQty

		UPDATE ItemConvertDetails SET ReferanceBatchDetailsStockId = @return_value, ReferanceType ='StockTransfer'
		WHERE ItemConvertDetailsId = @InwardId

	END
	ELSE
	BEGIN
	--print 'else';
	
		SELECT @InwardId = itemConvertDetailsId,@inwardPreviousQty = Quantity 
		FROM itemConvertDetails
		WHERE  ParentItemConvertDetailsId = @itemConvertDetailsId

		UPDATE itemConvertDetails
		SET
			Quantity = @quantity,
			PendingQuantity = @quantity - (quantity - PendingQuantity),
			Unit= @unit,
			BatchNo = @batchNo,
			ReferanceBatchDetailsStockId = @referanceBatchDetailsStockId,
			ReferanceType = @referanceType,
			Remarks = @remarks,
			FromPalletMasterId = @palletMasterId,
			FromLocationMasterId = @locationMasterId,
			ToPalletMasterId = @toPalletMasterId,
			ToLocationMasterId = @toLocationMasterId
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
			--ReferanceBatchDetailsStockId = @iReferanceBatchDetailsStockId,
			ReferanceType = 'StockTransfer',			-- @referanceType,
			Remarks = @remarks,
			FromPalletMasterId = @palletMasterId,
			FromLocationMasterId = @locationMasterId,
			ToPalletMasterId = @toPalletMasterId,
			ToLocationMasterId = @toLocationMasterId
			--DocumentDetailsId = @documentDetailsId,
			--DocumentType = @documentType,
			--DivisionMasterId = @divisionMasterId
			WHERE  ParentItemConvertDetailsId = @itemConvertDetailsId	
			set @returnValue = @itemConvertDetailsId

			EXEC @return_value = [WMS_MunimStockTransferInsertUpdate]
			@referanceType = @referanceType,
			@referanceBatchDetailsStockId = @referanceBatchDetailsStockId,
			@itemConvertId = @itemConvertId,
			@itemConvertDetailsId = @itemConvertDetailsId,
			@itemMasterIdInward = @toItemMasterId,
			@itemMasterIdOutaward = @itemMasterId,
			@quantity = @quantity,
			@inwardQuantity = @inwardQuantity,
			@previousQuantity = @preQuantity,
			@unit = @unit,
			@inwardUnit =@inwardUnit,
			@batchNo = @batchNo,
			@inwardBatchNo = @inwardBatchNo,
			@divisionMasterId =@divisionMasterId,
			@remarks = @remarks,
			@inwardId = @InwardId,
			@inwardPreviousQty = @inwardPreviousQty
			
	END
	
		IF @returnValue > 0
		BEGIN  
			IF  @documentType = 'ItemConvert'
			BEGIN
				UPDATE ItemConvertDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
				WHERE ItemConvertDetailsId = @documentDetailsId -- OR ParentItemConvertDetailsId = @itemConvertDetailsId
				IF @itemConvertDetailsId > 0
					Begin
						UPDATE ItemConvertDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
						WHERE ParentItemConvertDetailsId = @documentDetailsId				
					End
				IF (SELECT PendingQuantity From ItemConvertDetails where ItemConvertDetailsId=@documentDetailsId)<0
				BEGIN 					
					RAISERROR('Pallet stock is used by other users please reselect it!',16,3);				
				END
			END
			ELSE  IF  @documentType = 'ItemConvertProdRecAtJobWorker'
			BEGIN
				UPDATE ItemConvertProdRecAtJobWorkerDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
				WHERE ItemConvertProdRecAtJobWorkerDetailsId = @documentDetailsId 
				OR ParentItemConvertProdRecAtJobWorkerDetailsId = @documentDetailsId				
				
				IF (SELECT PendingQuantity From ItemConvertProdRecAtJobWorkerDetails where ItemConvertProdRecAtJobWorkerDetailsId=@documentDetailsId)<0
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
					--PRINT @sqlString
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
		END

	RETURN @returnValue



	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END