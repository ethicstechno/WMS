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
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	
	SELECT IC.*,
	ISNULL(CM.CompanyName,'') CompanyName,
	ISNULL(GM1.GodownName,'') BranchGodownName,
	ISNULL(LM.LocationName,'') FromLocationName,ISNULL(LM1.LocationName,'') ToLocationName,
	ISNULL(PM.PalletName,'') FromPalletName,
	ISNULL(PM1.PalletName,'') ToPalletName,IC1.UsedQuantity
	FROM ItemConvert IC
	LEFT JOIN Munim003..CompanyMaster CM ON CM.CompanyMasterId = IC.CompanyMasterId
	LEFT JOIN Munim003..GodownMaster GM1 ON GM1.GodownMasterId = IC.BranchGodownMasterId
	LEFT JOIN LocationMaster LM ON IC.FromLocationMasterId = LM.LocationMasterId
	LEFT JOIN LocationMaster LM1 ON IC.ToLocationMasterId = LM1.LocationMasterId
	LEFT JOIN PalletMaster PM ON IC.FROMPalletMasterId = PM.PalletMasterId
	LEFT JOIN PalletMaster PM1 ON IC.ToPalletMasterId = PM1.PalletMasterId
	LEFT JOIN  
	( 
		SELECT  
		ISNULL(SUM(Quantity),0) - ISNULL(SUM(PendingQuantity),0) AS UsedQuantity
		,ItemConvertId
		FROM ItemConvertDetails WHERE TransactionType = 'I'
		GROUP BY ItemConvertId
	)IC1
	ON IC1.ItemConvertId = IC.ItemConvertId
	WHERE IC.ItemConvertId = @itemConvertId

	
	SELECT DISTINCT 
	IM.ItemMasterId,
	IM.ItemName,
	ICD.ItemConvertId,
	ICD.PendingQuantity AS ActualPendingQuantity,
	ICD.Unit,ICD.BatchNo,ICD.Quantity,
	ICD.ItemConvertDetailsId,
	ICD.ReferanceBatchDetailsStockId,
	ICD.ReferanceType,
	ICD.DocumentDetailsId,
	ICD.DocumentType,
	ICD.DivisionMasterId,
	DM.DivisionName,
	ICD.Remarks,
	(PreTable.PendingQuantity + ICD.Quantity) AS PendingQuantity,
	PreTable.PendingQuantity AS PreDocumentPendingQuantity,
	IM1.ItemMasterId AS ToItemMasterId,
	IM1.ItemName AS ToItemName,
	ICD2.Quantity - ICD2.PendingQuantity AS UsedQuantity,
	ICD.Quantity AS PreQuantity,
	ICD2.BatchNo AS InwardBatchNo,
	ICD2.Quantity AS InwardQuantity,
	ICD2.Unit AS InwardUnit,
	ISNULL(LM.LocationName,'') LocationName,
	ISNULL(LM1.LocationName,'') ToLocationName,
	ISNULL(PM.PalletName,'') PalletName,
	ISNULL(PM1.PalletName,'') ToPalletName,
	ICD.FromLocationMasterId AS LocationMasterId,
	ICD.ToLocationMasterId,
	ICD.FromPalletMasterId AS PalletMasterId,
	ICD.ToPalletMasterId
	FROM ItemConvert SR With (Nolock)
	INNER JOIN  ItemConvertDetails ICD
	ON SR.ItemConvertId=ICD.ItemConvertId AND ICD.Transactiontype='O'
	INNER JOIN Munim003..DivisionMaster DM
	ON ICD.DivisionMasterId = DM.DivisionMasterId
	LEFT JOIN LocationMaster LM ON ICD.FromLocationMasterId = LM.LocationMasterId
	LEFT JOIN LocationMaster LM1 ON ICD.ToLocationMasterId = LM1.LocationMasterId
	LEFT JOIN PalletMaster PM ON ICD.FromPalletMasterId = PM.PalletMasterId
	LEFT JOIN PalletMaster PM1 ON ICD.ToPalletMasterId = PM1.PalletMasterId
	LEFT JOIN Munim003..ItemMaster IM
	ON ICD.ItemMasterId = IM.ItemMasterId 
	LEFT JOIN  ItemConvertDetails ICD2
	ON SR.ItemConvertId=ICD2.ItemConvertId AND ICD2.Transactiontype='I' AND ICD2.ParentItemConvertDetailsId = ICD.ItemConvertDetailsId
	LEFT JOIN Munim003..ItemMaster IM1
	ON ICD2.ItemMasterId = IM1.ItemMasterId 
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
	WHERE SR.ItemConvertId = @itemConvertId
	
	SET NOCOUNT OFF

END
GO