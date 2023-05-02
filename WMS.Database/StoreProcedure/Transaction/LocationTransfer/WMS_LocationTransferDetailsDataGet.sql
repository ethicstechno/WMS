USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationTransferDetailsDataGet')
BEGIN
	
	DROP PROCEDURE WMS_LocationTransferDetailsDataGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_LocationTransferDetailsDataGet  0
* PURPOSE	: For get the LocationTransfer records 
* REMARKS	: 
* CREATED ON: 25.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_LocationTransferDetailsDataGet]
(
	@palletMasterId NUMERIC(18,0)
)
WITH ENCRYPTION
AS

BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	
	SELECT 0 AS FromItemMasterId,'' AS FromItemName,0 AS ToItemMasterId,'' AS ToItemName,
	SRD.ItemMasterId,IM.ItemName,SRD.PendingQuantity,SRD.Unit,SRD.BatchNo,SRD.Quantity
	,SRD.StockReceiptDetailsId AS DocumentDetailsId,SRD.ReferanceBatchDetailsStockId,SRD.ReferanceType,
	'StockReceipt' AS DocumentType
	FROM StockReceipt SR
	INNER JOIN StockReceiptDetails SRD
	ON SRD.StockReceiptId = SR.StockReceiptId 
	AND PalletMasterId = @palletMasterId AND SRD.PendingQuantity > 0
	INNER JOIN Munim002..ItemMaster IM
	ON SRD.ItemMasterId = IM.ItemMasterId

	UNION

	SELECT 0 AS FromItemMasterId,'' AS FromItemName,0 AS ToItemMasterId,'' AS ToItemName,
	LTD.ItemMasterId,IM.ItemName,LTD.PendingQuantity,LTD.Unit,LTD.BatchNo,LTD.Quantity
	,LTD.LocationTransferDetailsId AS DocumentDetailsId,LTD.ReferanceBatchDetailsStockId,LTD.ReferanceType,
	'LocationTransfer' AS DocumentType FROM LocationTransfer LT
	INNER JOIN LocationTransferDetails LTD
	ON LT.LocationTransferId = LTD.LocationTransferId 
	AND PalletMasterId = @palletMasterId  AND LTD.PendingQuantity > 0
	INNER JOIN Munim002..ItemMaster IM
	ON LTD.ItemMasterId = IM.ItemMasterId

	UNION

	SELECT 0 AS FromItemMasterId,'' AS FromItemName,0 AS ToItemMasterId,'' AS ToItemName,
	PTD.ItemMasterId,IM.ItemName,PTD.PendingQuantity,PTD.Unit,PTD.BatchNo,PTD.Quantity
	,PTD.PalletTransferDetailsId AS DocumentDetailsId,PTD.ReferanceBatchDetailsStockId,PTD.ReferanceType,
	'PalletTransfer' AS DocumentType FROM PalletTransfer PT
	INNER JOIN PalletTransferDetails PTD
	ON PTD.PalletTransferId = PT.PalletTransferId 
	AND ToPalletMasterId = @palletMasterId  AND PTD.PendingQuantity > 0
	INNER JOIN Munim002..ItemMaster IM
	ON PTD.ItemMasterId = IM.ItemMasterId

	UNION

	SELECT ICD.FromItemMasterId AS ItemMasterId,IM.ItemName AS ItemMasterId,ICD.ToItemMasterId,IM1.ItemName AS ToItemName,
	0 AS ItemMasterId,'' AS ItemName,ICD.PendingQuantity,ICD.Unit,ICD.BatchNo,ICD.Quantity
	,ICD.ItemConvertDetailsId AS DocumentDetailsId,ICD.ReferanceBatchDetailsStockId,ICD.ReferanceType,
	'ItemConvert' AS DocumentType 
	FROM ItemConvert IC
	INNER JOIN ItemConvertDetails ICD
	ON IC.ItemConvertId = ICD.ItemConvertId 
	AND ToPalletMasterId = @palletMasterId  AND ICD.PendingQuantity > 0
	LEFT JOIN Munim002..ItemMaster IM
	ON ICD.FromItemMasterId = IM.ItemMasterId
	LEFT JOIN Munim002..ItemMaster IM1
	ON ICD.ToItemMasterId = IM1.ItemMasterId

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END