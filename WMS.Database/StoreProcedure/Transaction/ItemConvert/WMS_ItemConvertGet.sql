IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertGet')
BEGIN
	
	DROP PROCEDURE WMS_ItemConvertGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertGet 
* PURPOSE	: For get the ItemConvert records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertGet]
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
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @sqlString NVARCHAR(max) =''

	SET @sqlString = '
		SELECT 
		SR.ItemConvertId,
		SR.DocumentNo,CONVERT(VARCHAR,SR.DocumentDate, 105) AS DocumentDate,
		LM.LocationName AS FromLocationName,LM1.LocationName AS ToLocationName
		,PM.PalletName AS FromPalletName,PM1.PalletName AS ToPalletName
		--ICD2.ItemName AS FromItemName,ICD3.ItemName AS ToItemName,
		--SR1.UsedQuantity
		,case when sr.DocumentDate> dt.DataLockTillDate then ISNULL(SR1.UsedQuantity,0) else (SELECT SUM(Quantity) FROM ItemConvertDetails where TransactionType = ''O'' AND ItemConvertId = SR.ItemConvertId) end AS UsedQuantity
		,(SELECT SUM(Quantity) FROM ItemConvertDetails WHERE TransactionType = ''O'' AND ItemConvertId = SR.ItemConvertId) AS TotalOWQuantity
		,(SELECT SUM(Quantity) FROM ItemConvertDetails WHERE TransactionType = ''I'' AND ItemConvertId = SR.ItemConvertId) AS TotalIWQuantity
		,GM.GodownName AS BranchName
		FROM ItemConvert SR With (Nolock)
		LEFT JOIN  ( 
		SELECT  
		ISNULL(SUM(Quantity),0) - ISNULL(SUM(PendingQuantity),0) AS UsedQuantity
		,ItemConvertId
		FROM ItemConvertDetails 
		GROUP BY ItemConvertId
		)SR1
		ON SR1.ItemConvertId = SR.ItemConvertId
		LEFT JOIN LocationMaster LM
		ON SR.FromLocationMasterId = LM.LocationMasterId
		LEFT JOIN LocationMaster LM1
		ON SR.ToLocationMasterId = LM1.LocationMasterId
		LEFT JOIN PalletMaster PM
		ON SR.FromPalletMasterId = PM.PalletMasterId
		LEFT JOIN PalletMaster PM1
		ON SR.ToPalletMasterId = PM1.PalletMasterId
		LEFT JOIN Munim003..GodownMaster GM
		ON  SR.BranchGodownMasterId = GM.GodownMasterId
		--LEFT JOIN Munim003..ItemMaster IM
		--ON SRD.FromItemMasterId = IM.ItemMasterId
		--LEFT JOIN Munim003..ItemMaster IM1
		--ON SRD.ToItemMasterId = IM1.ItemMasterId
		left join (select min(DataLockTillDate)DataLockTillDate,BranchGodownMasterId,CompanyMasterId from Munim003..CategoryWiseDataLock
		where CategoryMasterId=459 group by BranchGodownMasterId,CompanyMasterId)dt on dt.BranchGodownMasterId=sr.BranchGodownMasterId
		and dt.CompanyMasterId=sr.CompanyMasterId 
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
		
	

		
		EXEC (@sqlString)


	SET NOCOUNT OFF

END

				   
		
GO

				   
		