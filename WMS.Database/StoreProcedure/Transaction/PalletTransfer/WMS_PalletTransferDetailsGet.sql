IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_PalletTransferDetailsGet')
BEGIN
	
	DROP PROCEDURE WMS_PalletTransferDetailsGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_PalletTransferDetailsGet 23
* PURPOSE	: For get the PalletTransfer records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_PalletTransferDetailsGet]
(
	@palletTransferId NUMERIC(18,0)
)
WITH ENCRYPTION
AS

BEGIN
	
	SET NOCOUNT ON;   
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	
	SELECT PT.*,
	ISNULL(CM.CompanyName,'') CompanyName,
	ISNULL(GM1.GodownName,'') BranchGodownName,
	ISNULL(LM.LocationName,'') FromLocationName,ISNULL(LM1.LocationName,'') ToLocationName,
	ISNULL(PM.PalletName,'') FROMPalletName,
	ISNULL(PM1.PalletName,'') ToPalletName,PT1.UsedQuantity
	FROM PalletTransfer PT
	LEFT JOIN Munim003..CompanyMaster CM ON CM.CompanyMasterId = PT.CompanyMasterId
	LEFT JOIN Munim003..GodownMaster GM1 ON GM1.GodownMasterId = PT.BranchGodownMasterId
	LEFT JOIN LocationMaster LM ON PT.FromLocationMasterId = LM.LocationMasterId
	LEFT JOIN LocationMaster LM1 ON PT.ToLocationMasterId = LM1.LocationMasterId
	LEFT JOIN PalletMaster PM ON PT.FROMPalletMasterId = PM.PalletMasterId
	LEFT JOIN PalletMaster PM1 ON PT.ToPalletMasterId = PM1.PalletMasterId
	LEFT JOIN  ( 
		SELECT  
		ISNULL(SUM(Quantity),0) - ISNULL(SUM(PendingQuantity),0) AS UsedQuantity
		,PalletTransferId
		FROM PalletTransferDetails 
		GROUP BY PalletTransferId
	)PT1
	ON PT1.PalletTransferId = PT.PalletTransferId
	WHERE PT.PalletTransferId = @palletTransferId

	
	SELECT 
	DISTINCT 
	DM.DivisionName,ISNULL((PreTable.PendingQuantity + PTD.Quantity),0) AS PendingQuantity
	,PTD.*
	,IM.ItemName
	,PTD.Quantity - PTD.PendingQuantity AS UsedQuantity
	,PTD.Quantity AS PreQuantity,PreTable.PendingQuantity AS PreDocumentPendingQuantity
	FROM PalletTransferDetails PTD
	INNER JOIN	Munim003..ItemMaster IM 
	ON PTD.ItemMasterId=IM.ItemMasterId
	INNER JOIN Munim003..DivisionMaster DM
	ON PTD.DivisionMasterId = DM.DivisionMasterId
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
	ON PreTable.DocumentDetailsId = PTD.DocumentDetailsId AND PreTable.DocumentType = PTD.DocumentType
	WHERE PalletTransferId = @palletTransferId 


	SET NOCOUNT OFF

END
GO