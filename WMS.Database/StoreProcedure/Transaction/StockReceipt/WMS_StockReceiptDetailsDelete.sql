IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_StockReceiptDetailsDelete')
BEGIN
	DROP PROCEDURE WMS_StockReceiptDetailsDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_StockReceiptDetailsDelete 73,0
* PURPOSE	: For delete the user records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_StockReceiptDetailsDelete]
(
	@stockReceiptDetailsId NUMERIC(18,0),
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
	DECLARE @mStockReceiptId DECIMAL(18,0) = 0
	DECLARE @mStockReceiptDetailsId DECIMAL(18,0) = 0
	DECLARE @mStockReceiptBatchDetailsId NUMERIC(18, 0)= 0
	DECLARE @mstockReceiptBatchDetailsStockId DECIMAL(18,0) = 0
	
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
	FROM WMS..StockReceiptDetails WHERE StockReceiptDetailsId=@stockReceiptDetailsId
	
	-- set stockreceiptbatchdetailsStock id from WMS 
	SELECT @mstockReceiptBatchDetailsStockId = 
	ReferanceBatchDetailsStockId FROM WMS..StockReceiptDetails WHERE StockReceiptDetailsId=@stockReceiptDetailsId
	
	-- set stockreceipt id -- set stockreceiptdetails id -- set stockreceiptbatchdetails id
		
	SELECT @mStockReceiptId = StockReceiptId
	,@mStockReceiptDetailsId = StockReceiptDetailsId
	,@mStockReceiptBatchDetailsId = StockReceiptBatchDetailsId
	FROM Munim003..StockReceiptBatchDetailsStock 
	WHERE StockReceiptBatchDetailsStockId = @mstockReceiptBatchDetailsStockId

	-- set transaction mode
	SET @transactionMode = ( SELECT TOP 1 M2SRD.TransactionMode 
									FROM Munim003.dbo.StockReceiptDetails AS M2SRD
									WHERE M2SRD.StockReceiptDetailsId = @mStockReceiptDetailsId )
	-- UPDATE DATA	
	
		-- update stock receipt batch details record
		UPDATE Munim003.dbo.StockReceiptBatchDetails 
		SET Quantity = ( Quantity - @WMSQty ),
			UnitQuantity = ( Quantity - @WMSQty ),
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * ( Quantity - @WMSQty )) ELSE ( ( Quantity - @WMSQty ) / ConversionFactor) END),
			ItemAmount = (( Quantity - @WMSQty ) * Rate),
			PassQuantity = ( Quantity - @WMSQty )
		--WHERE StockReceiptDetailsId = @mStockReceiptDetailsId
		WHERE StockReceiptBatchDetailsId = @mStockReceiptBatchDetailsId
		AND BatchNo = @batchNo

		-- update stock receipt batch details stock record
		UPDATE Munim003.dbo.StockReceiptBatchDetailsStock 
		SET PassQuantity = ( PassQuantity - @WMSQty ),
			UnitQuantity = ( PassQuantity - @WMSQty ),
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * ( PassQuantity - @WMSQty )) ELSE ( ( PassQuantity - @WMSQty ) / ConversionFactor) END),
			AvailableQuantity = ( PassQuantity - @WMSQty )
		--WHERE StockReceiptBatchDetailsId = @mStockReceiptBatchDetailsId
		WHERE StockReceiptBatchDetailsStockId = @mstockReceiptBatchDetailsStockId
					
		-- set total batch quantity to receipt details
		SET @mTotalDetailsQuantity =  (SELECT iSNULL(SUM(Quantity) ,0)
											FROM Munim003.dbo.StockReceiptBatchDetails  
											WHERE StockReceiptDetailsId = @mStockReceiptDetailsId
											--AND BatchNo = @batchNo
											)

		-- update Stock Receipt Details
		UPDATE Munim003.dbo.StockReceiptDetails 
		SET Quantity = @mTotalDetailsQuantity,
			UnitQuantity = @mTotalDetailsQuantity,
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * @mTotalDetailsQuantity) ELSE ( @mTotalDetailsQuantity / ConversionFactor) END),
			ItemAmount = (@mTotalDetailsQuantity * Rate)
		WHERE StockReceiptDetailsId = @mStockReceiptDetailsId

		SET @mTotalItemAmount =  (SELECT IsNull(SUM(ItemAmount) ,0)
											FROM Munim003.dbo.StockReceiptDetails  
											WHERE StockReceiptDetailsId = @mStockReceiptDetailsId)
	
		-- update Stock Receipt data
		UPDATE Munim003.dbo.StockReceipt 
		SET GrossAmount = @mTotalItemAmount
		WHERE StockReceiptId = @mStockReceiptId

		-- Delete From munim StockReceipt Tables If after Updation Qty = 0
		-- If No data found in ReceiptTables then Delete From UDF tables -- Munim

		DELETE FROM Munim003..StockReceiptBatchDetailsStock WHERE StockReceiptDetailsId = @mStockReceiptDetailsId And AvailableQuantity = 0
		
		IF EXISTS (SELECT 1 FROM Munim003..StockReceiptBatchDetails  WITH(NOLOCK) where StockReceiptDetailsId =@mStockReceiptDetailsId And Quantity = 0)
		BEGIN
			DELETE FROM Munim003..StockReceiptBatchDetailsUDF WHERE StockReceiptDetailsId = @mStockReceiptDetailsId
			DELETE FROM Munim003..StockReceiptBatchDetails WHERE StockReceiptDetailsId = @mStockReceiptDetailsId And Quantity = 0

		END
		
		IF EXISTS (SELECT 1 FROM Munim003..StockReceiptDetails  WITH(NOLOCK) where StockReceiptDetailsId =@mStockReceiptDetailsId And Quantity = 0)
		BEGIN			
			DELETE FROM Munim003..StockReceiptDetailsUDF WHERE StockReceiptDetailsId = @mStockReceiptDetailsId		
			DELETE FROM Munim003..StockReceiptDetails WHERE StockReceiptDetailsId = @mStockReceiptDetailsId And Quantity = 0
		END
		-- Delete from WMS
		SELECT @parentHistoryId = SR.HistoryId,
		       @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM StockReceiptDetails SRD WITH(NOLOCK)
		LEFT JOIN StockReceipt SR WITH(NOLOCK) ON SR.StockReceiptId = SRD.StockReceiptId
		WHERE SRD.StockReceiptDetailsId = @stockReceiptDetailsId;

		INSERT INTO StockReceiptDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			StockReceiptDetailsId, StockReceiptId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DivisionMasterId, PalletMasterId, LocationMasterId, BatchStatus, StockReceiptHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			StockReceiptDetailsId, StockReceiptId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DivisionMasterId, PalletMasterId, LocationMasterId, BatchStatus, @parentHistoryId
		FROM StockReceiptDetails WITH(NOLOCK)
		WHERE StockReceiptDetailsId = @stockReceiptDetailsId;

		DELETE FROM StockReceiptDetails where StockReceiptDetailsId=@stockReceiptDetailsId
	
		SET @returnValue=1
		RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO