IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MaterialLoadingAdviceDetailsDelete')
BEGIN
	DROP PROCEDURE WMS_MaterialLoadingAdviceDetailsDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_MaterialLoadingAdviceDetailsDelete 10035,0 
* PURPOSE	: For delete the user records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_MaterialLoadingAdviceDetailsDelete]
(
	@materialLoadingDetailsPalletLinkId NUMERIC(18,0),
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
	DECLARE @documentType VARCHAR(50);
	DECLARE @documentDetailsId NUMERIC(18,0);
	DECLARE @preQuantity NUMERIC(18,0)
	DECLARE @sqlString NVARCHAR(max) =''
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM MaterialLoadingDetailsPalletLink  WITH(NOLOCK) WHERE MaterialLoadingDetailsPalletLinkId=@materialLoadingDetailsPalletLinkId)
	BEGIN
		DECLARE @parentDetailHistoryId BIGINT = NULL;
		SELECT @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM MaterialLoadingDetailsPalletLink PL WITH(NOLOCK)
		LEFT JOIN MaterialLoading ML WITH(NOLOCK) ON ML.MaterialLoadingId = PL.MaterialLoadingId
		WHERE PL.MaterialLoadingDetailsPalletLinkId = @materialLoadingDetailsPalletLinkId;

		SELECT TOP 1 @parentDetailHistoryId = MLDH.MaterialLoadingDetailsHistoryId
		FROM MaterialLoadingDetailsPalletLink PL WITH(NOLOCK)
		INNER JOIN MaterialLoading ML WITH(NOLOCK) ON ML.MaterialLoadingId = PL.MaterialLoadingId
		INNER JOIN MaterialLoadingDetailsHistory MLDH WITH(NOLOCK)
			ON MLDH.MaterialLoadingDetailsId = PL.MaterialLoadingDetailsId
			AND MLDH.MaterialLoadingHistoryId = ML.HistoryId
		WHERE PL.MaterialLoadingDetailsPalletLinkId = @materialLoadingDetailsPalletLinkId
		ORDER BY MLDH.MaterialLoadingDetailsHistoryId DESC;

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
			MaterialLoadingDetailsPalletLinkId, MaterialLoadingDetailsId, MaterialLoadingId,
			PalletMasterId, LocationMasterId, DocumentDetailsId, DocumentType,
			ReferanceBatchDetailsStockId, ReferanceType, Quantity, LodingQty, BreakageQty,
			@parentDetailHistoryId
		FROM MaterialLoadingDetailsPalletLink WITH(NOLOCK)
		WHERE MaterialLoadingDetailsPalletLinkId = @materialLoadingDetailsPalletLinkId;
		
		SELECT @documentType = DocumentType
		FROM MaterialLoadingDetailsPalletLink
		WHERE MaterialLoadingDetailsPalletLinkId=@materialLoadingDetailsPalletLinkId
		
		IF LEN(@documentType)>0 -- CHANGE BY NISARGI 09102023
		BEGIN
			SET @sqlString = '
			UPDATE TD SET 
			TD.PendingQuantity = (TD.PendingQuantity + LTD.LodingQty + LTD.BreakageQty)
			FROM '+@documentType+'Details TD
			INNER JOIN MaterialLoadingDetailsPalletLink LTD
			ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
			WHERE LTD.MaterialLoadingDetailsPalletLinkId =' + CONVERT(VARCHAR(18), @materialLoadingDetailsPalletLinkId)
			
			EXEC (@sqlString)
		END
			DELETE FROM MaterialLoadingDetailsPalletLink where MaterialLoadingDetailsPalletLinkId=@materialLoadingDetailsPalletLinkId

		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO