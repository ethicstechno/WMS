IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_StockReceiptDetailsGet')
BEGIN
	
	DROP PROCEDURE WMS_StockReceiptDetailsGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_StockReceiptDetailsGet 79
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
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	
	SELECT 
	SR.*,
	ISNULL(GM.GodownName,'') GodownName,
	ISNULL(LM.LocationName,'') LocationName,
	ISNULL(PM.PalletName,'') PalletName,UsedQuantity,
	ISNULL(CM.CompanyName,'') CompanyName,
	ISNULL(GM1.GodownName,'') BranchGodownName,
	ISNULL(CAT.CategoryName,'') CategoryName,
	ISNULL(DM.DivisionName,'') DivisionName,
	ISNULL(AM.AccountName,'') PartyAccountName
	FROM StockReceipt SR
	LEFT JOIN Munim003..GodownMaster GM ON SR.GodownMasterId=GM.GodownMasterId
	LEFT JOIN LocationMaster LM ON SR.LocationMasterId = LM.LocationMasterId
	LEFT JOIN PalletMaster PM ON SR.PalletMasterId = PM.PalletMasterId
	LEFT JOIN Munim003..GodownMaster GM1  ON GM1.GodownMasterID = SR.BranchGodownMasterID
	LEFT JOIN Munim003..CompanyMaster CM ON CM.CompanyMasterId = SR.CompanyMasterId
	LEFT JOIN Munim003..CategoryMaster CAT ON CAT.CategoryMasterId = SR.CategoryMasterId
	LEFT JOIN Munim003..DivisionMaster DM ON DM.DivisionMasterId = SR.DivisionMasterId
	LEFT JOIN Munim003..AccountMaster AM ON AM.AccountMasterId = SR.PartyAccountMasterId
	LEFT JOIN
			(
				SELECT  
				ISNULL(SUM(Quantity),0) - ISNULL(SUM(PendingQuantity),0) AS UsedQuantity
				,StockReceiptId
				FROM StockReceiptDetails 
				GROUP BY StockReceiptId
			) SR1 ON SR1.StockReceiptId = SR.StockReceiptId
	WHERE SR.StockReceiptId = @stockReceiptId

	
	SELECT 
	DISTINCT 
	ISNULL(LM.LocationName,'') LocationName,
	ISNULL(PM.PalletName,'') PalletName,
	ISNULL(SOD.PendingQuantity,0) - ISNULL(MUsedQuantity,0) AS PendingQuantity,
	SOD.*,IM.ItemName,SOD.Quantity AS PreQuantity,
	CASE WHEN ISNULL(MUsedQuantity,0) > 0 THEN ISNULL(MUsedQuantity,0) ELSE 
	SOD.Quantity - SOD.PendingQuantity END AS UsedQuantity
	FROM StockReceiptDetails SOD
	INNER JOIN	Munim003..ItemMaster IM 
	ON SOD.ItemMasterId=IM.ItemMasterId	
	LEFT JOIN (
				SELECT 
				 ISNULL(SUM(Quantity),0) - ISNULL(SUM(AvailableQuantity),0) AS MUsedQuantity
				,SRBDS.StockReceiptBatchDetailsStockId
				FROM Munim003..StockReceiptBatchDetails SRBD
				INNER JOIN Munim003..StockReceiptBatchDetailsStock SRBDS
				ON SRBD.StockReceiptBatchDetailsId = SRBDS.StockReceiptBatchDetailsId
				GROUP BY 
				SRBDS.StockReceiptBatchDetailsStockId
			)TMP ON TMP.StockReceiptBatchDetailsStockId = SOD.ReferanceBatchDetailsStockId 
	LEFT JOIN LocationMaster LM ON SOD.LocationMasterId = LM.LocationMasterId
	LEFT JOIN PalletMaster PM ON SOD.PalletMasterId = PM.PalletMasterId
	WHERE StockReceiptId = @stockReceiptId 

	
	SET NOCOUNT OFF

END
GO