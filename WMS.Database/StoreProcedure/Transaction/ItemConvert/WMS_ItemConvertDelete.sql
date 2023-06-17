USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertDelete')
BEGIN
	DROP PROCEDURE WMS_ItemConvertDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertDelete 1,0
* PURPOSE	: For delete the ItemConvert records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertDelete]
(
	@itemConvertId NUMERIC(18,0),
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
	DECLARE @preQuantity NUMERIC(18,0)
	DECLARE @sqlString NVARCHAR(max) =''
	DECLARE @stockTransferBatchDetailsStockId DECIMAL(18,0) = 0
	DECLARE @mstockTransferId DECIMAL(18,0) = 0

	IF EXISTS (SELECT 1 FROM ItemConvert  WITH(NOLOCK) WHERE ItemConvertId=@itemConvertId)
	BEGIN
	

		SELECT @stockTransferBatchDetailsStockId = 
		ReferanceBatchDetailsStockId FROM ItemConvertDetails 
		WHERE itemConvertId=@itemConvertId AND TransactionType = 'I'
	
		SELECT @mstockTransferId = StockTransferId
		FROM Munim003..StockTransferBatchDetailsStock 
		WHERE StockTransferBatchDetailsStockId = @stockTransferBatchDetailsStockId

		SELECT @mstockTransferId

		IF @stockTransferBatchDetailsStockId > 0
		BEGIN
			DELETE FROM Munim003..StockTransferBatchDetailsStock WHERE StockTransferId = @mstockTransferId
			DELETE FROM Munim003..StockTransferBatchDetailsUDF WHERE StockTransferId = @mstockTransferId
			DELETE FROM Munim003..StockTransferBatchDetails WHERE StockTransferId = @mstockTransferId
			DELETE FROM Munim003..StockTransferDetailsUDF WHERE StockTransferId = @mstockTransferId
			DELETE FROM Munim003..StockTransferDetails WHERE StockTransferId = @mstockTransferId
			DELETE FROM Munim003..StockTransferUDF WHERE StockTransferId = @mstockTransferId
			DELETE FROM Munim003..StockTransfer WHERE StockTransferId = @mstockTransferId
		END


		SELECT @documentType = DocumentType,@documentDetailsId = DocumentDetailsId,@preQuantity = Quantity
		FROM ItemConvertDetails
		WHERE itemConvertId=@itemConvertId
		
			SET @sqlString = '
			UPDATE TD SET 
			TD.PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
			FROM '+@documentType+'Details TD
			INNER JOIN ItemConvertDetails LTD
			ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
			WHERE LTD.ItemConvertId =' + CONVERT(VARCHAR(18), @itemConvertId)
			PRINT @sqlString
			EXEC (@sqlString)
		

		DELETE FROM ItemConvertDetails where itemConvertId=@itemConvertId
		DELETE FROM ItemConvert where itemConvertId=@itemConvertId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END