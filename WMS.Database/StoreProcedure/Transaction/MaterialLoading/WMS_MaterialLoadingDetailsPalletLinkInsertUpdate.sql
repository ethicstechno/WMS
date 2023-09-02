USE [WMS]
GO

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
	@returnValue NUMERIC(18,0) OUT
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	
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
			IF @documentType = 'StockReceipt'
			BEGIN
				UPDATE StockReceiptDetails SET  pendingQuantity = (pendingQuantity + @preQuantity) - (@quantity)
				WHERE StockReceiptDetailsId = @documentDetailsId

				If (Select PendingQuantity From StockReceiptDetails where StockReceiptDetailsId=@documentDetailsId)<0
				Begin 
					
					RAISERROR('Pallet stock is used by other users please reselect it!',16,3);
				
				End				
				
			END
			ELSE IF @documentType = 'LocationTransfer'
			BEGIN
				UPDATE LocationTransferDetails SET  pendingQuantity = (pendingQuantity + @preQuantity) - (@quantity)
				WHERE LocationTransferDetailsId = @documentDetailsId
				
				If (Select PendingQuantity From LocationTransferDetails where LocationTransferDetailsId=@documentDetailsId)<0
				Begin 
					
					RAISERROR('Pallet stock is used by other users please reselect it!',16,3);
				
				End				
				
			END
			ELSE IF  @documentType = 'PalletTransfer'
			BEGIN
				UPDATE PalletTransferDetails SET  pendingQuantity = (pendingQuantity + @preQuantity) - (@quantity)
				WHERE PalletTransferDetailsId = @documentDetailsId
				
				If (Select PendingQuantity From PalletTransferDetails where PalletTransferDetailsId=@documentDetailsId)<0
				Begin 
					
					RAISERROR('Pallet stock is used by other users please reselect it!',16,3);
				
				End
				
			END
			ELSE IF  @documentType = 'ItemConvert'
			BEGIN
				UPDATE ItemConvertDetails SET  pendingQuantity = (pendingQuantity + @preQuantity) - (@quantity)
				WHERE ItemConvertDetailsId = @documentDetailsId OR ParentItemConvertDetailsId = @documentDetailsId
				
				If (Select PendingQuantity From ItemConvertDetails where ItemConvertDetailsId=@documentDetailsId)<0
				Begin 
					
					RAISERROR('Pallet stock is used by other users please reselect it!',16,3);
				
				End
				
			END
		END

	RETURN @returnValue



	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END