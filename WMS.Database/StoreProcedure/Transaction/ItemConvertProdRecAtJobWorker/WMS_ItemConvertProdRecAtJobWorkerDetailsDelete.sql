USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertProdRecAtJobWorkerDetailsDelete')
BEGIN
	DROP PROCEDURE WMS_ItemConvertProdRecAtJobWorkerDetailsDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertProdRecAtJobWorkerDetailsDelete  14,0
* PURPOSE	: For delete the user records 
* REMARKS	: 
* CREATED ON: 13.09.2023
* AUTHOR	: NISARGI PATEL
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertProdRecAtJobWorkerDetailsDelete]
(
	@itemConvertProdRecAtJobWorkerDetailsId NUMERIC(18,0),
	@returnValue bit OUT
)
WITH ENCRYPTION
AS
BEGIN

	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @documentType VARCHAR(50);
	DECLARE @documentDetailsId NUMERIC(18,0);
	DECLARE @sqlString NVARCHAR(max) =''
	DECLARE @inStockTransferBatchDetailsStockId DECIMAL(18,0) = 0
	DECLARE @outStockTransferBatchDetailsStockId DECIMAL(18,0) = 0
	DECLARE @outReferanceType varchar(100)
	DECLARE @outQuantity DECIMAL(18,3) = 0
	DECLARE @mstockTransferDetailsId DECIMAL(18,0) = 0
	DECLARE @mStockTransferBatchDetailsId DECIMAL(18,0) = 0

	IF EXISTS (SELECT 1 FROM ItemConvertProdRecAtJobWorkerDetails  WITH(NOLOCK) WHERE ItemConvertProdRecAtJobWorkerDetailsId =@itemConvertProdRecAtJobWorkerDetailsId)
	BEGIN
		/*
		SELECT @inStockTransferBatchDetailsStockId = 
		ReferanceBatchDetailsStockId FROM ItemConvertProdRecAtJobWorkerDetails 
		WHERE ItemConvertProdRecAtJobWorkerDetailsId=@itemConvertProdRecAtJobWorkerDetailsId AND TransactionType = 'I'
		*/
		SELECT @inStockTransferBatchDetailsStockId = ReferanceBatchDetailsStockId
		FROM ItemConvertProdRecAtJobWorkerDetails
		Where ParentItemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId
		AND TransactionType = 'I'

		SELECT @outStockTransferBatchDetailsStockId = ReferanceBatchDetailsStockId 
		,@outReferanceType = ReferanceType
		,@outQuantity = Quantity
		,@documentType = DocumentType
		,@documentDetailsId = DocumentDetailsId
		FROM ItemConvertProdRecAtJobWorkerDetails 
		WHERE ItemConvertProdRecAtJobWorkerDetailsId=@itemConvertProdRecAtJobWorkerDetailsId AND TransactionType = 'O'
		
		SELECT 
		@mStockTransferBatchDetailsId = M2SRBDS.StockTransferBatchDetailsId
		FROM Munim003.dbo.StockTransferBatchDetailsStock AS M2SRBDS 
		WHERE M2SRBDS.StockTransferBatchDetailsStockId = @inStockTransferBatchDetailsStockId
			
		SELECT 
		@mStockTransferDetailsId = M2SRBD.StockTransferDetailsId
		FROM Munim003.dbo.StockTransferBatchDetails AS M2SRBD				
		WHERE M2SRBD.StockTransferBatchDetailsID = @mStockTransferBatchDetailsId

		--SELECT @mstockTransferDetailsId
		
		IF @inStockTransferBatchDetailsStockId > 0 and @outStockTransferBatchDetailsStockId > 0
		BEGIN						
			-- Update availableQty in Munim  StockReceipt/StockTransfer 
			SET @sqlString = 
			'UPDATE Munim003.dbo.' + @outReferanceType + 'BatchDetailsStock
			SET AvailableQuantity = (AvailableQuantity + ' + convert(varchar(50), @outQuantity) + ' )
			WHERE ' + + @outReferanceType + 'BatchDetailsStockId = ' + Convert(varchar(50), @outStockTransferBatchDetailsStockId)

			Print (@sqlString)
			Exec  (@sqlString)
			-- Delete From Munim  StockTransfer 
			DELETE FROM Munim003..StockTransferBatchDetailsStock WHERE StockTransferDetailsId = @mstockTransferDetailsId
			DELETE FROM Munim003..StockTransferBatchDetailsUDF WHERE StockTransferDetailsId = @mstockTransferDetailsId
			DELETE FROM Munim003..StockTransferBatchDetails WHERE StockTransferDetailsId = @mstockTransferDetailsId
			DELETE FROM Munim003..StockTransferDetailsUDF WHERE StockTransferDetailsId = @mstockTransferDetailsId
			DELETE FROM Munim003..StockTransferDetails WHERE StockTransferDetailsId = @mstockTransferDetailsId
		END
		-- Update PendingQty in WMS ( From DocumentType & ID )
			SET @sqlString = '
			UPDATE TD SET 
			TD.PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
			FROM '+@documentType+'Details TD
			INNER JOIN ItemConvertProdRecAtJobWorkerDetails LTD
			ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
			WHERE LTD.ItemConvertProdRecAtJobWorkerDetailsId =' + CONVERT(VARCHAR(18), @itemConvertProdRecAtJobWorkerDetailsId)
			PRINT @sqlString
			EXEC (@sqlString)

		-- Delete From WMS ItemConvertProdRecAtJobWorkerDetails
		DELETE FROM ItemConvertProdRecAtJobWorkerDetails where ItemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId OR ParentItemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END