IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'WMS_PalletGlobalGet2')
BEGIN
	DROP PROCEDURE dbo.WMS_PalletGlobalGet2
END
GO

/*******************************************************************
* PROCEDURE	: WMS_PalletGlobalGet2
* PURPOSE	: High-performance set-based version of WMS_PalletGlobalGet
*             with 100% identical business logic, columns, and ORDER BY.
*             Replaces row-by-row WHILE + dynamic EXEC loop with
*             pre-filtered #MatchedPallets + set-based UPDATEs.
* REMARKS	: Original WMS_PalletGlobalGet remains untouched for WMS.Web.
* CREATED ON: 23.12.2026
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE dbo.WMS_PalletGlobalGet2
(
	@palletName NVARCHAR(100) = '',
	@type INT = 0, -- 0 all data, 1 activedata , 2 inactive
	@dataFlag INT = 0, -- 0 from master, 1 logic wise
	@itemmasterid DECIMAL(18,0) = 0,
	@batchno NVARCHAR(50) = '',
	@companyMasterId NUMERIC(18,0),
	@branchGodownMasterId NUMERIC(18,0),
	@topRecord SMALLINT = 20,
	@PageNumber INT = NULL,
	@PageSize INT = NULL,
	@TotalRecords INT = 0 OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @SearchPattern NVARCHAR(102) = CASE
		WHEN LEN(ISNULL(@palletName, '')) > 0 THEN @palletName + '%'
		ELSE '%'
	END;

	-- 1. Pre-filter PalletMaster first so transaction scans only touch matching pallets
	CREATE TABLE #MatchedPallets
	(
		PalletMasterId NUMERIC(18,0) PRIMARY KEY
	);

	INSERT INTO #MatchedPallets (PalletMasterId)
	SELECT PM.PalletMasterId
	FROM dbo.PalletMaster PM WITH (NOLOCK)
	WHERE (PM.PalletName LIKE @SearchPattern OR PM.PalletCode LIKE @SearchPattern)
	  AND (
			@type = 0
		 OR (@type = 1 AND PM.DeActivated = 0)
		 OR (@type = 2 AND PM.DeActivated = 1)
	  );

	-- 2. Collect latest stock/transfer entries ONLY for matched pallets
	CREATE TABLE #tmpPallet
	(
		SrNo NUMERIC(18,0),
		PalletMasterId NUMERIC(18,0),
		LocationMasterId NUMERIC(18,0),
		ReferenceId NUMERIC(18,0),
		ReferenceTable VARCHAR(50),
		EntryDateTime DATETIME,
		PrevLocationMasterId NUMERIC(18,0) DEFAULT 0
	);

	INSERT INTO #tmpPallet (SrNo, PalletMasterId, LocationMasterId, ReferenceId, ReferenceTable, EntryDateTime, PrevLocationMasterId)
	SELECT DISTINCT 0, SD.PalletMasterId, SD.LocationMasterId, SD.StockReceiptDetailsId, 'StockReceiptDetails', S.EntryDateTime, 0
	FROM dbo.StockReceipt S WITH (NOLOCK)
	INNER JOIN dbo.StockReceiptDetails SD WITH (NOLOCK) ON S.StockReceiptId = SD.StockReceiptId
	INNER JOIN #MatchedPallets MP ON MP.PalletMasterId = SD.PalletMasterId
	WHERE (@itemmasterid = 0 OR SD.ItemMasterId = @itemmasterid)
	  AND (LEN(ISNULL(@batchno, '')) = 0 OR SD.BatchNo = @batchno)
	  AND S.CompanyMasterId = @companyMasterId
	  AND S.BranchGodownMasterId = @branchGodownMasterId
	  AND SD.PendingQuantity > 0;

	INSERT INTO #tmpPallet (SrNo, PalletMasterId, LocationMasterId, ReferenceId, ReferenceTable, EntryDateTime, PrevLocationMasterId)
	SELECT DISTINCT 0, L.PalletMasterId, L.ToLocationMasterId, L.LocationTransferId, 'LocationTransfer', L.EntryDateTime, 0
	FROM dbo.LocationTransfer L WITH (NOLOCK)
	INNER JOIN dbo.LocationTransferDetails LD WITH (NOLOCK) ON L.LocationTransferId = LD.LocationTransferId
	INNER JOIN #MatchedPallets MP ON MP.PalletMasterId = L.PalletMasterId
	WHERE (@itemmasterid = 0 OR LD.ItemMasterId = @itemmasterid)
	  AND (LEN(ISNULL(@batchno, '')) = 0 OR LD.BatchNo = @batchno)
	  AND L.CompanyMasterId = @companyMasterId
	  AND L.BranchGodownMasterId = @branchGodownMasterId
	  AND LD.PendingQuantity > 0;

	INSERT INTO #tmpPallet (SrNo, PalletMasterId, LocationMasterId, ReferenceId, ReferenceTable, EntryDateTime, PrevLocationMasterId)
	SELECT DISTINCT 0, P.ToPalletMasterId, P.ToLocationMasterId, P.PalletTransferId, 'PalletTransfer', P.EntryDateTime, 0
	FROM dbo.PalletTransfer P WITH (NOLOCK)
	INNER JOIN dbo.PalletTransferDetails PD WITH (NOLOCK) ON P.PalletTransferId = PD.PalletTransferId
	INNER JOIN #MatchedPallets MP ON MP.PalletMasterId = P.ToPalletMasterId
	WHERE (@itemmasterid = 0 OR PD.ItemMasterId = @itemmasterid)
	  AND (LEN(ISNULL(@batchno, '')) = 0 OR PD.BatchNo = @batchno)
	  AND P.CompanyMasterId = @companyMasterId
	  AND P.BranchGodownMasterId = @branchGodownMasterId
	  AND PD.PendingQuantity > 0;

	INSERT INTO #tmpPallet (SrNo, PalletMasterId, LocationMasterId, ReferenceId, ReferenceTable, EntryDateTime, PrevLocationMasterId)
	SELECT DISTINCT 0, ID.ToPalletMasterId, ID.ToLocationMasterId, I.ItemConvertId, 'ItemConvert', I.EntryDateTime, 0
	FROM dbo.ItemConvert I WITH (NOLOCK)
	INNER JOIN dbo.ItemConvertDetails ID WITH (NOLOCK) ON I.ItemConvertId = ID.ItemConvertId
	INNER JOIN #MatchedPallets MP ON MP.PalletMasterId = ID.ToPalletMasterId
	WHERE (@itemmasterid = 0 OR ID.ItemMasterId = @itemmasterid)
	  AND (LEN(ISNULL(@batchno, '')) = 0 OR ID.BatchNo = @batchno)
	  AND I.CompanyMasterId = @companyMasterId
	  AND I.BranchGodownMasterId = @branchGodownMasterId
	  AND ID.PendingQuantity > 0
	  AND ID.TransactionType = 'I';

	INSERT INTO #tmpPallet (SrNo, PalletMasterId, LocationMasterId, ReferenceId, ReferenceTable, EntryDateTime, PrevLocationMasterId)
	SELECT DISTINCT 0, SD.PalletMasterId, SD.LocationMasterId, SD.ProdRecAtJobWorkerDetailsId, 'ProdRecAtJobWorkerDetails', S.EntryDateTime, 0
	FROM dbo.ProdRecAtJobWorker S WITH (NOLOCK)
	INNER JOIN dbo.ProdRecAtJobWorkerDetails SD WITH (NOLOCK) ON S.ProdRecAtJobWorkerId = SD.ProdRecAtJobWorkerId
	INNER JOIN #MatchedPallets MP ON MP.PalletMasterId = SD.PalletMasterId
	WHERE (@itemmasterid = 0 OR SD.ItemMasterId = @itemmasterid)
	  AND (LEN(ISNULL(@batchno, '')) = 0 OR SD.BatchNo = @batchno)
	  AND S.CompanyMasterId = @companyMasterId
	  AND S.BranchGodownMasterId = @branchGodownMasterId
	  AND SD.PendingQuantity > 0;

	INSERT INTO #tmpPallet (SrNo, PalletMasterId, LocationMasterId, ReferenceId, ReferenceTable, EntryDateTime, PrevLocationMasterId)
	SELECT DISTINCT 0, ID.ToPalletMasterId, ID.ToLocationMasterId, I.ItemConvertProdRecAtJobWorkerId, 'ItemConvertProdRecAtJobWorker', I.EntryDateTime, 0
	FROM dbo.ItemConvertProdRecAtJobWorker I WITH (NOLOCK)
	INNER JOIN dbo.ItemConvertProdRecAtJobWorkerDetails ID WITH (NOLOCK) ON I.ItemConvertProdRecAtJobWorkerId = ID.ItemConvertProdRecAtJobWorkerId
	INNER JOIN #MatchedPallets MP ON MP.PalletMasterId = ID.ToPalletMasterId
	WHERE (@itemmasterid = 0 OR ID.ItemMasterId = @itemmasterid)
	  AND (LEN(ISNULL(@batchno, '')) = 0 OR ID.BatchNo = @batchno)
	  AND I.CompanyMasterId = @companyMasterId
	  AND I.BranchGodownMasterId = @branchGodownMasterId
	  AND ID.PendingQuantity > 0
	  AND ID.TransactionType = 'I';

	-- 3. Keep only the latest entry per PalletMasterId (exact same PARTITION/ORDER logic)
	;WITH Ranked AS
	(
		SELECT
			SrNo,
			ROW_NUMBER() OVER (PARTITION BY PalletMasterId ORDER BY EntryDateTime DESC) AS PSrNo
		FROM #tmpPallet
	)
	UPDATE Ranked SET SrNo = PSrNo;

	DELETE FROM #tmpPallet WHERE SrNo > 1;

	-- 4. Set-based PrevLocationMasterId updates (replaces slow WHILE + dynamic EXEC loop)
	UPDATE T
	SET T.PrevLocationMasterId = S.LocationMasterId
	FROM #tmpPallet T
	INNER JOIN dbo.StockReceiptDetails S WITH (NOLOCK) ON S.StockReceiptDetailsId = T.ReferenceId
	WHERE T.ReferenceTable = 'StockReceiptDetails';

	UPDATE T
	SET T.PrevLocationMasterId = S.CurrentLocationMasterId
	FROM #tmpPallet T
	INNER JOIN dbo.LocationTransfer S WITH (NOLOCK) ON S.LocationTransferId = T.ReferenceId
	WHERE T.ReferenceTable = 'LocationTransfer';

	UPDATE T
	SET T.PrevLocationMasterId = S.FromLocationMasterId
	FROM #tmpPallet T
	INNER JOIN dbo.PalletTransfer S WITH (NOLOCK) ON S.PalletTransferId = T.ReferenceId
	WHERE T.ReferenceTable = 'PalletTransfer';

	UPDATE T
	SET T.PrevLocationMasterId = S.FromLocationMasterId
	FROM #tmpPallet T
	INNER JOIN dbo.ItemConvert S WITH (NOLOCK) ON S.ItemConvertId = T.ReferenceId
	WHERE T.ReferenceTable = 'ItemConvert';

	UPDATE T
	SET T.PrevLocationMasterId = S.LocationMasterId
	FROM #tmpPallet T
	INNER JOIN dbo.ProdRecAtJobWorkerDetails S WITH (NOLOCK) ON S.ProdRecAtJobWorkerDetailsId = T.ReferenceId
	WHERE T.ReferenceTable = 'ProdRecAtJobWorkerDetails';

	UPDATE T
	SET T.PrevLocationMasterId = S.FromLocationMasterId
	FROM #tmpPallet T
	INNER JOIN dbo.ItemConvertProdRecAtJobWorker S WITH (NOLOCK) ON S.ItemConvertProdRecAtJobWorkerId = T.ReferenceId
	WHERE T.ReferenceTable = 'ItemConvertProdRecAtJobWorker';

	-- 5. Exact same SELECT columns, joins, TOP (@topRecord), and ORDER BY T.PalletMasterId
	IF (@PageNumber IS NOT NULL AND @PageSize IS NOT NULL AND @PageNumber > 0 AND @PageSize > 0)
	BEGIN
		DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;

		IF @dataFlag = 0
		BEGIN
			SELECT @TotalRecords = COUNT(1)
			FROM dbo.PalletMaster PM WITH (NOLOCK)
			INNER JOIN #MatchedPallets MP ON MP.PalletMasterId = PM.PalletMasterId;

			SELECT
				PM.PalletMasterId,
				ISNULL(T.LocationMasterId, 0)     AS LocationMasterId,
				ISNULL(T.PrevLocationMasterId, 0) AS PrevLocationMasterId,
				ISNULL(LM.LocationName, '')       AS LocationName,
				ISNULL(LM1.LocationName, '')      AS PrevLocationName,
				ISNULL(GM.GodownName, '')         AS GodownName,
				ISNULL(GM.GodownMasterId, 0)      AS GodownMasterId,
				PM.*
			FROM dbo.PalletMaster PM WITH (NOLOCK)
			INNER JOIN #MatchedPallets MP ON MP.PalletMasterId = PM.PalletMasterId
			LEFT JOIN #tmpPallet T ON PM.PalletMasterId = T.PalletMasterId
			LEFT JOIN dbo.LocationMaster LM WITH (NOLOCK) ON T.LocationMasterId = LM.LocationMasterId
			LEFT JOIN dbo.LocationMaster LM1 WITH (NOLOCK) ON T.PrevLocationMasterId = LM1.LocationMasterId
			LEFT JOIN Munim003..GodownMaster GM WITH (NOLOCK) ON LM.GodownMasterId = GM.GodownMasterId
			ORDER BY T.PalletMasterId, PM.PalletMasterId
			OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
		END
		ELSE
		BEGIN
			SELECT @TotalRecords = COUNT(1)
			FROM #tmpPallet T
			INNER JOIN dbo.PalletMaster PM WITH (NOLOCK) ON PM.PalletMasterId = T.PalletMasterId
			INNER JOIN #MatchedPallets MP ON MP.PalletMasterId = PM.PalletMasterId
			INNER JOIN dbo.LocationMaster LM WITH (NOLOCK) ON T.LocationMasterId = LM.LocationMasterId;

			SELECT
				PM.PalletMasterId,
				ISNULL(T.LocationMasterId, 0)     AS LocationMasterId,
				ISNULL(T.PrevLocationMasterId, 0) AS PrevLocationMasterId,
				ISNULL(LM.LocationName, '')       AS LocationName,
				ISNULL(LM1.LocationName, '')      AS PrevLocationName,
				ISNULL(GM.GodownName, '')         AS GodownName,
				ISNULL(GM.GodownMasterId, 0)      AS GodownMasterId,
				PM.*
			FROM #tmpPallet T
			INNER JOIN dbo.PalletMaster PM WITH (NOLOCK) ON PM.PalletMasterId = T.PalletMasterId
			INNER JOIN #MatchedPallets MP ON MP.PalletMasterId = PM.PalletMasterId
			INNER JOIN dbo.LocationMaster LM WITH (NOLOCK) ON T.LocationMasterId = LM.LocationMasterId
			LEFT JOIN dbo.LocationMaster LM1 WITH (NOLOCK) ON T.PrevLocationMasterId = LM1.LocationMasterId
			LEFT JOIN Munim003..GodownMaster GM WITH (NOLOCK) ON LM.GodownMasterId = GM.GodownMasterId
			ORDER BY T.PalletMasterId, PM.PalletMasterId
			OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
		END
	END
	ELSE IF @dataFlag = 0
	BEGIN
		IF @topRecord > 0
		BEGIN
			SELECT TOP (@topRecord)
				PM.PalletMasterId,
				ISNULL(T.LocationMasterId, 0)     AS LocationMasterId,
				ISNULL(T.PrevLocationMasterId, 0) AS PrevLocationMasterId,
				ISNULL(LM.LocationName, '')       AS LocationName,
				ISNULL(LM1.LocationName, '')      AS PrevLocationName,
				ISNULL(GM.GodownName, '')         AS GodownName,
				ISNULL(GM.GodownMasterId, 0)      AS GodownMasterId,
				PM.*
			FROM dbo.PalletMaster PM WITH (NOLOCK)
			INNER JOIN #MatchedPallets MP ON MP.PalletMasterId = PM.PalletMasterId
			LEFT JOIN #tmpPallet T ON PM.PalletMasterId = T.PalletMasterId
			LEFT JOIN dbo.LocationMaster LM WITH (NOLOCK) ON T.LocationMasterId = LM.LocationMasterId
			LEFT JOIN dbo.LocationMaster LM1 WITH (NOLOCK) ON T.PrevLocationMasterId = LM1.LocationMasterId
			LEFT JOIN Munim003..GodownMaster GM WITH (NOLOCK) ON LM.GodownMasterId = GM.GodownMasterId
			ORDER BY T.PalletMasterId;
		END
		ELSE
		BEGIN
			SELECT
				PM.PalletMasterId,
				ISNULL(T.LocationMasterId, 0)     AS LocationMasterId,
				ISNULL(T.PrevLocationMasterId, 0) AS PrevLocationMasterId,
				ISNULL(LM.LocationName, '')       AS LocationName,
				ISNULL(LM1.LocationName, '')      AS PrevLocationName,
				ISNULL(GM.GodownName, '')         AS GodownName,
				ISNULL(GM.GodownMasterId, 0)      AS GodownMasterId,
				PM.*
			FROM dbo.PalletMaster PM WITH (NOLOCK)
			INNER JOIN #MatchedPallets MP ON MP.PalletMasterId = PM.PalletMasterId
			LEFT JOIN #tmpPallet T ON PM.PalletMasterId = T.PalletMasterId
			LEFT JOIN dbo.LocationMaster LM WITH (NOLOCK) ON T.LocationMasterId = LM.LocationMasterId
			LEFT JOIN dbo.LocationMaster LM1 WITH (NOLOCK) ON T.PrevLocationMasterId = LM1.LocationMasterId
			LEFT JOIN Munim003..GodownMaster GM WITH (NOLOCK) ON LM.GodownMasterId = GM.GodownMasterId
			ORDER BY T.PalletMasterId;
		END
	END
	ELSE
	BEGIN
		IF @topRecord > 0
		BEGIN
			SELECT TOP (@topRecord)
				PM.PalletMasterId,
				ISNULL(T.LocationMasterId, 0)     AS LocationMasterId,
				ISNULL(T.PrevLocationMasterId, 0) AS PrevLocationMasterId,
				ISNULL(LM.LocationName, '')       AS LocationName,
				ISNULL(LM1.LocationName, '')      AS PrevLocationName,
				ISNULL(GM.GodownName, '')         AS GodownName,
				ISNULL(GM.GodownMasterId, 0)      AS GodownMasterId,
				PM.*
			FROM #tmpPallet T
			INNER JOIN dbo.PalletMaster PM WITH (NOLOCK) ON PM.PalletMasterId = T.PalletMasterId
			INNER JOIN #MatchedPallets MP ON MP.PalletMasterId = PM.PalletMasterId
			INNER JOIN dbo.LocationMaster LM WITH (NOLOCK) ON T.LocationMasterId = LM.LocationMasterId
			LEFT JOIN dbo.LocationMaster LM1 WITH (NOLOCK) ON T.PrevLocationMasterId = LM1.LocationMasterId
			LEFT JOIN Munim003..GodownMaster GM WITH (NOLOCK) ON LM.GodownMasterId = GM.GodownMasterId
			ORDER BY T.PalletMasterId;
		END
		ELSE
		BEGIN
			SELECT
				PM.PalletMasterId,
				ISNULL(T.LocationMasterId, 0)     AS LocationMasterId,
				ISNULL(T.PrevLocationMasterId, 0) AS PrevLocationMasterId,
				ISNULL(LM.LocationName, '')       AS LocationName,
				ISNULL(LM1.LocationName, '')      AS PrevLocationName,
				ISNULL(GM.GodownName, '')         AS GodownName,
				ISNULL(GM.GodownMasterId, 0)      AS GodownMasterId,
				PM.*
			FROM #tmpPallet T
			INNER JOIN dbo.PalletMaster PM WITH (NOLOCK) ON PM.PalletMasterId = T.PalletMasterId
			INNER JOIN #MatchedPallets MP ON MP.PalletMasterId = PM.PalletMasterId
			INNER JOIN dbo.LocationMaster LM WITH (NOLOCK) ON T.LocationMasterId = LM.LocationMasterId
			LEFT JOIN dbo.LocationMaster LM1 WITH (NOLOCK) ON T.PrevLocationMasterId = LM1.LocationMasterId
			LEFT JOIN Munim003..GodownMaster GM WITH (NOLOCK) ON LM.GodownMasterId = GM.GodownMasterId
			ORDER BY T.PalletMasterId;
		END
	END

	DROP TABLE #tmpPallet;
	DROP TABLE #MatchedPallets;

	SET NOCOUNT OFF;
	SET XACT_ABORT OFF;
END
GO
