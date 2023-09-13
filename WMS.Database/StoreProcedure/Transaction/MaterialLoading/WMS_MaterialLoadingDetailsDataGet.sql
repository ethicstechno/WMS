USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MaterialLoadingDetailsDataGet')
BEGIN
	
	DROP PROCEDURE WMS_MaterialLoadingDetailsDataGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_MaterialLoadingDetailsDataGet  8058,' ','2023-01-01','2023-07-30',153
* PURPOSE	: For get the MaterialLoading records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_MaterialLoadingDetailsDataGet]
(
	@accountMasterId NUMERIC(18,0),
	@docNo VARCHAR(100),
	@fromDate date='2023-04-01',
	@toDate date='2023-04-30',
	@categoryMasterId NUMERIC(18,0),
	@companyMasterId NUMERIC(18,0),
	@branchGodownMasterId NUMERIC(18,0)
)
WITH ENCRYPTION
AS

BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @sqlString NVARCHAR(max) =''

		SET @sqlString = 
		'SELECT 
		S.SalesAdviceId,
		SD.SalesAdviceDetailsId,
		SDC.SalesAdviceDetailsCalculationId,
		CategoryName + '' / '' + CONVERT(VARCHAR(18),DocumentNo) AS DocNo,
		CONVERT(VARCHAR,DocumentDate, 105) AS DocumentDate,
		DivisionName,
		S.DivisionMasterId,
		SD.ItemMasterId,
		I.ItemName AS ItemName,
		SDC.BatchNo,
		SD.Unit,
		((SDC.Quantity-SDC.CancelledQuantity) - ISNULL(SavedQty,0)) AS AdviceQty,
		0 AS LodingQty,
		0 AS BreakageQty,
		0 AS PalletMasterId,
		'''' AS PalletName,
		SDC.ReferenceId AS ReferanceBatchDetailsStockId,
		REPLACE(SDC.TableName,''BatchDetails'','''') AS ReferanceType
		FROM Munim003..SalesAdvice S
		INNER JOIN  Munim003..SalesAdviceDetails SD
		ON S.SalesAdviceId = SD.SalesAdviceId 
		 AND CompanyMasterId = ' + CONVERT(VARCHAR(18),@companyMasterId) + '
		 AND BranchGodownMasterId = ' + CONVERT(VARCHAR(18),@branchGodownMasterId) + '
		'
		IF @accountMasterId > 0
		BEGIN
			SET @sqlString =  @sqlString + ' AND PartyAccountMasterId = ' + CONVERT(VARCHAR(18),@accountMasterId) + ''
		END
		IF LEN(@docNo) > 0
		BEGIN
			SET @sqlString =  @sqlString + ' AND DocumentNo = ''' + @docNo + ''''
		END
		IF @categoryMasterId > 0
		BEGIN
			SET @sqlString =  @sqlString + ' AND S.CategoryMasterId = ' + CONVERT(VARCHAR(18),@categoryMasterId) + ''
		END
		SET @sqlString =  @sqlString + ' AND DocumentDate >=''' + CONVERT(VARCHAR(18),@Fromdate) + ''' 
		AND DocumentDate <=''' + CONVERT(VARCHAR(18),@todate) + '''
		INNER JOIN Munim003..SalesAdviceDetailsCalculation SDC
		ON SD.SalesAdviceDetailsId = SDC.SalesAdviceDetailsId AND SDC.ReferenceId > 0 --AND SDC.PendingQuantity > 0
		
		--AND SDC.ReferenceId NOT IN (SELECT ReferanceBatchDetailsStockId FROM MaterialLoadingdetailspalletlink)
		
		LEFT JOIN Munim003..CategoryMaster C
		ON S.CategoryMasterId = C.CategoryMasterId
		LEFT JOIN Munim003..DivisionMaster D
		ON S.DivisionMasterId = D.DivisionMasterId
		LEFT JOIN Munim003..ItemMaster I
		ON SD.ItemMasterId = I.ItemMasterId
		LEFT JOIN (
		SELECT SalesAdviceDetailsCalculationId,SUM(LodingQty) AS SavedQty --+ BreackageQty
		FROM MaterialLoadingdetails
		GROUP BY SalesAdviceDetailsCalculationId
		) AS TEMQTY
		ON TEMQTY.SalesAdviceDetailsCalculationId = SDC.SalesAdviceDetailsCalculationId 
		WHERE ((SDC.Quantity-SDC.CancelledQuantity) - ISNULL(SavedQty,0)) > 0
		ORDER BY SDC.SalesAdviceDetailsCalculationId 
		
		'
	
		PRINT @sqlString
		EXEC (@sqlString)


	SET NOCOUNT OFF
	SET XACT_ABORT OFF
END