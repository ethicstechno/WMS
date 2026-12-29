IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_PalletTransferGet')
BEGIN
	
	DROP PROCEDURE WMS_PalletTransferGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_PalletTransferGet 
* PURPOSE	: For get the PalletTransfer records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_PalletTransferGet]
(
	@Fromdate date='2023-05-01',
	@todate date='2023-05-30',
	@FromPalletMasterId NUMERIC(18,0)=0,
	@toPalletMasterId NUMERIC(18,0)=0,
	@FromlocationMasterId NUMERIC(18,0)=0,
	@tolocationMasterId NUMERIC(18,0)=0,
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
			PalletTransferId     NUMERIC(18,0) PRIMARY KEY,
			DocumentNo           INT,
			DocumentDate         DATE,
			FromLocationMasterId NUMERIC(18,0),
			ToLocationMasterId   NUMERIC(18,0),
			FromPalletMasterId   NUMERIC(18,0),
			ToPalletMasterId     NUMERIC(18,0),
			TotalCount           INT
		);

		SELECT
			SR.PalletTransferId,
			SR.DocumentNo,
			SR.DocumentDate,
			SR.FromLocationMasterId,
			SR.ToLocationMasterId,
			SR.FromPalletMasterId,
			SR.ToPalletMasterId
		INTO #Filtered
		FROM dbo.PalletTransfer SR WITH (NOLOCK)
		LEFT JOIN dbo.LocationMaster LM  WITH (NOLOCK) ON SR.FromLocationMasterId = LM.LocationMasterId
		LEFT JOIN dbo.LocationMaster LM1 WITH (NOLOCK) ON SR.ToLocationMasterId   = LM1.LocationMasterId
		LEFT JOIN dbo.PalletMaster PM    WITH (NOLOCK) ON SR.FromPalletMasterId   = PM.PalletMasterId
		LEFT JOIN dbo.PalletMaster PM1   WITH (NOLOCK) ON SR.ToPalletMasterId     = PM1.PalletMasterId
		WHERE SR.CompanyMasterId      = @companyMasterId
		  AND SR.BranchGodownMasterId = @branchGodownMasterId
		  AND (@Fromdate IS NULL OR SR.DocumentDate >= @Fromdate)
		  AND (@todate   IS NULL OR SR.DocumentDate <= @todate)
		  AND (@FromPalletMasterId   = 0 OR SR.FromPalletMasterId   = @FromPalletMasterId)
		  AND (@toPalletMasterId     = 0 OR SR.ToPalletMasterId     = @toPalletMasterId)
		  AND (@FromlocationMasterId = 0 OR SR.FromLocationMasterId = @FromlocationMasterId)
		  AND (@tolocationMasterId   = 0 OR SR.ToLocationMasterId   = @tolocationMasterId)
		  AND (@itemMasterId         = 0 OR EXISTS (
				SELECT 1 FROM dbo.PalletTransferDetails d WITH (NOLOCK)
				WHERE d.PalletTransferId = SR.PalletTransferId AND d.ItemMasterId = @itemMasterId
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

		INSERT INTO #PageHeaders
		SELECT
			PalletTransferId, DocumentNo, DocumentDate,
			FromLocationMasterId, ToLocationMasterId,
			FromPalletMasterId, ToPalletMasterId,
			@TotalRecords
		FROM #Filtered
		ORDER BY
			CASE WHEN @SortColumn = 'DocumentNo'   AND @SortDirection = 'ASC'  THEN DocumentNo END ASC,
			CASE WHEN @SortColumn = 'DocumentNo'   AND @SortDirection = 'DESC' THEN DocumentNo END DESC,
			CASE WHEN @SortColumn = 'DocumentDate' AND @SortDirection = 'ASC'  THEN DocumentDate END ASC,
			CASE WHEN @SortColumn = 'DocumentDate' AND @SortDirection = 'DESC' THEN DocumentDate END DESC,
			PalletTransferId DESC
		OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
		OPTION (RECOMPILE);

		SELECT
			PH.PalletTransferId,
			PH.DocumentNo,
			CONVERT(VARCHAR(10), PH.DocumentDate, 105) AS DocumentDate,
			LM.LocationName  AS FromLocationName,
			LM1.LocationName AS ToLocationName,
			PM.PalletName    AS FromPalletName,
			PM1.PalletName   AS ToPalletName,
			ISNULL(Agg.UsedQuantity, 0)  AS UsedQuantity,
			ISNULL(Agg.TotalQuantity, 0) AS TotalQuantity
		FROM #PageHeaders PH
		LEFT JOIN
		(
			SELECT
				PTD.PalletTransferId,
				ISNULL(SUM(PTD.Quantity), 0) - ISNULL(SUM(PTD.PendingQuantity), 0) AS UsedQuantity,
				ISNULL(SUM(PTD.Quantity), 0) AS TotalQuantity
			FROM dbo.PalletTransferDetails PTD WITH (NOLOCK)
			INNER JOIN #PageHeaders P ON P.PalletTransferId = PTD.PalletTransferId
			GROUP BY PTD.PalletTransferId
		) Agg ON Agg.PalletTransferId = PH.PalletTransferId
		LEFT JOIN dbo.LocationMaster LM  WITH (NOLOCK) ON PH.FromLocationMasterId = LM.LocationMasterId
		LEFT JOIN dbo.LocationMaster LM1 WITH (NOLOCK) ON PH.ToLocationMasterId   = LM1.LocationMasterId
		LEFT JOIN dbo.PalletMaster PM    WITH (NOLOCK) ON PH.FromPalletMasterId   = PM.PalletMasterId
		LEFT JOIN dbo.PalletMaster PM1   WITH (NOLOCK) ON PH.ToPalletMasterId     = PM1.PalletMasterId
		ORDER BY
			CASE WHEN @SortColumn = 'DocumentNo'   AND @SortDirection = 'ASC'  THEN PH.DocumentNo END ASC,
			CASE WHEN @SortColumn = 'DocumentNo'   AND @SortDirection = 'DESC' THEN PH.DocumentNo END DESC,
			CASE WHEN @SortColumn = 'DocumentDate' AND @SortDirection = 'ASC'  THEN PH.DocumentDate END ASC,
			CASE WHEN @SortColumn = 'DocumentDate' AND @SortDirection = 'DESC' THEN PH.DocumentDate END DESC,
			PH.PalletTransferId DESC;

		SELECT ISNULL(SUM(PTD.Quantity), 0) AS totalQuantity
		FROM dbo.PalletTransferDetails PTD WITH (NOLOCK)
		INNER JOIN #Filtered F ON F.PalletTransferId = PTD.PalletTransferId;

		DROP TABLE #Filtered;
		DROP TABLE #PageHeaders;
		SET NOCOUNT OFF;
		RETURN;
	END

	DECLARE @sqlString NVARCHAR(max) =''

	SET @sqlString = '
		SELECT 
		SR.PalletTransferId,
		SR.DocumentNo,CONVERT(VARCHAR,SR.DocumentDate, 105) AS DocumentDate,
		LM.LocationName AS FromLocationName,LM1.LocationName AS ToLocationName
		,PM.PalletName AS FromPalletName,PM1.PalletName AS ToPalletName,--IM.ItemName,
		SR1.UsedQuantity
		,(SELECT SUM(Quantity) FROM PalletTransferDetails WHERE PalletTransferId = SR.PalletTransferId) AS TotalQuantity	
		FROM PalletTransfer SR With (Nolock)
		--LEFT JOIN PalletTransferDetails SRD
		--ON SR.PalletTransferId = SRD.PalletTransferId
		LEFT JOIN  ( 
		SELECT  
		ISNULL(SUM(Quantity),0) - ISNULL(SUM(PendingQuantity),0) AS UsedQuantity
		,PalletTransferId
		FROM PalletTransferDetails 
		GROUP BY PalletTransferId
		)SR1
		ON SR1.PalletTransferId = SR.PalletTransferId
		LEFT JOIN LocationMaster LM
		ON SR.FromLocationMasterId = LM.LocationMasterId
		LEFT JOIN LocationMaster LM1
		ON SR.ToLocationMasterId = LM1.LocationMasterId
		LEFT JOIN PalletMaster PM
		ON SR.FromPalletMasterId = PM.PalletMasterId
		LEFT JOIN PalletMaster PM1
		ON SR.ToPalletMasterId = PM1.PalletMasterId
		--LEFT JOIN Munim003..ItemMaster IM
		--ON SRD.ItemMasterId = IM.ItemMasterId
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
		IF @FromlocationMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.FromLocationMasterId = ' +  CONVERT(VARCHAR(18),@FromlocationMasterId) 
		END
		IF @tolocationMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.ToLocationMasterId = ' +  CONVERT(VARCHAR(18),@tolocationMasterId) 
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
