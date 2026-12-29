IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertProdRecAtJobWorkerDetailsDelete')
BEGIN
	DROP PROCEDURE WMS_ItemConvertProdRecAtJobWorkerDetailsDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertProdRecAtJobWorkerDetailsDelete  14,0
* PURPOSE	: For delete the user records 
* REMARKS	: 
* CREATED ON: 13.09.2023 -- HV/18.09.2023
* AUTHOR	: NISARGI PATEL
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertProdRecAtJobWorkerDetailsDelete]
(
	@itemConvertProdRecAtJobWorkerDetailsId NUMERIC(18,0),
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
	DECLARE @inProdRecAtJobWorkerBatchDetailsStockId DECIMAL(18,0) = 0
	DECLARE @outProdRecAtJobWorkerBatchDetailsStockId DECIMAL(18,0) = 0
	DECLARE @outReferanceType varchar(100)
	DECLARE @outQuantity DECIMAL(18,3) = 0
	DECLARE @mProdRecAtJobWorkerDetailsId DECIMAL(18,0) = 0
	DECLARE @mProdRecAtJobWorkerBatchDetailsId DECIMAL(18,0) = 0
	DECLARE @parentHistoryId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM ItemConvertProdRecAtJobWorkerDetails  WITH(NOLOCK) WHERE ItemConvertProdRecAtJobWorkerDetailsId =@itemConvertProdRecAtJobWorkerDetailsId)
	BEGIN
		SELECT @parentHistoryId = ICP.HistoryId,
		       @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM ItemConvertProdRecAtJobWorkerDetails ICPD WITH(NOLOCK)
		LEFT JOIN ItemConvertProdRecAtJobWorker ICP WITH(NOLOCK) ON ICP.ItemConvertProdRecAtJobWorkerId = ICPD.ItemConvertProdRecAtJobWorkerId
		WHERE ICPD.ItemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId;

		INSERT INTO ItemConvertProdRecAtJobWorkerDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			ItemConvertProdRecAtJobWorkerDetailsId, ItemConvertProdRecAtJobWorkerId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, TransactionType,
			ParentItemConvertProdRecAtJobWorkerDetailsId, Remarks, DocumentDetailsId, DocumentType, DivisionMasterId,
			FromPalletMasterId, FromLocationMasterId, ToPalletMasterId, ToLocationMasterId,
			ItemConvertProdRecAtJobWorkerHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			ItemConvertProdRecAtJobWorkerDetailsId, ItemConvertProdRecAtJobWorkerId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, TransactionType,
			ParentItemConvertProdRecAtJobWorkerDetailsId, Remarks, DocumentDetailsId, DocumentType, DivisionMasterId,
			FromPalletMasterId, FromLocationMasterId, ToPalletMasterId, ToLocationMasterId,
			@parentHistoryId
		FROM ItemConvertProdRecAtJobWorkerDetails WITH(NOLOCK)
		WHERE ItemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId OR ParentItemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId;
		/*
		SELECT @inProdRecAtJobWorkerBatchDetailsStockId = 
		ReferanceBatchDetailsStockId FROM ItemConvertProdRecAtJobWorkerDetails 
		WHERE ItemConvertProdRecAtJobWorkerDetailsId=@itemConvertProdRecAtJobWorkerDetailsId AND TransactionType = 'I'
		*/
		SELECT @inProdRecAtJobWorkerBatchDetailsStockId = ReferanceBatchDetailsStockId
		FROM ItemConvertProdRecAtJobWorkerDetails
		Where ParentItemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId
		AND TransactionType = 'I'

		SELECT @outProdRecAtJobWorkerBatchDetailsStockId = ReferanceBatchDetailsStockId 
		,@outReferanceType = ReferanceType
		,@outQuantity = Quantity
		,@documentType = DocumentType
		,@documentDetailsId = DocumentDetailsId
		FROM ItemConvertProdRecAtJobWorkerDetails 
		WHERE ItemConvertProdRecAtJobWorkerDetailsId=@itemConvertProdRecAtJobWorkerDetailsId AND TransactionType = 'O'
		
		SELECT 
		@mProdRecAtJobWorkerBatchDetailsId = PRJWBDS.ProdRecAtJobWorkerBatchDetailsId
		FROM Munim003.dbo.ProdRecAtJobWorkerBatchDetailsStock AS PRJWBDS 
		WHERE PRJWBDS.ProdRecAtJobWorkerBatchDetailsStockId = @inProdRecAtJobWorkerBatchDetailsStockId
			
		SELECT 
		@mProdRecAtJobWorkerDetailsId = PRJWBD.ProdRecAtJobWorkerDetailsId
		FROM Munim003.dbo.ProdRecAtJobWorkerBatchDetails AS PRJWBD				
		WHERE PRJWBD.ProdRecAtJobWorkerBatchDetailsID = @mProdRecAtJobWorkerBatchDetailsId

		--SELECT @mProdRecAtJobWorkerDetailsId
		
		IF @inProdRecAtJobWorkerBatchDetailsStockId > 0 and @outProdRecAtJobWorkerBatchDetailsStockId > 0
		BEGIN						
			-- Update availableQty in Munim  ProdRecAtJobWorker 
			SET @sqlString = 
			'UPDATE Munim003.dbo.' + @outReferanceType + 'BatchDetailsStock
			SET AvailableQuantity = (AvailableQuantity + ' + convert(varchar(50), @outQuantity) + ' )
			WHERE ' + + @outReferanceType + 'BatchDetailsStockId = ' + Convert(varchar(50), @outProdRecAtJobWorkerBatchDetailsStockId)

			
			Exec  (@sqlString)
			-- Delete From Munim  ProdRecAtJobWorker 
			DELETE FROM Munim003..ProdRecAtJobWorkerBatchDetailsStock WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId
			DELETE FROM Munim003..ProdRecAtJobWorkerBatchDetailsUDF WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId
			DELETE FROM Munim003..ProdRecAtJobWorkerBatchDetails WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId
			DELETE FROM Munim003..ProdRecAtJobWorkerDetailsUDF WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId
			DELETE FROM Munim003..ProdRecAtJobWorkerDetails WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId
		END
		-- Update PendingQty in WMS ( From DocumentType & ID )
		IF LEN(@documentType)>0 -- CHANGE BY NISARGI 09102023
		BEGIN
			SET @sqlString = '
			UPDATE TD SET 
			TD.PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
			FROM '+@documentType+'Details TD
			INNER JOIN ItemConvertProdRecAtJobWorkerDetails LTD
			ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
			WHERE LTD.ItemConvertProdRecAtJobWorkerDetailsId =' + CONVERT(VARCHAR(18), @itemConvertProdRecAtJobWorkerDetailsId)
			
			EXEC (@sqlString)
		END
		-- Delete From WMS ItemConvertProdRecAtJobWorkerDetails
		DELETE FROM ItemConvertProdRecAtJobWorkerDetails where ItemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId OR ParentItemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO
