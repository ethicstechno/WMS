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
			ItemConvertId        NUMERIC(18,0) PRIMARY KEY,
			DocumentNo           INT,
			DocumentDate         DATE,
			FromLocationMasterId NUMERIC(18,0),
			ToLocationMasterId   NUMERIC(18,0),
			FromPalletMasterId   NUMERIC(18,0),
			ToPalletMasterId     NUMERIC(18,0),
			BranchGodownMasterId NUMERIC(18,0),
			CompanyMasterId      NUMERIC(18,0),
			TotalCount           INT
		);

		SELECT
			SR.ItemConvertId,
			SR.DocumentNo,
			SR.DocumentDate,
			SR.FromLocationMasterId,
			SR.ToLocationMasterId,
			SR.FromPalletMasterId,
			SR.ToPalletMasterId,
			SR.BranchGodownMasterId,
			SR.CompanyMasterId,
			ISNULL(GM.GodownName, '') AS BranchName
		INTO #Filtered
		FROM dbo.ItemConvert SR WITH (NOLOCK)
		LEFT JOIN dbo.LocationMaster LM     WITH (NOLOCK) ON SR.FromLocationMasterId = LM.LocationMasterId
		LEFT JOIN dbo.LocationMaster LM1    WITH (NOLOCK) ON SR.ToLocationMasterId   = LM1.LocationMasterId
		LEFT JOIN dbo.PalletMaster PM       WITH (NOLOCK) ON SR.FromPalletMasterId   = PM.PalletMasterId
		LEFT JOIN dbo.PalletMaster PM1      WITH (NOLOCK) ON SR.ToPalletMasterId     = PM1.PalletMasterId
		LEFT JOIN Munim003..GodownMaster GM WITH (NOLOCK) ON SR.BranchGodownMasterId = GM.GodownMasterId
		WHERE SR.CompanyMasterId      = @companyMasterId
		  AND SR.BranchGodownMasterId = @branchGodownMasterId
		  AND (@Fromdate IS NULL OR SR.DocumentDate >= @Fromdate)
		  AND (@todate   IS NULL OR SR.DocumentDate <= @todate)
		  AND (@FromPalletMasterId = 0 OR SR.FromPalletMasterId = @FromPalletMasterId)
		  AND (@toPalletMasterId   = 0 OR SR.ToPalletMasterId   = @toPalletMasterId)
		  AND (@FromItemMasterId   = 0 OR EXISTS (
				SELECT 1 FROM dbo.ItemConvertDetails d WITH (NOLOCK)
				WHERE d.ItemConvertId = SR.ItemConvertId AND d.ItemMasterId = @FromItemMasterId
		  ))
		  AND (@toItemMasterId     = 0 OR EXISTS (
				SELECT 1 FROM dbo.ItemConvertDetails d WITH (NOLOCK)
				WHERE d.ItemConvertId = SR.ItemConvertId AND d.ItemMasterId = @toItemMasterId
		  ))
		  AND (@SearchPattern IS NULL OR (
				CAST(SR.DocumentNo AS NVARCHAR(20)) LIKE @SearchPattern
			 OR LM.LocationName  LIKE @SearchPattern
			 OR LM1.LocationName LIKE @SearchPattern
			 OR PM.PalletName    LIKE @SearchPattern
			 OR PM1.PalletName   LIKE @SearchPattern
		  ))
		OPTION (RECOMPILE);

		SELECT @TotalRecords = COUNT(1) FROM #Filtered;

		IF @SortColumn IN ('TotalOWQuantity', 'TotalIWQuantity')
		BEGIN
			INSERT INTO #PageHeaders
			SELECT
				F.ItemConvertId, F.DocumentNo, F.DocumentDate,
				F.FromLocationMasterId, F.ToLocationMasterId,
				F.FromPalletMasterId, F.ToPalletMasterId,
				F.BranchGodownMasterId, F.CompanyMasterId,
				@TotalRecords
			FROM #Filtered F
			LEFT JOIN
			(
				SELECT
					ICD.ItemConvertId,
					SUM(CASE WHEN ICD.TransactionType = 'O' THEN ISNULL(ICD.Quantity, 0) ELSE 0 END) AS TotalOWQuantity,
					SUM(CASE WHEN ICD.TransactionType = 'I' THEN ISNULL(ICD.Quantity, 0) ELSE 0 END) AS TotalIWQuantity
				FROM dbo.ItemConvertDetails ICD WITH (NOLOCK)
				INNER JOIN #Filtered F2 ON F2.ItemConvertId = ICD.ItemConvertId
				GROUP BY ICD.ItemConvertId
			) Q ON Q.ItemConvertId = F.ItemConvertId
			ORDER BY
				CASE WHEN @SortColumn = 'TotalOWQuantity' AND @SortDirection = 'ASC'  THEN ISNULL(Q.TotalOWQuantity, 0) END ASC,
				CASE WHEN @SortColumn = 'TotalOWQuantity' AND @SortDirection = 'DESC' THEN ISNULL(Q.TotalOWQuantity, 0) END DESC,
				CASE WHEN @SortColumn = 'TotalIWQuantity' AND @SortDirection = 'ASC'  THEN ISNULL(Q.TotalIWQuantity, 0) END ASC,
				CASE WHEN @SortColumn = 'TotalIWQuantity' AND @SortDirection = 'DESC' THEN ISNULL(Q.TotalIWQuantity, 0) END DESC,
				F.ItemConvertId DESC
			OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE);
		END
		ELSE
		BEGIN
			INSERT INTO #PageHeaders
			SELECT
				ItemConvertId, DocumentNo, DocumentDate,
				FromLocationMasterId, ToLocationMasterId,
				FromPalletMasterId, ToPalletMasterId,
				BranchGodownMasterId, CompanyMasterId,
				@TotalRecords
			FROM #Filtered
			ORDER BY
				CASE WHEN @SortColumn = 'DocumentNo'   AND @SortDirection = 'ASC'  THEN DocumentNo END ASC,
				CASE WHEN @SortColumn = 'DocumentNo'   AND @SortDirection = 'DESC' THEN DocumentNo END DESC,
				CASE WHEN @SortColumn = 'DocumentDate' AND @SortDirection = 'ASC'  THEN DocumentDate END ASC,
				CASE WHEN @SortColumn = 'DocumentDate' AND @SortDirection = 'DESC' THEN DocumentDate END DESC,
				CASE WHEN @SortColumn = 'BranchName'   AND @SortDirection = 'ASC'  THEN BranchName END ASC,
				CASE WHEN @SortColumn = 'BranchName'   AND @SortDirection = 'DESC' THEN BranchName END DESC,
				ItemConvertId DESC
			OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE);
		END

		SELECT
			PH.ItemConvertId,
			PH.DocumentNo,
			CONVERT(VARCHAR(10), PH.DocumentDate, 105) AS DocumentDate,
			LM.LocationName  AS FromLocationName,
			LM1.LocationName AS ToLocationName,
			PM.PalletName    AS FromPalletName,
			PM1.PalletName   AS ToPalletName,
			CASE
				WHEN PH.DocumentDate > dt.DataLockTillDate THEN ISNULL(Agg.UsedQuantity, 0)
				ELSE ISNULL(Agg.TotalOWQuantity, 0)
			END AS UsedQuantity,
			ISNULL(Agg.TotalOWQuantity, 0) AS TotalOWQuantity,
			ISNULL(Agg.TotalIWQuantity, 0) AS TotalIWQuantity,
			GM.GodownName AS BranchName
		FROM #PageHeaders PH
		LEFT JOIN
		(
			SELECT
				ICD.ItemConvertId,
				ISNULL(SUM(ICD.Quantity), 0) - ISNULL(SUM(ICD.PendingQuantity), 0) AS UsedQuantity,
				SUM(CASE WHEN ICD.TransactionType = 'O' THEN ISNULL(ICD.Quantity, 0) ELSE 0 END) AS TotalOWQuantity,
				SUM(CASE WHEN ICD.TransactionType = 'I' THEN ISNULL(ICD.Quantity, 0) ELSE 0 END) AS TotalIWQuantity
			FROM dbo.ItemConvertDetails ICD WITH (NOLOCK)
			INNER JOIN #PageHeaders P ON P.ItemConvertId = ICD.ItemConvertId
			GROUP BY ICD.ItemConvertId
		) Agg ON Agg.ItemConvertId = PH.ItemConvertId
		LEFT JOIN dbo.LocationMaster LM     WITH (NOLOCK) ON PH.FromLocationMasterId = LM.LocationMasterId
		LEFT JOIN dbo.LocationMaster LM1    WITH (NOLOCK) ON PH.ToLocationMasterId   = LM1.LocationMasterId
		LEFT JOIN dbo.PalletMaster PM       WITH (NOLOCK) ON PH.FromPalletMasterId   = PM.PalletMasterId
		LEFT JOIN dbo.PalletMaster PM1      WITH (NOLOCK) ON PH.ToPalletMasterId     = PM1.PalletMasterId
		LEFT JOIN Munim003..GodownMaster GM WITH (NOLOCK) ON PH.BranchGodownMasterId = GM.GodownMasterId
		LEFT JOIN
		(
			SELECT MIN(DataLockTillDate) AS DataLockTillDate, BranchGodownMasterId, CompanyMasterId
			FROM Munim003..CategoryWiseDataLock WITH (NOLOCK)
			WHERE CategoryMasterId = 459
			GROUP BY BranchGodownMasterId, CompanyMasterId
		) dt ON dt.BranchGodownMasterId = PH.BranchGodownMasterId
			AND dt.CompanyMasterId      = PH.CompanyMasterId
		ORDER BY
			CASE WHEN @SortColumn = 'DocumentNo'      AND @SortDirection = 'ASC'  THEN PH.DocumentNo END ASC,
			CASE WHEN @SortColumn = 'DocumentNo'      AND @SortDirection = 'DESC' THEN PH.DocumentNo END DESC,
			CASE WHEN @SortColumn = 'DocumentDate'    AND @SortDirection = 'ASC'  THEN PH.DocumentDate END ASC,
			CASE WHEN @SortColumn = 'DocumentDate'    AND @SortDirection = 'DESC' THEN PH.DocumentDate END DESC,
			CASE WHEN @SortColumn = 'BranchName'      AND @SortDirection = 'ASC'  THEN GM.GodownName END ASC,
			CASE WHEN @SortColumn = 'BranchName'      AND @SortDirection = 'DESC' THEN GM.GodownName END DESC,
			CASE WHEN @SortColumn = 'TotalOWQuantity' AND @SortDirection = 'ASC'  THEN ISNULL(Agg.TotalOWQuantity, 0) END ASC,
			CASE WHEN @SortColumn = 'TotalOWQuantity' AND @SortDirection = 'DESC' THEN ISNULL(Agg.TotalOWQuantity, 0) END DESC,
			CASE WHEN @SortColumn = 'TotalIWQuantity' AND @SortDirection = 'ASC'  THEN ISNULL(Agg.TotalIWQuantity, 0) END ASC,
			CASE WHEN @SortColumn = 'TotalIWQuantity' AND @SortDirection = 'DESC' THEN ISNULL(Agg.TotalIWQuantity, 0) END DESC,
			PH.ItemConvertId DESC;

		SELECT
			ISNULL(SUM(CASE WHEN ICD.TransactionType = 'O' THEN ISNULL(ICD.Quantity, 0) ELSE 0 END), 0) AS totalOWQuantity,
			ISNULL(SUM(CASE WHEN ICD.TransactionType = 'I' THEN ISNULL(ICD.Quantity, 0) ELSE 0 END), 0) AS totalIWQuantity
		FROM dbo.ItemConvertDetails ICD WITH (NOLOCK)
		INNER JOIN #Filtered F ON F.ItemConvertId = ICD.ItemConvertId;

		DROP TABLE #Filtered;
		DROP TABLE #PageHeaders;
		SET NOCOUNT OFF;
		RETURN;
	END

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

				   
		