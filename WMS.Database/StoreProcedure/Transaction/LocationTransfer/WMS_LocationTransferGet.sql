IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationTransferGet')
BEGIN
	
	DROP PROCEDURE WMS_LocationTransferGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_LocationTransferGet 
* PURPOSE	: For get the LocationTransfer records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_LocationTransferGet]
(
	@Fromdate DATE='2023-05-01',
	@todate DATE='2023-05-30',
	@currentLocationMasterId NUMERIC(18,0)=0,
	@tolocationMasterId NUMERIC(18,0)=0,
	@palletMasterId NUMERIC(18,0)=0,
	@itemMasterId NUMERIC(18,0)=0,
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
			LocationTransferId      NUMERIC(18,0) PRIMARY KEY,
			DocumentNo              INT,
			DocumentDate            DATE,
			CurrentLocationMasterId NUMERIC(18,0),
			ToLocationMasterId      NUMERIC(18,0),
			PalletMasterId          NUMERIC(18,0),
			TotalCount              INT
		);

		SELECT
			SR.LocationTransferId,
			SR.DocumentNo,
			SR.DocumentDate,
			SR.CurrentLocationMasterId,
			SR.ToLocationMasterId,
			SR.PalletMasterId,
			ISNULL(LM.LocationName, '')  AS FromLocationName,
			ISNULL(LM1.LocationName, '') AS ToLocationName,
			ISNULL(PM.PalletName, '')    AS PalletName
		INTO #Filtered
		FROM dbo.LocationTransfer SR WITH (NOLOCK)
		LEFT JOIN dbo.LocationMaster LM  WITH (NOLOCK) ON SR.CurrentLocationMasterId = LM.LocationMasterId
		LEFT JOIN dbo.LocationMaster LM1 WITH (NOLOCK) ON SR.ToLocationMasterId      = LM1.LocationMasterId
		LEFT JOIN dbo.PalletMaster PM    WITH (NOLOCK) ON SR.PalletMasterId          = PM.PalletMasterId
		WHERE SR.CompanyMasterId      = @companyMasterId
		  AND SR.BranchGodownMasterId = @branchGodownMasterId
		  AND (@Fromdate IS NULL OR SR.DocumentDate >= @Fromdate)
		  AND (@todate   IS NULL OR SR.DocumentDate <= @todate)
		  AND (@currentLocationMasterId = 0 OR SR.CurrentLocationMasterId = @currentLocationMasterId)
		  AND (@tolocationMasterId      = 0 OR SR.ToLocationMasterId      = @tolocationMasterId)
		  AND (@palletMasterId          = 0 OR SR.PalletMasterId          = @palletMasterId)
		  AND (@itemMasterId            = 0 OR EXISTS (
				SELECT 1 FROM dbo.LocationTransferDetails d WITH (NOLOCK)
				WHERE d.LocationTransferId = SR.LocationTransferId AND d.ItemMasterId = @itemMasterId
		  ))
		  AND (@SearchPattern IS NULL OR (
				CAST(SR.DocumentNo AS NVARCHAR(20)) LIKE @SearchPattern
			 OR LM.LocationName  LIKE @SearchPattern
			 OR LM1.LocationName LIKE @SearchPattern
			 OR PM.PalletName    LIKE @SearchPattern
		  ))
		OPTION (RECOMPILE);

		SELECT @TotalRecords = COUNT(1) FROM #Filtered;

		IF @SortColumn = 'TotalQuantity'
		BEGIN
			INSERT INTO #PageHeaders
			SELECT
				F.LocationTransferId, F.DocumentNo, F.DocumentDate,
				F.CurrentLocationMasterId, F.ToLocationMasterId,
				F.PalletMasterId, @TotalRecords
			FROM #Filtered F
			LEFT JOIN
			(
				SELECT LTD.LocationTransferId, ISNULL(SUM(LTD.Quantity), 0) AS TotalQuantity
				FROM dbo.LocationTransferDetails LTD WITH (NOLOCK)
				INNER JOIN #Filtered F2 ON F2.LocationTransferId = LTD.LocationTransferId
				GROUP BY LTD.LocationTransferId
			) Q ON Q.LocationTransferId = F.LocationTransferId
			ORDER BY
				CASE WHEN @SortDirection = 'ASC'  THEN ISNULL(Q.TotalQuantity, 0) END ASC,
				CASE WHEN @SortDirection = 'DESC' THEN ISNULL(Q.TotalQuantity, 0) END DESC,
				F.LocationTransferId DESC
			OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE);
		END
		ELSE
		BEGIN
			INSERT INTO #PageHeaders
			SELECT
				LocationTransferId, DocumentNo, DocumentDate,
				CurrentLocationMasterId, ToLocationMasterId,
				PalletMasterId, @TotalRecords
			FROM #Filtered
			ORDER BY
				CASE WHEN @SortColumn = 'DocumentNo'       AND @SortDirection = 'ASC'  THEN DocumentNo END ASC,
				CASE WHEN @SortColumn = 'DocumentNo'       AND @SortDirection = 'DESC' THEN DocumentNo END DESC,
				CASE WHEN @SortColumn = 'DocumentDate'     AND @SortDirection = 'ASC'  THEN DocumentDate END ASC,
				CASE WHEN @SortColumn = 'DocumentDate'     AND @SortDirection = 'DESC' THEN DocumentDate END DESC,
				CASE WHEN @SortColumn = 'FromLocationName' AND @SortDirection = 'ASC'  THEN FromLocationName END ASC,
				CASE WHEN @SortColumn = 'FromLocationName' AND @SortDirection = 'DESC' THEN FromLocationName END DESC,
				CASE WHEN @SortColumn = 'ToLocationName'   AND @SortDirection = 'ASC'  THEN ToLocationName END ASC,
				CASE WHEN @SortColumn = 'ToLocationName'   AND @SortDirection = 'DESC' THEN ToLocationName END DESC,
				CASE WHEN @SortColumn = 'PalletName'       AND @SortDirection = 'ASC'  THEN PalletName END ASC,
				CASE WHEN @SortColumn = 'PalletName'       AND @SortDirection = 'DESC' THEN PalletName END DESC,
				LocationTransferId DESC
			OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE);
		END

		SELECT
			PH.LocationTransferId,
			PH.DocumentNo,
			CONVERT(VARCHAR(10), PH.DocumentDate, 105) AS DocumentDate,
			LM.LocationName  AS FROMLocationName,
			LM1.LocationName AS ToLocationName,
			PM.PalletName,
			ISNULL(Agg.UsedQuantity, 0)  AS UsedQuantity,
			ISNULL(Agg.TotalQuantity, 0) AS TotalQuantity
		FROM #PageHeaders PH
		LEFT JOIN
		(
			SELECT
				LTD.LocationTransferId,
				ISNULL(SUM(LTD.Quantity), 0) - ISNULL(SUM(LTD.PendingQuantity), 0) AS UsedQuantity,
				ISNULL(SUM(LTD.Quantity), 0) AS TotalQuantity
			FROM dbo.LocationTransferDetails LTD WITH (NOLOCK)
			INNER JOIN #PageHeaders P ON P.LocationTransferId = LTD.LocationTransferId
			GROUP BY LTD.LocationTransferId
		) Agg ON Agg.LocationTransferId = PH.LocationTransferId
		LEFT JOIN dbo.LocationMaster LM  WITH (NOLOCK) ON PH.CurrentLocationMasterId = LM.LocationMasterId
		LEFT JOIN dbo.LocationMaster LM1 WITH (NOLOCK) ON PH.ToLocationMasterId      = LM1.LocationMasterId
		LEFT JOIN dbo.PalletMaster PM    WITH (NOLOCK) ON PH.PalletMasterId          = PM.PalletMasterId
		ORDER BY
			CASE WHEN @SortColumn = 'DocumentNo'       AND @SortDirection = 'ASC'  THEN PH.DocumentNo END ASC,
			CASE WHEN @SortColumn = 'DocumentNo'       AND @SortDirection = 'DESC' THEN PH.DocumentNo END DESC,
			CASE WHEN @SortColumn = 'DocumentDate'     AND @SortDirection = 'ASC'  THEN PH.DocumentDate END ASC,
			CASE WHEN @SortColumn = 'DocumentDate'     AND @SortDirection = 'DESC' THEN PH.DocumentDate END DESC,
			CASE WHEN @SortColumn = 'FromLocationName' AND @SortDirection = 'ASC'  THEN LM.LocationName END ASC,
			CASE WHEN @SortColumn = 'FromLocationName' AND @SortDirection = 'DESC' THEN LM.LocationName END DESC,
			CASE WHEN @SortColumn = 'ToLocationName'   AND @SortDirection = 'ASC'  THEN LM1.LocationName END ASC,
			CASE WHEN @SortColumn = 'ToLocationName'   AND @SortDirection = 'DESC' THEN LM1.LocationName END DESC,
			CASE WHEN @SortColumn = 'PalletName'       AND @SortDirection = 'ASC'  THEN PM.PalletName END ASC,
			CASE WHEN @SortColumn = 'PalletName'       AND @SortDirection = 'DESC' THEN PM.PalletName END DESC,
			CASE WHEN @SortColumn = 'TotalQuantity'    AND @SortDirection = 'ASC'  THEN ISNULL(Agg.TotalQuantity, 0) END ASC,
			CASE WHEN @SortColumn = 'TotalQuantity'    AND @SortDirection = 'DESC' THEN ISNULL(Agg.TotalQuantity, 0) END DESC,
			PH.LocationTransferId DESC;

		SELECT ISNULL(SUM(LTD.Quantity), 0) AS totalQuantity
		FROM dbo.LocationTransferDetails LTD WITH (NOLOCK)
		INNER JOIN #Filtered F ON F.LocationTransferId = LTD.LocationTransferId;

		DROP TABLE #Filtered;
		DROP TABLE #PageHeaders;
		SET NOCOUNT OFF;
		RETURN;
	END

	DECLARE @sqlString NVARCHAR(max) =''

	SET @sqlString = '
		SELECT 
		SR.LocationTransferId,
		SR.DocumentNo,CONVERT(VARCHAR,SR.DocumentDate, 105) AS DocumentDate,
		LM.LocationName AS FROMLocationName,LM1.LocationName AS ToLocationName,PM.PalletName,--IM.ItemName,
		SR1.UsedQuantity
		,(SELECT SUM(Quantity) FROM LocationTransferDetails WHERE LocationTransferId = SR.LocationTransferId) AS TotalQuantity
		FROM LocationTransfer SR With (Nolock)
		--LEFT JOIN LocationTransferDetails SRD
		--ON SR.LocationTransferId = SRD.LocationTransferId
		LEFT JOIN  ( 
		SELECT  
		ISNULL(SUM(Quantity),0) - ISNULL(SUM(PendingQuantity),0) AS UsedQuantity
		,LocationTransferId
		FROM LocationTransferDetails
		GROUP BY LocationTransferId
		)SR1
		ON SR1.LocationTransferId = SR.LocationTransferId
		LEFT JOIN LocationMaster LM
		ON SR.CurrentLocationMasterId = LM.LocationMasterId
		LEFT JOIN LocationMaster LM1
		ON SR.ToLocationMasterId = LM1.LocationMasterId
		LEFT JOIN PalletMaster PM
		ON SR.PalletMasterId = PM.PalletMasterId
		--LEFT JOIN Munim003..ItemMaster IM
		--ON SRD.ItemMasterId = IM.ItemMasterId
		WHERE 
		SR.CompanyMasterId = ' +  CONVERT(VARCHAR(18),@companyMasterId) +' AND
		SR.BranchGodownMasterId = ' +  CONVERT(VARCHAR(18),@branchGodownMasterId) +' AND
		SR.DocumentDate >=''' + CONVERT(VARCHAR(18),@Fromdate) + ''' AND
		SR.DocumentDate <=''' + CONVERT(VARCHAR(18),@todate) +''''

		IF @currentLocationMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.CurrentLocationMasterId = ' +  CONVERT(VARCHAR(18),@currentLocationMasterId)
		END
		IF @tolocationMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.ToLocationMasterId = ' +  CONVERT(VARCHAR(18),@tolocationMasterId) 
		END
		IF @palletMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.PalletMasterId = ' +  CONVERT(VARCHAR(18),@palletMasterId) 
		END
		IF @itemMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SRD.ItemMasterId = ' +  CONVERT(VARCHAR(18),@itemMasterId) 
		END
		
		
		EXEC (@sqlString)


	SET NOCOUNT OFF

END

				   
		
GO

				   
		