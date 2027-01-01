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
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	
	SELECT LT.*,ISNULL(GM.GodownName,'') GodownName,
	ISNULL(CM.CompanyName,'') CompanyName,
	ISNULL(GM1.GodownName,'') BranchGodownName,
	ISNULL(LM1.LocationName,'') ToLocationName,
	ISNULL(LM.LocationName,'') CurrentLocationName,
	ISNULL(PM.PalletName,'') PalletName,LT1.UsedQuantity
	FROM LocationTransfer LT
	LEFT JOIN  Munim003..GodownMaster GM ON LT.GodownMasterId=GM.GodownMasterId
	LEFT JOIN Munim003..CompanyMaster CM ON CM.CompanyMasterId = LT.CompanyMasterId
	LEFT JOIN Munim003..GodownMaster GM1 ON GM1.GodownMasterId = LT.BranchGodownMasterId
	LEFT JOIN LocationMaster LM ON LT.CurrentLocationMasterId = LM.LocationMasterId
	LEFT JOIN LocationMaster LM1 ON LT.ToLocationMasterId = LM1.LocationMasterId
	LEFT JOIN PalletMaster PM ON LT.PalletMasterId = PM.PalletMasterId
	LEFT JOIN  ( 
		SELECT  
		ISNULL(SUM(Quantity),0) - ISNULL(SUM(PendingQuantity),0) AS UsedQuantity
		,LocationTransferId
		FROM LocationTransferDetails
		GROUP BY LocationTransferId
		)LT1
		ON LT1.LocationTransferId = LT.LocationTransferId
	WHERE LT.LocationTransferId = @locationTransferId

	
	SELECT DISTINCT (PreTable.PendingQuantity + LTD.Quantity) AS PendingQuantity,LTD.*,IM.ItemName ,
	LTD.Quantity - LTD.PendingQuantity AS UsedQuantity,
	LTD.Quantity AS PreQuantity,DM.DivisionName
	FROM LocationTransferDetails LTD
	INNER JOIN Munim003..DivisionMaster DM
	ON LTD.DivisionMasterId = DM.DivisionMasterId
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

END
GO
