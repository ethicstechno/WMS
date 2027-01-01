IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MaterialLoadingDetailsPalletLinkInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_MaterialLoadingDetailsPalletLinkInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_MaterialLoadingDetailsInsertUpdate 
* PURPOSE	: For insert the MaterialLoading records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_MaterialLoadingDetailsPalletLinkInsertUpdate
(
	@materialLoadingDetailsPalletLinkId NUMERIC(18,0),
	@materialLoadingDetailsId NUMERIC(18,0),
	@materialLoadingId NUMERIC(18,0),
	@palletMasterId NUMERIC(18,3),
	@locationMasterId NUMERIC(18,3),
	@documentDetailsId NUMERIC(18,3),
	@documentType VARCHAR(100),
	@referanceBatchDetailsStockId NUMERIC(18,0),
	@referanceType VARCHAR(100),
	@quantity NUMERIC(18,3),
	@lodingQty NUMERIC(18,3),
	@breakageQty NUMERIC(18,3),
	@preQuantity NUMERIC(18,3) = 0,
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
	DECLARE @effActionBy BIGINT = 0;
	
	--SET @quantity = (@lodingQty + @breakageQty)
	IF NOT EXISTS (SELECT 1 FROM MaterialLoadingDetailsPalletLink WITH(NOLOCK) WHERE MaterialLoadingDetailsPalletLinkId = @materialLoadingDetailsPalletLinkId)
	BEGIN
		INSERT INTO MaterialLoadingDetailsPalletLink 
		(
		MaterialLoadingDetailsId,
		MaterialLoadingId,
		PalletMasterId,
		LocationMasterId,
		DocumentDetailsId,
		DocumentType,
		ReferanceBatchDetailsStockId,
		ReferanceType,
		LodingQty,
		BreakageQty
		)
		VALUES
		(
		@materialLoadingDetailsId ,
		@materialLoadingId ,
		@palletMasterId ,
		@locationMasterId ,
		@documentDetailsId ,
		@documentType ,
		@referanceBatchDetailsStockId ,
		@referanceType ,
		@lodingQty,
		@breakageQty
		)

		SET @returnValue = @@IDENTITY
	
	END
	ELSE
	BEGIN
		DECLARE @parentDetailHistoryId BIGINT = NULL;
		SELECT @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM MaterialLoading ML WITH(NOLOCK)
		WHERE ML.MaterialLoadingId = @materialLoadingId;

		SELECT TOP 1 @parentDetailHistoryId = MLDH.MaterialLoadingDetailsHistoryId
		FROM MaterialLoadingDetailsHistory MLDH WITH(NOLOCK)
		INNER JOIN MaterialLoading ML WITH(NOLOCK)
			ON ML.MaterialLoadingId = MLDH.MaterialLoadingId
			AND ML.HistoryId = MLDH.MaterialLoadingHistoryId
		WHERE MLDH.MaterialLoadingDetailsId = @materialLoadingDetailsId
		ORDER BY MLDH.MaterialLoadingDetailsHistoryId DESC;

		INSERT INTO MaterialLoadingDetailsPalletLinkHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			MaterialLoadingDetailsPalletLinkId, MaterialLoadingDetailsId, MaterialLoadingId,
			PalletMasterId, LocationMasterId, DocumentDetailsId, DocumentType,
			ReferanceBatchDetailsStockId, ReferanceType, Quantity, LodingQty, BreakageQty,
			MaterialLoadingDetailsHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'UPDATE', @actionReason,
			MaterialLoadingDetailsPalletLinkId, MaterialLoadingDetailsId, MaterialLoadingId,
			PalletMasterId, LocationMasterId, DocumentDetailsId, DocumentType,
			ReferanceBatchDetailsStockId, ReferanceType, Quantity, LodingQty, BreakageQty,
			@parentDetailHistoryId
		FROM MaterialLoadingDetailsPalletLink WITH(NOLOCK)
		WHERE MaterialLoadingDetailsPalletLinkId = @materialLoadingDetailsPalletLinkId;

		UPDATE MaterialLoadingDetailsPalletLink
		SET
			MaterialLoadingDetailsId = @materialLoadingDetailsId,
			MaterialLoadingId = @materialLoadingId,
			PalletMasterId = @palletMasterId,
			LocationMasterId = @locationMasterId,
			DocumentDetailsId = @documentDetailsId,
			DocumentType = @documentType,
			ReferanceBatchDetailsStockId = @referanceBatchDetailsStockId,
			ReferanceType = @referanceType,
			LodingQty = @lodingQty,
			BreakageQty = @breakageQty

			WHERE MaterialLoadingDetailsPalletLinkId=@materialLoadingDetailsPalletLinkId 	 	

			set @returnValue = @materialLoadingDetailsPalletLinkId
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
			--	UPDATE StockReceiptDetails SET  pendingQuantity = (pendingQuantity + @preQuantity) - (@quantity)
			--	WHERE StockReceiptDetailsId = @documentDetailsId

			--	If (Select PendingQuantity From StockReceiptDetails where StockReceiptDetailsId=@documentDetailsId)<0
			--	Begin 
					
			--		RAISERROR('Pallet stock is used by other users please reselect it!',16,3);
				
			--	End				
				
			--END
			--ELSE IF @documentType = 'LocationTransfer'
			--BEGIN
			--	UPDATE LocationTransferDetails SET  pendingQuantity = (pendingQuantity + @preQuantity) - (@quantity)
			--	WHERE LocationTransferDetailsId = @documentDetailsId
				
			--	If (Select PendingQuantity From LocationTransferDetails where LocationTransferDetailsId=@documentDetailsId)<0
			--	Begin 
					
			--		RAISERROR('Pallet stock is used by other users please reselect it!',16,3);
				
			--	End				
				
			--END
			--ELSE IF  @documentType = 'PalletTransfer'
			--BEGIN
			--	UPDATE PalletTransferDetails SET  pendingQuantity = (pendingQuantity + @preQuantity) - (@quantity)
			--	WHERE PalletTransferDetailsId = @documentDetailsId
				
			--	If (Select PendingQuantity From PalletTransferDetails where PalletTransferDetailsId=@documentDetailsId)<0
			--	Begin 
					
			--		RAISERROR('Pallet stock is used by other users please reselect it!',16,3);
				
			--	End
				
			--END
			--ELSE IF  @documentType = 'ItemConvert'
			--BEGIN
			--	UPDATE ItemConvertDetails SET  pendingQuantity = (pendingQuantity + @preQuantity) - (@quantity)
			--	WHERE ItemConvertDetailsId = @documentDetailsId OR ParentItemConvertDetailsId = @documentDetailsId
				
			--	If (Select PendingQuantity From ItemConvertDetails where ItemConvertDetailsId=@documentDetailsId)<0
			--	Begin 
					
			--		RAISERROR('Pallet stock is used by other users please reselect it!',16,3);
				
			--	End
				
			--END
		END

	RETURN @returnValue



	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO