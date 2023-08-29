USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertDetailsGet')
BEGIN
	
	DROP PROCEDURE WMS_ItemConvertDetailsGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertDetailsGet 23
* PURPOSE	: For get the ItemConvert records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertDetailsGet]
(
	@itemConvertId NUMERIC(18,0)
)
WITH ENCRYPTION
AS

BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	
	SELECT IC.*,ISNULL(LM.LocationName,'') FromLocationName,ISNULL(LM1.LocationName,'') ToLocationName,
	ISNULL(PM.PalletName,'') FromPalletName,
	ISNULL(PM1.PalletName,'') ToPalletName,IC1.UsedQuantity
	FROM ItemConvert IC
	LEFT JOIN LocationMaster LM ON IC.FromLocationMasterId = LM.LocationMasterId
	LEFT JOIN LocationMaster LM1 ON IC.ToLocationMasterId = LM1.LocationMasterId
	LEFT JOIN PalletMaster PM ON IC.FROMPalletMasterId = PM.PalletMasterId
	LEFT JOIN PalletMaster PM1 ON IC.ToPalletMasterId = PM1.PalletMasterId
		LEFT JOIN  ( 
		SELECT  
		ISNULL(SUM(Quantity),0) - ISNULL(SUM(PendingQuantity),0) AS UsedQuantity
		,ItemConvertId
		FROM ItemConvertDetails WHERE TransactionType = 'I'
		GROUP BY ItemConvertId
		)IC1
		ON IC1.ItemConvertId = IC.ItemConvertId
	WHERE IC.ItemConvertId = @itemConvertId

	
	SELECT DISTINCT --ICD.FromItemMasterId AS ItemMasterId,
	ICD2.*--,IM.ItemName AS ItemName
	,ICD3.ItemMasterId AS ToItemMasterId,ICD3.ItemName AS ToItemName,ICD3.Quantity - ICD3.ActualPendingQuantity AS UsedQuantity
	,ICD2.Quantity AS PreQuantity,ICD3.BatchNo AS InwardBatchNo
	,ICD3.Quantity AS InwardQuantity
	,ICD3.Unit AS InwardUnit
	 FROM ItemConvert SR With (Nolock)
		LEFT JOIN (
			SELECT IM.ItemMasterId,IM.ItemName,
			ICD.ItemConvertId,
			ICD.PendingQuantity AS ActualPendingQuantity,
			(PreTable.PendingQuantity + ICD.Quantity) AS PendingQuantity --ICD.PENDINGQUANTITY
			,ICD.Unit,ICD.BatchNo,ICD.Quantity,ICD.ItemConvertDetailsId			,ICD.ReferanceBatchDetailsStockId,ICD.ReferanceType,ICD.DocumentDetailsId,ICD.DocumentType,ICD.DivisionMasterId
			,PreTable.PendingQuantity AS PreDocumentPendingQuantity,ICD.Remarks
			FROM ItemConvertDetails ICD 
			LEFT JOIN Munim003..ItemMaster IM
			ON ICD.ItemMasterId = IM.ItemMasterId 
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
			ON PreTable.DocumentDetailsId = ICD.DocumentDetailsId AND PreTable.DocumentType = ICD.DocumentType
			WHERE ICD.ParentItemConvertDetailsId = 0
		) AS ICD2
		ON SR.ItemConvertId = ICD2.ItemConvertId 
		LEFT JOIN (
			SELECT IM.ItemMasterId,IM.ItemName,ICD.ItemConvertId,ICD.ParentItemConvertDetailsId,
			ICD.PendingQuantity,ICD.Unit,ICD.BatchNo,ICD.Quantity,ICD.ItemConvertDetailsId
			,ICD.ItemConvertDetailsId AS DocumentDetailsId,ICD.ReferanceBatchDetailsStockId,ICD.ReferanceType,ICD.PendingQuantity AS ActualPendingQuantity
			FROM ItemConvertDetails  ICD 
			LEFT JOIN Munim003..ItemMaster IM
			ON ICD.ItemMasterId = IM.ItemMasterId 
			WHERE ParentItemConvertDetailsId > 0
		) AS ICD3
		ON ICD3.ParentItemConvertDetailsId = ICD2.ItemConvertDetailsId
	WHERE SR.ItemConvertId = @itemConvertId 


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END