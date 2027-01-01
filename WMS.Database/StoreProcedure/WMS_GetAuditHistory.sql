SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID('dbo.WMS_GetAuditHistory', 'P') IS NOT NULL
    DROP PROCEDURE dbo.WMS_GetAuditHistory;
GO

/* ============================================================================
   WMS Dynamic Audit History SP (Adapted from EthicsConnect ECSP_AuditHistoryGet)
   - Resolves Base Table, History Table, Detail History Table & PK/FK dynamically
     from dbo.MenuMaster using @referenceFormId (or @tableName).
   - Computes ALL Header & Detail diffs inside SQL using LAG() + OUTER APPLY.
   - Resolves ALL lookup Master IDs to human-readable Names (never shows raw IDs).
   - Always includes CREATED (Record Registered) + UPDATE / DELETE entries.
   - Returns ONLY 2 result sets:
       1. TotalCount
       2. Timeline rows (ActionType, Subject, EventDateTime, PerformedByUserName,
          ActionReason, ChangesJson) — ordered newest first.
   ============================================================================ */
CREATE PROCEDURE [dbo].[WMS_GetAuditHistory]
(
    @referenceFormId INT = 0,
    @referenceId     BIGINT = 0,
    @tableName       VARCHAR(100) = '',
    @pageIndex       INT = 1,
    @pageSize        INT = 50,
    @debugSql        BIT = 0
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF ISNULL(@referenceId, 0) <= 0 OR (ISNULL(@referenceFormId, 0) <= 0 AND RTRIM(LTRIM(ISNULL(@tableName, ''))) = '')
    BEGIN
        RAISERROR('referenceId and (referenceFormId or tableName) are required.', 16, 1);
        RETURN;
    END

    IF @pageIndex < 1 SET @pageIndex = 1;
    IF @pageSize <= 0 SET @pageSize = 50;
    DECLARE @offset INT = (@pageIndex - 1) * @pageSize;

    ---------------------------------------------------------------------------
    -- 1. Resolve Base Table, History Table & PK / FK columns from MenuMaster
    ---------------------------------------------------------------------------
    DECLARE @baseTableName VARCHAR(100) = RTRIM(LTRIM(ISNULL(@tableName, '')));

    IF @baseTableName = '' AND ISNULL(@referenceFormId, 0) > 0
    BEGIN
        DECLARE @controller VARCHAR(100) = '';
        SELECT TOP 1 @controller = LTRIM(RTRIM(ISNULL(Controller, '')))
        FROM [dbo].[MenuMaster] WITH (NOLOCK)
        WHERE FormId = @referenceFormId;

        IF @controller <> ''
        BEGIN
            IF OBJECT_ID(N'[dbo].' + QUOTENAME(@controller), 'U') IS NOT NULL
                SET @baseTableName = @controller;
            ELSE IF OBJECT_ID(N'[dbo].' + QUOTENAME(@controller + 'Master'), 'U') IS NOT NULL
                SET @baseTableName = @controller + 'Master';
        END
    END

    IF RIGHT(@baseTableName, 7) = 'History'
        SET @baseTableName = LEFT(@baseTableName, LEN(@baseTableName) - 7);

    DECLARE @historyTableName VARCHAR(100) = @baseTableName + 'History';

    IF @baseTableName = '' OR OBJECT_ID(N'[dbo].' + QUOTENAME(@historyTableName), 'U') IS NULL
    BEGIN
        RAISERROR('Audit history table does not exist for the specified FormId or TableName.', 16, 1);
        RETURN;
    END

    DECLARE @fkIdColumn      SYSNAME = NULL;
    DECLARE @historyPkColumn SYSNAME = NULL;

    SELECT TOP 1 @fkIdColumn = c.name
    FROM sys.indexes i
    INNER JOIN sys.index_columns ic ON i.object_id = ic.object_id AND i.index_id = ic.index_id
    INNER JOIN sys.columns c ON ic.object_id = c.object_id AND ic.column_id = c.column_id
    WHERE i.object_id = OBJECT_ID(N'[dbo].' + QUOTENAME(@baseTableName)) AND i.is_primary_key = 1
    ORDER BY ic.key_ordinal ASC;

    SELECT TOP 1 @historyPkColumn = c.name
    FROM sys.indexes i
    INNER JOIN sys.index_columns ic ON i.object_id = ic.object_id AND i.index_id = ic.index_id
    INNER JOIN sys.columns c ON ic.object_id = c.object_id AND ic.column_id = c.column_id
    WHERE i.object_id = OBJECT_ID(N'[dbo].' + QUOTENAME(@historyTableName)) AND i.is_primary_key = 1
    ORDER BY ic.key_ordinal ASC;

    ---------------------------------------------------------------------------
    -- 2. Lookup definitions (Maps raw IDs -> Human-readable Names)
    ---------------------------------------------------------------------------
    DECLARE @HasMunim BIT = CASE WHEN DB_ID(N'Munim003') IS NOT NULL THEN 1 ELSE 0 END;

    DECLARE @Lookups TABLE (
        IdCol       SYSNAME,
        Alias       VARCHAR(20),
        PrevAlias   VARCHAR(20),
        RefTable    NVARCHAR(200),
        RefIdCol    SYSNAME,
        RefNameCol  SYSNAME,
        FieldLabel  NVARCHAR(100),
        NeedMunim   BIT,
        SkipTable   SYSNAME NULL
    );

    INSERT INTO @Lookups (IdCol, Alias, PrevAlias, RefTable, RefIdCol, RefNameCol, FieldLabel, NeedMunim, SkipTable)
    VALUES
        ('CompanyMasterId',      '__cm',  '__pcm',  N'Munim003..CompanyMaster',  'CompanyMasterId',  'CompanyName',  N'Company',       1, NULL),
        ('BranchGodownMasterId', '__bgm', '__pbgm', N'Munim003..GodownMaster',   'GodownMasterId',   'GodownName',   N'Branch',        1, NULL),
        ('GodownMasterId',       '__gm',  '__pgm',  N'Munim003..GodownMaster',   'GodownMasterId',   'GodownName',   N'Godown',        1, NULL),
        ('CategoryMasterId',     '__cat', '__pcat', N'Munim003..CategoryMaster', 'CategoryMasterId', 'CategoryName', N'Category',      1, NULL),
        ('DivisionMasterId',     '__dm',  '__pdm',  N'Munim003..DivisionMaster', 'DivisionMasterId', 'DivisionName', N'Division',      1, NULL),
        ('LocationMasterId',     '__lm',  '__plm',  N'[dbo].[LocationMaster]',   'LocationMasterId', 'LocationName', N'Location',      0, NULL),
        ('PalletMasterId',       '__pm',  '__ppm',  N'[dbo].[PalletMaster]',     'PalletMasterId',   'PalletName',   N'Pallet',        0, NULL),
        ('PartyAccountMasterId', '__pam', '__ppam', N'Munim003..AccountMaster',  'AccountMasterId',  'AccountName',  N'Party Account', 1, NULL),
        ('AccountMasterId',      '__am',  '__pam2', N'Munim003..AccountMaster',  'AccountMasterId',  'AccountName',  N'Account',       1, 'UserMaster'),
        ('ItemMasterId',         '__im',  '__pim',  N'Munim003..ItemMaster',     'ItemMasterId',     'ItemName',     N'Item',          1, NULL),
        ('FromLocationMasterId', '__flm', '__pflm', N'[dbo].[LocationMaster]',   'LocationMasterId', 'LocationName', N'From Location', 0, NULL),
        ('ToLocationMasterId',   '__tlm', '__ptlm', N'[dbo].[LocationMaster]',   'LocationMasterId', 'LocationName', N'To Location',   0, NULL),
        ('FromPalletMasterId',   '__fpm', '__pfpm', N'[dbo].[PalletMaster]',     'PalletMasterId',   'PalletName',   N'From Pallet',   0, NULL),
        ('ToPalletMasterId',     '__tpm', '__ptpm', N'[dbo].[PalletMaster]',     'PalletMasterId',   'PalletName',   N'To Pallet',     0, NULL),
        ('UserRoleId',           '__ur',  '__pur',  N'[dbo].[UserRole]',         'UserRoleId',       'UserRoleName', N'User Role',     0, NULL);

    ---------------------------------------------------------------------------
    -- 3. Build dynamic Header LAG() & ChangesJson expressions
    ---------------------------------------------------------------------------
    DECLARE @histObjId INT = OBJECT_ID(N'[dbo].' + QUOTENAME(@historyTableName));
    DECLARE @lagColsSql NVARCHAR(MAX) = N'';
    DECLARE @changesJsonSql NVARCHAR(MAX) = N'';
    DECLARE @headerJoinsSql NVARCHAR(MAX) = N'';

    SELECT
        @lagColsSql += N', LAG(SRH.' + QUOTENAME(c.name) + N', 1) OVER (ORDER BY SRH.' + QUOTENAME(@historyPkColumn) + N' ASC) AS ' + QUOTENAME('Prev_' + c.name),
        @changesJsonSql +=
            CASE
                -- Lookup ID columns -> resolve Name
                WHEN l.IdCol IS NOT NULL THEN
                    N'+ ISNULL(CASE WHEN ISNULL(H.' + QUOTENAME(c.name) + N', 0) <> ISNULL(H.' + QUOTENAME('Prev_' + c.name) + N', 0) ' +
                    N'AND (H.' + QUOTENAME(c.name) + N' IS NOT NULL OR H.' + QUOTENAME('Prev_' + c.name) + N' IS NOT NULL) ' +
                    N'THEN N'',{"field":"' + l.FieldLabel + N'","oldValue":"'' + REPLACE(REPLACE(ISNULL(' + l.PrevAlias + N'.' + QUOTENAME(l.RefNameCol) + N', N''—''), ''\'', ''\\''), ''"'', ''\"'') + ' +
                    N'N''","newValue":"'' + REPLACE(REPLACE(ISNULL(' + l.Alias + N'.' + QUOTENAME(l.RefNameCol) + N', N''—''), ''\'', ''\\''), ''"'', ''\"'') + N''"}'' END, N'''') '
                -- Boolean columns
                WHEN ty.name = 'bit' THEN
                    N'+ ISNULL(CASE WHEN ISNULL(CAST(H.' + QUOTENAME(c.name) + N' AS INT), -1) <> ISNULL(CAST(H.' + QUOTENAME('Prev_' + c.name) + N' AS INT), -1) ' +
                    N'THEN N'',{"field":"' + c.name + N'","oldValue":"'' + CASE WHEN H.' + QUOTENAME('Prev_' + c.name) + N' = 1 THEN N''Yes'' ELSE N''No'' END + ' +
                    N'N''","newValue":"'' + CASE WHEN H.' + QUOTENAME(c.name) + N' = 1 THEN N''Yes'' ELSE N''No'' END + N''"}'' END, N'''') '
                -- Date columns
                WHEN ty.name IN ('date', 'datetime', 'datetime2', 'smalldatetime') THEN
                    N'+ ISNULL(CASE WHEN ISNULL(CONVERT(VARCHAR(30), H.' + QUOTENAME(c.name) + N', 120), '''') <> ISNULL(CONVERT(VARCHAR(30), H.' + QUOTENAME('Prev_' + c.name) + N', 120), '''') ' +
                    N'THEN N'',{"field":"' + c.name + N'","oldValue":"'' + ISNULL(CONVERT(VARCHAR(20), H.' + QUOTENAME('Prev_' + c.name) + N', 105), ''—'') + ' +
                    N'N''","newValue":"'' + ISNULL(CONVERT(VARCHAR(20), H.' + QUOTENAME(c.name) + N', 105), ''—'') + N''"}'' END, N'''') '
                -- Regular non-ID business columns
                ELSE
                    N'+ ISNULL(CASE WHEN ISNULL(LTRIM(RTRIM(CAST(H.' + QUOTENAME(c.name) + N' AS NVARCHAR(MAX)))), N'''') <> ISNULL(LTRIM(RTRIM(CAST(H.' + QUOTENAME('Prev_' + c.name) + N' AS NVARCHAR(MAX)))), N'''') ' +
                    N'AND (H.' + QUOTENAME(c.name) + N' IS NOT NULL OR H.' + QUOTENAME('Prev_' + c.name) + N' IS NOT NULL) ' +
                    N'THEN N'',{"field":"' + c.name + N'","oldValue":"'' + REPLACE(REPLACE(ISNULL(NULLIF(LTRIM(RTRIM(CAST(H.' + QUOTENAME('Prev_' + c.name) + N' AS NVARCHAR(500)))), N''''), N''—''), ''\'', ''\\''), ''"'', ''\"'') + ' +
                    N'N''","newValue":"'' + REPLACE(REPLACE(ISNULL(NULLIF(LTRIM(RTRIM(CAST(H.' + QUOTENAME(c.name) + N' AS NVARCHAR(500)))), N''''), N''—''), ''\'', ''\\''), ''"'', ''\"'') + N''"}'' END, N'''') '
            END
    FROM sys.columns c
    INNER JOIN sys.types ty ON c.user_type_id = ty.user_type_id
    LEFT JOIN @Lookups l
        ON l.IdCol COLLATE DATABASE_DEFAULT = c.name COLLATE DATABASE_DEFAULT
       AND (l.NeedMunim = 0 OR @HasMunim = 1)
       AND (l.SkipTable IS NULL OR l.SkipTable <> @baseTableName)
    WHERE c.object_id = @histObjId
      AND c.name COLLATE DATABASE_DEFAULT NOT IN (
          @historyPkColumn COLLATE DATABASE_DEFAULT, @fkIdColumn COLLATE DATABASE_DEFAULT,
          'ActionByUserMasterId', 'ActionDateTime', 'ActionType', 'ActionReason',
          'EntryUserMasterId', 'EntryDateTime', 'EntryVersion', 'EntryComputer',
          'EditUserMasterId', 'EditDateTime', 'EditVersion', 'EditComputer',
          'HistoryId', 'YearId', 'Password', 'QRCodeUrl'
      )
      -- Exclude any raw *Id column that has NO lookup mapping
      AND (c.name NOT LIKE '%Id' OR l.IdCol IS NOT NULL)
    ORDER BY c.column_id ASC;

    SELECT @headerJoinsSql +=
        N' LEFT JOIN ' + l.RefTable + N' ' + l.Alias + N' WITH (NOLOCK) ON ' + l.Alias + N'.' + QUOTENAME(l.RefIdCol) + N' = H.' + QUOTENAME(l.IdCol) +
        N' LEFT JOIN ' + l.RefTable + N' ' + l.PrevAlias + N' WITH (NOLOCK) ON ' + l.PrevAlias + N'.' + QUOTENAME(l.RefIdCol) + N' = H.' + QUOTENAME('Prev_' + l.IdCol)
    FROM @Lookups l
    WHERE (l.NeedMunim = 0 OR @HasMunim = 1)
      AND (l.SkipTable IS NULL OR l.SkipTable <> @baseTableName)
      AND l.IdCol COLLATE DATABASE_DEFAULT NOT IN (@fkIdColumn COLLATE DATABASE_DEFAULT, @historyPkColumn COLLATE DATABASE_DEFAULT)
      AND COL_LENGTH(N'[dbo].' + QUOTENAME(@historyTableName), l.IdCol) IS NOT NULL;

    -- Header metadata flags
    DECLARE @hasEntryDate BIT = CASE WHEN COL_LENGTH(N'[dbo].' + QUOTENAME(@baseTableName), 'EntryDateTime') IS NOT NULL THEN 1 ELSE 0 END;
    DECLARE @hasEntryUser BIT = CASE WHEN COL_LENGTH(N'[dbo].' + QUOTENAME(@baseTableName), 'EntryUserMasterId') IS NOT NULL THEN 1 ELSE 0 END;
    DECLARE @hasEditDate  BIT = CASE WHEN COL_LENGTH(N'[dbo].' + QUOTENAME(@baseTableName), 'EditDateTime') IS NOT NULL THEN 1 ELSE 0 END;
    DECLARE @hasEditUser  BIT = CASE WHEN COL_LENGTH(N'[dbo].' + QUOTENAME(@baseTableName), 'EditUserMasterId') IS NOT NULL THEN 1 ELSE 0 END;
    DECLARE @hasActionReason BIT = CASE WHEN COL_LENGTH(N'[dbo].' + QUOTENAME(@historyTableName), 'ActionReason') IS NOT NULL THEN 1 ELSE 0 END;

    DECLARE @childBaseTableName VARCHAR(100) = @baseTableName + 'Details';
    DECLARE @hasChildBaseTable  BIT = CASE WHEN OBJECT_ID(N'[dbo].' + QUOTENAME(@childBaseTableName), 'U') IS NOT NULL THEN 1 ELSE 0 END;

    ---------------------------------------------------------------------------
    -- 4. Detect optional Detail History Table (<BaseTable>DetailsHistory)
    ---------------------------------------------------------------------------
    DECLARE @childTableName     VARCHAR(100) = @baseTableName + 'DetailsHistory';
    DECLARE @childParentFkCol   SYSNAME = @historyPkColumn;
    DECLARE @childEntityIdCol   SYSNAME = @baseTableName + 'DetailsId';
    DECLARE @childPkCol         SYSNAME = NULL;
    DECLARE @hasChildHistory    BIT = 0;
    DECLARE @hasChildItem       BIT = 0;
    DECLARE @hasChildMenu       BIT = 0;

    IF OBJECT_ID(N'[dbo].' + QUOTENAME(@childTableName), 'U') IS NOT NULL
       AND COL_LENGTH(N'[dbo].' + QUOTENAME(@childTableName), @childParentFkCol) IS NOT NULL
       AND COL_LENGTH(N'[dbo].' + QUOTENAME(@childTableName), @childEntityIdCol) IS NOT NULL
    BEGIN
        SET @hasChildHistory = 1;

        SELECT TOP 1 @childPkCol = c.name
        FROM sys.indexes i
        INNER JOIN sys.index_columns ic ON i.object_id = ic.object_id AND i.index_id = ic.index_id
        INNER JOIN sys.columns c ON ic.object_id = c.object_id AND ic.column_id = c.column_id
        WHERE i.object_id = OBJECT_ID(N'[dbo].' + QUOTENAME(@childTableName)) AND i.is_primary_key = 1
        ORDER BY ic.key_ordinal ASC;

        -- UserRoleDetails rows are deleted & re-inserted on save with new UserRoleDetailsId;
        -- match by FormId and display MenuMaster.MenuText instead of raw Row #ID.
        IF @childEntityIdCol = 'UserRoleDetailsId'
           AND COL_LENGTH(N'[dbo].' + QUOTENAME(@childTableName), 'FormId') IS NOT NULL
        BEGIN
            SET @childEntityIdCol = 'FormId';
            SET @hasChildMenu = 1;
        END

        IF @HasMunim = 1 AND COL_LENGTH(N'[dbo].' + QUOTENAME(@childTableName), 'ItemMasterId') IS NOT NULL
            SET @hasChildItem = 1;
    END

    DECLARE @childAnyChangeSql  NVARCHAR(MAX) = N'';
    DECLARE @childJsonRowsSql   NVARCHAR(MAX) = N'';
    DECLARE @childJoinsSql      NVARCHAR(MAX) = N'';

    IF @hasChildHistory = 1
    BEGIN
        SELECT
            @childAnyChangeSql +=
                N' OR ISNULL(LTRIM(RTRIM(CAST(C.' + QUOTENAME(c.name) + N' AS NVARCHAR(MAX)))), N''~NULL~'') <> ISNULL(LTRIM(RTRIM(CAST(P.' + QUOTENAME(c.name) + N' AS NVARCHAR(MAX)))), N''~NULL~'') ',
            @childJsonRowsSql +=
                CASE
                    WHEN l.IdCol IS NOT NULL THEN
                        N'+ ISNULL(CASE WHEN ISNULL(C.' + QUOTENAME(c.name) + N', 0) <> ISNULL(P.' + QUOTENAME(c.name) + N', 0) ' +
                        N'THEN N'',{"field":"' + l.FieldLabel + N' ('' + REPLACE(REPLACE(' +
                            CASE
                                WHEN @hasChildItem = 1 THEN N'ISNULL(CIM.ItemName, N''Row #'' + CAST(C.' + QUOTENAME(@childEntityIdCol) + N' AS NVARCHAR(20)))'
                                WHEN @hasChildMenu = 1 THEN N'ISNULL(CMM.MenuText, N''Form #'' + CAST(C.' + QUOTENAME(@childEntityIdCol) + N' AS NVARCHAR(20)))'
                                ELSE N'N''Row #'' + CAST(C.' + QUOTENAME(@childEntityIdCol) + N' AS NVARCHAR(20))'
                            END +
                        N', ''\'', ''\\''), ''"'', ''\"'') + N'')","oldValue":"'' + REPLACE(REPLACE(ISNULL(' + l.PrevAlias + N'.' + QUOTENAME(l.RefNameCol) + N', N''—''), ''\'', ''\\''), ''"'', ''\"'') + ' +
                        N'N''","newValue":"'' + REPLACE(REPLACE(ISNULL(' + l.Alias + N'.' + QUOTENAME(l.RefNameCol) + N', N''—''), ''\'', ''\\''), ''"'', ''\"'') + N''"}'' END, N'''') '
                    WHEN ty.name = 'bit' THEN
                        N'+ ISNULL(CASE WHEN ISNULL(CAST(C.' + QUOTENAME(c.name) + N' AS INT), -1) <> ISNULL(CAST(P.' + QUOTENAME(c.name) + N' AS INT), -1) ' +
                        N'THEN N'',{"field":"' + c.name +
                            CASE
                                WHEN @hasChildItem = 1 THEN N' ('' + REPLACE(REPLACE(ISNULL(CIM.ItemName, N''Row #'' + CAST(C.' + QUOTENAME(@childEntityIdCol) + N' AS NVARCHAR(20))), ''\'', ''\\''), ''"'', ''\"'') + N'')'
                                WHEN @hasChildMenu = 1 THEN N' ('' + REPLACE(REPLACE(ISNULL(CMM.MenuText, N''Form #'' + CAST(C.' + QUOTENAME(@childEntityIdCol) + N' AS NVARCHAR(20))), ''\'', ''\\''), ''"'', ''\"'') + N'')'
                                ELSE N' (Row #'' + CAST(C.' + QUOTENAME(@childEntityIdCol) + N' AS NVARCHAR(20)) + N'')'
                            END +
                        N'","oldValue":"'' + CASE WHEN P.' + QUOTENAME(c.name) + N' = 1 THEN N''Yes'' ELSE N''No'' END + ' +
                        N'N''","newValue":"'' + CASE WHEN C.' + QUOTENAME(c.name) + N' = 1 THEN N''Yes'' ELSE N''No'' END + N''"}'' END, N'''') '
                    ELSE
                        N'+ ISNULL(CASE WHEN ISNULL(LTRIM(RTRIM(CAST(C.' + QUOTENAME(c.name) + N' AS NVARCHAR(MAX)))), N''~NULL~'') <> ISNULL(LTRIM(RTRIM(CAST(P.' + QUOTENAME(c.name) + N' AS NVARCHAR(MAX)))), N''~NULL~'') ' +
                        N'THEN N'',{"field":"' +
                            CASE c.name
                                WHEN 'Quantity'        THEN 'Qty'
                                WHEN 'PendingQuantity' THEN 'Pending Qty'
                                WHEN 'LodingQty'       THEN 'Loading Qty'
                                WHEN 'BreakageQty'     THEN 'Breakage Qty'
                                WHEN 'ShortCloseQty'   THEN 'Short Close Qty'
                                WHEN 'BatchNo'         THEN 'Batch No'
                                WHEN 'BatchStatus'     THEN 'Batch Status'
                                ELSE c.name
                            END +
                            CASE
                                WHEN @hasChildItem = 1 THEN N' ('' + REPLACE(REPLACE(ISNULL(CIM.ItemName, N''Row #'' + CAST(C.' + QUOTENAME(@childEntityIdCol) + N' AS NVARCHAR(20))), ''\'', ''\\''), ''"'', ''\"'') + N'')'
                                WHEN @hasChildMenu = 1 THEN N' ('' + REPLACE(REPLACE(ISNULL(CMM.MenuText, N''Form #'' + CAST(C.' + QUOTENAME(@childEntityIdCol) + N' AS NVARCHAR(20))), ''\'', ''\\''), ''"'', ''\"'') + N'')'
                                ELSE N' (Row #'' + CAST(C.' + QUOTENAME(@childEntityIdCol) + N' AS NVARCHAR(20)) + N'')'
                            END +
                        N'","oldValue":"'' + REPLACE(REPLACE(ISNULL(NULLIF(LTRIM(RTRIM(CAST(P.' + QUOTENAME(c.name) + N' AS NVARCHAR(300)))), N''''), N''—''), ''\'', ''\\''), ''"'', ''\"'') + ' +
                        N'N''","newValue":"'' + REPLACE(REPLACE(ISNULL(NULLIF(LTRIM(RTRIM(CAST(C.' + QUOTENAME(c.name) + N' AS NVARCHAR(300)))), N''''), N''—''), ''\'', ''\\''), ''"'', ''\"'') + N''"}'' END, N'''') '
                END
        FROM sys.columns c
        INNER JOIN sys.types ty ON c.user_type_id = ty.user_type_id
        LEFT JOIN @Lookups l
            ON l.IdCol COLLATE DATABASE_DEFAULT = c.name COLLATE DATABASE_DEFAULT
           AND (l.NeedMunim = 0 OR @HasMunim = 1)
        WHERE c.object_id = OBJECT_ID(N'[dbo].' + QUOTENAME(@childTableName))
          AND c.name COLLATE DATABASE_DEFAULT NOT IN (
              @childPkCol COLLATE DATABASE_DEFAULT, @childParentFkCol COLLATE DATABASE_DEFAULT, @childEntityIdCol COLLATE DATABASE_DEFAULT, @fkIdColumn COLLATE DATABASE_DEFAULT,
              @baseTableName + 'DetailsId',
              'ItemMasterId',
              'ActionByUserMasterId', 'ActionDateTime', 'ActionType', 'ActionReason',
              'EntryUserMasterId', 'EntryDateTime', 'EntryVersion', 'EntryComputer',
              'EditUserMasterId', 'EditDateTime', 'EditVersion', 'EditComputer',
              'ReferanceBatchDetailsStockId'
          )
          AND (c.name NOT LIKE '%Id' OR l.IdCol IS NOT NULL)
          AND (@hasChildBaseTable = 0 OR COL_LENGTH(N'[dbo].' + QUOTENAME(@childBaseTableName), c.name) IS NOT NULL)
        ORDER BY c.column_id ASC;

        SELECT @childJoinsSql +=
            N' LEFT JOIN ' + l.RefTable + N' ' + l.Alias + N' WITH (NOLOCK) ON ' + l.Alias + N'.' + QUOTENAME(l.RefIdCol) + N' = C.' + QUOTENAME(l.IdCol) +
            N' LEFT JOIN ' + l.RefTable + N' ' + l.PrevAlias + N' WITH (NOLOCK) ON ' + l.PrevAlias + N'.' + QUOTENAME(l.RefIdCol) + N' = P.' + QUOTENAME(l.IdCol)
        FROM @Lookups l
        WHERE l.IdCol <> 'ItemMasterId'
          AND (l.NeedMunim = 0 OR @HasMunim = 1)
          AND COL_LENGTH(N'[dbo].' + QUOTENAME(@childTableName), l.IdCol) IS NOT NULL;
    END

    ---------------------------------------------------------------------------
    -- 5. Build Dynamic Timeline Query (Exact EthicsConnect Format)
    ---------------------------------------------------------------------------
    DECLARE @sql NVARCHAR(MAX) = N'
    IF OBJECT_ID(''tempdb..#AuditTimeline'') IS NOT NULL DROP TABLE #AuditTimeline;

    CREATE TABLE #AuditTimeline
    (
        SortSeq             BIGINT,
        ActionType          NVARCHAR(30)  COLLATE DATABASE_DEFAULT,
        SourceId            BIGINT,
        EventDateTime       DATETIME,
        Subject             NVARCHAR(100) COLLATE DATABASE_DEFAULT,
        ActionReason        NVARCHAR(500) COLLATE DATABASE_DEFAULT,
        PerformedByUserName NVARCHAR(150) COLLATE DATABASE_DEFAULT,
        ChangesJson         NVARCHAR(MAX) COLLATE DATABASE_DEFAULT
    );

    -- A. History snapshots (UPDATE / DELETE) + first snapshot as CREATED fallback
    INSERT INTO #AuditTimeline
    SELECT
        H.SeqNo AS SortSeq,
        CASE WHEN H.SeqNo = 1 AND ISNULL(H.ActionType, '''') <> ''DELETE'' THEN ''CREATED'' ELSE ISNULL(H.ActionType, ''UPDATE'') END,
        H.' + QUOTENAME(@historyPkColumn) + N',
        CASE
            WHEN H.SeqNo = 1 AND ISNULL(H.ActionType, '''') <> ''DELETE'' AND ' + CASE WHEN @hasEntryDate = 1 THEN N'B.EntryDateTime IS NOT NULL' ELSE N'1=0' END + N' THEN ' + CASE WHEN @hasEntryDate = 1 THEN N'B.EntryDateTime' ELSE N'H.ActionDateTime' END + N'
            WHEN ISNULL(H.ActionType, '''') <> ''DELETE'' AND H.Prev_ActionDateTime IS NOT NULL THEN H.Prev_ActionDateTime
            ELSE H.ActionDateTime
        END,
        CASE
            WHEN H.ActionType = ''DELETE'' THEN ''Record Deleted''
            WHEN H.SeqNo = 1 THEN ''Record Registered''
            ELSE ''Record Updated''
        END,
        ' + CASE WHEN @hasActionReason = 1 THEN N'NULLIF(LTRIM(RTRIM(H.ActionReason)), '''')' ELSE N'NULL' END + N',
        CASE
            WHEN H.SeqNo = 1 AND ISNULL(H.ActionType, '''') <> ''DELETE'' AND ' + CASE WHEN @hasEntryUser = 1 THEN N'EU.UserName IS NOT NULL' ELSE N'1=0' END + N' THEN ' + CASE WHEN @hasEntryUser = 1 THEN N'EU.UserName' ELSE N'UM.UserName' END + N'
            WHEN ISNULL(H.ActionType, '''') <> ''DELETE'' AND PUM.UserName IS NOT NULL THEN PUM.UserName
            ELSE ISNULL(UM.UserName, ''System'')
        END,
        CASE
            WHEN H.SeqNo = 1 THEN N''[]''
            ELSE N''['' + ISNULL(NULLIF(STUFF(N'''' ' + ISNULL(@changesJsonSql, N'') + N', 1, 1, N''''), N''''), N'''') + N'']''
        END
    FROM (
        SELECT SRH.*,
               ROW_NUMBER() OVER (ORDER BY SRH.' + QUOTENAME(@historyPkColumn) + N' ASC) AS SeqNo,
               LAG(SRH.ActionDateTime, 1) OVER (ORDER BY SRH.' + QUOTENAME(@historyPkColumn) + N' ASC) AS Prev_ActionDateTime,
               LAG(SRH.ActionByUserMasterId, 1) OVER (ORDER BY SRH.' + QUOTENAME(@historyPkColumn) + N' ASC) AS Prev_ActionByUserMasterId'
               + ISNULL(@lagColsSql, N'') + N'
        FROM [dbo].' + QUOTENAME(@historyTableName) + N' SRH WITH (NOLOCK)
        WHERE SRH.' + QUOTENAME(@fkIdColumn) + N' = @referenceId
    ) H
    LEFT JOIN [dbo].' + QUOTENAME(@baseTableName) + N' B WITH (NOLOCK) ON B.' + QUOTENAME(@fkIdColumn) + N' = @referenceId
    LEFT JOIN [dbo].[UserMaster] UM WITH (NOLOCK) ON UM.UserMasterId = H.ActionByUserMasterId
    LEFT JOIN [dbo].[UserMaster] PUM WITH (NOLOCK) ON PUM.UserMasterId = H.Prev_ActionByUserMasterId
    ' + CASE WHEN @hasEntryUser = 1 THEN N'LEFT JOIN [dbo].[UserMaster] EU WITH (NOLOCK) ON EU.UserMasterId = B.EntryUserMasterId' ELSE N'' END + N'
    ' + ISNULL(@headerJoinsSql, N'') + N';

    -- B. If no history exists yet, still show CREATED (Record Registered) from MainTable
    IF NOT EXISTS (SELECT 1 FROM #AuditTimeline)
    BEGIN
        INSERT INTO #AuditTimeline
        SELECT
            1,
            ''CREATED'',
            B.' + QUOTENAME(@fkIdColumn) + N',
            ' + CASE WHEN @hasEntryDate = 1 THEN N'B.EntryDateTime' ELSE N'GETDATE()' END + N',
            ''Record Registered'',
            NULL,
            ' + CASE WHEN @hasEntryUser = 1 THEN N'ISNULL(EU.UserName, ''System'')' ELSE N'''System''' END + N',
            N''[]''
        FROM [dbo].' + QUOTENAME(@baseTableName) + N' B WITH (NOLOCK)
        ' + CASE WHEN @hasEntryUser = 1 THEN N'LEFT JOIN [dbo].[UserMaster] EU WITH (NOLOCK) ON EU.UserMasterId = B.EntryUserMasterId' ELSE N'' END + N'
        WHERE B.' + QUOTENAME(@fkIdColumn) + N' = @referenceId;
    END;
    ';

    -- C. Detail/Item-level diff (Added / Removed / Modified)
    IF @hasChildHistory = 1
    BEGIN
        SET @sql += N'
    ;WITH HistorySeq AS
    (
        SELECT SRH.' + QUOTENAME(@historyPkColumn) + N' AS HistoryId,
               ROW_NUMBER() OVER (ORDER BY SRH.' + QUOTENAME(@historyPkColumn) + N' ASC) AS SeqNo,
               LAG(SRH.' + QUOTENAME(@historyPkColumn) + N', 1) OVER (ORDER BY SRH.' + QUOTENAME(@historyPkColumn) + N' ASC) AS PrevHistoryId
        FROM [dbo].' + QUOTENAME(@historyTableName) + N' SRH WITH (NOLOCK)
        WHERE SRH.' + QUOTENAME(@fkIdColumn) + N' = @referenceId
    ),
    ItemIds AS
    (
        SELECT DISTINCT HS.HistoryId, HS.SeqNo, HS.PrevHistoryId, PC.' + QUOTENAME(@childEntityIdCol) + N' AS DetailId
        FROM HistorySeq HS
        JOIN [dbo].' + QUOTENAME(@childTableName) + N' PC WITH (NOLOCK) ON PC.' + QUOTENAME(@childParentFkCol) + N' = HS.HistoryId
        UNION
        SELECT DISTINCT HS.HistoryId, HS.SeqNo, HS.PrevHistoryId, PP.' + QUOTENAME(@childEntityIdCol) + N' AS DetailId
        FROM HistorySeq HS
        JOIN [dbo].' + QUOTENAME(@childTableName) + N' PP WITH (NOLOCK) ON PP.' + QUOTENAME(@childParentFkCol) + N' = HS.PrevHistoryId
    ),
    ItemCompare AS
    (
        SELECT
            II.HistoryId,
            II.SeqNo,
            C.' + QUOTENAME(@childPkCol) + N' AS C_Pk,
            P.' + QUOTENAME(@childPkCol) + N' AS P_Pk,
            ' + CASE
                WHEN @hasChildItem = 1 THEN
                    N'ISNULL(CIM.ItemName, N''Item #'' + CAST(II.DetailId AS NVARCHAR(20))) AS C_ItemName,
                      ISNULL(PIM.ItemName, N''Item #'' + CAST(II.DetailId AS NVARCHAR(20))) AS P_ItemName'
                WHEN @hasChildMenu = 1 THEN
                    N'ISNULL(CMM.MenuText, N''Form #'' + CAST(II.DetailId AS NVARCHAR(20))) AS C_ItemName,
                      ISNULL(PMM.MenuText, N''Form #'' + CAST(II.DetailId AS NVARCHAR(20))) AS P_ItemName'
                ELSE
                    N'N''Row #'' + CAST(II.DetailId AS NVARCHAR(20)) AS C_ItemName,
                      N''Row #'' + CAST(II.DetailId AS NVARCHAR(20)) AS P_ItemName'
            END + N',
            CASE WHEN (1 = 0 ' + ISNULL(@childAnyChangeSql, N'') + N') THEN 1 ELSE 0 END AS AnyChanged,
            N'''' ' + ISNULL(@childJsonRowsSql, N'') + N' AS RowFragments
        FROM ItemIds II
        OUTER APPLY (SELECT TOP 1 * FROM [dbo].' + QUOTENAME(@childTableName) + N' WITH (NOLOCK) WHERE ' + QUOTENAME(@childParentFkCol) + N' = II.HistoryId AND ' + QUOTENAME(@childEntityIdCol) + N' = II.DetailId ORDER BY ' + QUOTENAME(@childPkCol) + N' DESC) C
        OUTER APPLY (SELECT TOP 1 * FROM [dbo].' + QUOTENAME(@childTableName) + N' WITH (NOLOCK) WHERE ' + QUOTENAME(@childParentFkCol) + N' = II.PrevHistoryId AND ' + QUOTENAME(@childEntityIdCol) + N' = II.DetailId ORDER BY ' + QUOTENAME(@childPkCol) + N' DESC) P
        ' + CASE
                WHEN @hasChildItem = 1 THEN N'LEFT JOIN Munim003..ItemMaster CIM WITH (NOLOCK) ON CIM.ItemMasterId = C.ItemMasterId LEFT JOIN Munim003..ItemMaster PIM WITH (NOLOCK) ON PIM.ItemMasterId = P.ItemMasterId'
                WHEN @hasChildMenu = 1 THEN N'LEFT JOIN [dbo].[MenuMaster] CMM WITH (NOLOCK) ON CMM.FormId = C.FormId LEFT JOIN [dbo].[MenuMaster] PMM WITH (NOLOCK) ON PMM.FormId = P.FormId'
                ELSE N''
            END + N'
        ' + ISNULL(@childJoinsSql, N'') + N'
    ),
    ItemChanges AS
    (
        SELECT
            HistoryId,
            CASE
                WHEN P_Pk IS NULL AND C_Pk IS NOT NULL
                    THEN N'',{"field":"Item Added","oldValue":"—","newValue":"'' + REPLACE(REPLACE(C_ItemName, ''\'', ''\\''), ''"'', ''\"'') + N''"}''
                WHEN C_Pk IS NULL AND P_Pk IS NOT NULL
                    THEN N'',{"field":"Item Removed","oldValue":"'' + REPLACE(REPLACE(P_ItemName, ''\'', ''\\''), ''"'', ''\"'') + N''","newValue":"—"}''
                WHEN C_Pk IS NOT NULL AND P_Pk IS NOT NULL AND AnyChanged = 1 AND SeqNo > 1
                    THEN RowFragments
                ELSE N''''
            END AS Fragment
        FROM ItemCompare
    ),
    ItemAgg AS
    (
        SELECT HistoryId, STRING_AGG(Fragment, N'''') AS AllFragments
        FROM ItemChanges
        WHERE Fragment <> N''''
        GROUP BY HistoryId
    )
    UPDATE AT
    SET AT.ChangesJson =
        CASE
            WHEN AT.ChangesJson = N''[]'' THEN N''['' + STUFF(IA.AllFragments, 1, 1, N'''') + N'']''
            ELSE STUFF(AT.ChangesJson, LEN(AT.ChangesJson), 0, IA.AllFragments)
        END
    FROM #AuditTimeline AT
    INNER JOIN ItemAgg IA ON IA.HistoryId = AT.SourceId;
    ';
    END

    -- D. Latest LIVE change (WMS stores BEFORE-update snapshots in History,
    --    so compare Main/Detail live rows against the latest History snapshot!)
    DECLARE @liveHeaderColsSql NVARCHAR(MAX) = N'';
    SELECT @liveHeaderColsSql += N', P.' + QUOTENAME(c.name) + N' AS ' + QUOTENAME('Prev_' + c.name)
    FROM sys.columns c
    WHERE c.object_id = @histObjId
      AND c.name COLLATE DATABASE_DEFAULT NOT IN (
          @historyPkColumn COLLATE DATABASE_DEFAULT, @fkIdColumn COLLATE DATABASE_DEFAULT,
          'ActionByUserMasterId', 'ActionDateTime', 'ActionType', 'ActionReason',
          'EntryUserMasterId', 'EntryDateTime', 'EntryVersion', 'EntryComputer',
          'EditUserMasterId', 'EditDateTime', 'EditVersion', 'EditComputer',
          'HistoryId', 'YearId', 'Password', 'QRCodeUrl'
      )
      AND c.name COLLATE DATABASE_DEFAULT IN (
          SELECT mc.name COLLATE DATABASE_DEFAULT
          FROM sys.columns mc
          WHERE mc.object_id = OBJECT_ID(N'[dbo].' + QUOTENAME(@baseTableName))
      );

    DECLARE @liveCurrentColsSql NVARCHAR(MAX) = N'';
    SELECT @liveCurrentColsSql += N', B.' + QUOTENAME(c.name)
    FROM sys.columns c
    WHERE c.object_id = @histObjId
      AND c.name COLLATE DATABASE_DEFAULT NOT IN (
          @historyPkColumn COLLATE DATABASE_DEFAULT, @fkIdColumn COLLATE DATABASE_DEFAULT,
          'ActionByUserMasterId', 'ActionDateTime', 'ActionType', 'ActionReason',
          'EntryUserMasterId', 'EntryDateTime', 'EntryVersion', 'EntryComputer',
          'EditUserMasterId', 'EditDateTime', 'EditVersion', 'EditComputer',
          'HistoryId', 'YearId', 'Password', 'QRCodeUrl'
      )
      AND c.name COLLATE DATABASE_DEFAULT IN (
          SELECT mc.name COLLATE DATABASE_DEFAULT
          FROM sys.columns mc
          WHERE mc.object_id = OBJECT_ID(N'[dbo].' + QUOTENAME(@baseTableName))
      );

    DECLARE @latestHeaderJsonSql NVARCHAR(MAX) = N'';
    SELECT @latestHeaderJsonSql +=
        CASE
            WHEN l.IdCol IS NOT NULL THEN
                N'+ ISNULL(CASE WHEN ISNULL(H.' + QUOTENAME(c.name) + N', 0) <> ISNULL(H.' + QUOTENAME('Prev_' + c.name) + N', 0) ' +
                N'AND (H.' + QUOTENAME(c.name) + N' IS NOT NULL OR H.' + QUOTENAME('Prev_' + c.name) + N' IS NOT NULL) ' +
                N'THEN N'',{"field":"' + l.FieldLabel + N'","oldValue":"'' + REPLACE(REPLACE(ISNULL(' + l.PrevAlias + N'.' + QUOTENAME(l.RefNameCol) + N', N''—''), ''\'', ''\\''), ''"'', ''\"'') + ' +
                N'N''","newValue":"'' + REPLACE(REPLACE(ISNULL(' + l.Alias + N'.' + QUOTENAME(l.RefNameCol) + N', N''—''), ''\'', ''\\''), ''"'', ''\"'') + N''"}'' END, N'''') '
            WHEN ty.name = 'bit' THEN
                N'+ ISNULL(CASE WHEN ISNULL(CAST(H.' + QUOTENAME(c.name) + N' AS INT), -1) <> ISNULL(CAST(H.' + QUOTENAME('Prev_' + c.name) + N' AS INT), -1) ' +
                N'THEN N'',{"field":"' + c.name + N'","oldValue":"'' + CASE WHEN H.' + QUOTENAME('Prev_' + c.name) + N' = 1 THEN N''Yes'' ELSE N''No'' END + ' +
                N'N''","newValue":"'' + CASE WHEN H.' + QUOTENAME(c.name) + N' = 1 THEN N''Yes'' ELSE N''No'' END + N''"}'' END, N'''') '
            WHEN ty.name IN ('date', 'datetime', 'datetime2', 'smalldatetime') THEN
                N'+ ISNULL(CASE WHEN ISNULL(CONVERT(VARCHAR(30), H.' + QUOTENAME(c.name) + N', 120), '''') <> ISNULL(CONVERT(VARCHAR(30), H.' + QUOTENAME('Prev_' + c.name) + N', 120), '''') ' +
                N'THEN N'',{"field":"' + c.name + N'","oldValue":"'' + ISNULL(CONVERT(VARCHAR(20), H.' + QUOTENAME('Prev_' + c.name) + N', 105), ''—'') + ' +
                N'N''","newValue":"'' + ISNULL(CONVERT(VARCHAR(20), H.' + QUOTENAME(c.name) + N', 105), ''—'') + N''"}'' END, N'''') '
            ELSE
                N'+ ISNULL(CASE WHEN ISNULL(LTRIM(RTRIM(CAST(H.' + QUOTENAME(c.name) + N' AS NVARCHAR(MAX)))), N'''') <> ISNULL(LTRIM(RTRIM(CAST(H.' + QUOTENAME('Prev_' + c.name) + N' AS NVARCHAR(MAX)))), N'''') ' +
                N'AND (H.' + QUOTENAME(c.name) + N' IS NOT NULL OR H.' + QUOTENAME('Prev_' + c.name) + N' IS NOT NULL) ' +
                N'THEN N'',{"field":"' + c.name + N'","oldValue":"'' + REPLACE(REPLACE(ISNULL(NULLIF(LTRIM(RTRIM(CAST(H.' + QUOTENAME('Prev_' + c.name) + N' AS NVARCHAR(500)))), N''''), N''—''), ''\'', ''\\''), ''"'', ''\"'') + ' +
                N'N''","newValue":"'' + REPLACE(REPLACE(ISNULL(NULLIF(LTRIM(RTRIM(CAST(H.' + QUOTENAME(c.name) + N' AS NVARCHAR(500)))), N''''), N''—''), ''\'', ''\\''), ''"'', ''\"'') + N''"}'' END, N'''') '
        END
    FROM sys.columns c
    INNER JOIN sys.types ty ON c.user_type_id = ty.user_type_id
    LEFT JOIN @Lookups l
        ON l.IdCol COLLATE DATABASE_DEFAULT = c.name COLLATE DATABASE_DEFAULT
       AND (l.NeedMunim = 0 OR @HasMunim = 1)
       AND (l.SkipTable IS NULL OR l.SkipTable <> @baseTableName)
    WHERE c.object_id = @histObjId
      AND c.name COLLATE DATABASE_DEFAULT NOT IN (
          @historyPkColumn COLLATE DATABASE_DEFAULT, @fkIdColumn COLLATE DATABASE_DEFAULT,
          'ActionByUserMasterId', 'ActionDateTime', 'ActionType', 'ActionReason',
          'EntryUserMasterId', 'EntryDateTime', 'EntryVersion', 'EntryComputer',
          'EditUserMasterId', 'EditDateTime', 'EditVersion', 'EditComputer',
          'HistoryId', 'YearId', 'Password', 'QRCodeUrl'
      )
      AND (c.name NOT LIKE '%Id' OR l.IdCol IS NOT NULL)
      AND c.name COLLATE DATABASE_DEFAULT IN (
          SELECT mc.name COLLATE DATABASE_DEFAULT
          FROM sys.columns mc
          WHERE mc.object_id = OBJECT_ID(N'[dbo].' + QUOTENAME(@baseTableName))
      );

    SET @sql += N'
    DECLARE @latestHistId BIGINT = NULL;
    SELECT TOP 1 @latestHistId = ' + QUOTENAME(@historyPkColumn) + N'
    FROM [dbo].' + QUOTENAME(@historyTableName) + N' WITH (NOLOCK)
    WHERE ' + QUOTENAME(@fkIdColumn) + N' = @referenceId
    ORDER BY ' + QUOTENAME(@historyPkColumn) + N' DESC;

    IF @latestHistId IS NOT NULL AND EXISTS (SELECT 1 FROM [dbo].' + QUOTENAME(@baseTableName) + N' WITH (NOLOCK) WHERE ' + QUOTENAME(@fkIdColumn) + N' = @referenceId)
    BEGIN
        INSERT INTO #AuditTimeline
        SELECT
            999999999,
            ''UPDATE'',
            -1,
            ' + CASE WHEN @hasEditDate = 1 AND @hasEntryDate = 1 THEN N'ISNULL(H.__EditDt, H.__EntryDt)' WHEN @hasEditDate = 1 THEN N'H.__EditDt' ELSE N'GETDATE()' END + N',
            ''Record Updated'',
            NULL,
            ' + CASE WHEN @hasEditUser = 1 AND @hasEntryUser = 1 THEN N'ISNULL(EDU.UserName, ISNULL(EU.UserName, ''System''))' WHEN @hasEditUser = 1 THEN N'ISNULL(EDU.UserName, ''System'')' ELSE N'''System''' END + N',
            N''['' + ISNULL(NULLIF(STUFF(N'''' ' + ISNULL(@latestHeaderJsonSql, N'') + N', 1, 1, N''''), N''''), N'''') + N'']''
        FROM (
            SELECT
                B.' + QUOTENAME(@fkIdColumn) + N' AS __RefId'
                + CASE WHEN @hasEditDate = 1 THEN N', B.EditDateTime AS __EditDt' ELSE N'' END
                + CASE WHEN @hasEntryDate = 1 THEN N', B.EntryDateTime AS __EntryDt' ELSE N'' END
                + CASE WHEN @hasEditUser = 1 THEN N', B.EditUserMasterId AS __EditUid' ELSE N'' END
                + CASE WHEN @hasEntryUser = 1 THEN N', B.EntryUserMasterId AS __EntryUid' ELSE N'' END
                + @liveCurrentColsSql
                + @liveHeaderColsSql + N'
            FROM [dbo].' + QUOTENAME(@baseTableName) + N' B WITH (NOLOCK)
            INNER JOIN [dbo].' + QUOTENAME(@historyTableName) + N' P WITH (NOLOCK) ON P.' + QUOTENAME(@historyPkColumn) + N' = @latestHistId
            WHERE B.' + QUOTENAME(@fkIdColumn) + N' = @referenceId
        ) H
        ' + CASE WHEN @hasEditUser = 1 THEN N'LEFT JOIN [dbo].[UserMaster] EDU WITH (NOLOCK) ON EDU.UserMasterId = H.__EditUid' ELSE N'' END + N'
        ' + CASE WHEN @hasEntryUser = 1 THEN N'LEFT JOIN [dbo].[UserMaster] EU WITH (NOLOCK) ON EU.UserMasterId = H.__EntryUid' ELSE N'' END + N'
        ' + ISNULL(@headerJoinsSql, N'') + N';
    ';

    IF @hasChildHistory = 1 AND @hasChildBaseTable = 1
    BEGIN
        SET @sql += N'
        ;WITH LiveItemIds AS
        (
            SELECT DISTINCT DC.' + QUOTENAME(@childEntityIdCol) + N' AS DetailId
            FROM [dbo].' + QUOTENAME(@childBaseTableName) + N' DC WITH (NOLOCK)
            WHERE DC.' + QUOTENAME(@fkIdColumn) + N' = @referenceId
            UNION
            SELECT DISTINCT DP.' + QUOTENAME(@childEntityIdCol) + N' AS DetailId
            FROM [dbo].' + QUOTENAME(@childTableName) + N' DP WITH (NOLOCK)
            WHERE DP.' + QUOTENAME(@childParentFkCol) + N' = @latestHistId
        ),
        LiveItemCompare AS
        (
            SELECT
                LI.DetailId,
                C.' + QUOTENAME(@childEntityIdCol) + N' AS C_Pk,
                P.' + QUOTENAME(@childPkCol) + N' AS P_Pk,
                ' + CASE
                    WHEN @hasChildItem = 1 THEN
                        N'ISNULL(CIM.ItemName, N''Item #'' + CAST(LI.DetailId AS NVARCHAR(20))) AS C_ItemName,
                          ISNULL(PIM.ItemName, N''Item #'' + CAST(LI.DetailId AS NVARCHAR(20))) AS P_ItemName'
                    WHEN @hasChildMenu = 1 THEN
                        N'ISNULL(CMM.MenuText, N''Form #'' + CAST(LI.DetailId AS NVARCHAR(20))) AS C_ItemName,
                          ISNULL(PMM.MenuText, N''Form #'' + CAST(LI.DetailId AS NVARCHAR(20))) AS P_ItemName'
                    ELSE
                        N'N''Row #'' + CAST(LI.DetailId AS NVARCHAR(20)) AS C_ItemName,
                          N''Row #'' + CAST(LI.DetailId AS NVARCHAR(20)) AS P_ItemName'
                END + N',
                CASE WHEN (1 = 0 ' + ISNULL(@childAnyChangeSql, N'') + N') THEN 1 ELSE 0 END AS AnyChanged,
                N'''' ' + ISNULL(@childJsonRowsSql, N'') + N' AS RowFragments
            FROM LiveItemIds LI
            OUTER APPLY (SELECT TOP 1 * FROM [dbo].' + QUOTENAME(@childBaseTableName) + N' WITH (NOLOCK) WHERE ' + QUOTENAME(@fkIdColumn) + N' = @referenceId AND ' + QUOTENAME(@childEntityIdCol) + N' = LI.DetailId) C
            OUTER APPLY (SELECT TOP 1 * FROM [dbo].' + QUOTENAME(@childTableName) + N' WITH (NOLOCK) WHERE ' + QUOTENAME(@childParentFkCol) + N' = @latestHistId AND ' + QUOTENAME(@childEntityIdCol) + N' = LI.DetailId ORDER BY ' + QUOTENAME(@childPkCol) + N' DESC) P
            ' + CASE
                    WHEN @hasChildItem = 1 THEN N'LEFT JOIN Munim003..ItemMaster CIM WITH (NOLOCK) ON CIM.ItemMasterId = C.ItemMasterId LEFT JOIN Munim003..ItemMaster PIM WITH (NOLOCK) ON PIM.ItemMasterId = P.ItemMasterId'
                    WHEN @hasChildMenu = 1 THEN N'LEFT JOIN [dbo].[MenuMaster] CMM WITH (NOLOCK) ON CMM.FormId = C.FormId LEFT JOIN [dbo].[MenuMaster] PMM WITH (NOLOCK) ON PMM.FormId = P.FormId'
                    ELSE N''
                END + N'
            ' + ISNULL(@childJoinsSql, N'') + N'
        ),
        LiveItemChanges AS
        (
            SELECT
                CASE
                    WHEN P_Pk IS NULL AND C_Pk IS NOT NULL
                        THEN N'',{"field":"Item Added","oldValue":"—","newValue":"'' + REPLACE(REPLACE(C_ItemName, ''\'', ''\\''), ''"'', ''\"'') + N''"}''
                    WHEN C_Pk IS NULL AND P_Pk IS NOT NULL
                        THEN N'',{"field":"Item Removed","oldValue":"'' + REPLACE(REPLACE(P_ItemName, ''\'', ''\\''), ''"'', ''\"'') + N''","newValue":"—"}''
                    WHEN C_Pk IS NOT NULL AND P_Pk IS NOT NULL AND AnyChanged = 1
                        THEN RowFragments
                    ELSE N''''
                END AS Fragment
            FROM LiveItemCompare
        )
        UPDATE AT
        SET AT.ChangesJson =
            CASE
                WHEN AT.ChangesJson = N''[]'' THEN N''['' + STUFF(LA.AllFragments, 1, 1, N'''') + N'']''
                ELSE STUFF(AT.ChangesJson, LEN(AT.ChangesJson), 0, LA.AllFragments)
            END
        FROM #AuditTimeline AT
        CROSS JOIN (SELECT STRING_AGG(Fragment, N'''') AS AllFragments FROM LiveItemChanges WHERE Fragment <> N'''') LA
        WHERE AT.SourceId = -1 AND LA.AllFragments IS NOT NULL AND LA.AllFragments <> N'''';
        ';
    END

    SET @sql += N'
    END;
    ';

    -- E. Optional MaterialLoadingDetailsPalletLinkHistory diff (Pallet-level changes)
    IF @baseTableName = 'MaterialLoading'
       AND OBJECT_ID(N'[dbo].[MaterialLoadingDetailsPalletLinkHistory]', 'U') IS NOT NULL
       AND OBJECT_ID(N'[dbo].[MaterialLoadingDetailsPalletLink]', 'U') IS NOT NULL
    BEGIN
        SET @sql += N'
    IF OBJECT_ID(''tempdb..#PLHistSeq'') IS NOT NULL DROP TABLE #PLHistSeq;
    IF OBJECT_ID(''tempdb..#PLSnap'') IS NOT NULL DROP TABLE #PLSnap;

    SELECT
        MLH.MaterialLoadingHistoryId AS HistoryId,
        ROW_NUMBER() OVER (ORDER BY MLH.MaterialLoadingHistoryId ASC) AS SeqNo,
        LAG(MLH.MaterialLoadingHistoryId, 1) OVER (ORDER BY MLH.MaterialLoadingHistoryId ASC) AS PrevHistoryId
    INTO #PLHistSeq
    FROM [dbo].[MaterialLoadingHistory] MLH WITH (NOLOCK)
    WHERE MLH.MaterialLoadingId = @referenceId;

    SELECT
        COALESCE(MDH.MaterialLoadingHistoryId, NearH.MaterialLoadingHistoryId) AS HistoryId,
        PLH.MaterialLoadingDetailsPalletLinkId AS PalletLinkId,
        PLH.MaterialLoadingDetailsId AS DetailsId,
        PLH.PalletMasterId,
        PLH.LocationMasterId,
        ISNULL(PLH.LodingQty, 0) AS LodingQty,
        ISNULL(PLH.BreakageQty, 0) AS BreakageQty,
        PLH.MaterialLoadingDetailsPalletLinkHistoryId AS PkId
    INTO #PLSnap
    FROM [dbo].[MaterialLoadingDetailsPalletLinkHistory] PLH WITH (NOLOCK)
    LEFT JOIN [dbo].[MaterialLoadingDetailsHistory] MDH WITH (NOLOCK)
        ON MDH.MaterialLoadingDetailsHistoryId = PLH.MaterialLoadingDetailsHistoryId
    OUTER APPLY (
        SELECT TOP 1 H2.MaterialLoadingHistoryId
        FROM [dbo].[MaterialLoadingHistory] H2 WITH (NOLOCK)
        WHERE PLH.MaterialLoadingDetailsHistoryId IS NULL
          AND H2.MaterialLoadingId = @referenceId
        ORDER BY ABS(DATEDIFF(MILLISECOND, H2.ActionDateTime, PLH.ActionDateTime)) ASC,
                 H2.MaterialLoadingHistoryId ASC
    ) NearH
    WHERE PLH.MaterialLoadingId = @referenceId
      AND COALESCE(MDH.MaterialLoadingHistoryId, NearH.MaterialLoadingHistoryId) IS NOT NULL;

    ;WITH PLPair AS (
        SELECT DISTINCT HS.HistoryId, HS.SeqNo, HS.PrevHistoryId, S.PalletLinkId
        FROM #PLHistSeq HS
        INNER JOIN #PLSnap S ON S.HistoryId = HS.HistoryId
        WHERE HS.SeqNo > 1
        UNION
        SELECT DISTINCT HS.HistoryId, HS.SeqNo, HS.PrevHistoryId, S.PalletLinkId
        FROM #PLHistSeq HS
        INNER JOIN #PLSnap S ON S.HistoryId = HS.PrevHistoryId
        WHERE HS.SeqNo > 1
    ),
    PLCompare AS (
        SELECT
            PR.HistoryId,
            PR.PalletLinkId,
            C.PalletLinkId AS C_Pk,
            P.PalletLinkId AS P_Pk,
            C.PalletMasterId AS C_PalId, P.PalletMasterId AS P_PalId,
            C.LocationMasterId AS C_LocId, P.LocationMasterId AS P_LocId,
            C.LodingQty AS C_Load, P.LodingQty AS P_Load,
            C.BreakageQty AS C_Brk, P.BreakageQty AS P_Brk,
            REPLACE(REPLACE(ISNULL(IM.ItemName, N''Detail #'' + CAST(COALESCE(C.DetailsId, P.DetailsId) AS NVARCHAR(20))), ''\'', ''\\''), ''"'', ''\"'') AS ItemNameEsc,
            REPLACE(REPLACE(ISNULL(CPM.PalletName, N''Pallet #'' + CAST(ISNULL(C.PalletMasterId, 0) AS NVARCHAR(20))), ''\'', ''\\''), ''"'', ''\"'') AS C_PalName,
            REPLACE(REPLACE(ISNULL(PPM.PalletName, N''Pallet #'' + CAST(ISNULL(P.PalletMasterId, 0) AS NVARCHAR(20))), ''\'', ''\\''), ''"'', ''\"'') AS P_PalName,
            REPLACE(REPLACE(ISNULL(CLM.LocationName, N''—''), ''\'', ''\\''), ''"'', ''\"'') AS C_LocName,
            REPLACE(REPLACE(ISNULL(PLM.LocationName, N''—''), ''\'', ''\\''), ''"'', ''\"'') AS P_LocName
        FROM PLPair PR
        OUTER APPLY (SELECT TOP 1 * FROM #PLSnap WHERE HistoryId = PR.HistoryId AND PalletLinkId = PR.PalletLinkId ORDER BY PkId DESC) C
        OUTER APPLY (SELECT TOP 1 * FROM #PLSnap WHERE HistoryId = PR.PrevHistoryId AND PalletLinkId = PR.PalletLinkId ORDER BY PkId DESC) P
        OUTER APPLY (SELECT TOP 1 ItemMasterId FROM [dbo].[MaterialLoadingDetails] MLD WITH (NOLOCK) WHERE MLD.MaterialLoadingDetailsId = COALESCE(C.DetailsId, P.DetailsId)) LD
        OUTER APPLY (SELECT TOP 1 ItemMasterId FROM [dbo].[MaterialLoadingDetailsHistory] MLDH WITH (NOLOCK) WHERE LD.ItemMasterId IS NULL AND MLDH.MaterialLoadingDetailsId = COALESCE(C.DetailsId, P.DetailsId) ORDER BY MLDH.MaterialLoadingDetailsHistoryId DESC) LDH
        LEFT JOIN Munim003..ItemMaster IM WITH (NOLOCK) ON IM.ItemMasterId = COALESCE(LD.ItemMasterId, LDH.ItemMasterId)
        LEFT JOIN [dbo].[PalletMaster] CPM WITH (NOLOCK) ON CPM.PalletMasterId = C.PalletMasterId
        LEFT JOIN [dbo].[PalletMaster] PPM WITH (NOLOCK) ON PPM.PalletMasterId = P.PalletMasterId
        LEFT JOIN [dbo].[LocationMaster] CLM WITH (NOLOCK) ON CLM.LocationMasterId = C.LocationMasterId
        LEFT JOIN [dbo].[LocationMaster] PLM WITH (NOLOCK) ON PLM.LocationMasterId = P.LocationMasterId
    ),
    PLFrags AS (
        SELECT
            HistoryId,
            CASE
                WHEN P_Pk IS NULL AND C_Pk IS NOT NULL THEN
                    N'',{"field":"Pallet Added ('' + ItemNameEsc + N'')","oldValue":"—","newValue":"'' + C_PalName + N'' | '' + C_LocName + N'' | Qty: '' + CONVERT(NVARCHAR(30), C_Load) + CASE WHEN C_Brk > 0 THEN N'' | Brk: '' + CONVERT(NVARCHAR(30), C_Brk) ELSE N'''' END + N''"}''
                WHEN C_Pk IS NULL AND P_Pk IS NOT NULL THEN
                    N'',{"field":"Pallet Removed ('' + ItemNameEsc + N'')","oldValue":"'' + P_PalName + N'' | '' + P_LocName + N'' | Qty: '' + CONVERT(NVARCHAR(30), P_Load) + CASE WHEN P_Brk > 0 THEN N'' | Brk: '' + CONVERT(NVARCHAR(30), P_Brk) ELSE N'''' END + N''","newValue":"—"}''
                WHEN C_Pk IS NOT NULL AND P_Pk IS NOT NULL THEN
                    ISNULL(CASE WHEN ISNULL(C_PalId, 0) <> ISNULL(P_PalId, 0) THEN N'',{"field":"Pallet ('' + ItemNameEsc + N'')","oldValue":"'' + P_PalName + N''","newValue":"'' + C_PalName + N''"}'' END, N'''')
                    + ISNULL(CASE WHEN ISNULL(C_LocId, 0) <> ISNULL(P_LocId, 0) THEN N'',{"field":"Pallet Location ['' + C_PalName + N''] ('' + ItemNameEsc + N'')","oldValue":"'' + P_LocName + N''","newValue":"'' + C_LocName + N''"}'' END, N'''')
                    + ISNULL(CASE WHEN ISNULL(C_Load, 0) <> ISNULL(P_Load, 0) THEN N'',{"field":"Pallet Qty ['' + C_PalName + N''] ('' + ItemNameEsc + N'')","oldValue":"'' + CONVERT(NVARCHAR(30), P_Load) + N''","newValue":"'' + CONVERT(NVARCHAR(30), C_Load) + N''"}'' END, N'''')
                    + ISNULL(CASE WHEN ISNULL(C_Brk, 0) <> ISNULL(P_Brk, 0) THEN N'',{"field":"Pallet Brk Qty ['' + C_PalName + N''] ('' + ItemNameEsc + N'')","oldValue":"'' + CONVERT(NVARCHAR(30), P_Brk) + N''","newValue":"'' + CONVERT(NVARCHAR(30), C_Brk) + N''"}'' END, N'''')
                ELSE N''''
            END AS Fragment
        FROM PLCompare
    ),
    PLAgg AS (
        SELECT HistoryId, STRING_AGG(Fragment, N'''') AS AllFragments
        FROM PLFrags
        WHERE Fragment <> N''''
        GROUP BY HistoryId
    )
    UPDATE AT
    SET AT.ChangesJson =
        CASE
            WHEN AT.ChangesJson = N''[]'' THEN N''['' + STUFF(PA.AllFragments, 1, 1, N'''') + N'']''
            ELSE STUFF(AT.ChangesJson, LEN(AT.ChangesJson), 0, PA.AllFragments)
        END
    FROM #AuditTimeline AT
    INNER JOIN PLAgg PA ON PA.HistoryId = AT.SourceId;

    IF @latestHistId IS NOT NULL
    BEGIN
        ;WITH LivePLIds AS (
            SELECT DISTINCT MaterialLoadingDetailsPalletLinkId AS PalletLinkId
            FROM [dbo].[MaterialLoadingDetailsPalletLink] WITH (NOLOCK)
            WHERE MaterialLoadingId = @referenceId
            UNION
            SELECT DISTINCT PalletLinkId
            FROM #PLSnap
            WHERE HistoryId = @latestHistId
        ),
        LivePLCompare AS (
            SELECT
                L.PalletLinkId,
                C.MaterialLoadingDetailsPalletLinkId AS C_Pk,
                P.PalletLinkId AS P_Pk,
                C.PalletMasterId AS C_PalId, P.PalletMasterId AS P_PalId,
                C.LocationMasterId AS C_LocId, P.LocationMasterId AS P_LocId,
                ISNULL(C.LodingQty, 0) AS C_Load, ISNULL(P.LodingQty, 0) AS P_Load,
                ISNULL(C.BreakageQty, 0) AS C_Brk, ISNULL(P.BreakageQty, 0) AS P_Brk,
                REPLACE(REPLACE(ISNULL(IM.ItemName, N''Detail #'' + CAST(COALESCE(C.MaterialLoadingDetailsId, P.DetailsId) AS NVARCHAR(20))), ''\'', ''\\''), ''"'', ''\"'') AS ItemNameEsc,
                REPLACE(REPLACE(ISNULL(CPM.PalletName, N''Pallet #'' + CAST(ISNULL(C.PalletMasterId, 0) AS NVARCHAR(20))), ''\'', ''\\''), ''"'', ''\"'') AS C_PalName,
                REPLACE(REPLACE(ISNULL(PPM.PalletName, N''Pallet #'' + CAST(ISNULL(P.PalletMasterId, 0) AS NVARCHAR(20))), ''\'', ''\\''), ''"'', ''\"'') AS P_PalName,
                REPLACE(REPLACE(ISNULL(CLM.LocationName, N''—''), ''\'', ''\\''), ''"'', ''\"'') AS C_LocName,
                REPLACE(REPLACE(ISNULL(PLM.LocationName, N''—''), ''\'', ''\\''), ''"'', ''\"'') AS P_LocName
            FROM LivePLIds L
            LEFT JOIN [dbo].[MaterialLoadingDetailsPalletLink] C WITH (NOLOCK) ON C.MaterialLoadingDetailsPalletLinkId = L.PalletLinkId
            OUTER APPLY (SELECT TOP 1 * FROM #PLSnap WHERE HistoryId = @latestHistId AND PalletLinkId = L.PalletLinkId ORDER BY PkId DESC) P
            OUTER APPLY (SELECT TOP 1 ItemMasterId FROM [dbo].[MaterialLoadingDetails] MLD WITH (NOLOCK) WHERE MLD.MaterialLoadingDetailsId = COALESCE(C.MaterialLoadingDetailsId, P.DetailsId)) LD
            OUTER APPLY (SELECT TOP 1 ItemMasterId FROM [dbo].[MaterialLoadingDetailsHistory] MLDH WITH (NOLOCK) WHERE LD.ItemMasterId IS NULL AND MLDH.MaterialLoadingDetailsId = COALESCE(C.MaterialLoadingDetailsId, P.DetailsId) ORDER BY MLDH.MaterialLoadingDetailsHistoryId DESC) LDH
            LEFT JOIN Munim003..ItemMaster IM WITH (NOLOCK) ON IM.ItemMasterId = COALESCE(LD.ItemMasterId, LDH.ItemMasterId)
            LEFT JOIN [dbo].[PalletMaster] CPM WITH (NOLOCK) ON CPM.PalletMasterId = C.PalletMasterId
            LEFT JOIN [dbo].[PalletMaster] PPM WITH (NOLOCK) ON PPM.PalletMasterId = P.PalletMasterId
            LEFT JOIN [dbo].[LocationMaster] CLM WITH (NOLOCK) ON CLM.LocationMasterId = C.LocationMasterId
            LEFT JOIN [dbo].[LocationMaster] PLM WITH (NOLOCK) ON PLM.LocationMasterId = P.LocationMasterId
        ),
        LivePLFrags AS (
            SELECT
                CASE
                    WHEN P_Pk IS NULL AND C_Pk IS NOT NULL THEN
                        N'',{"field":"Pallet Added ('' + ItemNameEsc + N'')","oldValue":"—","newValue":"'' + C_PalName + N'' | '' + C_LocName + N'' | Qty: '' + CONVERT(NVARCHAR(30), C_Load) + CASE WHEN C_Brk > 0 THEN N'' | Brk: '' + CONVERT(NVARCHAR(30), C_Brk) ELSE N'''' END + N''"}''
                    WHEN C_Pk IS NULL AND P_Pk IS NOT NULL THEN
                        N'',{"field":"Pallet Removed ('' + ItemNameEsc + N'')","oldValue":"'' + P_PalName + N'' | '' + P_LocName + N'' | Qty: '' + CONVERT(NVARCHAR(30), P_Load) + CASE WHEN P_Brk > 0 THEN N'' | Brk: '' + CONVERT(NVARCHAR(30), P_Brk) ELSE N'''' END + N''","newValue":"—"}''
                    WHEN C_Pk IS NOT NULL AND P_Pk IS NOT NULL THEN
                        ISNULL(CASE WHEN ISNULL(C_PalId, 0) <> ISNULL(P_PalId, 0) THEN N'',{"field":"Pallet ('' + ItemNameEsc + N'')","oldValue":"'' + P_PalName + N''","newValue":"'' + C_PalName + N''"}'' END, N'''')
                        + ISNULL(CASE WHEN ISNULL(C_LocId, 0) <> ISNULL(P_LocId, 0) THEN N'',{"field":"Pallet Location ['' + C_PalName + N''] ('' + ItemNameEsc + N'')","oldValue":"'' + P_LocName + N''","newValue":"'' + C_LocName + N''"}'' END, N'''')
                        + ISNULL(CASE WHEN ISNULL(C_Load, 0) <> ISNULL(P_Load, 0) THEN N'',{"field":"Pallet Qty ['' + C_PalName + N''] ('' + ItemNameEsc + N'')","oldValue":"'' + CONVERT(NVARCHAR(30), P_Load) + N''","newValue":"'' + CONVERT(NVARCHAR(30), C_Load) + N''"}'' END, N'''')
                        + ISNULL(CASE WHEN ISNULL(C_Brk, 0) <> ISNULL(P_Brk, 0) THEN N'',{"field":"Pallet Brk Qty ['' + C_PalName + N''] ('' + ItemNameEsc + N'')","oldValue":"'' + CONVERT(NVARCHAR(30), P_Brk) + N''","newValue":"'' + CONVERT(NVARCHAR(30), C_Brk) + N''"}'' END, N'''')
                    ELSE N''''
                END AS Fragment
            FROM LivePLCompare
        )
        UPDATE AT
        SET AT.ChangesJson =
            CASE
                WHEN AT.ChangesJson = N''[]'' THEN N''['' + STUFF(LA.AllFragments, 1, 1, N'''') + N'']''
                ELSE STUFF(AT.ChangesJson, LEN(AT.ChangesJson), 0, LA.AllFragments)
            END
        FROM #AuditTimeline AT
        CROSS JOIN (SELECT STRING_AGG(Fragment, N'''') AS AllFragments FROM LivePLFrags WHERE Fragment <> N'''') LA
        WHERE AT.SourceId = -1 AND LA.AllFragments IS NOT NULL AND LA.AllFragments <> N'''';
    END;

    DROP TABLE IF EXISTS #PLHistSeq;
    DROP TABLE IF EXISTS #PLSnap;
    ';
    END

    -- Return ONLY entries with actual changes (keep CREATED always)
    SET @sql += N'
    DELETE FROM #AuditTimeline
    WHERE ActionType <> ''CREATED''
      AND ActionType <> ''DELETE''
      AND (ChangesJson IS NULL OR ChangesJson = N''[]'');

    SELECT COUNT(1) AS TotalCount FROM #AuditTimeline;

    SELECT
        ActionType,
        Subject,
        EventDateTime,
        PerformedByUserName,
        ActionReason,
        ChangesJson
    FROM #AuditTimeline
    ORDER BY SortSeq DESC, EventDateTime DESC
    OFFSET @offset ROWS FETCH NEXT @pageSize ROWS ONLY;

    DROP TABLE IF EXISTS #AuditTimeline;
    ';

    IF @debugSql = 1
    BEGIN
        SELECT @sql AS GeneratedSql;
        RETURN;
    END

    EXEC sp_executesql
        @sql,
        N'@referenceId BIGINT, @offset INT, @pageSize INT',
        @referenceId = @referenceId,
        @offset = @offset,
        @pageSize = @pageSize;

    SET NOCOUNT OFF;
END
GO
