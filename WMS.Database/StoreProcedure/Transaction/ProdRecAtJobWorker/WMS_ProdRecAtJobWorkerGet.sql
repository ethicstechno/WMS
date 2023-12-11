USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ProdRecAtJobWorkerGet')
BEGIN
	
	DROP PROCEDURE WMS_ProdRecAtJobWorkerGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_ProdRecAtJobWorkerGet 
* PURPOSE	: For get the ProdRecAtJobWorker records 
* REMARKS	: 
* CREATED ON: 13.09.2023
* AUTHOR	: NISARGI PATEL
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ProdRecAtJobWorkerGet]
(
	@Fromdate date='2023-05-01',
	@todate date='2023-05-30',
	@categorymasterId NUMERIC(18,0)=0,
	--@locationMasterId NUMERIC(18,0)=0,
	--@palletMasterId NUMERIC(18,0)=0,
	--@itemMasterId NUMERIC(18,0)=0,
	@companyMasterId NUMERIC(18,0)=0,
	@branchGodownMasterId NUMERIC(18,0)=0,
	@divisionMasterId NUMERIC(18,0)=0,
	@partyAccountMasterId NUMERIC(18,0)=0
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
		SR.ProdRecAtJobWorkerId,
		CM.CategoryName +'' / '' +CONVERT(VARCHAR(18),SR.DocumentNo) AS DocumentNo,
		CONVERT(VARCHAR,SR.DocumentDate, 105) AS DocumentDate,
		DM.DivisionName,
		LM.LocationName,PM.PalletName,--IM.ItemName,
		ISNULL(SR1.UsedQuantity,0) AS UsedQuantity
		,GM.GodownName AS BranchName
		,GM1.GodownName
		,AM.AccountName AS PartyAccountName
		,(SELECT SUM(Quantity) FROM ProdRecAtJobWorkerDetails WHERE ProdRecAtJobWorkerId = SR.ProdRecAtJobWorkerId) AS TotalQuantity	 	
		FROM ProdRecAtJobWorker SR With (Nolock)
		LEFT JOIN  ( 
		SELECT  
		case when ISNULL(SUM(MUsedQuantity),0) > 0 then  ISNULL(SUM(MUsedQuantity),0) else
		ISNULL(SUM(SRD.Quantity),0) - ISNULL(SUM(SRD.PendingQuantity),0) end 
		AS UsedQuantity
		,SRD.ProdRecAtJobWorkerId
		FROM ProdRecAtJobWorkerDetails SRD
		LEFT JOIN (
		SELECT ISNULL(SUM(Quantity),0) - ISNULL(SUM(AvailableQuantity),0) AS MUsedQuantity,SRBDS.ProdRecAtJobWorkerBatchDetailsStockId
		FROM Munim003..ProdRecAtJobWorkerBatchDetails SRBD
		INNER JOIN Munim003..ProdRecAtJobWorkerBatchDetailsStock SRBDS
		ON SRBD.ProdRecAtJobWorkerDetailsId = SRBDS.ProdRecAtJobWorkerDetailsId
		GROUP BY SRBDS.ProdRecAtJobWorkerBatchDetailsStockId
		)TMP
		ON TMP.ProdRecAtJobWorkerBatchDetailsStockId = SRD.ReferanceBatchDetailsStockId 
		GROUP BY ProdRecAtJobWorkerId
		)SR1
		ON SR1.ProdRecAtJobWorkerId = SR.ProdRecAtJobWorkerId
		LEFT JOIN LocationMaster LM
		ON SR.LocationMasterId = LM.LocationMasterId
		LEFT JOIN PalletMaster PM
		ON SR.PalletMasterId = PM.PalletMasterId
		LEFT JOIN Munim003..CategoryMaster CM
		ON SR.CategoryMasterId = CM.CategoryMasterId
		LEFT JOIN Munim003..DivisionMaster DM
		ON SR.DivisionMasterId = DM.DivisionMasterId
		LEFT JOIN Munim003..GodownMaster GM
		ON  SR.BranchGodownMasterId = GM.GodownMasterId
		LEFT JOIN Munim003..GodownMaster GM1
		ON  SR.GodownMasterId = GM1.GodownMasterId
		LEFT JOIN Munim003..AccountMaster AM 
		ON  SR.PartyAccountMasterId = AM.AccountMasterId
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
	--IF @locationMasterId > 0
		--BEGIN
		--SET @sqlString = @sqlString + '
		--AND SR.LocationMasterId = ' +  CONVERT(VARCHAR(18),@locationMasterId) 
		--END
		--IF @palletMasterId > 0
		--BEGIN
		--SET @sqlString = @sqlString + '
		--AND SR.PalletMasterId = ' +  CONVERT(VARCHAR(18),@palletMasterId) 
		--END
		IF @divisionMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.DivisionMasterId = ' +  CONVERT(VARCHAR(18),@divisionMasterId) 
		END
		IF @partyAccountMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.PartyAccountMasterId = ' +  CONVERT(VARCHAR(18),@partyAccountMasterId) 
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