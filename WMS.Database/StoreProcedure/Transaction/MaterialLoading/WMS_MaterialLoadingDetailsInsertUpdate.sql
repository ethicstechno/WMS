USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MaterialLoadingDetailsInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_MaterialLoadingDetailsInsertUpdate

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

CREATE PROCEDURE [WMS_MaterialLoadingDetailsInsertUpdate]
(
	@materialLoadingDetailsId NUMERIC(18,0),
	@materialLoadingId NUMERIC(18,0),
	@itemMasterId NUMERIC(18,0),
	@quantity NUMERIC(18,3),
	@lodingQty NUMERIC(18,3),
	@breakageQty NUMERIC(18,3),
	@preQuantity NUMERIC(18,3),
	@pendingQuantity NUMERIC(18,3),
	@unit VARCHAR(10),
	@batchNo VARCHAR(10),
	@palletMasterId NUMERIC(18,3),--
	@locationMasterId NUMERIC(18,3),--
	@referanceBatchDetailsStockId  NUMERIC(18,0),
	@referanceType VARCHAR(100),
	@remarks  VARCHAR(250),
	@documentDetailsId NUMERIC(18,0),--
	@documentType VARCHAR(100),--
	@salesAdviceDetailsCalculationId NUMERIC(18,0),
	@divisionMasterId NUMERIC(18,0),--
	@returnValue NUMERIC(18,0) OUT
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	
	
	IF NOT EXISTS (SELECT 1 FROM MaterialLoadingDetails WITH(NOLOCK) WHERE MaterialLoadingDetailsId = @materialLoadingDetailsId)
	BEGIN
		INSERT INTO MaterialLoadingDetails 
		(
		MaterialLoadingId,
		ItemMasterId,
		Quantity,
		LodingQty,
		BreakageQty,
		PendingQuantity,
		Unit,
		BatchNo,
		PalletMasterId,
		LocationMasterId,
		ReferanceBatchDetailsStockId,
		ReferanceType,
		Remarks,
		DocumentDetailsId,
		DocumentType,
		SalesAdviceDetailsCalculationId,
		DivisionMasterId
		)
		VALUES
		(
		@materialLoadingId,
		@itemMasterId,
		@quantity,
		@lodingQty,
		@breakageQty,
		@quantity,
		@unit,
		@batchNo,
		@palletMasterId,
		@locationMasterId,
		@referanceBatchDetailsStockId,
		@referanceType,
		@remarks,
		@documentDetailsId,
		@documentType,
		@salesAdviceDetailsCalculationId,
		@divisionMasterId
		)

		SET @returnValue = @@IDENTITY
	
	END
	ELSE
	BEGIN

		UPDATE materialLoadingDetails
		SET
			MaterialLoadingId = @materialLoadingId,
			ItemMasterId = @itemMasterId,
			Quantity = @quantity,
			LodingQty = @lodingQty,
			BreakageQty = @breakageQty,
			PendingQuantity = @quantity - (quantity - PendingQuantity),
			Unit= @unit,
			BatchNo = @batchNo,
			PalletMasterId = @palletMasterId,
			LocationMasterId = @locationMasterId,
			ReferanceBatchDetailsStockId = @referanceBatchDetailsStockId,
			ReferanceType = @referanceType,
			Remarks = @remarks,
			DocumentDetailsId = @documentDetailsId,
			DocumentType = @documentType,
			SalesAdviceDetailsCalculationId = @salesAdviceDetailsCalculationId,
			DivisionMasterId = @divisionMasterId
			WHERE materialLoadingDetailsId=@materialLoadingDetailsId 	 	

			set @returnValue = @materialLoadingDetailsId
	END
	
		IF @returnValue > 0
		BEGIN  
			IF @documentType = 'StockReceipt'
			BEGIN
				UPDATE StockReceiptDetails SET  pendingQuantity = (pendingQuantity + @preQuantity) - (@lodingQty + @breakageQty)
				WHERE StockReceiptDetailsId = @documentDetailsId
			END
			ELSE IF @documentType = 'LocationTransfer'
			BEGIN
				UPDATE LocationTransferDetails SET  pendingQuantity = (pendingQuantity + @preQuantity) - (@lodingQty + @breakageQty)
				WHERE LocationTransferDetailsId = @documentDetailsId
			END
			ELSE IF  @documentType = 'PalletTransfer'
			BEGIN
				UPDATE PalletTransferDetails SET  pendingQuantity = (pendingQuantity + @preQuantity) - (@lodingQty + @breakageQty)
				WHERE PalletTransferDetailsId = @documentDetailsId
			END
			ELSE IF  @documentType = 'ItemConvert'
			BEGIN
				UPDATE ItemConvertDetails SET  pendingQuantity = (pendingQuantity + @preQuantity) - (@lodingQty + @breakageQty)
				WHERE ItemConvertDetailsId = @documentDetailsId OR ParentItemConvertDetailsId = @documentDetailsId
			END
		END

	RETURN @returnValue



	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END