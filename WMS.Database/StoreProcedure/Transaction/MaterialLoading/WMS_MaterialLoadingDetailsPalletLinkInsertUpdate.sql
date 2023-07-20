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
	@documentType NUMERIC(18,3),
	@referanceBatchDetailsStockId NUMERIC(18,0),
	@referanceType VARCHAR(100),
	@quantity NUMERIC(18,3),
	@returnValue NUMERIC(18,0) OUT
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	
	
	IF NOT EXISTS (SELECT 1 FROM MaterialLoadingDetailsPalletLink WITH(NOLOCK) WHERE @materialLoadingDetailsPalletLinkId = @materialLoadingDetailsPalletLinkId)
	BEGIN
		INSERT INTO MaterialLoadingDetailsPalletLink 
		(
		MaterialLoadingDetailsPalletLinkId,
		MaterialLoadingDetailsId,
		MaterialLoadingId,
		PalletMasterId,
		LocationMasterId,
		DocumentDetailsId,
		DocumentType,
		ReferanceBatchDetailsStockId,
		ReferanceType,
		Quantity
		)
		VALUES
		(
		@materialLoadingDetailsPalletLinkId ,
		@materialLoadingDetailsId ,
		@materialLoadingId ,
		@palletMasterId ,
		@locationMasterId ,
		@documentDetailsId ,
		@documentType ,
		@referanceBatchDetailsStockId ,
		@referanceType ,
		@quantity 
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
			Quantity = @quantity


			WHERE @materialLoadingDetailsPalletLinkId=@materialLoadingDetailsPalletLinkId 	 	

			set @returnValue = @materialLoadingDetailsPalletLinkId
	END
	
		--IF @returnValue > 0
		--BEGIN  
		--	IF @documentType = 'StockReceipt'
		--	BEGIN
		--		UPDATE StockReceiptDetails SET  pendingQuantity = (pendingQuantity + @preQuantity) - (@lodingQty + @breakageQty)
		--		WHERE StockReceiptDetailsId = @documentDetailsId
		--	END
		--	ELSE IF @documentType = 'LocationTransfer'
		--	BEGIN
		--		UPDATE LocationTransferDetails SET  pendingQuantity = (pendingQuantity + @preQuantity) - (@lodingQty + @breakageQty)
		--		WHERE LocationTransferDetailsId = @documentDetailsId
		--	END
		--	ELSE IF  @documentType = 'PalletTransfer'
		--	BEGIN
		--		UPDATE PalletTransferDetails SET  pendingQuantity = (pendingQuantity + @preQuantity) - (@lodingQty + @breakageQty)
		--		WHERE PalletTransferDetailsId = @documentDetailsId
		--	END
		--	ELSE IF  @documentType = 'ItemConvert'
		--	BEGIN
		--		UPDATE ItemConvertDetails SET  pendingQuantity = (pendingQuantity + @preQuantity) - (@lodingQty + @breakageQty)
		--		WHERE ItemConvertDetailsId = @documentDetailsId OR ParentItemConvertDetailsId = @documentDetailsId
		--	END
		--END

	RETURN @returnValue



	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END