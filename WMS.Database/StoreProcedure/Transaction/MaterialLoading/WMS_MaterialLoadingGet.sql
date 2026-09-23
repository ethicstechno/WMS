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
	@Fromdate date='2021-04-01',
	@todate date='2023-12-30',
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
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @sqlString NVARCHAR(max) =''

	SET @sqlString = '
		SELECT 
		SR.MaterialLoadingId
		--,AM.AccountName
		,sr1.customername as Accountname
		,SR.DocumentNo
		,CONVERT(VARCHAR,SR.DocumentDate, 105) AS DocumentDate
		,AdviceNo
		,AdviceDate
		,Usedquantity AS UsedQuantity
		,TotalLodingQty AS TotalAdviceQty
		,TotalLodingQty
		,TotalBreakageQty
		,GM.GodownName AS BranchName
		,DM.DivisionName
		FROM MaterialLoading SR With (Nolock)
		LEFT JOIN Munim003..GodownMaster GM
		ON  SR.BranchGodownMasterId = GM.GodownMasterId
		LEFT JOIN  ( 
		SELECT  
		ISNULL(SUM(LodingQty),0) AS TotalLodingQty, ISNULL(SUM(BreakageQty),0) AS TotalBreakageQty
		, ISNULL(SUM(AdviceQty),0) AS TotalAdviceQty
		,MaterialLoadingId,MAX(TMP.AdviceNo) AS AdviceNo,MAX(TMP.AdviceDate) AS AdviceDate,MAX(DivisionMasterId) AS DivisionMasterId
		, sum(case when tmp.ReferenceId=mld1.ReferanceBatchDetailsStockId and pendingQuantity>0  then 0 else LodingQty end) as UsedQuantity
		,max(tmp.CustomerName) as CustomerName
		FROM MaterialLoadingDetails MLD
		left join (select distinct ReferanceBatchDetailsStockId,MaterialLoadingDetailsId from MaterialLoadingDetailsPalletLink )mld1 on mld.MaterialLoadingDetailsId=mld1.MaterialLoadingDetailsId
		LEFT JOIN
		(
			SELECT CategoryName + '' / '' + CONVERT(VARCHAR(18),DocumentNo) AS AdviceNo,
			CONVERT(VARCHAR,DocumentDate, 105) AS AdviceDate,SalesAdviceDetailsCalculationId,sdc.ReferenceId
			,am.accountname as CustomerName
			,(SDC.Quantity+SDC.CancelledQuantity) AS AdviceQty
			,(sdc.pendingQuantity)pendingQuantity
			FROM Munim003..SalesAdvice S
			INNER JOIN  Munim003..SalesAdviceDetails SD
			ON S.SalesAdviceId = SD.SalesAdviceId
			INNER JOIN Munim003..SalesAdviceDetailsCalculation SDC
			ON SD.SalesAdviceDetailsId = SDC.SalesAdviceDetailsId 
			LEFT JOIN Munim003..CategoryMaster C
			ON S.CategoryMasterId = C.CategoryMasterId
			LEFT JOIN Munim003..AccountMaster am
			ON S.PartyAccountMasterId = am.accountMasterId
		) AS Tmp ON 
		Tmp.SalesAdviceDetailsCalculationId = MLD.SalesAdviceDetailsCalculationId 
			GROUP BY MaterialLoadingId
		)SR1
		ON SR1.MaterialLoadingId = SR.MaterialLoadingId		
		LEFT JOIN Munim003..DivisionMaster DM
		ON SR1.DivisionMasterId = DM.DivisionMasterId
		LEFT JOIN Munim003..AccountMaster AM
		ON SR.PartyAccountMasterId = AM.AccountMasterId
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
		
		
		EXEC (@sqlString)

	SET NOCOUNT OFF

END
GO
