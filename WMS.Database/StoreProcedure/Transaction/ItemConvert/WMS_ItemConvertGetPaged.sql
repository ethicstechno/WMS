IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'WMS_ItemConvertGetPaged')
BEGIN
    DROP PROCEDURE dbo.WMS_ItemConvertGetPaged
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/*
================================================================================
PROCEDURE : dbo.WMS_ItemConvertGetPaged
PURPOSE   : High-performance server-side paged, searchable, sortable ItemConvert
            list. Filters & pages headers first, then aggregates details only
            for the returned page.
================================================================================
*/
CREATE PROCEDURE dbo.WMS_ItemConvertGetPaged
(
    @Fromdate             DATE = NULL,
    @Todate               DATE = NULL,
    @FromPalletMasterId   NUMERIC(18,0) = 0,
    @ToPalletMasterId     NUMERIC(18,0) = 0,
    @FromItemMasterId     NUMERIC(18,0) = 0,
    @ToItemMasterId       NUMERIC(18,0) = 0,
    @CompanyMasterId      NUMERIC(18,0) = 0,
    @BranchGodownMasterId NUMERIC(18,0) = 0,
    @PageNumber           INT = 1,
    @PageSize             INT = 25,
    @SearchText           NVARCHAR(100) = NULL,
    @SortColumn           VARCHAR(50) = 'DocumentDate',
    @SortDirection        VARCHAR(4) = 'DESC',
    @TotalRecords         INT = 0 OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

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

    ;WITH Filtered AS
    (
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
        FROM dbo.ItemConvert SR
        LEFT JOIN dbo.LocationMaster LM     ON SR.FromLocationMasterId = LM.LocationMasterId
        LEFT JOIN dbo.LocationMaster LM1    ON SR.ToLocationMasterId   = LM1.LocationMasterId
        LEFT JOIN dbo.PalletMaster PM       ON SR.FromPalletMasterId   = PM.PalletMasterId
        LEFT JOIN dbo.PalletMaster PM1      ON SR.ToPalletMasterId     = PM1.PalletMasterId
        LEFT JOIN Munim003..GodownMaster GM ON SR.BranchGodownMasterId = GM.GodownMasterId
        WHERE SR.CompanyMasterId = @CompanyMasterId
          AND SR.BranchGodownMasterId = @BranchGodownMasterId
          AND (@Fromdate IS NULL OR SR.DocumentDate >= @Fromdate)
          AND (@Todate   IS NULL OR SR.DocumentDate <= @Todate)
          AND (@FromPalletMasterId = 0 OR SR.FromPalletMasterId = @FromPalletMasterId)
          AND (@ToPalletMasterId   = 0 OR SR.ToPalletMasterId   = @ToPalletMasterId)
          AND (@FromItemMasterId   = 0 OR EXISTS (
                SELECT 1 FROM dbo.ItemConvertDetails d
                WHERE d.ItemConvertId = SR.ItemConvertId AND d.ItemMasterId = @FromItemMasterId
          ))
          AND (@ToItemMasterId     = 0 OR EXISTS (
                SELECT 1 FROM dbo.ItemConvertDetails d
                WHERE d.ItemConvertId = SR.ItemConvertId AND d.ItemMasterId = @ToItemMasterId
          ))
          AND (@SearchPattern IS NULL OR (
                CAST(SR.DocumentNo AS NVARCHAR(20)) LIKE @SearchPattern
             OR LM.LocationName  LIKE @SearchPattern
             OR LM1.LocationName LIKE @SearchPattern
             OR PM.PalletName    LIKE @SearchPattern
             OR PM1.PalletName   LIKE @SearchPattern
          ))
    ),
    Counted AS
    (
        SELECT *, COUNT(1) OVER() AS TotalCount
        FROM Filtered
    )
    INSERT INTO #PageHeaders
    SELECT
        ItemConvertId, DocumentNo, DocumentDate,
        FromLocationMasterId, ToLocationMasterId,
        FromPalletMasterId, ToPalletMasterId,
        BranchGodownMasterId, CompanyMasterId,
        TotalCount
    FROM Counted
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

    SELECT TOP 1 @TotalRecords = TotalCount FROM #PageHeaders;
    SET @TotalRecords = ISNULL(@TotalRecords, 0);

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
            SUM(ISNULL(ICD.Quantity, 0)) - SUM(ISNULL(ICD.PendingQuantity, 0)) AS UsedQuantity,
            SUM(CASE WHEN ICD.TransactionType = 'O' THEN ISNULL(ICD.Quantity, 0) ELSE 0 END) AS TotalOWQuantity,
            SUM(CASE WHEN ICD.TransactionType = 'I' THEN ISNULL(ICD.Quantity, 0) ELSE 0 END) AS TotalIWQuantity
        FROM dbo.ItemConvertDetails ICD
        INNER JOIN #PageHeaders P ON P.ItemConvertId = ICD.ItemConvertId
        GROUP BY ICD.ItemConvertId
    ) Agg ON Agg.ItemConvertId = PH.ItemConvertId
    LEFT JOIN dbo.LocationMaster LM  ON PH.FromLocationMasterId = LM.LocationMasterId
    LEFT JOIN dbo.LocationMaster LM1 ON PH.ToLocationMasterId   = LM1.LocationMasterId
    LEFT JOIN dbo.PalletMaster PM    ON PH.FromPalletMasterId   = PM.PalletMasterId
    LEFT JOIN dbo.PalletMaster PM1   ON PH.ToPalletMasterId     = PM1.PalletMasterId
    LEFT JOIN Munim003..GodownMaster GM ON PH.BranchGodownMasterId = GM.GodownMasterId
    LEFT JOIN
    (
        SELECT MIN(DataLockTillDate) AS DataLockTillDate, BranchGodownMasterId, CompanyMasterId
        FROM Munim003..CategoryWiseDataLock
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
END
GO
