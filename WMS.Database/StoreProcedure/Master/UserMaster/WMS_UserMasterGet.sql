IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_UserMasterGet')
BEGIN
	
	DROP PROCEDURE WMS_UserMasterGet

END
GO

/*******************************************************************
* PROCEDURE	: WMS_UserMasterGet 
* PURPOSE	: For gets the user records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE WMS_UserMasterGet
(
	@PageNumber INT = NULL,
	@PageSize INT = NULL,
	@SearchText NVARCHAR(100) = NULL,
	@SortColumn VARCHAR(50) = 'UserName',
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
			SELECT UM.*, UR.UserRoleName
			FROM dbo.UserMaster AS UM WITH (NOLOCK)
			LEFT JOIN dbo.UserRole AS UR WITH (NOLOCK) ON UM.UserRoleId = UR.UserRoleId
			WHERE (@SearchPattern IS NULL OR (
					ISNULL(UM.UserName, '')     LIKE @SearchPattern
				 OR ISNULL(UR.UserRoleName, '') LIKE @SearchPattern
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
			CASE WHEN @SortColumn = 'UserName'     AND @SortDirection = 'ASC'  THEN UserName END ASC,
			CASE WHEN @SortColumn = 'UserName'     AND @SortDirection = 'DESC' THEN UserName END DESC,
			CASE WHEN @SortColumn = 'UserRoleName' AND @SortDirection = 'ASC'  THEN UserRoleName END ASC,
			CASE WHEN @SortColumn = 'UserRoleName' AND @SortDirection = 'DESC' THEN UserRoleName END DESC,
			CASE WHEN @SortColumn = 'DeActivated'  AND @SortDirection = 'ASC'  THEN DeActivated END ASC,
			CASE WHEN @SortColumn = 'DeActivated'  AND @SortDirection = 'DESC' THEN DeActivated END DESC,
			UserMasterId DESC
		OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
		OPTION (RECOMPILE);

		SELECT TOP 1 @TotalRecords = TotalCount FROM #PageRows;
		SET @TotalRecords = ISNULL(@TotalRecords, 0);

		SELECT * FROM #PageRows
		ORDER BY
			CASE WHEN @SortColumn = 'UserName'     AND @SortDirection = 'ASC'  THEN UserName END ASC,
			CASE WHEN @SortColumn = 'UserName'     AND @SortDirection = 'DESC' THEN UserName END DESC,
			CASE WHEN @SortColumn = 'UserRoleName' AND @SortDirection = 'ASC'  THEN UserRoleName END ASC,
			CASE WHEN @SortColumn = 'UserRoleName' AND @SortDirection = 'DESC' THEN UserRoleName END DESC,
			CASE WHEN @SortColumn = 'DeActivated'  AND @SortDirection = 'ASC'  THEN DeActivated END ASC,
			CASE WHEN @SortColumn = 'DeActivated'  AND @SortDirection = 'DESC' THEN DeActivated END DESC,
			UserMasterId DESC;

		DROP TABLE #PageRows;
		SET NOCOUNT OFF;
		RETURN;
	END

	SELECT UM.*,UR.UserRoleName FROM UserMaster AS UM
	LEFT JOIN UserRole UR
	ON UM.UserRoleId = UR.UserRoleId
	

	SET NOCOUNT OFF

END
GO