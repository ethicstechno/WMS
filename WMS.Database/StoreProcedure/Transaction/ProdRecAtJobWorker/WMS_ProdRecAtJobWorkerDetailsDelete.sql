IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ProdRecAtJobWorkerDetailsDelete')
BEGIN
	DROP PROCEDURE WMS_ProdRecAtJobWorkerDetailsDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_ProdRecAtJobWorkerDetailsDelete 73,0
* PURPOSE	: For delete the user records 
* REMARKS	: 
* CREATED ON: 13.09.2023
* AUTHOR	: NISARGI PATEL
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ProdRecAtJobWorkerDetailsDelete]
(
	@prodRecAtJobWorkerDetailsId NUMERIC(18,0),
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
	DECLARE @mProdRecAtJobWorkerId DECIMAL(18,0) = 0
	DECLARE @mProdRecAtJobWorkerDetailsId DECIMAL(18,0) = 0
	DECLARE @mProdRecAtJobWorkerBatchDetailsId NUMERIC(18, 0)= 0
	DECLARE @mprodRecAtJobWorkerBatchDetailsStockId DECIMAL(18,0) = 0
	
	DECLARE @WMSQty DECIMAL(18,3) = 0
	DECLARE @mQty DECIMAL(18,3) = 0
	Declare @batchNo VARCHAR(10)
	DECLARE @mTotalDetailsQuantity DECIMAL(18,3) = 0
	DECLARE @mTotalItemAmount NUMERIC(18, 2) = 0	
	DECLARE @transactionMode VARCHAR(2) = ''
	DECLARE @parentHistoryId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;
	
	-- set Qty & Batchno from WMS 
	SELECT @WMSQty = Quantity
	,@batchNo = BatchNo
	FROM WMS..ProdRecAtJobWorkerDetails WHERE ProdRecAtJobWorkerDetailsId=@prodRecAtJobWorkerDetailsId
	
	-- set prodRecAtJobWorkerbatchdetailsStock id from WMS 
	SELECT @mprodRecAtJobWorkerBatchDetailsStockId = 
	ReferanceBatchDetailsStockId FROM WMS..ProdRecAtJobWorkerDetails WHERE ProdRecAtJobWorkerDetailsId=@prodRecAtJobWorkerDetailsId
	
	-- set prodRecAtJobWorker id -- set prodRecAtJobWorkerdetails id -- set prodRecAtJobWorkerbatchdetails id
		
	SELECT @mProdRecAtJobWorkerId = ProdRecAtJobWorkerId
	,@mProdRecAtJobWorkerDetailsId = ProdRecAtJobWorkerDetailsId
	,@mProdRecAtJobWorkerBatchDetailsId = ProdRecAtJobWorkerBatchDetailsId
	FROM Munim003..ProdRecAtJobWorkerBatchDetailsStock 
	WHERE ProdRecAtJobWorkerBatchDetailsStockId = @mprodRecAtJobWorkerBatchDetailsStockId

	-- set transaction mode
	SET @transactionMode = ( SELECT TOP 1 M2SRD.TransactionMode 
									FROM Munim003.dbo.ProdRecAtJobWorkerDetails AS M2SRD
									WHERE M2SRD.ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId )
	-- UPDATE DATA	
	
		-- update stock receipt batch details record
		UPDATE Munim003.dbo.ProdRecAtJobWorkerBatchDetails 
		SET Quantity = ( Quantity - @WMSQty ),
			UnitQuantity = ( Quantity - @WMSQty ),
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * ( Quantity - @WMSQty )) ELSE ( ( Quantity - @WMSQty ) / ConversionFactor) END),
			ItemAmount = (( Quantity - @WMSQty ) * Rate),
			PassQuantity = ( Quantity - @WMSQty )
		--WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId
		WHERE ProdRecAtJobWorkerBatchDetailsId = @mProdRecAtJobWorkerBatchDetailsId
		AND BatchNo = @batchNo

		-- update stock receipt batch details stock record
		UPDATE Munim003.dbo.ProdRecAtJobWorkerBatchDetailsStock 
		SET PassQuantity = ( PassQuantity - @WMSQty ),
			UnitQuantity = ( PassQuantity - @WMSQty ),
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * ( PassQuantity - @WMSQty )) ELSE ( ( PassQuantity - @WMSQty ) / ConversionFactor) END),
			AvailableQuantity = ( PassQuantity - @WMSQty )
		--WHERE ProdRecAtJobWorkerBatchDetailsId = @mProdRecAtJobWorkerBatchDetailsId
		WHERE ProdRecAtJobWorkerBatchDetailsStockId = @mprodRecAtJobWorkerBatchDetailsStockId
					
		-- set total batch quantity to receipt details
		SET @mTotalDetailsQuantity =  (SELECT iSNULL(SUM(Quantity) ,0)
											FROM Munim003.dbo.ProdRecAtJobWorkerBatchDetails  
											WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId
											--AND BatchNo = @batchNo
											)

		-- update Stock Receipt Details
		UPDATE Munim003.dbo.ProdRecAtJobWorkerDetails 
		SET Quantity = @mTotalDetailsQuantity,
			UnitQuantity = @mTotalDetailsQuantity,
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * @mTotalDetailsQuantity) ELSE ( @mTotalDetailsQuantity / ConversionFactor) END),
			ItemAmount = (@mTotalDetailsQuantity * Rate)
		WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId

		SET @mTotalItemAmount =  (SELECT IsNull(SUM(ItemAmount) ,0)
											FROM Munim003.dbo.ProdRecAtJobWorkerDetails  
											WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId)
	
		-- update Stock Receipt data
		UPDATE Munim003.dbo.ProdRecAtJobWorker 
		SET GrossAmount = @mTotalItemAmount
		WHERE ProdRecAtJobWorkerId = @mProdRecAtJobWorkerId

		-- Delete From munim ProdRecAtJobWorker Tables If after Updation Qty = 0
		-- If No data found in ReceiptTables then Delete From UDF tables -- Munim

		DELETE FROM Munim003..ProdRecAtJobWorkerBatchDetailsStock WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId And AvailableQuantity = 0
		
		IF EXISTS (SELECT 1 FROM Munim003..ProdRecAtJobWorkerBatchDetails  WITH(NOLOCK) where ProdRecAtJobWorkerDetailsId =@mProdRecAtJobWorkerDetailsId And Quantity = 0)
		BEGIN
			DELETE FROM Munim003..ProdRecAtJobWorkerBatchDetailsUDF WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId
			DELETE FROM Munim003..ProdRecAtJobWorkerBatchDetails WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId And Quantity = 0

		END
		
		IF EXISTS (SELECT 1 FROM Munim003..ProdRecAtJobWorkerDetails  WITH(NOLOCK) where ProdRecAtJobWorkerDetailsId =@mProdRecAtJobWorkerDetailsId And Quantity = 0)
		BEGIN			
			DELETE FROM Munim003..ProdRecAtJobWorkerDetailsUDF WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId		
			DELETE FROM Munim003..ProdRecAtJobWorkerDetails WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId And Quantity = 0
		END
		-- Delete from WMS
		SELECT @parentHistoryId = PR.HistoryId,
		       @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM ProdRecAtJobWorkerDetails PRD WITH(NOLOCK)
		LEFT JOIN ProdRecAtJobWorker PR WITH(NOLOCK) ON PR.ProdRecAtJobWorkerId = PRD.ProdRecAtJobWorkerId
		WHERE PRD.ProdRecAtJobWorkerDetailsId = @prodRecAtJobWorkerDetailsId;

		INSERT INTO ProdRecAtJobWorkerDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			ProdRecAtJobWorkerDetailsId, ProdRecAtJobWorkerId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DivisionMasterId, PalletMasterId, LocationMasterId, BatchStatus, ProdRecAtJobWorkerHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			ProdRecAtJobWorkerDetailsId, ProdRecAtJobWorkerId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DivisionMasterId, PalletMasterId, LocationMasterId, BatchStatus, @parentHistoryId
		FROM ProdRecAtJobWorkerDetails WITH(NOLOCK)
		WHERE ProdRecAtJobWorkerDetailsId = @prodRecAtJobWorkerDetailsId;

		DELETE FROM ProdRecAtJobWorkerDetails where ProdRecAtJobWorkerDetailsId=@prodRecAtJobWorkerDetailsId
	
		SET @returnValue=1
		RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO