USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_StockReceiptDelete')
BEGIN
	DROP PROCEDURE WMS_StockReceiptDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_StockReceiptDelete 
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
	@stockReceiptId numeric(18,0),
	@returnValue bit out
)
WITH ENCRYPTION
AS

BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF EXISTS (select 1 from stockReceipt  WITH(NOLOCK) where stockReceiptId=@stockReceiptId)
	BEGIN
		DELETE FROM stockReceiptDetails where stockReceiptId=@stockReceiptId
		DELETE FROM stockReceipt where stockReceiptId=@stockReceiptId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END