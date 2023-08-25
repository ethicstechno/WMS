USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_StockReceiptGet')
BEGIN
	
	DROP PROCEDURE WMS_StockReceiptGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_StockReceiptGet 
* PURPOSE	: For get the StockReceipt records 
* REMARKS	: 
* CREATED ON: 21.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_StockReceiptGet]
(
	@Fromdate date='2023-05-01',
	@todate date='2023-05-30',
	@categorymasterId NUMERIC(18,0)=0,
	@locationMasterId NUMERIC(18,0)=0,
	@palletMasterId NUMERIC(18,0)=0,
	@itemMasterId NUMERIC(18,0)=0,
	@companyMasterId NUMERIC(18,0)=0,
	@branchGodownMasterId NUMERIC(18,0)=0
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @sqlString NVARCHAR(max) =''

	SET @sqlString = '
		SELECT 
		SR.DocumentNo AS DocNo,
		SR.StockReceiptId,
		CM.CategoryName +'' / '' +CONVERT(VARCHAR(18),SR.DocumentNo) AS DocumentNo,
		CONVERT(VARCHAR,SR.DocumentDate, 105) AS DocumentDate,
		DM.DivisionName,
		LM.LocationName,PM.PalletName,--IM.ItemName,
		ISNULL(SR1.UsedQuantity,0) AS UsedQuantity	 	
		FROM StockReceipt SR With (Nolock)
		LEFT JOIN  ( 
		SELECT  
		case when ISNULL(SUM(MUsedQuantity),0) > 0 then  ISNULL(SUM(MUsedQuantity),0) else
		ISNULL(SUM(SRD.Quantity),0) - ISNULL(SUM(SRD.PendingQuantity),0) end 
		AS UsedQuantity
		,SRD.StockReceiptId
		FROM StockReceiptDetails SRD
		LEFT JOIN (
		SELECT ISNULL(SUM(Quantity),0) - ISNULL(SUM(AvailableQuantity),0) AS MUsedQuantity,SRBDS.StockReceiptBatchDetailsStockId
		FROM Munim003..StockReceiptBatchDetails SRBD
		INNER JOIN Munim003..StockReceiptBatchDetailsStock SRBDS
		ON SRBD.StockReceiptDetailsId = SRBDS.StockReceiptDetailsId
		GROUP BY SRBDS.StockReceiptBatchDetailsStockId
		)TMP
		ON TMP.StockReceiptBatchDetailsStockId = SRD.ReferanceBatchDetailsStockId 
		GROUP BY StockReceiptId
		)SR1
		ON SR1.StockReceiptId = SR.StockReceiptId
		LEFT JOIN LocationMaster LM
		ON SR.LocationMasterId = LM.LocationMasterId
		LEFT JOIN PalletMaster PM
		ON SR.PalletMasterId = PM.PalletMasterId
		LEFT JOIN Munim003..CategoryMaster CM
		ON SR.CategoryMasterId = CM.CategoryMasterId
		LEFT JOIN Munim003..DivisionMaster DM
		ON SR.DivisionMasterId = DM.DivisionMasterId
		WHERE 
		SR.CompanyMasterId = ' +  CONVERT(VARCHAR(18),@companyMasterId) +' AND
		SR.BranchGodownMasterId = ' +  CONVERT(VARCHAR(18),@branchGodownMasterId) +' AND
		SR.DocumentDate >=''' + CONVERT(VARCHAR(18),@Fromdate) + ''' AND
		SR.DocumentDate <=''' + CONVERT(VARCHAR(18),@todate) +''''

		IF @categorymasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.CategoryMasterId = ' +  CONVERT(VARCHAR(18),@categorymasterId)
		END
		IF @locationMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.LocationMasterId = ' +  CONVERT(VARCHAR(18),@locationMasterId) 
		END
		IF @palletMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.PalletMasterId = ' +  CONVERT(VARCHAR(18),@palletMasterId) 
		END
		--IF @itemMasterId > 0
		--BEGIN
		--SET @sqlString = @sqlString + '
		--AND SRD.ItemMasterId = ' +  CONVERT(VARCHAR(18),@itemMasterId) 
		--END
		
		PRINT @sqlString
		EXEC (@sqlString)


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END

				   
		