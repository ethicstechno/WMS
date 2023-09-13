USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertProdRecAtJobWorkerGet')
BEGIN
	
	DROP PROCEDURE WMS_ItemConvertProdRecAtJobWorkerGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertProdRecAtJobWorkerGet 
* PURPOSE	: For get the ItemConvertProdRecAtJobWorker records 
* REMARKS	: 
* CREATED ON: 13.09.2023
* AUTHOR	: NISARGI PATEL
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertProdRecAtJobWorkerGet]
(
	@Fromdate date='2023-04-01',
	@todate date='2023-04-30',
	@FromPalletMasterId NUMERIC(18,0)=0,
	@toPalletMasterId NUMERIC(18,0)=0,
	@FromItemMasterId NUMERIC(18,0)=0,
	@toItemMasterId NUMERIC(18,0)=0,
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
		SR.ItemConvertProdRecAtJobWorkerId,
		SR.DocumentNo,CONVERT(VARCHAR,SR.DocumentDate, 105) AS DocumentDate,
		LM.LocationName AS FromLocationName,LM1.LocationName AS ToLocationName
		,PM.PalletName AS FromPalletName,PM1.PalletName AS ToPalletName,
		--ICD2.ItemName AS FromItemName,ICD3.ItemName AS ToItemName,
		SR1.UsedQuantity
		FROM ItemConvertProdRecAtJobWorker SR With (Nolock)
		--LEFT JOIN (
		--	SELECT IM.ItemMasterId,IM.ItemName,ICD.ItemConvertProdRecAtJobWorkerId,ICD.PendingQuantity,ICD.Unit,ICD.BatchNo,ICD.Quantity,ICD.ItemConvertProdRecAtJobWorkerDetailsId
		--	,ICD.ItemConvertProdRecAtJobWorkerDetailsId AS DocumentDetailsId,ICD.ReferanceBatchDetailsStockId,ICD.ReferanceType
		--	FROM ItemConvertProdRecAtJobWorkerDetails ICD 
		--	LEFT JOIN Munim003..ItemMaster IM
		--	ON ICD.ItemMasterId = IM.ItemMasterId 
		--	WHERE ICD.ParentItemConvertProdRecAtJobWorkerDetailsId = 0
		--) AS ICD2
		--ON SR.ItemConvertProdRecAtJobWorkerId = ICD2.ItemConvertProdRecAtJobWorkerId 
		--LEFT JOIN (
		--	SELECT IM.ItemMasterId,IM.ItemName,ICD.ItemConvertProdRecAtJobWorkerId,ICD.ParentItemConvertProdRecAtJobWorkerDetailsId,
		--	ICD.PendingQuantity,ICD.Unit,ICD.BatchNo,ICD.Quantity,ICD.ItemConvertProdRecAtJobWorkerDetailsId
		--	,ICD.ItemConvertProdRecAtJobWorkerDetailsId AS DocumentDetailsId,ICD.ReferanceBatchDetailsStockId,ICD.ReferanceType
		--	FROM ItemConvertProdRecAtJobWorkerDetails  ICD 
		--	LEFT JOIN Munim003..ItemMaster IM
		--	ON ICD.ItemMasterId = IM.ItemMasterId 
		--	WHERE ParentItemConvertProdRecAtJobWorkerDetailsId > 0
		--) AS ICD3
		--ON ICD3.ParentItemConvertProdRecAtJobWorkerDetailsId = ICD2.ItemConvertProdRecAtJobWorkerDetailsId
		LEFT JOIN  ( 
		SELECT  
		ISNULL(SUM(Quantity),0) - ISNULL(SUM(PendingQuantity),0) AS UsedQuantity
		,ItemConvertProdRecAtJobWorkerId
		FROM ItemConvertProdRecAtJobWorkerDetails 
		GROUP BY ItemConvertProdRecAtJobWorkerId
		)SR1
		ON SR1.ItemConvertProdRecAtJobWorkerId = SR.ItemConvertProdRecAtJobWorkerId
		LEFT JOIN LocationMaster LM
		ON SR.FromLocationMasterId = LM.LocationMasterId
		LEFT JOIN LocationMaster LM1
		ON SR.ToLocationMasterId = LM1.LocationMasterId
		LEFT JOIN PalletMaster PM
		ON SR.FromPalletMasterId = PM.PalletMasterId
		LEFT JOIN PalletMaster PM1
		ON SR.ToPalletMasterId = PM1.PalletMasterId
		--LEFT JOIN Munim003..ItemMaster IM
		--ON SRD.FromItemMasterId = IM.ItemMasterId
		--LEFT JOIN Munim003..ItemMaster IM1
		--ON SRD.ToItemMasterId = IM1.ItemMasterId
		WHERE 
		SR.CompanyMasterId = ' +  CONVERT(VARCHAR(18),@companyMasterId) +' AND
		SR.BranchGodownMasterId = ' +  CONVERT(VARCHAR(18),@branchGodownMasterId) +' AND
		SR.DocumentDate >=''' + CONVERT(VARCHAR(18),@Fromdate) + ''' AND
		SR.DocumentDate <=''' + CONVERT(VARCHAR(18),@todate) +''''

		IF @FromPalletMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.FromPalletMasterId = ' +  CONVERT(VARCHAR(18),@FromPalletMasterId)
		END
		IF @toPalletMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.ToPalletMasterId= ' +  CONVERT(VARCHAR(18),@toPalletMasterId) 
		END
		IF @FromItemMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.FromItemMasterId = ' +  CONVERT(VARCHAR(18),@FromItemMasterId) 
		END
		IF @toItemMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.ToItemMasterId = ' +  CONVERT(VARCHAR(18),@toItemMasterId) 
		END
		
	

		PRINT @sqlString
		EXEC (@sqlString)


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END

				   
		