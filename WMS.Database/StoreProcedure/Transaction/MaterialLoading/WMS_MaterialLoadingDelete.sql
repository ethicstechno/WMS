IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MaterialLoadingDelete')
BEGIN
	DROP PROCEDURE WMS_MaterialLoadingDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_MaterialLoadingDelete 1,0
* PURPOSE	: For delete the MaterialLoading records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_MaterialLoadingDelete]
(
	@materialLoadingId NUMERIC(18,0),
	@returnValue bit OUT,
	@actionByUserMasterId BIGINT = NULL,
	@actionReason VARCHAR(1000) = NULL
)
WITH ENCRYPTION
AS

BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @sqlString NVARCHAR(max) =''
	DECLARE @documentType VARCHAR(50);
	DECLARE @count int;
	DECLARE @Counter INT 
	SET @Counter=1
	DECLARE @historyId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM MaterialLoading  WITH(NOLOCK) WHERE MaterialLoadingId=@materialLoadingId)
	BEGIN
		SET @effActionBy = ISNULL(@actionByUserMasterId, 0);

		INSERT INTO MaterialLoadingHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			MaterialLoadingId, CompanyMasterId, BranchGodownMasterId, PartyAccountMasterId,
			PalletMasterId, LocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			FromDate, ToDate, DocNo, HistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			MaterialLoadingId, CompanyMasterId, BranchGodownMasterId, PartyAccountMasterId,
			PalletMasterId, LocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			FromDate, ToDate, DocNo, HistoryId
		FROM MaterialLoading WITH(NOLOCK)
		WHERE MaterialLoadingId = @materialLoadingId;

		SET @historyId = SCOPE_IDENTITY();

		INSERT INTO MaterialLoadingDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			MaterialLoadingDetailsId, MaterialLoadingId, ItemMasterId, LodingQty, BreakageQty,
			Unit, BatchNo, SalesAdviceDetailsCalculationId, DivisionMasterId, SalesAdviceDetailsId,
			ShortCloseQty, SalesAdviceCancellationBatchWiseDetailsId, MaterialLoadingHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			MaterialLoadingDetailsId, MaterialLoadingId, ItemMasterId, LodingQty, BreakageQty,
			Unit, BatchNo, SalesAdviceDetailsCalculationId, DivisionMasterId, SalesAdviceDetailsId,
			ShortCloseQty, SalesAdviceCancellationBatchWiseDetailsId, @historyId
		FROM MaterialLoadingDetails WITH(NOLOCK)
		WHERE MaterialLoadingId = @materialLoadingId;

		INSERT INTO MaterialLoadingDetailsPalletLinkHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			MaterialLoadingDetailsPalletLinkId, MaterialLoadingDetailsId, MaterialLoadingId,
			PalletMasterId, LocationMasterId, DocumentDetailsId, DocumentType,
			ReferanceBatchDetailsStockId, ReferanceType, Quantity, LodingQty, BreakageQty,
			MaterialLoadingDetailsHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			PL.MaterialLoadingDetailsPalletLinkId, PL.MaterialLoadingDetailsId, PL.MaterialLoadingId,
			PL.PalletMasterId, PL.LocationMasterId, PL.DocumentDetailsId, PL.DocumentType,
			PL.ReferanceBatchDetailsStockId, PL.ReferanceType, PL.Quantity, PL.LodingQty, PL.BreakageQty,
			DH.MaterialLoadingDetailsHistoryId
		FROM MaterialLoadingDetailsPalletLink PL WITH(NOLOCK)
		OUTER APPLY (
			SELECT TOP 1 MLDH.MaterialLoadingDetailsHistoryId
			FROM MaterialLoadingDetailsHistory MLDH WITH(NOLOCK)
			WHERE MLDH.MaterialLoadingDetailsId = PL.MaterialLoadingDetailsId
			  AND MLDH.MaterialLoadingHistoryId = @historyId
			ORDER BY MLDH.MaterialLoadingDetailsHistoryId DESC
		) DH
		WHERE PL.MaterialLoadingId = @materialLoadingId;

	CREATE TABLE #TMP(
	Id int IDENTITY(1,1),
	DocumentType varchar(100)
	)
	
	INSERT INTO #TMP
	SELECT DISTINCT DocumentType 
	FROM MaterialLoadingDetailsPalletLink
	WHERE materialLoadingId=@materialLoadingId

	SELECT @count = MAX(Id) FROM #TMP
		
		WHILE ( @Counter <= @count)
		BEGIN

			SELECT  @documentType = DocumentType 
			FROM #TMP WHERE Id = @Counter

			IF LEN(@documentType)>0 -- CHANGE BY NISARGI 09102023
			BEGIN

				SET @sqlString = '
				UPDATE TD SET 
				TD.PendingQuantity = (TD.PendingQuantity + LTD.QTY)
				FROM '+@documentType+'Details TD
				INNER JOIN (
				SELECT MaterialLoadingId,DocumentDetailsId,SUM(LodingQty + BreakageQty) AS QTY FROM
				MaterialLoadingDetailsPalletLink 
				GROUP BY DocumentDetailsId,MaterialLoadingId
				) AS LTD
				ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
				WHERE LTD.MaterialLoadingId =' + CONVERT(VARCHAR(18), @materialLoadingId)

				
				EXEC (@sqlString)
			END
			SET @Counter  = @Counter  + 1
		END

		DELETE FROM MaterialLoadingDetailsPalletLink where materialLoadingId=@materialLoadingId
		DELETE FROM MaterialLoadingDetails where materialLoadingId=@materialLoadingId
		DELETE FROM MaterialLoading where materialLoadingId=@materialLoadingId

		SET @returnValue=1
		DROP TABLE #TMP
	END
	RETURN @returnValue
	

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO