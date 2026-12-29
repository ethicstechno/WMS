IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ProdRecAtJobWorkerDelete')
BEGIN
	DROP PROCEDURE WMS_ProdRecAtJobWorkerDelete 
END
GO
/*******************************************************************
* PROCEDURE	: WMS_ProdRecAtJobWorkerDelete 55,0
* PURPOSE	: For delete the ProdRecAtJobWorker records 
* REMARKS	: 
* CREATED ON: 13.09.2023
* AUTHOR	: NISARGI PATEL
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ProdRecAtJobWorkerDelete]
(
	@prodRecAtJobWorkerId NUMERIC(18,0),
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
	DECLARE @mprodRecAtJobWorkerId DECIMAL(18,0) = 0
	DECLARE @mProdRecAtJobWorkerDetailsId DECIMAL(18,0) = 0
	DECLARE @mProdRecAtJobWorkerBatchDetailsId NUMERIC(18, 0)= 0
	DECLARE @mprodRecAtJobWorkerBatchDetailsStockId DECIMAL(18,0) = 0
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
		--wProdRecAtJobWorkerDetailsId numeric(18,0),
		wReferanceBatchDetailsStockId numeric(18,0),
		wReferanceType varchar(50),
		wSRQuantity numeric(18,3), 
		wBatchNo varchar(10)
 		)

	Insert Into #tmpSRDetailsWMS
	SELECT ReferanceBatchDetailsStockId,ReferanceType,Sum(Quantity) As wSRQuantity,BatchNo
	FROM WMS..ProdRecAtJobWorkerDetails
	Where ProdRecAtJobWorkerId = @prodRecAtJobWorkerId
	Group By ReferanceBatchDetailsStockId,ReferanceType,BatchNo
	
	SET @WMS_StartSRIndex = 1          
	SET @WMS_EndSRIndex = ( SELECT COUNT(1) FROM #tmpSRDetailsWMS ) 	
	
	If(@WMS_EndSRIndex>0)
			Begin
				WHILE(@WMS_StartSRIndex<=@WMS_EndSRIndex )     -- For Loop  (For PODetailsId)
				BEGIN
				-- set munim prodRecAtJobWorkerbatchdetailsStock id from WMS 
					SELECT @mprodRecAtJobWorkerBatchDetailsStockId = wReferanceBatchDetailsStockId 
					,@WMSQty = wSRQuantity
					,@batchNo = wBatchNo
					FROM #tmpSRDetailsWMS 
					WHERE AutoId=@WMS_StartSRIndex
	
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
					WHERE ProdRecAtJobWorkerBatchDetailsStockId = @mprodRecAtJobWorkerBatchDetailsStockId
					
					-- set total batch quantity to receipt details
					SET @mTotalDetailsQuantity =  (SELECT IsNull(SUM(Quantity) ,0)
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
					
				SET @WMS_StartSRIndex = @WMS_StartSRIndex + 1
				END
			END
			--------- IF No details Records Found then Delete Header Row from munim
			Declare @SRDCnt int = 0
			Set @SRDCnt = (SELECT ISNULL(Count(SRD.ProdRecAtJobWorkerDetailsId),0) FROM Munim003..ProdRecAtJobWorker  SR WITH(NOLOCK) 
						INNER JOIN Munim003..ProdRecAtJobWorkerDetails  SRD WITH(NOLOCK) ON SR.ProdRecAtJobWorkerId = SRD.ProdRecAtJobWorkerId
						where SR.ProdRecAtJobWorkerId = @mProdRecAtJobWorkerId)
			If @SRDCnt = 0
				Begin
					DELETE FROM Munim003..ProdRecAtJobWorkerUDF WHERE ProdRecAtJobWorkerId = @mprodRecAtJobWorkerId		
					DELETE FROM Munim003..ProdRecAtJobWorker WHERE ProdRecAtJobWorkerId = @mprodRecAtJobWorkerId		
				End
			BEGIN
				DELETE FROM Munim003..ProdRecAtJobWorkerDetailsUDF WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId		
				DELETE FROM Munim003..ProdRecAtJobWorkerDetails WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId And Quantity = 0
			END

		SET @effActionBy = ISNULL(@actionByUserMasterId, 0);

		INSERT INTO ProdRecAtJobWorkerHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			ProdRecAtJobWorkerId, CompanyMasterId, BranchGodownMasterId, GodownMasterId, CategoryMasterId,
			DivisionMasterId, LocationMasterId, PalletMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			PartyAccountMasterId, HistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			ProdRecAtJobWorkerId, CompanyMasterId, BranchGodownMasterId, GodownMasterId, CategoryMasterId,
			DivisionMasterId, LocationMasterId, PalletMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			PartyAccountMasterId, HistoryId
		FROM ProdRecAtJobWorker WITH(NOLOCK)
		WHERE ProdRecAtJobWorkerId = @prodRecAtJobWorkerId;

		SET @historyId = SCOPE_IDENTITY();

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
			DivisionMasterId, PalletMasterId, LocationMasterId, BatchStatus, @historyId
		FROM ProdRecAtJobWorkerDetails WITH(NOLOCK)
		WHERE ProdRecAtJobWorkerId = @prodRecAtJobWorkerId;

		DELETE FROM ProdRecAtJobWorkerDetails where ProdRecAtJobWorkerId=@prodRecAtJobWorkerId
		DELETE FROM ProdRecAtJobWorker where ProdRecAtJobWorkerId=@prodRecAtJobWorkerId
		SET @returnValue=1
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO