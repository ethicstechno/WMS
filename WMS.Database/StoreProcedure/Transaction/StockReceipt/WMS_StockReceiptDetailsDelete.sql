USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_StockReceiptDetailsDelete')
BEGIN
	DROP PROCEDURE WMS_StockReceiptDetailsDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_UserRoleDetailsDelete 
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
	@stockReceiptDetailsId numeric(18,0),
	@returnValue bit out
)
WITH ENCRYPTION
AS
BEGIN

	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF EXISTS (select 1 from StockReceiptDetails  WITH(NOLOCK) where StockReceiptDetailsId =@stockReceiptDetailsId)
	BEGIN
		DELETE FROM StockReceiptDetails where StockReceiptDetailsId=@stockReceiptDetailsId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END