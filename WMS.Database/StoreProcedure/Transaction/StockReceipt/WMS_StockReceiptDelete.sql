IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_StockReceiptDelete')
BEGIN
	DROP PROCEDURE WMS_StockReceiptDelete 
END
GO
/*******************************************************************
* PROCEDURE	: WMS_StockReceiptDelete 55,0
* PURPOSE	: For delete the StockReceipt records 
* REMARKS	: 
* CREATED ON: 21.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_StockReceiptDelete]
(
	@stockReceiptId NUMERIC(18,0),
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
	DECLARE @mstockReceiptId DECIMAL(18,0) = 0
	DECLARE @mStockReceiptDetailsId DECIMAL(18,0) = 0
	DECLARE @mStockReceiptBatchDetailsId NUMERIC(18, 0)= 0
	DECLARE @mstockReceiptBatchDetailsStockId DECIMAL(18,0) = 0
	DECLARE @WMS_StartSRIndex int           
	DECLARE @WMS_EndSRIndex  int
	
	DECLARE @WMSQty DECIMAL(18,3) = 0
	DECLARE @mQty DECIMAL(18,3) = 0
	Declare @batchNo VARCHAR(10)
	DECLARE @mTotalDetailsQuantity DECIMAL(18,3) = 0
	DECLARE @mTotalItemAmount NUMERIC(18, 2) = 0	
	DECLARE @transactionMode VARCHAR(2) = ''
	DECLARE @historyId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	Create table #tmpSRDetailsWMS
		(
		AutoId int IDENTITY(1, 1),
		--wStockReceiptDetailsId numeric(18,0),
		wReferanceBatchDetailsStockId numeric(18,0),
		wReferanceType varchar(50),
		wSRQuantity numeric(18,3), 
		wBatchNo varchar(10)
 		)

	Insert Into #tmpSRDetailsWMS
	SELECT ReferanceBatchDetailsStockId,ReferanceType,Sum(Quantity) As wSRQuantity,BatchNo
	FROM WMS..StockReceiptDetails
	Where StockReceiptId = @stockReceiptId
	Group By ReferanceBatchDetailsStockId,ReferanceType,BatchNo
	
	SET @WMS_StartSRIndex = 1          
	SET @WMS_EndSRIndex = ( SELECT COUNT(1) FROM #tmpSRDetailsWMS ) 	
	
	If(@WMS_EndSRIndex>0)
			Begin
				WHILE(@WMS_StartSRIndex<=@WMS_EndSRIndex )     -- For Loop  (For PODetailsId)
				BEGIN
				-- set munim stockreceiptbatchdetailsStock id from WMS 
					SELECT @mstockReceiptBatchDetailsStockId = wReferanceBatchDetailsStockId 
					,@WMSQty = wSRQuantity
					,@batchNo = wBatchNo
					FROM #tmpSRDetailsWMS 
					WHERE AutoId=@WMS_StartSRIndex
	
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
					WHERE StockReceiptBatchDetailsStockId = @mstockReceiptBatchDetailsStockId
					
					-- set total batch quantity to receipt details
					SET @mTotalDetailsQuantity =  (SELECT IsNull(SUM(Quantity) ,0)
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
					
				SET @WMS_StartSRIndex = @WMS_StartSRIndex + 1
				END
			END
			--------- IF No details Records Found then Delete Header Row from munim
			Declare @SRDCnt int = 0
			Set @SRDCnt = (SELECT ISNULL(Count(SRD.StockReceiptDetailsId),0) FROM Munim003..StockReceipt  SR WITH(NOLOCK) 
						INNER JOIN Munim003..StockReceiptDetails  SRD WITH(NOLOCK) ON SR.StockReceiptId = SRD.StockReceiptId
						where SR.StockReceiptId = @mStockReceiptId)
			If @SRDCnt = 0
				Begin
					DELETE FROM Munim003..StockReceiptUDF WHERE StockReceiptId = @mstockReceiptId		
					DELETE FROM Munim003..StockReceipt WHERE StockReceiptId = @mstockReceiptId		
				End
			BEGIN
				DELETE FROM Munim003..StockReceiptDetailsUDF WHERE StockReceiptDetailsId = @mStockReceiptDetailsId		
				DELETE FROM Munim003..StockReceiptDetails WHERE StockReceiptDetailsId = @mStockReceiptDetailsId And Quantity = 0
			END

		SET @effActionBy = ISNULL(@actionByUserMasterId, 0);

		INSERT INTO StockReceiptHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			StockReceiptId, CompanyMasterId, BranchGodownMasterId, GodownMasterId, CategoryMasterId,
			DivisionMasterId, LocationMasterId, PalletMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			PartyAccountMasterId, HistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			StockReceiptId, CompanyMasterId, BranchGodownMasterId, GodownMasterId, CategoryMasterId,
			DivisionMasterId, LocationMasterId, PalletMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			PartyAccountMasterId, HistoryId
		FROM StockReceipt WITH(NOLOCK)
		WHERE StockReceiptId = @stockReceiptId;

		SET @historyId = SCOPE_IDENTITY();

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
			DivisionMasterId, PalletMasterId, LocationMasterId, BatchStatus, @historyId
		FROM StockReceiptDetails WITH(NOLOCK)
		WHERE StockReceiptId = @stockReceiptId;

		DELETE FROM StockReceiptDetails where StockReceiptId=@stockReceiptId
		DELETE FROM StockReceipt where StockReceiptId=@stockReceiptId
		SET @returnValue=1
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO