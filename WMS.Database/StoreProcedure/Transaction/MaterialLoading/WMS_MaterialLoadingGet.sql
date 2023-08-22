USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MaterialLoadingGet')
BEGIN
	
	DROP PROCEDURE WMS_MaterialLoadingGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_MaterialLoadingGet
* PURPOSE	: For get the MaterialLoading records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_MaterialLoadingGet]
(
	@Fromdate date='2023-04-01',
	@todate date='2023-04-30',
	@palletMasterId NUMERIC(18,0)=0,
	@locationMasterId NUMERIC(18,0)=0,
	@partyAccountMasterId NUMERIC(18,0)=0,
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
		SR.MaterialLoadingId
		,SR1.AccountName 
		,SR.DocumentNo
		,CONVERT(VARCHAR,SR.DocumentDate, 105) AS DocumentDate
		,AdviceNo
		,AdviceDate
		,0 AS UsedQuantity
		,TotalLodingQty AS TotalAdviceQty
		,TotalLodingQty
		,TotalBreakageQty
		FROM MaterialLoading SR With (Nolock)
		LEFT JOIN  ( 
		SELECT  
		ISNULL(SUM(LodingQty),0) AS TotalLodingQty, ISNULL(SUM(BreakageQty),0) AS TotalBreakageQty
		, ISNULL(SUM(AdviceQty),0) AS TotalAdviceQty
		,MaterialLoadingId,MAX(TMP.AdviceNo) AS AdviceNo,MAX(TMP.AdviceDate) AS AdviceDate,Max(AccountName) as AccountName
		FROM MaterialLoadingDetails MLD
		LEFT JOIN
		(
			SELECT CategoryName + '' / '' + CONVERT(VARCHAR(18),DocumentNo) AS AdviceNo,
			CONVERT(VARCHAR,DocumentDate, 105) AS AdviceDate,SalesAdviceDetailsCalculationId
			,(SDC.Quantity+SDC.CancelledQuantity) AS AdviceQty,AM.AccountName
			FROM Munim003..SalesAdvice S
			INNER JOIN  Munim003..SalesAdviceDetails SD
			ON S.SalesAdviceId = SD.SalesAdviceId
			INNER JOIN Munim003..SalesAdviceDetailsCalculation SDC
			ON SD.SalesAdviceDetailsId = SDC.SalesAdviceDetailsId 
			LEFT JOIN Munim003..CategoryMaster C
			ON S.CategoryMasterId = C.CategoryMasterId
			LEFT JOIN Munim003..AccountMaster AM
			ON S.PartyAccountMasterId = AM.AccountMasterId
		) AS Tmp ON 
		Tmp.SalesAdviceDetailsCalculationId = MLD.SalesAdviceDetailsCalculationId 
		GROUP BY MaterialLoadingId
		)SR1
		ON SR1.MaterialLoadingId = SR.MaterialLoadingId		
		WHERE  
		SR.CompanyMasterId = ' +  CONVERT(VARCHAR(18),@companyMasterId) +' AND
		SR.BranchGodownMasterId = ' +  CONVERT(VARCHAR(18),@branchGodownMasterId) +' AND
		SR.DocumentDate >=''' + CONVERT(VARCHAR(18),@Fromdate) + ''' AND
		SR.DocumentDate <=''' + CONVERT(VARCHAR(18),@todate) +''''

		IF @partyAccountMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.PartyAccountMasterId = ' +  CONVERT(VARCHAR(18),@partyAccountMasterId) 
		END
		
	

		PRINT @sqlString
		EXEC (@sqlString)


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END

				   
		