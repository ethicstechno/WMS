USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_StockReceiptDetailsInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_StockReceiptDetailsInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_StockReceiptDetailsInsertUpdate 
* PURPOSE	: For insert the StockReceipt records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_StockReceiptDetailsInsertUpdate]
(
	@stockReceiptDetailsId numeric(18,0),
	@stockReceiptId numeric(18,0),
	@itemMasterId numeric(18,0),
	@quantity numeric(18,3),
	@unit varchar(10),
	@batchNo varchar(10),
	@stockReceiptBatchDetailsStockId  numeric(18,0),
	@remarks  varchar(250),
	@returnValue numeric(18,0) out
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	
	
	IF NOT EXISTS (SELECT 1 FROM stockReceiptDetails WITH(NOLOCK) WHERE stockReceiptDetailsId = @stockReceiptDetailsId)
	BEGIN
		INSERT INTO stockReceiptDetails 
		(
		StockReceiptId,
		ItemMasterId,
		Quantity,
		PendingQuantity,
		Unit,
		BatchNo,
		StockReceiptBatchDetailsStockId,
		Remarks,
		ForwardTransactionDetailsId,
		ForwardTransactionType
		)
		VALUES
		(
		@stockReceiptId,
		@itemMasterId,
		@quantity,
		@quantity,
		@unit,
		@batchNo,
		@stockReceiptBatchDetailsStockId,
		@remarks,
		0,
		''
		)

		SET @returnValue = @@IDENTITY
	END
	ELSE
	BEGIN

		UPDATE stockReceiptDetails
		SET
			StockReceiptId = @stockReceiptId,
			ItemMasterId = @itemMasterId,
			Quantity = @quantity,
			Unit = @unit,
			BatchNo = @batchNo,
			StockReceiptBatchDetailsStockId = @stockReceiptBatchDetailsStockId,
			Remarks = @remarks
			WHERE stockReceiptDetailsId=@stockReceiptDetailsId			

			set @returnValue = @stockReceiptDetailsId
	END


	RETURN @returnValue



	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END