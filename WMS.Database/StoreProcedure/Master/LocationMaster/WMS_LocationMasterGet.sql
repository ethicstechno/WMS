IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationMasterGet')
BEGIN
	
	DROP PROCEDURE WMS_LocationMasterGet

END
GO

/*******************************************************************
* PROCEDURE	: WMS_LocationMasterGet 
* PURPOSE	: For gets the Location records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE WMS_LocationMasterGet
(
	@PageNumber INT = NULL,
	@PageSize INT = NULL,
	@SearchText NVARCHAR(100) = NULL,
	@SortColumn VARCHAR(50) = 'LocationCode',
	@SortDirection VARCHAR(4) = 'ASC',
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

		;WITH Filtered AS
		(
			SELECT LM.*, GM.GodownName
			FROM dbo.LocationMaster AS LM WITH (NOLOCK)
			LEFT JOIN Munim003..GodownMaster AS GM WITH (NOLOCK) ON LM.GodownMasterId = GM.GodownMasterId
			WHERE (@SearchPattern IS NULL OR (
					ISNULL(LM.LocationCode, '') LIKE @SearchPattern
				 OR ISNULL(LM.LocationName, '') LIKE @SearchPattern
				 OR ISNULL(GM.GodownName, '')   LIKE @SearchPattern
			))
		),
		Counted AS
		(
			SELECT *, COUNT(1) OVER() AS TotalCount
			FROM Filtered
		)
		SELECT *
		INTO #PageRows
		FROM Counted
		ORDER BY
			CASE WHEN @SortColumn = 'LocationCode' AND @SortDirection = 'ASC'  THEN LocationCode END ASC,
			CASE WHEN @SortColumn = 'LocationCode' AND @SortDirection = 'DESC' THEN LocationCode END DESC,
			CASE WHEN @SortColumn = 'LocationName' AND @SortDirection = 'ASC'  THEN LocationName END ASC,
			CASE WHEN @SortColumn = 'LocationName' AND @SortDirection = 'DESC' THEN LocationName END DESC,
			CASE WHEN @SortColumn = 'GodownName'   AND @SortDirection = 'ASC'  THEN GodownName END ASC,
			CASE WHEN @SortColumn = 'GodownName'   AND @SortDirection = 'DESC' THEN GodownName END DESC,
			CASE WHEN @SortColumn = 'DeActivated'  AND @SortDirection = 'ASC'  THEN DeActivated END ASC,
			CASE WHEN @SortColumn = 'DeActivated'  AND @SortDirection = 'DESC' THEN DeActivated END DESC,
			LocationMasterId DESC
		OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
		OPTION (RECOMPILE);

		SELECT TOP 1 @TotalRecords = TotalCount FROM #PageRows;
		SET @TotalRecords = ISNULL(@TotalRecords, 0);

		SELECT * FROM #PageRows
		ORDER BY
			CASE WHEN @SortColumn = 'LocationCode' AND @SortDirection = 'ASC'  THEN LocationCode END ASC,
			CASE WHEN @SortColumn = 'LocationCode' AND @SortDirection = 'DESC' THEN LocationCode END DESC,
			CASE WHEN @SortColumn = 'LocationName' AND @SortDirection = 'ASC'  THEN LocationName END ASC,
			CASE WHEN @SortColumn = 'LocationName' AND @SortDirection = 'DESC' THEN LocationName END DESC,
			CASE WHEN @SortColumn = 'GodownName'   AND @SortDirection = 'ASC'  THEN GodownName END ASC,
			CASE WHEN @SortColumn = 'GodownName'   AND @SortDirection = 'DESC' THEN GodownName END DESC,
			CASE WHEN @SortColumn = 'DeActivated'  AND @SortDirection = 'ASC'  THEN DeActivated END ASC,
			CASE WHEN @SortColumn = 'DeActivated'  AND @SortDirection = 'DESC' THEN DeActivated END DESC,
			LocationMasterId DESC;

		DROP TABLE #PageRows;
		SET NOCOUNT OFF;
		RETURN;
	END

	SELECT LM.*,GM.GodownName FROM LocationMaster AS LM
	LEFT JOIN Munim003..GodownMaster AS GM
	ON LM.GodownMasterId = GM.GodownMasterId
	

	SET NOCOUNT OFF

END
GO
