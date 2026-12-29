IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_PalletMasterGet')
BEGIN
	
	DROP PROCEDURE WMS_PalletMasterGet

END
GO

/*******************************************************************
* PROCEDURE	: WMS_PalletMasterGet 
* PURPOSE	: For gets the Pallet records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE WMS_PalletMasterGet
(
	@PageNumber INT = NULL,
	@PageSize INT = NULL,
	@SearchText NVARCHAR(100) = NULL,
	@SortColumn VARCHAR(50) = 'PalletCode',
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
			SELECT PM.*
			FROM dbo.PalletMaster AS PM WITH (NOLOCK)
			WHERE (@SearchPattern IS NULL OR (
					ISNULL(PM.PalletCode, '') LIKE @SearchPattern
				 OR ISNULL(PM.PalletName, '') LIKE @SearchPattern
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
			CASE WHEN @SortColumn = 'PalletCode'  AND @SortDirection = 'ASC'  THEN PalletCode END ASC,
			CASE WHEN @SortColumn = 'PalletCode'  AND @SortDirection = 'DESC' THEN PalletCode END DESC,
			CASE WHEN @SortColumn = 'PalletName'  AND @SortDirection = 'ASC'  THEN PalletName END ASC,
			CASE WHEN @SortColumn = 'PalletName'  AND @SortDirection = 'DESC' THEN PalletName END DESC,
			CASE WHEN @SortColumn = 'DeActivated' AND @SortDirection = 'ASC'  THEN DeActivated END ASC,
			CASE WHEN @SortColumn = 'DeActivated' AND @SortDirection = 'DESC' THEN DeActivated END DESC,
			PalletMasterId DESC
		OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
		OPTION (RECOMPILE);

		SELECT TOP 1 @TotalRecords = TotalCount FROM #PageRows;
		SET @TotalRecords = ISNULL(@TotalRecords, 0);

		SELECT * FROM #PageRows
		ORDER BY
			CASE WHEN @SortColumn = 'PalletCode'  AND @SortDirection = 'ASC'  THEN PalletCode END ASC,
			CASE WHEN @SortColumn = 'PalletCode'  AND @SortDirection = 'DESC' THEN PalletCode END DESC,
			CASE WHEN @SortColumn = 'PalletName'  AND @SortDirection = 'ASC'  THEN PalletName END ASC,
			CASE WHEN @SortColumn = 'PalletName'  AND @SortDirection = 'DESC' THEN PalletName END DESC,
			CASE WHEN @SortColumn = 'DeActivated' AND @SortDirection = 'ASC'  THEN DeActivated END ASC,
			CASE WHEN @SortColumn = 'DeActivated' AND @SortDirection = 'DESC' THEN DeActivated END DESC,
			PalletMasterId DESC;

		DROP TABLE #PageRows;
		SET NOCOUNT OFF;
		RETURN;
	END
	
		SELECT PM.* FROM PalletMaster AS PM
	


	SET NOCOUNT OFF

END
GO
