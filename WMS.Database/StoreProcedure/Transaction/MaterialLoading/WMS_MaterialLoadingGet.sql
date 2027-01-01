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
	@branchGodownMasterId NUMERIC(18,0)=0,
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
			MaterialLoadingId    NUMERIC(18,0) PRIMARY KEY,
			DocumentNo           INT,
			DocumentDate         DATE,
			BranchGodownMasterId NUMERIC(18,0),
			PartyAccountMasterId NUMERIC(18,0),
			TotalCount           INT
		);

		SELECT
			SR.MaterialLoadingId,
			SR.DocumentNo,
			SR.DocumentDate,
			SR.BranchGodownMasterId,
			SR.PartyAccountMasterId,
			ISNULL(GM.GodownName, '') AS BranchName,
			ISNULL(AM.AccountName, '') AS AccountName
		INTO #Filtered
		FROM dbo.MaterialLoading SR WITH (NOLOCK)
		LEFT JOIN Munim003..GodownMaster GM  WITH (NOLOCK) ON SR.BranchGodownMasterId = GM.GodownMasterId
		LEFT JOIN Munim003..AccountMaster AM WITH (NOLOCK) ON SR.PartyAccountMasterId = AM.AccountMasterId
		WHERE SR.CompanyMasterId      = @companyMasterId
		  AND SR.BranchGodownMasterId = @branchGodownMasterId
		  AND (@Fromdate IS NULL OR SR.DocumentDate >= @Fromdate)
		  AND (@todate   IS NULL OR SR.DocumentDate <= @todate)
		  AND (@partyAccountMasterId = 0 OR SR.PartyAccountMasterId = @partyAccountMasterId)
		  AND (@SearchPattern IS NULL OR (
				CAST(SR.DocumentNo AS NVARCHAR(20)) LIKE @SearchPattern
			 OR GM.GodownName  LIKE @SearchPattern
			 OR AM.AccountName LIKE @SearchPattern
			 OR EXISTS (
					SELECT 1
					FROM dbo.MaterialLoadingDetails MLD WITH (NOLOCK)
					INNER JOIN Munim003..SalesAdviceDetailsCalculation SDC WITH (NOLOCK) ON SDC.SalesAdviceDetailsCalculationId = MLD.SalesAdviceDetailsCalculationId
					INNER JOIN Munim003..SalesAdviceDetails SD WITH (NOLOCK) ON SD.SalesAdviceDetailsId = SDC.SalesAdviceDetailsId
					INNER JOIN Munim003..SalesAdvice S WITH (NOLOCK) ON S.SalesAdviceId = SD.SalesAdviceId
					LEFT JOIN Munim003..CategoryMaster C WITH (NOLOCK) ON C.CategoryMasterId = S.CategoryMasterId
					LEFT JOIN Munim003..AccountMaster AM2 WITH (NOLOCK) ON AM2.AccountMasterId = S.PartyAccountMasterId
					WHERE MLD.MaterialLoadingId = SR.MaterialLoadingId
					  AND (
							(ISNULL(C.CategoryName, '') + ' / ' + CONVERT(VARCHAR(18), S.DocumentNo)) LIKE @SearchPattern
						 OR AM2.AccountName LIKE @SearchPattern
					  )
			 )
		  ))
		OPTION (RECOMPILE);

		SELECT @TotalRecords = COUNT(1) FROM #Filtered;

		IF @SortColumn IN ('TotalAdviceQty', 'TotalLodingQty', 'TotalBreakageQty', 'AdviceNo', 'AdviceDate', 'DivisionName')
		BEGIN
			INSERT INTO #PageHeaders
			SELECT
				F.MaterialLoadingId, F.DocumentNo, F.DocumentDate,
				F.BranchGodownMasterId, F.PartyAccountMasterId, @TotalRecords
			FROM #Filtered F
			LEFT JOIN (
				SELECT
					MLD.MaterialLoadingId,
					ISNULL(SUM(MLD.LodingQty), 0)   AS TotalLodingQty,
					ISNULL(SUM(MLD.BreakageQty), 0) AS TotalBreakageQty,
					MAX(C.CategoryName + ' / ' + CONVERT(VARCHAR(18), S.DocumentNo)) AS AdviceNo,
					MAX(S.DocumentDate)             AS AdviceDate,
					MAX(DM.DivisionName)            AS DivisionName
				FROM dbo.MaterialLoadingDetails MLD WITH (NOLOCK)
				INNER JOIN #Filtered F2 ON F2.MaterialLoadingId = MLD.MaterialLoadingId
				LEFT JOIN Munim003..DivisionMaster DM WITH (NOLOCK) ON DM.DivisionMasterId = MLD.DivisionMasterId
				LEFT JOIN Munim003..SalesAdviceDetailsCalculation SDC WITH (NOLOCK) ON SDC.SalesAdviceDetailsCalculationId = MLD.SalesAdviceDetailsCalculationId
				LEFT JOIN Munim003..SalesAdviceDetails SD WITH (NOLOCK) ON SD.SalesAdviceDetailsId = SDC.SalesAdviceDetailsId
				LEFT JOIN Munim003..SalesAdvice S WITH (NOLOCK) ON S.SalesAdviceId = SD.SalesAdviceId
				LEFT JOIN Munim003..CategoryMaster C WITH (NOLOCK) ON C.CategoryMasterId = S.CategoryMasterId
				GROUP BY MLD.MaterialLoadingId
			) Q ON Q.MaterialLoadingId = F.MaterialLoadingId
			ORDER BY
				CASE WHEN @SortColumn IN ('TotalAdviceQty', 'TotalLodingQty') AND @SortDirection = 'ASC'  THEN ISNULL(Q.TotalLodingQty, 0)   END ASC,
				CASE WHEN @SortColumn IN ('TotalAdviceQty', 'TotalLodingQty') AND @SortDirection = 'DESC' THEN ISNULL(Q.TotalLodingQty, 0)   END DESC,
				CASE WHEN @SortColumn = 'TotalBreakageQty'                    AND @SortDirection = 'ASC'  THEN ISNULL(Q.TotalBreakageQty, 0) END ASC,
				CASE WHEN @SortColumn = 'TotalBreakageQty'                    AND @SortDirection = 'DESC' THEN ISNULL(Q.TotalBreakageQty, 0) END DESC,
				CASE WHEN @SortColumn = 'AdviceNo'                            AND @SortDirection = 'ASC'  THEN ISNULL(Q.AdviceNo, '')        END ASC,
				CASE WHEN @SortColumn = 'AdviceNo'                            AND @SortDirection = 'DESC' THEN ISNULL(Q.AdviceNo, '')        END DESC,
				CASE WHEN @SortColumn = 'AdviceDate'                          AND @SortDirection = 'ASC'  THEN Q.AdviceDate                  END ASC,
				CASE WHEN @SortColumn = 'AdviceDate'                          AND @SortDirection = 'DESC' THEN Q.AdviceDate                  END DESC,
				CASE WHEN @SortColumn = 'DivisionName'                        AND @SortDirection = 'ASC'  THEN ISNULL(Q.DivisionName, '')    END ASC,
				CASE WHEN @SortColumn = 'DivisionName'                        AND @SortDirection = 'DESC' THEN ISNULL(Q.DivisionName, '')    END DESC,
				F.MaterialLoadingId DESC
			OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE);
		END
		ELSE
		BEGIN
			INSERT INTO #PageHeaders
			SELECT
				MaterialLoadingId, DocumentNo, DocumentDate,
				BranchGodownMasterId, PartyAccountMasterId, @TotalRecords
			FROM #Filtered
			ORDER BY
				CASE WHEN @SortColumn = 'DocumentNo'   AND @SortDirection = 'ASC'  THEN DocumentNo END ASC,
				CASE WHEN @SortColumn = 'DocumentNo'   AND @SortDirection = 'DESC' THEN DocumentNo END DESC,
				CASE WHEN @SortColumn = 'DocumentDate' AND @SortDirection = 'ASC'  THEN DocumentDate END ASC,
				CASE WHEN @SortColumn = 'DocumentDate' AND @SortDirection = 'DESC' THEN DocumentDate END DESC,
				CASE WHEN @SortColumn = 'BranchName'   AND @SortDirection = 'ASC'  THEN BranchName END ASC,
				CASE WHEN @SortColumn = 'BranchName'   AND @SortDirection = 'DESC' THEN BranchName END DESC,
				CASE WHEN @SortColumn = 'AccountName'  AND @SortDirection = 'ASC'  THEN AccountName END ASC,
				CASE WHEN @SortColumn = 'AccountName'  AND @SortDirection = 'DESC' THEN AccountName END DESC,
				MaterialLoadingId DESC
			OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE);
		END

		SELECT
			PH.MaterialLoadingId,
			SR1.CustomerName AS Accountname,
			PH.DocumentNo,
			CONVERT(VARCHAR(10), PH.DocumentDate, 105) AS DocumentDate,
			SR1.AdviceNo,
			SR1.AdviceDate,
			ISNULL(SR1.UsedQuantity, 0)     AS UsedQuantity,
			ISNULL(SR1.TotalLodingQty, 0)   AS TotalAdviceQty,
			ISNULL(SR1.TotalLodingQty, 0)   AS TotalLodingQty,
			ISNULL(SR1.TotalBreakageQty, 0) AS TotalBreakageQty,
			GM.GodownName AS BranchName,
			DM.DivisionName
		FROM #PageHeaders PH
		LEFT JOIN Munim003..GodownMaster GM WITH (NOLOCK) ON PH.BranchGodownMasterId = GM.GodownMasterId
		LEFT JOIN
		(
			SELECT
				MLD.MaterialLoadingId,
				ISNULL(SUM(MLD.LodingQty), 0)   AS TotalLodingQty,
				ISNULL(SUM(MLD.BreakageQty), 0) AS TotalBreakageQty,
				ISNULL(SUM(Tmp.AdviceQty), 0)   AS TotalAdviceQty,
				MAX(Tmp.AdviceNo)               AS AdviceNo,
				MAX(Tmp.AdviceDate)             AS AdviceDate,
				MAX(Tmp.RawAdviceDate)          AS RawAdviceDate,
				MAX(MLD.DivisionMasterId)       AS DivisionMasterId,
				SUM(CASE WHEN Tmp.ReferenceId = mld1.ReferanceBatchDetailsStockId AND Tmp.PendingQuantity > 0 THEN 0 ELSE MLD.LodingQty END) AS UsedQuantity,
				MAX(Tmp.CustomerName)           AS CustomerName
			FROM dbo.MaterialLoadingDetails MLD WITH (NOLOCK)
			INNER JOIN #PageHeaders P ON P.MaterialLoadingId = MLD.MaterialLoadingId
			LEFT JOIN (
				SELECT DISTINCT ReferanceBatchDetailsStockId, MaterialLoadingDetailsId
				FROM dbo.MaterialLoadingDetailsPalletLink WITH (NOLOCK)
			) mld1 ON MLD.MaterialLoadingDetailsId = mld1.MaterialLoadingDetailsId
			LEFT JOIN
			(
				SELECT
					C.CategoryName + ' / ' + CONVERT(VARCHAR(18), S.DocumentNo) AS AdviceNo,
					CONVERT(VARCHAR(10), S.DocumentDate, 105) AS AdviceDate,
					S.DocumentDate AS RawAdviceDate,
					SDC.SalesAdviceDetailsCalculationId,
					SDC.ReferenceId,
					am.AccountName AS CustomerName,
					(SDC.Quantity + SDC.CancelledQuantity) AS AdviceQty,
					SDC.PendingQuantity
				FROM Munim003..SalesAdvice S WITH (NOLOCK)
				INNER JOIN Munim003..SalesAdviceDetails SD WITH (NOLOCK) ON S.SalesAdviceId = SD.SalesAdviceId
				INNER JOIN Munim003..SalesAdviceDetailsCalculation SDC WITH (NOLOCK) ON SD.SalesAdviceDetailsId = SDC.SalesAdviceDetailsId
				LEFT JOIN Munim003..CategoryMaster C WITH (NOLOCK) ON S.CategoryMasterId = C.CategoryMasterId
				LEFT JOIN Munim003..AccountMaster am WITH (NOLOCK) ON S.PartyAccountMasterId = am.AccountMasterId
			) AS Tmp ON Tmp.SalesAdviceDetailsCalculationId = MLD.SalesAdviceDetailsCalculationId
			GROUP BY MLD.MaterialLoadingId
		) SR1 ON SR1.MaterialLoadingId = PH.MaterialLoadingId
		LEFT JOIN Munim003..DivisionMaster DM WITH (NOLOCK) ON SR1.DivisionMasterId = DM.DivisionMasterId
		ORDER BY
			CASE WHEN @SortColumn = 'DocumentNo'                          AND @SortDirection = 'ASC'  THEN PH.DocumentNo END ASC,
			CASE WHEN @SortColumn = 'DocumentNo'                          AND @SortDirection = 'DESC' THEN PH.DocumentNo END DESC,
			CASE WHEN @SortColumn = 'DocumentDate'                        AND @SortDirection = 'ASC'  THEN PH.DocumentDate END ASC,
			CASE WHEN @SortColumn = 'DocumentDate'                        AND @SortDirection = 'DESC' THEN PH.DocumentDate END DESC,
			CASE WHEN @SortColumn = 'AdviceNo'                            AND @SortDirection = 'ASC'  THEN SR1.AdviceNo END ASC,
			CASE WHEN @SortColumn = 'AdviceNo'                            AND @SortDirection = 'DESC' THEN SR1.AdviceNo END DESC,
			CASE WHEN @SortColumn = 'AdviceDate'                          AND @SortDirection = 'ASC'  THEN SR1.RawAdviceDate END ASC,
			CASE WHEN @SortColumn = 'AdviceDate'                          AND @SortDirection = 'DESC' THEN SR1.RawAdviceDate END DESC,
			CASE WHEN @SortColumn = 'BranchName'                          AND @SortDirection = 'ASC'  THEN GM.GodownName END ASC,
			CASE WHEN @SortColumn = 'BranchName'                          AND @SortDirection = 'DESC' THEN GM.GodownName END DESC,
			CASE WHEN @SortColumn = 'DivisionName'                        AND @SortDirection = 'ASC'  THEN DM.DivisionName END ASC,
			CASE WHEN @SortColumn = 'DivisionName'                        AND @SortDirection = 'DESC' THEN DM.DivisionName END DESC,
			CASE WHEN @SortColumn = 'AccountName'                         AND @SortDirection = 'ASC'  THEN SR1.CustomerName END ASC,
			CASE WHEN @SortColumn = 'AccountName'                         AND @SortDirection = 'DESC' THEN SR1.CustomerName END DESC,
			CASE WHEN @SortColumn IN ('TotalAdviceQty', 'TotalLodingQty') AND @SortDirection = 'ASC'  THEN ISNULL(SR1.TotalLodingQty, 0) END ASC,
			CASE WHEN @SortColumn IN ('TotalAdviceQty', 'TotalLodingQty') AND @SortDirection = 'DESC' THEN ISNULL(SR1.TotalLodingQty, 0) END DESC,
			CASE WHEN @SortColumn = 'TotalBreakageQty'                    AND @SortDirection = 'ASC'  THEN ISNULL(SR1.TotalBreakageQty, 0) END ASC,
			CASE WHEN @SortColumn = 'TotalBreakageQty'                    AND @SortDirection = 'DESC' THEN ISNULL(SR1.TotalBreakageQty, 0) END DESC,
			PH.MaterialLoadingId DESC;

		SELECT
			ISNULL(SUM(MLD.LodingQty), 0)   AS totalAdviceQty,
			ISNULL(SUM(MLD.LodingQty), 0)   AS totalLodingQty,
			ISNULL(SUM(MLD.BreakageQty), 0) AS totalBreakageQty
		FROM dbo.MaterialLoadingDetails MLD WITH (NOLOCK)
		INNER JOIN #Filtered F ON F.MaterialLoadingId = MLD.MaterialLoadingId;

		DROP TABLE #Filtered;
		DROP TABLE #PageHeaders;
		SET NOCOUNT OFF;
		RETURN;
	END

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
