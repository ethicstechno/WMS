USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationTransferDetailsGet')
BEGIN
	
	DROP PROCEDURE WMS_LocationTransferDetailsGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_LocationTransferDetailsGet 
* PURPOSE	: For get the LocationTransfer records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_LocationTransferDetailsGet]
(
	@locationTransferId NUMERIC(18,0)
)
WITH ENCRYPTION
AS

BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	
	SELECT LT.*,ISNULL(GM.GodownName,'') GodownName,
	ISNULL(LM1.LocationName,'') ToLocationName,
	ISNULL(LM.LocationName,'') CurrentLocationName,
	ISNULL(PM.PalletName,'') PalletName
	FROM LocationTransfer LT
	LEFT JOIN  Munim003..GodownMaster GM ON LT.GodownMasterId=GM.GodownMasterId
	LEFT JOIN LocationMaster LM ON LT.CurrentLocationMasterId = LM.LocationMasterId
	LEFT JOIN LocationMaster LM1 ON LT.ToLocationMasterId = LM1.LocationMasterId
	LEFT JOIN PalletMaster PM ON LT.PalletMasterId = PM.PalletMasterId
	WHERE LT.LocationTransferId = @locationTransferId

	
	SELECT DISTINCT (PreTable.PendingQuantity + LTD.Quantity) AS PendingQuantity,LTD.*,IM.ItemName ,
	LTD.Quantity - LTD.PendingQuantity AS UsedQuantity,
	LTD.Quantity AS PreQuantity
	FROM LocationTransferDetails LTD
	INNER JOIN	Munim003..ItemMaster IM 
	ON LTD.ItemMasterId=IM.ItemMasterId	
	LEFT JOIN 
	(
		SELECT StockReceiptDetailsId AS DocumentDetailsId,PendingQuantity,'StockReceipt' AS DocumentType 
		FROM StockReceiptDetails
		UNION
		SELECT LocationTransferDetailsId AS DocumentDetailsId,PendingQuantity ,'LocationTransfer' AS DocumentType
		FROM LocationTransferDetails
		UNION
		SELECT PalletTransferDetailsId AS DocumentDetailsId,PendingQuantity,'PalletTransfer' AS DocumentType 
		FROM PalletTransferDetails
		UNION
		SELECT ItemConvertDetailsId AS DocumentDetailsId,PendingQuantity,'ItemConvert' AS DocumentType   
		FROM ItemConvertDetails
	) AS PreTable
	ON PreTable.DocumentDetailsId = LTD.DocumentDetailsId AND PreTable.DocumentType = LTD.DocumentType
	WHERE LocationTransferId = @locationTransferId 


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END