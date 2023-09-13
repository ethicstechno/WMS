USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertProdRecAtJobWorkerDelete')
BEGIN
	DROP PROCEDURE WMS_ItemConvertProdRecAtJobWorkerDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertProdRecAtJobWorkerDelete 1,0
* PURPOSE	: For delete the ItemConvertProdRecAtJobWorker records 
* REMARKS	: 
* CREATED ON: 13.09.2023
* AUTHOR	: NISARGI PATEL
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertProdRecAtJobWorkerDelete]
(
	@itemConvertProdRecAtJobWorkerId NUMERIC(18,0),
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
	DECLARE @mstockTransferId DECIMAL(18,0) = 0
	Declare @l_Start int
	Declare @l_End int
	Declare @TempReferanceBatchDetailsStockId	DECIMAL(18,0)
	Declare @tempItemConvertProdRecAtJobWorkerDetailsId DECIMAL(18,0)
	DECLARE @mstockTransferDetailsId DECIMAL(18,0) = 0
	DECLARE @mStockTransferBatchDetailsId DECIMAL(18,0) = 0

	IF EXISTS (SELECT 1 FROM ItemConvertProdRecAtJobWorker  WITH(NOLOCK) WHERE ItemConvertProdRecAtJobWorkerId=@itemConvertProdRecAtJobWorkerId)
	BEGIN
	
		Create Table #RefBatchDetailsStock
			(
				AutoId int IDENTITY(1, 1),
				itemConvertProdRecAtJobWorkerDetailsId Decimal(18,0),
				ReferanceBatchDetailsStockId Decimal(18,0),
				TransactionType Varchar(10)
			)
		Insert Into #RefBatchDetailsStock
		SELECT ItemConvertProdRecAtJobWorkerDetailsId,ReferanceBatchDetailsStockId,TransactionType
		FROM ItemConvertProdRecAtJobWorkerDetails
		Where TransactionType = 'O'
		And ItemConvertProdRecAtJobWorkerId = @itemConvertProdRecAtJobWorkerId

		
		SET @l_Start = 1
		SET @l_End = ( SELECT COUNT(1) FROM #RefBatchDetailsStock ) 
		WHILE(@l_Start<=@l_End)     -- For Loop 
			BEGIN
				-- Reset Value after every Detail Record deleted in loop
				Set @inStockTransferBatchDetailsStockId = 0
				Set @outStockTransferBatchDetailsStockId = 0
				Set @mStockTransferBatchDetailsId = 0
				Set @mStockTransferDetailsId = 0
				Select @tempItemConvertProdRecAtJobWorkerDetailsId = ItemConvertProdRecAtJobWorkerDetailsId 
				From #RefBatchDetailsStock Where AutoId=@l_Start	
				----- Set StockTransferBatchDetailsStockId For Inward
				SELECT @inStockTransferBatchDetailsStockId = ReferanceBatchDetailsStockId
				FROM ItemConvertProdRecAtJobWorkerDetails
				Where ParentItemConvertProdRecAtJobWorkerDetailsId = @tempItemConvertProdRecAtJobWorkerDetailsId
				AND TransactionType = 'I'
				----- Set StockTransferBatchDetailsStockId For OutWard
				SELECT @outStockTransferBatchDetailsStockId = ReferanceBatchDetailsStockId 
				,@outReferanceType = ReferanceType
				,@outQuantity = Quantity
				,@documentType = DocumentType
				,@documentDetailsId = DocumentDetailsId
				FROM ItemConvertProdRecAtJobWorkerDetails 
				WHERE ItemConvertProdRecAtJobWorkerDetailsId=@tempItemConvertProdRecAtJobWorkerDetailsId AND TransactionType = 'O'
	
				SELECT 
				@mStockTransferBatchDetailsId = M2SRBDS.StockTransferBatchDetailsId
				FROM Munim003.dbo.StockTransferBatchDetailsStock AS M2SRBDS 
				WHERE M2SRBDS.StockTransferBatchDetailsStockId = @inStockTransferBatchDetailsStockId
			
				SELECT 
				@mStockTransferDetailsId = M2SRBD.StockTransferDetailsId
				FROM Munim003.dbo.StockTransferBatchDetails AS M2SRBD				
				WHERE M2SRBD.StockTransferBatchDetailsID = @mStockTransferBatchDetailsId
				------ Set Header ID one time hear.
				------ B'ze after delete Detils record can't able to find Header ID
				If @mstockTransferId = 0	-- In Loop everytime no need to Set HeaderID
					Begin
						SELECT @mstockTransferId = StockTransferId
						FROM Munim003..StockTransferDetails 
						WHERE StockTransferDetailsId = @mStockTransferDetailsId
					END

				IF @inStockTransferBatchDetailsStockId > 0 and @outStockTransferBatchDetailsStockId > 0
					BEGIN						
						-- Update availableQty in Munim  StockReceipt/StockTransfer 
							SET @sqlString = 
							'UPDATE Munim003.dbo.' + @outReferanceType + 'BatchDetailsStock
							SET AvailableQuantity = (AvailableQuantity + ' + convert(varchar(50), @outQuantity) + ' )
							WHERE ' + + @outReferanceType + 'BatchDetailsStockId = ' + Convert(varchar(50), @outStockTransferBatchDetailsStockId)

							--Print (@sqlString)
							Exec  (@sqlString)
					END
				
				SET @l_Start = @l_Start + 1
			END -- For Loop 
		-- Delete From Munim  StockTransfer Detail Tables
		DELETE FROM Munim003..StockTransferBatchDetailsStock WHERE StockTransferId = @mstockTransferId
		DELETE FROM Munim003..StockTransferBatchDetailsUDF WHERE StockTransferId = @mstockTransferId
		DELETE FROM Munim003..StockTransferBatchDetails WHERE StockTransferId = @mstockTransferId
		DELETE FROM Munim003..StockTransferDetailsUDF WHERE StockTransferId = @mstockTransferId
		DELETE FROM Munim003..StockTransferDetails WHERE StockTransferId = @mstockTransferId	

		DELETE FROM Munim003..StockTransferUDF WHERE StockTransferId = @mstockTransferId
		DELETE FROM Munim003..StockTransfer WHERE StockTransferId = @mstockTransferId

		-- Update PendingQty in WMS ( From DocumentType & ID )
		SET @sqlString = '
		UPDATE TD SET 
		TD.PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
		FROM '+@documentType+'Details TD
		INNER JOIN ItemConvertProdRecAtJobWorkerDetails LTD
		ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
		WHERE LTD.ItemConvertProdRecAtJobWorkerId =' + CONVERT(VARCHAR(18), @itemConvertProdRecAtJobWorkerId)
		PRINT @sqlString
		EXEC (@sqlString)
		
		-- Delete From WMS ItemConvertProdRecAtJobWorker/ItemConvertProdRecAtJobWorkerDetails
		DELETE FROM ItemConvertProdRecAtJobWorkerDetails where itemConvertProdRecAtJobWorkerId=@itemConvertProdRecAtJobWorkerId
		DELETE FROM ItemConvertProdRecAtJobWorker where itemConvertProdRecAtJobWorkerId=@itemConvertProdRecAtJobWorkerId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END