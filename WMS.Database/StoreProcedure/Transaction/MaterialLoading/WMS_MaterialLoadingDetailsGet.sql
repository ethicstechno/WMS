IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MaterialLoadingDetailsGet')
BEGIN
	
	DROP PROCEDURE WMS_MaterialLoadingDetailsGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_MaterialLoadingDetailsGet  10052
* PURPOSE	: For get the MaterialLoading records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_MaterialLoadingDetailsGet]
(
	@materialLoadingId NUMERIC(18,0)
)
WITH ENCRYPTION
AS

BEGIN
	
	SET NOCOUNT ON;   
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @fromDate date,
	@toDate date,
	@docNo VARCHAR(100)
	
	SELECT DISTINCT ISNULL(SalesAdviceId,0) AS SalesAdviceId,SDC.AdviceNo as DocNo,ML.*,
	ISNULL(CM.CompanyName,'') CompanyName,
	ISNULL(GM1.GodownName,'') BranchGodownName,
	ISNULL(LM.LocationName,'') LocationName,
	ISNULL(SDC.PartyAccountName,'') PartyAccountName
	,SDC.CategoryMasterId
	,ISNULL(SDC.CategoryName,'') AS CategoryName
	FROM MaterialLoading ML
	LEFT JOIN Munim003..CompanyMaster CM ON CM.CompanyMasterId = ML.CompanyMasterId
	LEFT JOIN Munim003..GodownMaster GM1 ON GM1.GodownMasterId = ML.BranchGodownMasterId
	LEFT JOIN LocationMaster LM ON ML.LocationMasterId = LM.LocationMasterId
	LEFT JOIN MaterialLoadingDetails MLD ON ML.MaterialLoadingId = MLD.MaterialLoadingId
	LEFT JOIN
	(
		SELECT DISTINCT S.SalesAdviceId,
		DocumentNo,DocumentDate,S.DivisionMasterId,SalesAdviceDetailsCalculationId,ReferenceId,PendingQuantity
		,AM.AccountName AS PartyAccountName,S.CategoryMasterId,ISNULL(C.CategoryName,'') AS CategoryName,CONVERT(VARCHAR(18),DocumentNo) AS AdviceNo
		FROM  Munim003..SalesAdvice S
		INNER JOIN Munim003..SalesAdviceDetailsCalculation SDC
		ON S.SalesAdviceId = SDC.SalesAdviceId  AND SDC.ReferenceId > 0 --AND SDC.PendingQuantity > 0
		LEFT JOIN Munim003..CategoryMaster C
		ON S.CategoryMasterId = C.CategoryMasterId
		LEFT JOIN Munim003..AccountMaster AM
			ON S.PartyAccountMasterId = AM.AccountMasterId
	)SDC
	ON MLD.SalesAdviceDetailsCalculationId= SDC.SalesAdviceDetailsCalculationId
	WHERE ML.MaterialLoadingId = @materialLoadingId
	
	SELECT @fromDate = FromDate,@toDate = ToDate,@docNo = DocNo
	FROM MaterialLoading
	WHERE MaterialLoadingId = @materialLoadingId


	SELECT S.SalesAdviceId,SD.SalesAdviceDetailsId,MaterialLoadingId,MaterialLoadingDetailsId,SD.ItemMasterId,LodingQty,BreakageQty,
		SD.Unit,SDC.BatchNo,SDC.SalesAdviceDetailsCalculationId,D.DivisionName,S.DivisionMasterId,ItemName
		,((SDC.Quantity-SDC.CancelledQuantity+ ISNULL(LodingQty,0)) - ISNULL(SavedQty,0))   AS AdviceQty,
		 CategoryName + ' / ' + CONVERT(VARCHAR(18),DocumentNo) AS DocNo,AM.AccountName AS PartyAccountName
		 ,CONVERT(VARCHAR(18),S.DocumentNo) AS AdviceNo,S.CategoryMasterId,SDC.ReferenceId AS ReferanceBatchDetailsStockId,
		REPLACE(SDC.TableName,'BatchDetails','') AS ReferanceType,ShortCloseQty,CASE WHEN ShortCloseQty > 0 THEN 1 ELSE 0 END AS ShortClose
		FROM  Munim003..SalesAdvice S
		INNER JOIN Munim003..SalesAdviceDetails SD
		ON S.SalesAdviceId = SD.SalesAdviceId
		INNER JOIN Munim003..SalesAdviceDetailsCalculation SDC
		ON SD.SalesAdviceDetailsId = SDC.SalesAdviceDetailsId  AND SDC.ReferenceId > 0 --AND SDC.PendingQuantity > 0
		AND DocumentDate<= @toDate AND DocumentDate > = @fromDate AND DocumentNo = @docNo 
		LEFT JOIN 
		(
			SELECT MaterialLoadingId,MaterialLoadingDetailsId,SalesAdviceDetailsCalculationId,SUM(LodingQty) AS LodingQty , SUM(BreakageQty) AS BreakageQty,ISNULL(ShortCloseQty,0) AS ShortCloseQty
			FROM MaterialLoadingdetails
			WHERE MaterialLoadingId = @materialLoadingId 
			GROUP BY MaterialLoadingId,MaterialLoadingDetailsId,SalesAdviceDetailsCalculationId,ShortCloseQty
		) AS ML
		ON SDC.SalesAdviceDetailsCalculationId = ML.SalesAdviceDetailsCalculationId
		LEFT JOIN Munim003..ItemMaster I
		ON SD.ItemMasterId = I.ItemMasterId
		LEFT JOIN Munim003..CategoryMaster C
		ON S.CategoryMasterId = C.CategoryMasterId
		LEFT JOIN Munim003..AccountMaster AM
		ON S.PartyAccountMasterId = AM.AccountMasterId
		LEFT JOIN Munim003..DivisionMaster D
		ON S.DivisionMasterId = D.DivisionMasterId
		LEFT JOIN (
		SELECT SalesAdviceDetailsCalculationId,SUM(LodingQty) AS SavedQty
		FROM MaterialLoadingdetails
		GROUP BY SalesAdviceDetailsCalculationId
		) AS TEMQTY
		ON TEMQTY.SalesAdviceDetailsCalculationId = SDC.SalesAdviceDetailsCalculationId
		WHERE ((SDC.Quantity-SDC.CancelledQuantity+ ISNULL(LodingQty,0)) - ISNULL(SavedQty,0)) > 0
	 

	SELECT MLDPL.*,PalletName,LocationName
	FROM MaterialLoadingDetailsPalletLink MLDPL
	INNER JOIN PalletMaster P
	ON MLDPL.PalletMasterId = P.PalletMasterId
	INNER JOIN LocationMaster L
	ON MLDPL.LocationMasterId = L.LocationMasterId
	WHERE MLDPL.MaterialLoadingId = @materialLoadingId 

	SET NOCOUNT OFF

END
GO
