IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'WMS_StockReceiptGetPaged')
BEGIN
    DROP PROCEDURE dbo.WMS_StockReceiptGetPaged
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/*
================================================================================
PROCEDURE : dbo.WMS_StockReceiptGetPaged
PURPOSE   : High-performance server-side paged, searchable, sortable StockReceipt
            list. Filters & pages headers first, then aggregates details only
            for the returned page.
================================================================================
*/
CREATE PROCEDURE dbo.WMS_StockReceiptGetPaged
(
    @Fromdate             DATE = NULL,
    @Todate               DATE = NULL,
    @CategoryMasterId     NUMERIC(18,0) = 0,
    @CompanyMasterId      NUMERIC(18,0) = 0,
    @BranchGodownMasterId NUMERIC(18,0) = 0,
    @DivisionMasterId     NUMERIC(18,0) = 0,
    @PartyAccountMasterId NUMERIC(18,0) = 0,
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
        StockReceiptId       NUMERIC(18,0) PRIMARY KEY,
        DivisionMasterId     NUMERIC(18,0),
        CategoryMasterId     NUMERIC(18,0),
        LocationMasterId     NUMERIC(18,0),
        PalletMasterId       NUMERIC(18,0),
        GodownMasterId       NUMERIC(18,0),
        BranchGodownMasterId NUMERIC(18,0),
        CompanyMasterId      NUMERIC(18,0),
        DocumentNo           INT,
        DocumentDate         DATE,
        TotalCount           INT
    );

    ;WITH Filtered AS
    (
        SELECT
            SR.StockReceiptId,
            SR.DivisionMasterId,
            SR.CategoryMasterId,
            SR.LocationMasterId,
            SR.PalletMasterId,
            SR.GodownMasterId,
            SR.BranchGodownMasterId,
            SR.CompanyMasterId,
            SR.DocumentNo,
            SR.DocumentDate,
            ISNULL(GM.GodownName, '')   AS BranchName,
            ISNULL(DM.DivisionName, '') AS DivisionName
        FROM dbo.StockReceipt SR
        LEFT JOIN dbo.LocationMaster LM ON SR.LocationMasterId = LM.LocationMasterId
        LEFT JOIN dbo.PalletMaster PM   ON SR.PalletMasterId   = PM.PalletMasterId
        LEFT JOIN Munim003..CategoryMaster CM ON SR.CategoryMasterId     = CM.CategoryMasterId
        LEFT JOIN Munim003..DivisionMaster DM ON SR.DivisionMasterId     = DM.DivisionMasterId
        LEFT JOIN Munim003..GodownMaster GM   ON SR.BranchGodownMasterId = GM.GodownMasterId
        WHERE SR.CompanyMasterId      = @CompanyMasterId
          AND SR.BranchGodownMasterId = @BranchGodownMasterId
          AND (@Fromdate IS NULL OR SR.DocumentDate >= @Fromdate)
          AND (@Todate   IS NULL OR SR.DocumentDate <= @Todate)
          AND (@CategoryMasterId = 0 OR SR.CategoryMasterId = @CategoryMasterId)
          AND (@DivisionMasterId = 0 OR SR.DivisionMasterId = @DivisionMasterId)
          AND (@SearchPattern IS NULL OR (
                CAST(SR.DocumentNo AS NVARCHAR(20)) LIKE @SearchPattern
             OR CM.CategoryName LIKE @SearchPattern
             OR DM.DivisionName LIKE @SearchPattern
             OR LM.LocationName LIKE @SearchPattern
             OR PM.PalletName   LIKE @SearchPattern
          ))
    ),
    Counted AS
    (
        SELECT *, COUNT(1) OVER() AS TotalCount
        FROM Filtered
    )
    INSERT INTO #PageHeaders
    SELECT
        StockReceiptId, DivisionMasterId, CategoryMasterId,
        LocationMasterId, PalletMasterId, GodownMasterId,
        BranchGodownMasterId, CompanyMasterId, DocumentNo,
        DocumentDate, TotalCount
    FROM Counted
    ORDER BY
        CASE WHEN @SortColumn = 'DocumentNo'   AND @SortDirection = 'ASC'  THEN DocumentNo END ASC,
        CASE WHEN @SortColumn = 'DocumentNo'   AND @SortDirection = 'DESC' THEN DocumentNo END DESC,
        CASE WHEN @SortColumn = 'DocumentDate' AND @SortDirection = 'ASC'  THEN DocumentDate END ASC,
        CASE WHEN @SortColumn = 'DocumentDate' AND @SortDirection = 'DESC' THEN DocumentDate END DESC,
        CASE WHEN @SortColumn = 'BranchName'   AND @SortDirection = 'ASC'  THEN BranchName END ASC,
        CASE WHEN @SortColumn = 'BranchName'   AND @SortDirection = 'DESC' THEN BranchName END DESC,
        CASE WHEN @SortColumn = 'DivisionName' AND @SortDirection = 'ASC'  THEN DivisionName END ASC,
        CASE WHEN @SortColumn = 'DivisionName' AND @SortDirection = 'DESC' THEN DivisionName END DESC,
        StockReceiptId DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
    OPTION (RECOMPILE);

    SELECT TOP 1 @TotalRecords = TotalCount FROM #PageHeaders;
    SET @TotalRecords = ISNULL(@TotalRecords, 0);

    SELECT
        PH.DivisionMasterId,
        PH.DocumentNo AS DocNo,
        PH.StockReceiptId,
        ISNULL(CM.CategoryName, '') + ' / ' + CONVERT(VARCHAR(18), PH.DocumentNo) AS DocumentNo,
        CONVERT(VARCHAR(10), PH.DocumentDate, 105) AS DocumentDate,
        DM.DivisionName,
        LM.LocationName,
        PM.PalletName,
        CASE
            WHEN PH.DocumentDate > dt.DataLockTillDate THEN ISNULL(Agg.UsedQuantity, 0)
            ELSE ISNULL(Agg.TotalQuantity, 0)
        END AS UsedQuantity,
        GM.GodownName  AS BranchName,
        GM1.GodownName AS GodownName,
        ISNULL(Agg.TotalQuantity, 0) AS TotalQuantity
    FROM #PageHeaders PH
    LEFT JOIN
    (
        SELECT
            SRD.StockReceiptId,
            SUM(ISNULL(SRD.Quantity, 0)) AS TotalQuantity,
            CASE
                WHEN ISNULL(SUM(TMP.MUsedQuantity), 0) > 0 THEN ISNULL(SUM(TMP.MUsedQuantity), 0)
                ELSE SUM(ISNULL(SRD.Quantity, 0)) - SUM(ISNULL(SRD.PendingQuantity, 0))
            END AS UsedQuantity
        FROM dbo.StockReceiptDetails SRD
        INNER JOIN #PageHeaders P ON P.StockReceiptId = SRD.StockReceiptId
        LEFT JOIN
        (
            SELECT
                SRBDS.StockReceiptBatchDetailsStockId,
                SUM(ISNULL(SRBD.Quantity, 0)) - SUM(ISNULL(SRBD.AvailableQuantity, 0)) AS MUsedQuantity
            FROM Munim003..StockReceiptBatchDetails SRBD
            INNER JOIN Munim003..StockReceiptBatchDetailsStock SRBDS
                ON SRBD.StockReceiptDetailsId = SRBDS.StockReceiptDetailsId
            GROUP BY SRBDS.StockReceiptBatchDetailsStockId
        ) TMP ON TMP.StockReceiptBatchDetailsStockId = SRD.ReferanceBatchDetailsStockId
        GROUP BY SRD.StockReceiptId
    ) Agg ON Agg.StockReceiptId = PH.StockReceiptId
    LEFT JOIN dbo.LocationMaster LM ON PH.LocationMasterId = LM.LocationMasterId
    LEFT JOIN dbo.PalletMaster PM   ON PH.PalletMasterId   = PM.PalletMasterId
    LEFT JOIN Munim003..CategoryMaster CM ON PH.CategoryMasterId = CM.CategoryMasterId
    LEFT JOIN Munim003..DivisionMaster DM ON PH.DivisionMasterId = DM.DivisionMasterId
    LEFT JOIN Munim003..GodownMaster GM   ON PH.BranchGodownMasterId = GM.GodownMasterId
    LEFT JOIN Munim003..GodownMaster GM1  ON PH.GodownMasterId       = GM1.GodownMasterId
    LEFT JOIN
    (
        SELECT MIN(DataLockTillDate) AS DataLockTillDate, BranchGodownMasterId, CompanyMasterId
        FROM Munim003..CategoryWiseDataLock
        WHERE CategoryMasterId = 459
        GROUP BY BranchGodownMasterId, CompanyMasterId
    ) dt ON dt.BranchGodownMasterId = PH.BranchGodownMasterId
        AND dt.CompanyMasterId      = PH.CompanyMasterId
    ORDER BY
        CASE WHEN @SortColumn = 'DocumentNo'    AND @SortDirection = 'ASC'  THEN PH.DocumentNo END ASC,
        CASE WHEN @SortColumn = 'DocumentNo'    AND @SortDirection = 'DESC' THEN PH.DocumentNo END DESC,
        CASE WHEN @SortColumn = 'DocumentDate'  AND @SortDirection = 'ASC'  THEN PH.DocumentDate END ASC,
        CASE WHEN @SortColumn = 'DocumentDate'  AND @SortDirection = 'DESC' THEN PH.DocumentDate END DESC,
        CASE WHEN @SortColumn = 'BranchName'    AND @SortDirection = 'ASC'  THEN GM.GodownName END ASC,
        CASE WHEN @SortColumn = 'BranchName'    AND @SortDirection = 'DESC' THEN GM.GodownName END DESC,
        CASE WHEN @SortColumn = 'DivisionName'  AND @SortDirection = 'ASC'  THEN DM.DivisionName END ASC,
        CASE WHEN @SortColumn = 'DivisionName'  AND @SortDirection = 'DESC' THEN DM.DivisionName END DESC,
        CASE WHEN @SortColumn = 'TotalQuantity' AND @SortDirection = 'ASC'  THEN ISNULL(Agg.TotalQuantity, 0) END ASC,
        CASE WHEN @SortColumn = 'TotalQuantity' AND @SortDirection = 'DESC' THEN ISNULL(Agg.TotalQuantity, 0) END DESC,
        PH.StockReceiptId DESC;
END
GO
