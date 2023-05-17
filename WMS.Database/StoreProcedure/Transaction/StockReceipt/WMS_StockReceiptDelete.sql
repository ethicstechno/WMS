USE [WMS]
GO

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
	@returnValue bit OUT
)
WITH ENCRYPTION
AS

BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @stockReceiptBatchDetailsStockId DECIMAL(18,0) = 0
	DECLARE @mstockReceiptId DECIMAL(18,0) = 0

	SELECT @stockReceiptBatchDetailsStockId = 
	ReferanceBatchDetailsStockId FROM StockReceiptDetails WHERE stockReceiptId=@stockReceiptId
	
	SELECT @mstockReceiptId = StockReceiptId
	FROM Munim002..StockReceiptBatchDetailsStock 
	WHERE StockReceiptBatchDetailsStockId = @stockReceiptBatchDetailsStockId
	
	IF EXISTS (SELECT 1 FROM stockReceipt  WITH(NOLOCK) where stockReceiptId=@stockReceiptId)
	BEGIN		
		IF @stockReceiptBatchDetailsStockId > 0
		BEGIN
			DELETE FROM Munim002..StockReceiptBatchDetailsStock WHERE StockReceiptId = @mStockReceiptId
			DELETE FROM Munim002..StockReceiptBatchDetailsUDF WHERE StockReceiptId = @mStockReceiptId
			DELETE FROM Munim002..StockReceiptBatchDetails WHERE StockReceiptId = @mStockReceiptId
			DELETE FROM Munim002..StockReceiptDetailsUDF WHERE StockReceiptId = @mStockReceiptId
			DELETE FROM Munim002..StockReceiptDetails WHERE StockReceiptId = @mStockReceiptId
			DELETE FROM Munim002..StockReceiptUDF WHERE StockReceiptId = @mStockReceiptId
			DELETE FROM Munim002..StockReceipt WHERE StockReceiptId = @mStockReceiptId
		END
		DELETE FROM StockReceiptDetails where StockReceiptId=@stockReceiptId
		DELETE FROM StockReceipt where StockReceiptId=@stockReceiptId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END