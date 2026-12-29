IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertDetailsDelete')
BEGIN
	DROP PROCEDURE WMS_ItemConvertDetailsDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertDetailsDelete  14,0
* PURPOSE	: For delete the user records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertDetailsDelete]
(
	@itemConvertDetailsId NUMERIC(18,0),
	@returnValue bit OUT,
	@actionByUserMasterId BIGINT = NULL,
	@actionReason VARCHAR(1000) = NULL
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
	DECLARE @parentHistoryId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM ItemConvertDetails  WITH(NOLOCK) WHERE ItemConvertDetailsId =@itemConvertDetailsId)
	BEGIN
		SELECT @parentHistoryId = IC.HistoryId,
		       @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM ItemConvertDetails ICD WITH(NOLOCK)
		LEFT JOIN ItemConvert IC WITH(NOLOCK) ON IC.ItemConvertId = ICD.ItemConvertId
		WHERE ICD.ItemConvertDetailsId = @itemConvertDetailsId;

		INSERT INTO ItemConvertDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			ItemConvertDetailsId, ItemConvertId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, TransactionType,
			ParentItemConvertDetailsId, Remarks, DocumentDetailsId, DocumentType, DivisionMasterId,
			FromPalletMasterId, FromLocationMasterId, ToPalletMasterId, ToLocationMasterId,
			ItemConvertHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			ItemConvertDetailsId, ItemConvertId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, TransactionType,
			ParentItemConvertDetailsId, Remarks, DocumentDetailsId, DocumentType, DivisionMasterId,
			FromPalletMasterId, FromLocationMasterId, ToPalletMasterId, ToLocationMasterId,
			@parentHistoryId
		FROM ItemConvertDetails WITH(NOLOCK)
		WHERE ItemConvertDetailsId = @itemConvertDetailsId OR ParentItemConvertDetailsId = @itemConvertDetailsId;
		/*
		SELECT @inStockTransferBatchDetailsStockId = 
		ReferanceBatchDetailsStockId FROM ItemConvertDetails 
		WHERE ItemConvertDetailsId=@itemConvertDetailsId AND TransactionType = 'I'
		*/
		SELECT @inStockTransferBatchDetailsStockId = ReferanceBatchDetailsStockId
		FROM ItemConvertDetails
		Where ParentItemConvertDetailsId = @itemConvertDetailsId
		AND TransactionType = 'I'

		SELECT @outStockTransferBatchDetailsStockId = ReferanceBatchDetailsStockId 
		,@outReferanceType = ReferanceType
		,@outQuantity = Quantity
		,@documentType = DocumentType
		,@documentDetailsId = DocumentDetailsId
		FROM ItemConvertDetails 
		WHERE ItemConvertDetailsId=@itemConvertDetailsId AND TransactionType = 'O'
				
		SELECT 
		@mStockTransferBatchDetailsId = M2SRBDS.StockTransferBatchDetailsId
		FROM Munim003.dbo.StockTransferBatchDetailsStock AS M2SRBDS 
		WHERE M2SRBDS.StockTransferBatchDetailsStockId = @inStockTransferBatchDetailsStockId
			
		SELECT 
		@mStockTransferDetailsId = M2SRBD.StockTransferDetailsId
		FROM Munim003.dbo.StockTransferBatchDetails AS M2SRBD				
		WHERE M2SRBD.StockTransferBatchDetailsID = @mStockTransferBatchDetailsId


		SELECT 
		Distinct
		ICD.StockTransferDetailsId
		Into #TempId
		FROM Munim003.dbo.StockTransferDetails ICD
		WHERE StockTransferDetailsId = @mStockTransferDetailsId OR ReferenceStockTransferDetailsId = @mStockTransferDetailsId
		--SELECT @mstockTransferDetailsId

		IF @inStockTransferBatchDetailsStockId > 0 and @outStockTransferBatchDetailsStockId > 0
		BEGIN						
			-- Update availableQty in Munim  StockReceipt/StockTransfer 
			SET @sqlString = 
			'UPDATE Munim003.dbo.' + @outReferanceType + 'BatchDetailsStock
			SET AvailableQuantity = (AvailableQuantity + ' + convert(varchar(50), @outQuantity) + ' )
			WHERE ' + + @outReferanceType + 'BatchDetailsStockId = ' + Convert(varchar(50), @outStockTransferBatchDetailsStockId)

			
			Exec  (@sqlString)
			-- Delete From Munim  StockTransfer 
			DELETE FROM Munim003..StockTransferBatchDetailsStock WHERE StockTransferDetailsId IN (SELECT StockTransferDetailsId FROM #TempId)
			DELETE FROM Munim003..StockTransferBatchDetailsUDF WHERE StockTransferDetailsId  IN (SELECT StockTransferDetailsId FROM #TempId)
			DELETE FROM Munim003..StockTransferBatchDetails WHERE StockTransferDetailsId  IN (SELECT StockTransferDetailsId FROM #TempId)
			DELETE FROM Munim003..StockTransferDetailsUDF WHERE StockTransferDetailsId  IN (SELECT StockTransferDetailsId FROM #TempId)
			DELETE FROM Munim003..StockTransferDetails WHERE StockTransferDetailsId  IN (SELECT StockTransferDetailsId FROM #TempId)
		END
		-- Update PendingQty in WMS ( From DocumentType & ID )
		IF LEN(@documentType)>0 -- CHANGE BY NISARGI 09102023
		BEGIN
			SET @sqlString = '
			UPDATE TD SET 
			TD.PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
			FROM '+@documentType+'Details TD
			INNER JOIN ItemConvertDetails LTD
			ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
			WHERE LTD.ItemConvertDetailsId =' + CONVERT(VARCHAR(18), @itemConvertDetailsId)
		
			EXEC (@sqlString)
		END
		-- Delete From WMS ItemConvertDetails
		DELETE FROM ItemConvertDetails where ItemConvertDetailsId = @itemConvertDetailsId OR ParentItemConvertDetailsId = @itemConvertDetailsId
		SET @returnValue=1
	END
	RETURN @returnValue

	DROP TABLE #TempId

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO