USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationTransferDetailsDataGet')
BEGIN
	
	DROP PROCEDURE WMS_LocationTransferDetailsDataGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_LocationTransferDetailsDataGet  36,'ARH'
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
	@palletMasterId NUMERIC(18,0),
	@itemName NVARCHAR(100)=''
)
WITH ENCRYPTION
AS

BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @sqlQuery VARCHAR(MAX)=''
	DECLARE @conditionQuery VARCHAR(MAX)=''
	IF(len(@itemName)>0)
	BEGIN
		set @itemName = ''''+@itemName+'%'''
	END
	ELSE 
	BEGIN
		set @itemName='''%'''
	END
	

	IF(@palletMasterId = -1)
	BEGIN

		SELECT
		ItemMasterId,
		ItemName,
		ItemCode,
		0 AS ToItemMasterId,
		'' AS ToItemName,
		AllowableQuantity AS PendingQuantity,
		Unit,
		BatchNo,
		BatchNo AS InwardBatchNo,
		AllowableQuantity AS Quantity,
		UniqueBatchDetailsStockId as ReferanceBatchDetailsStockId,
		REPLACE(TableName,'BatchDetails','') AS ReferanceType,
		0 AS DocumentDetailsId,
		'' AS DocumentType 
		from Munim003..CMView_StockInwardBatchDetails 
		where AllowableQuantity > 0 
		AND UniqueBatchDetailsStockId NOT IN (SELECT ReferanceBatchDetailsStockId FROM StockReceiptDetails)
		AND UniqueBatchDetailsStockId NOT IN (SELECT ReferanceBatchDetailsStockId FROM PalletTransferDetails)
		AND  REPLACE(TableName,'BatchDetails','')  IN (SELECT ReferanceType FROM PalletTransferDetails)

	END
	ELSE
	BEGIN
	

	SET @sqlQuery=  '
	SELECT SRD.DivisionMasterId,SRD.ItemMasterId,IM.ItemName,IM.ItemCode,0 AS ToItemMasterId,'''' AS ToItemName,
	--SRD.ItemMasterId,IM.ItemName,
	SRD.PendingQuantity,SRD.Unit,SRD.BatchNo,SRD.BatchNo AS InwardBatchNo,SRD.PendingQuantity AS Quantity
	,SRD.StockReceiptDetailsId AS DocumentDetailsId,SRD.ReferanceBatchDetailsStockId,SRD.ReferanceType,
	''StockReceipt'' AS DocumentType
	FROM StockReceipt SR
	INNER JOIN StockReceiptDetails SRD
	ON SRD.StockReceiptId = SR.StockReceiptId 
	AND PalletMasterId = ' + CONVERT(VARCHAR(100),@palletMasterId) + ' AND SRD.PendingQuantity > 0
	INNER JOIN Munim003..ItemMaster IM
	ON SRD.ItemMasterId = IM.ItemMasterId
	WHERE (IM.ItemName like  '+ @itemName +' OR IM.ItemCode like  '+ @itemName +')

	UNION

	SELECT LTD.DivisionMasterId,LTD.ItemMasterId,IM.ItemName,IM.ItemCode,0 AS ToItemMasterId,'''' AS ToItemName,
	--LTD.ItemMasterId,IM.ItemName,
	LTD.PendingQuantity,LTD.Unit,LTD.BatchNo,LTD.BatchNo AS InwardBatchNo,LTD.PendingQuantity AS Quantity
	,LTD.LocationTransferDetailsId AS DocumentDetailsId,LTD.ReferanceBatchDetailsStockId,LTD.ReferanceType,
	''LocationTransfer'' AS DocumentType FROM LocationTransfer LT
	INNER JOIN LocationTransferDetails LTD
	ON LT.LocationTransferId = LTD.LocationTransferId 
	AND PalletMasterId = ' + CONVERT(VARCHAR(100),@palletMasterId) + '  AND LTD.PendingQuantity > 0
	INNER JOIN Munim003..ItemMaster IM
	ON LTD.ItemMasterId = IM.ItemMasterId
	WHERE (IM.ItemName like  '+ @itemName +' OR IM.ItemCode like  '+ @itemName +')

	UNION

	SELECT PTD.DivisionMasterId,PTD.ItemMasterId,IM.ItemName,IM.ItemCode,0 AS ToItemMasterId,'''' AS ToItemName,
	--PTD.ItemMasterId,IM.ItemName,
	PTD.PendingQuantity,PTD.Unit,PTD.BatchNo,PTD.BatchNo AS InwardBatchNo,PTD.PendingQuantity AS Quantity
	,PTD.PalletTransferDetailsId AS DocumentDetailsId,PTD.ReferanceBatchDetailsStockId,PTD.ReferanceType,
	''PalletTransfer'' AS DocumentType FROM PalletTransfer PT
	INNER JOIN PalletTransferDetails PTD
	ON PTD.PalletTransferId = PT.PalletTransferId 
	AND ToPalletMasterId = ' + CONVERT(VARCHAR(100),@palletMasterId) + '  AND PTD.PendingQuantity > 0
	INNER JOIN Munim003..ItemMaster IM
	ON PTD.ItemMasterId = IM.ItemMasterId
	WHERE (IM.ItemName like  '+ @itemName +' OR IM.ItemCode like  '+ @itemName +')

	UNION

	SELECT ICD3.DivisionMasterId,ICD3.ItemMasterId,ICD3.ItemName,ICD3.ItemCode,
	--ICD2.ItemMasterId AS ToItemMasterId,ICD2.ItemName AS ToItemName,
	0 AS ToItemMasterId,'''' AS ToItemName,
	ICD3.PendingQuantity,ICD3.Unit,ICD3.BatchNo,ICD3.BatchNo AS InwardBatchNo,ICD3.PendingQuantity AS Quantity
	,ICD3.ItemConvertDetailsId AS DocumentDetailsId,ICD3.ReferanceBatchDetailsStockId,ICD3.ReferanceType,
	''ItemConvert'' AS DocumentType  
	FROM ItemConvert IC
	INNER JOIN (
	SELECT ICD.DivisionMasterId,IM.ItemMasterId,IM.ItemName,IM.ItemCode,ICD.ItemConvertId,ICD.PendingQuantity,ICD.Unit,ICD.BatchNo,ICD.Quantity,ICD.ItemConvertDetailsId
	,ICD.ItemConvertDetailsId AS DocumentDetailsId,ICD.ReferanceBatchDetailsStockId,ICD.ReferanceType
	FROM ItemConvertDetails ICD 
	LEFT JOIN Munim003..ItemMaster IM
	ON ICD.ItemMasterId = IM.ItemMasterId 
	WHERE ICD.ParentItemConvertDetailsId = 0
	) AS ICD2
	ON IC.ItemConvertId = ICD2.ItemConvertId 
	INNER JOIN (
	SELECT ICD.DivisionMasterId,IM.ItemMasterId,IM.ItemName,IM.ItemCode,ICD.ItemConvertId,ICD.ParentItemConvertDetailsId,
	ICD.PendingQuantity,ICD.Unit,ICD.BatchNo,ICD.PendingQuantity AS Quantity,ICD.ItemConvertDetailsId
	,ICD.ItemConvertDetailsId AS DocumentDetailsId,ICD.ReferanceBatchDetailsStockId,ICD.ReferanceType
	FROM ItemConvertDetails  ICD 
	LEFT JOIN Munim003..ItemMaster IM
	ON ICD.ItemMasterId = IM.ItemMasterId 
	WHERE ParentItemConvertDetailsId > 0
	AND (IM.ItemName like  '+ @itemName +' OR IM.ItemCode like  '+ @itemName +')
	) AS ICD3
	ON ICD3.ParentItemConvertDetailsId = ICD2.ItemConvertDetailsId 
	WHERE ICD2.PendingQuantity > 0 AND ToPalletMasterId = ' + CONVERT(VARCHAR(100),@palletMasterId) 

	PRINT @sqlQuery
	EXEC (@sqlQuery  + @conditionQuery)

	END

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END