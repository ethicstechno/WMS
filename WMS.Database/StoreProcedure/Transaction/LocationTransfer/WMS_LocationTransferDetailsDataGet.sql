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

	
	SELECT SRD.ItemMasterId,IM.ItemName,0 AS ToItemMasterId,'' AS ToItemName,
	--SRD.ItemMasterId,IM.ItemName,
	SRD.PendingQuantity,SRD.Unit,SRD.BatchNo,SRD.Quantity
	,SRD.StockReceiptDetailsId AS DocumentDetailsId,SRD.ReferanceBatchDetailsStockId,SRD.ReferanceType,
	'StockReceipt' AS DocumentType
	FROM StockReceipt SR
	INNER JOIN StockReceiptDetails SRD
	ON SRD.StockReceiptId = SR.StockReceiptId 
	AND PalletMasterId = @palletMasterId AND SRD.PendingQuantity > 0
	INNER JOIN Munim002..ItemMaster IM
	ON SRD.ItemMasterId = IM.ItemMasterId

	UNION

	SELECT LTD.ItemMasterId,IM.ItemName,0 AS ToItemMasterId,'' AS ToItemName,
	--LTD.ItemMasterId,IM.ItemName,
	LTD.PendingQuantity,LTD.Unit,LTD.BatchNo,LTD.Quantity
	,LTD.LocationTransferDetailsId AS DocumentDetailsId,LTD.ReferanceBatchDetailsStockId,LTD.ReferanceType,
	'LocationTransfer' AS DocumentType FROM LocationTransfer LT
	INNER JOIN LocationTransferDetails LTD
	ON LT.LocationTransferId = LTD.LocationTransferId 
	AND PalletMasterId = @palletMasterId  AND LTD.PendingQuantity > 0
	INNER JOIN Munim002..ItemMaster IM
	ON LTD.ItemMasterId = IM.ItemMasterId

	UNION

	SELECT PTD.ItemMasterId,IM.ItemName,0 AS ToItemMasterId,'' AS ToItemName,
	--PTD.ItemMasterId,IM.ItemName,
	PTD.PendingQuantity,PTD.Unit,PTD.BatchNo,PTD.Quantity
	,PTD.PalletTransferDetailsId AS DocumentDetailsId,PTD.ReferanceBatchDetailsStockId,PTD.ReferanceType,
	'PalletTransfer' AS DocumentType FROM PalletTransfer PT
	INNER JOIN PalletTransferDetails PTD
	ON PTD.PalletTransferId = PT.PalletTransferId 
	AND ToPalletMasterId = @palletMasterId  AND PTD.PendingQuantity > 0
	INNER JOIN Munim002..ItemMaster IM
	ON PTD.ItemMasterId = IM.ItemMasterId

	UNION

	SELECT ICD2.ItemMasterId,ICD2.ItemName,
	ICD3.ItemMasterId AS ToItemMasterId,ICD3.ItemName AS ToItemName,
	--0 AS ItemMasterId,'' AS ItemName,
	ICD2.PendingQuantity,ICD2.Unit,ICD2.BatchNo,ICD2.Quantity
	,ICD2.ItemConvertDetailsId AS DocumentDetailsId,ICD2.ReferanceBatchDetailsStockId,ICD2.ReferanceType,
	--ICD3.PendingQuantity,ICD3.Unit,ICD3.BatchNo,ICD3.Quantity
	--,ICD3.ItemConvertDetailsId AS DocumentDetailsId,ICD3.ReferanceBatchDetailsStockId,ICD3.ReferanceType,
	'ItemConvert' AS DocumentType  
	FROM ItemConvert IC
	LEFT JOIN (
	SELECT IM.ItemMasterId,IM.ItemName,ICD.ItemConvertId,ICD.PendingQuantity,ICD.Unit,ICD.BatchNo,ICD.Quantity,ICD.ItemConvertDetailsId
	,ICD.ItemConvertDetailsId AS DocumentDetailsId,ICD.ReferanceBatchDetailsStockId,ICD.ReferanceType
	FROM ItemConvertDetails ICD 
	LEFT JOIN Munim002..ItemMaster IM
	ON ICD.ItemMasterId = IM.ItemMasterId 
	WHERE ICD.ParentItemConvertDetailsId = 0
	) AS ICD2
	ON IC.ItemConvertId = ICD2.ItemConvertId 
	LEFT JOIN (
	SELECT IM.ItemMasterId,IM.ItemName,ICD.ItemConvertId,ICD.ParentItemConvertDetailsId,
	ICD.PendingQuantity,ICD.Unit,ICD.BatchNo,ICD.Quantity,ICD.ItemConvertDetailsId
	,ICD.ItemConvertDetailsId AS DocumentDetailsId,ICD.ReferanceBatchDetailsStockId,ICD.ReferanceType
	FROM ItemConvertDetails  ICD 
	LEFT JOIN Munim002..ItemMaster IM
	ON ICD.ItemMasterId = IM.ItemMasterId 
	WHERE ParentItemConvertDetailsId > 0
	) AS ICD3
	ON ICD3.ParentItemConvertDetailsId = ICD2.ItemConvertDetailsId AND ToPalletMasterId = @palletMasterId

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END