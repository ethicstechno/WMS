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
	@partyAccountMasterId NUMERIC(18,0)=0,
	@PageNumber INT = NULL,
	@PageSize INT = NULL,
	@SearchText NVARCHAR(100) = NULL,
	@SortColumn VARCHAR(50) = 'DocumentDate',
	@SortDirection VARCHAR(4) = 'DESC',
	@TotalRecords INT = 0 OUTPUT
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;   
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF @PageNumber IS NOT NULL AND @PageSize IS NOT NULL
	BEGIN
		IF @PageNumber < 1 SET @PageNumber = 1;
		IF @PageSize < 1 SET @PageSize = 25;
		IF @PageSize > 200 SET @PageSize = 200;

		DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
		DECLARE @SearchPattern NVARCHAR(102) = CASE WHEN NULLIF(LTRIM(RTRIM(@SearchText)), '') IS NOT NULL
													THEN '%' + LTRIM(RTRIM(@SearchText)) + '%'
													ELSE NULL END;

		CREATE TABLE #PageHeaders
		(
			ProdRecAtJobWorkerId NUMERIC(18,0) PRIMARY KEY,
			DocumentNo           INT,
			DocumentDate         DATE,
			CategoryMasterId     NUMERIC(18,0),
			DivisionMasterId     NUMERIC(18,0),
			LocationMasterId     NUMERIC(18,0),
			PalletMasterId       NUMERIC(18,0),
			BranchGodownMasterId NUMERIC(18,0),
			GodownMasterId       NUMERIC(18,0),
			PartyAccountMasterId NUMERIC(18,0),
			TotalCount           INT
		);

		SELECT
			SR.ProdRecAtJobWorkerId,
			SR.DocumentNo,
			SR.DocumentDate,
			SR.CategoryMasterId,
			SR.DivisionMasterId,
			SR.LocationMasterId,
			SR.PalletMasterId,
			SR.BranchGodownMasterId,
			SR.GodownMasterId,
			SR.PartyAccountMasterId,
			ISNULL(GM.GodownName, '')   AS BranchName,
			ISNULL(DM.DivisionName, '') AS DivisionName,
			ISNULL(AM.AccountName, '')  AS PartyAccountName
		INTO #Filtered
		FROM dbo.ProdRecAtJobWorker SR WITH (NOLOCK)
		LEFT JOIN dbo.LocationMaster LM       WITH (NOLOCK) ON SR.LocationMasterId     = LM.LocationMasterId
		LEFT JOIN dbo.PalletMaster PM         WITH (NOLOCK) ON SR.PalletMasterId       = PM.PalletMasterId
		LEFT JOIN Munim003..CategoryMaster CM WITH (NOLOCK) ON SR.CategoryMasterId     = CM.CategoryMasterId
		LEFT JOIN Munim003..DivisionMaster DM WITH (NOLOCK) ON SR.DivisionMasterId     = DM.DivisionMasterId
		LEFT JOIN Munim003..GodownMaster GM   WITH (NOLOCK) ON SR.BranchGodownMasterId = GM.GodownMasterId
		LEFT JOIN Munim003..AccountMaster AM  WITH (NOLOCK) ON SR.PartyAccountMasterId = AM.AccountMasterId
		WHERE SR.CompanyMasterId      = @companyMasterId
		  AND SR.BranchGodownMasterId = @branchGodownMasterId
		  AND (@Fromdate IS NULL OR SR.DocumentDate >= @Fromdate)
		  AND (@todate   IS NULL OR SR.DocumentDate <= @todate)
		  AND (@categorymasterId     = 0 OR SR.CategoryMasterId     = @categorymasterId)
		  AND (@divisionMasterId     = 0 OR SR.DivisionMasterId     = @divisionMasterId)
		  AND (@partyAccountMasterId = 0 OR SR.PartyAccountMasterId = @partyAccountMasterId)
		  AND (@SearchPattern IS NULL OR (
				CAST(SR.DocumentNo AS NVARCHAR(20)) LIKE @SearchPattern
			 OR CM.CategoryName LIKE @SearchPattern
			 OR DM.DivisionName LIKE @SearchPattern
			 OR LM.LocationName LIKE @SearchPattern
			 OR PM.PalletName   LIKE @SearchPattern
			 OR AM.AccountName  LIKE @SearchPattern
		  ))
		OPTION (RECOMPILE);

		SELECT @TotalRecords = COUNT(1) FROM #Filtered;

		IF @SortColumn = 'TotalQuantity'
		BEGIN
			INSERT INTO #PageHeaders
			SELECT
				F.ProdRecAtJobWorkerId, F.DocumentNo, F.DocumentDate,
				F.CategoryMasterId, F.DivisionMasterId, F.LocationMasterId,
				F.PalletMasterId, F.BranchGodownMasterId, F.GodownMasterId,
				F.PartyAccountMasterId, @TotalRecords
			FROM #Filtered F
			LEFT JOIN
			(
				SELECT SRD.ProdRecAtJobWorkerId, ISNULL(SUM(SRD.Quantity), 0) AS TotalQuantity
				FROM dbo.ProdRecAtJobWorkerDetails SRD WITH (NOLOCK)
				INNER JOIN #Filtered F2 ON F2.ProdRecAtJobWorkerId = SRD.ProdRecAtJobWorkerId
				GROUP BY SRD.ProdRecAtJobWorkerId
			) Q ON Q.ProdRecAtJobWorkerId = F.ProdRecAtJobWorkerId
			ORDER BY
				CASE WHEN @SortDirection = 'ASC'  THEN ISNULL(Q.TotalQuantity, 0) END ASC,
				CASE WHEN @SortDirection = 'DESC' THEN ISNULL(Q.TotalQuantity, 0) END DESC,
				F.ProdRecAtJobWorkerId DESC
			OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE);
		END
		ELSE
		BEGIN
			INSERT INTO #PageHeaders
			SELECT
				ProdRecAtJobWorkerId, DocumentNo, DocumentDate,
				CategoryMasterId, DivisionMasterId, LocationMasterId,
				PalletMasterId, BranchGodownMasterId, GodownMasterId,
				PartyAccountMasterId, @TotalRecords
			FROM #Filtered
			ORDER BY
				CASE WHEN @SortColumn = 'DocumentNo'       AND @SortDirection = 'ASC'  THEN DocumentNo END ASC,
				CASE WHEN @SortColumn = 'DocumentNo'       AND @SortDirection = 'DESC' THEN DocumentNo END DESC,
				CASE WHEN @SortColumn = 'DocumentDate'     AND @SortDirection = 'ASC'  THEN DocumentDate END ASC,
				CASE WHEN @SortColumn = 'DocumentDate'     AND @SortDirection = 'DESC' THEN DocumentDate END DESC,
				CASE WHEN @SortColumn = 'BranchName'       AND @SortDirection = 'ASC'  THEN BranchName END ASC,
				CASE WHEN @SortColumn = 'BranchName'       AND @SortDirection = 'DESC' THEN BranchName END DESC,
				CASE WHEN @SortColumn = 'DivisionName'     AND @SortDirection = 'ASC'  THEN DivisionName END ASC,
				CASE WHEN @SortColumn = 'DivisionName'     AND @SortDirection = 'DESC' THEN DivisionName END DESC,
				CASE WHEN @SortColumn = 'PartyAccountName' AND @SortDirection = 'ASC'  THEN PartyAccountName END ASC,
				CASE WHEN @SortColumn = 'PartyAccountName' AND @SortDirection = 'DESC' THEN PartyAccountName END DESC,
				ProdRecAtJobWorkerId DESC
			OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE);
		END

		SELECT
			PH.DocumentNo AS DocNo,
			PH.ProdRecAtJobWorkerId,
			ISNULL(CM.CategoryName, '') + ' / ' + CONVERT(VARCHAR(18), PH.DocumentNo) AS DocumentNo,
			CONVERT(VARCHAR(10), PH.DocumentDate, 105) AS DocumentDate,
			DM.DivisionName,
			LM.LocationName,
			PM.PalletName,
			ISNULL(Agg.UsedQuantity, 0)  AS UsedQuantity,
			GM.GodownName  AS BranchName,
			GM1.GodownName AS GodownName,
			AM.AccountName AS PartyAccountName,
			ISNULL(Agg.TotalQuantity, 0) AS TotalQuantity
		FROM #PageHeaders PH
		LEFT JOIN
		(
			SELECT
				SRD.ProdRecAtJobWorkerId,
				ISNULL(SUM(SRD.Quantity), 0) AS TotalQuantity,
				CASE
					WHEN ISNULL(SUM(TMP.MUsedQuantity), 0) > 0 THEN ISNULL(SUM(TMP.MUsedQuantity), 0)
					ELSE ISNULL(SUM(SRD.Quantity), 0) - ISNULL(SUM(SRD.PendingQuantity), 0)
				END AS UsedQuantity
			FROM dbo.ProdRecAtJobWorkerDetails SRD WITH (NOLOCK)
			INNER JOIN #PageHeaders P ON P.ProdRecAtJobWorkerId = SRD.ProdRecAtJobWorkerId
			LEFT JOIN
			(
				SELECT
					SRBDS.ProdRecAtJobWorkerBatchDetailsStockId,
					ISNULL(SUM(SRBD.Quantity), 0) - ISNULL(SUM(SRBDS.AvailableQuantity), 0) AS MUsedQuantity
				FROM Munim003..ProdRecAtJobWorkerBatchDetails SRBD WITH (NOLOCK)
				INNER JOIN Munim003..ProdRecAtJobWorkerBatchDetailsStock SRBDS WITH (NOLOCK)
					ON SRBD.ProdRecAtJobWorkerDetailsId = SRBDS.ProdRecAtJobWorkerDetailsId
				GROUP BY SRBDS.ProdRecAtJobWorkerBatchDetailsStockId
			) TMP ON TMP.ProdRecAtJobWorkerBatchDetailsStockId = SRD.ReferanceBatchDetailsStockId
			GROUP BY SRD.ProdRecAtJobWorkerId
		) Agg ON Agg.ProdRecAtJobWorkerId = PH.ProdRecAtJobWorkerId
		LEFT JOIN dbo.LocationMaster LM       WITH (NOLOCK) ON PH.LocationMasterId     = LM.LocationMasterId
		LEFT JOIN dbo.PalletMaster PM         WITH (NOLOCK) ON PH.PalletMasterId       = PM.PalletMasterId
		LEFT JOIN Munim003..CategoryMaster CM WITH (NOLOCK) ON PH.CategoryMasterId     = CM.CategoryMasterId
		LEFT JOIN Munim003..DivisionMaster DM WITH (NOLOCK) ON PH.DivisionMasterId     = DM.DivisionMasterId
		LEFT JOIN Munim003..GodownMaster GM   WITH (NOLOCK) ON PH.BranchGodownMasterId = GM.GodownMasterId
		LEFT JOIN Munim003..GodownMaster GM1  WITH (NOLOCK) ON PH.GodownMasterId       = GM1.GodownMasterId
		LEFT JOIN Munim003..AccountMaster AM  WITH (NOLOCK) ON PH.PartyAccountMasterId = AM.AccountMasterId
		ORDER BY
			CASE WHEN @SortColumn = 'DocumentNo'       AND @SortDirection = 'ASC'  THEN PH.DocumentNo END ASC,
			CASE WHEN @SortColumn = 'DocumentNo'       AND @SortDirection = 'DESC' THEN PH.DocumentNo END DESC,
			CASE WHEN @SortColumn = 'DocumentDate'     AND @SortDirection = 'ASC'  THEN PH.DocumentDate END ASC,
			CASE WHEN @SortColumn = 'DocumentDate'     AND @SortDirection = 'DESC' THEN PH.DocumentDate END DESC,
			CASE WHEN @SortColumn = 'BranchName'       AND @SortDirection = 'ASC'  THEN GM.GodownName END ASC,
			CASE WHEN @SortColumn = 'BranchName'       AND @SortDirection = 'DESC' THEN GM.GodownName END DESC,
			CASE WHEN @SortColumn = 'DivisionName'     AND @SortDirection = 'ASC'  THEN DM.DivisionName END ASC,
			CASE WHEN @SortColumn = 'DivisionName'     AND @SortDirection = 'DESC' THEN DM.DivisionName END DESC,
			CASE WHEN @SortColumn = 'PartyAccountName' AND @SortDirection = 'ASC'  THEN AM.AccountName END ASC,
			CASE WHEN @SortColumn = 'PartyAccountName' AND @SortDirection = 'DESC' THEN AM.AccountName END DESC,
			CASE WHEN @SortColumn = 'TotalQuantity'    AND @SortDirection = 'ASC'  THEN ISNULL(Agg.TotalQuantity, 0) END ASC,
			CASE WHEN @SortColumn = 'TotalQuantity'    AND @SortDirection = 'DESC' THEN ISNULL(Agg.TotalQuantity, 0) END DESC,
			PH.ProdRecAtJobWorkerId DESC;

		SELECT ISNULL(SUM(SRD.Quantity), 0) AS totalQuantity
		FROM dbo.ProdRecAtJobWorkerDetails SRD WITH (NOLOCK)
		INNER JOIN #Filtered F ON F.ProdRecAtJobWorkerId = SRD.ProdRecAtJobWorkerId;

		DROP TABLE #Filtered;
		DROP TABLE #PageHeaders;
		SET NOCOUNT OFF;
		RETURN;
	END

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
		
		
		EXEC (@sqlString)


	SET NOCOUNT OFF

END
GO