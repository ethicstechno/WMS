USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_StockReceiptDetailsGet')
BEGIN
	
	DROP PROCEDURE WMS_StockReceiptDetailsGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_StockReceiptDetailsGet 
* PURPOSE	: For get the StockReceipt records 
* REMARKS	: 
* CREATED ON: 21.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_StockReceiptDetailsGet]
(
	@stockReceiptId NUMERIC(18,0)
)
WITH ENCRYPTION
AS

BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @dataLock BIT =0
	

	SELECT SR.*,ISNULL(GM.GodownName,'') GodownName,
	ISNULL(LM.LocationName,'') LocationName,
	ISNULL(PM.PalletName,'') PalletName,
	@dataLock as DataLock
	FROM StockReceipt SR
	LEFT JOIN  Munim002..GodownMaster GM ON SR.GodownMasterId=GM.GodownMasterId
	LEFT JOIN LocationMaster LM ON SR.LocationMasterId = LM.LocationMasterId
	LEFT JOIN PalletMaster PM ON SR.PalletMasterId = PM.PalletMasterId
	WHERE SR.StockReceiptId = @stockReceiptId

	
	SELECT DISTINCT SOD.*,IM.ItemName,SOD.Quantity - SOD.PendingQuantity AS UsedQuantity
	FROM StockReceiptDetails SOD
	INNER JOIN	Munim002..ItemMaster IM 
	ON SOD.ItemMasterId=IM.ItemMasterId	
	WHERE StockReceiptId = @stockReceiptId 

	
	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END