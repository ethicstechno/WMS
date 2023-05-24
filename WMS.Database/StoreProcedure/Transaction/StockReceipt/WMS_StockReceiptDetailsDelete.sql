USE [WMS]
GO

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
	@returnValue bit OUT
)
WITH ENCRYPTION
AS
BEGIN

	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @stockReceiptBatchDetailsStockId DECIMAL(18,0) = 0
	DECLARE @mStockReceiptDetailsId DECIMAL(18,0) = 0

	SELECT @stockReceiptBatchDetailsStockId = 
	ReferanceBatchDetailsStockId FROM StockReceiptDetails WHERE StockReceiptDetailsId=@stockReceiptDetailsId
	
	SELECT @mStockReceiptDetailsId = StockReceiptDetailsId
	FROM Munim003..StockReceiptBatchDetailsStock 
	WHERE StockReceiptBatchDetailsStockId = @stockReceiptBatchDetailsStockId

	IF EXISTS (SELECT 1 FROM StockReceiptDetails  WITH(NOLOCK) where StockReceiptDetailsId =@stockReceiptDetailsId)
	BEGIN
		DELETE FROM Munim003..StockReceiptBatchDetailsStock WHERE StockReceiptDetailsId = @mStockReceiptDetailsId
		DELETE FROM Munim003..StockReceiptBatchDetailsUDF WHERE StockReceiptDetailsId = @mStockReceiptDetailsId
		DELETE FROM Munim003..StockReceiptBatchDetails WHERE StockReceiptDetailsId = @mStockReceiptDetailsId
		DELETE FROM Munim003..StockReceiptDetailsUDF WHERE StockReceiptDetailsId = @mStockReceiptDetailsId
		DELETE FROM Munim003..StockReceiptDetails WHERE StockReceiptDetailsId = @mStockReceiptDetailsId
		DELETE FROM StockReceiptDetails where StockReceiptDetailsId=@stockReceiptDetailsId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END