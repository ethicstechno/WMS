USE [WMS]
GO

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
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	
	SELECT DISTINCT SDC.AdviceNo as DocNo,ML.*,
	ISNULL(LM.LocationName,'') LocationName,
	ISNULL(SDC.PartyAccountName,'') PartyAccountName
	,SDC.CategoryMasterId
	FROM MaterialLoading ML
	LEFT JOIN LocationMaster LM ON ML.LocationMasterId = LM.LocationMasterId
	LEFT JOIN MaterialLoadingDetails MLD ON ML.MaterialLoadingId = MLD.MaterialLoadingId
	LEFT JOIN
	(
		SELECT DISTINCT 
		DocumentNo,DocumentDate,S.DivisionMasterId,SalesAdviceDetailsCalculationId,ReferenceId,PendingQuantity
		,AM.AccountName AS PartyAccountName,S.CategoryMasterId,CONVERT(VARCHAR(18),DocumentNo) AS AdviceNo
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

	
	SELECT 
	 DISTINCT 
	 MLD.*
	,IM.ItemName
	,MLD.LodingQty AS AdviceQty
	,D.DivisionName,SDC.DivisionMasterId,DocNo,PartyAccountName,AdviceNo,SDC.CategoryMasterId
	FROM MaterialLoadingDetails MLD
	INNER JOIN	Munim003..ItemMaster IM 
	ON MLD.ItemMasterId=IM.ItemMasterId		
	INNER JOIN
	(
		SELECT DISTINCT CategoryName + ' / ' + CONVERT(VARCHAR(18),DocumentNo) AS DocNo,
		DocumentNo,DocumentDate,S.DivisionMasterId,SalesAdviceDetailsCalculationId,ReferenceId,PendingQuantity
		,AM.AccountName AS PartyAccountName,S.CategoryMasterId,CONVERT(VARCHAR(18),DocumentNo) AS AdviceNo
		FROM  Munim003..SalesAdvice S
		INNER JOIN Munim003..SalesAdviceDetailsCalculation SDC
		ON S.SalesAdviceId = SDC.SalesAdviceId  AND SDC.ReferenceId > 0 --AND SDC.PendingQuantity > 0
		LEFT JOIN Munim003..CategoryMaster C
		ON S.CategoryMasterId = C.CategoryMasterId
		LEFT JOIN Munim003..AccountMaster AM
			ON S.PartyAccountMasterId = AM.AccountMasterId
	)SDC
	ON MLD.SalesAdviceDetailsCalculationId= SDC.SalesAdviceDetailsCalculationId
	LEFT JOIN Munim003..DivisionMaster D
	ON MLD.DivisionMasterId = D.DivisionMasterId
	WHERE MLD.MaterialLoadingId = @materialLoadingId 

	SELECT MLDPL.*,PalletName,LocationName
	FROM MaterialLoadingDetailsPalletLink MLDPL
	INNER JOIN PalletMaster P
	ON MLDPL.PalletMasterId = P.PalletMasterId
	INNER JOIN LocationMaster L
	ON MLDPL.LocationMasterId = L.LocationMasterId
	WHERE MLDPL.MaterialLoadingId = @materialLoadingId 

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END