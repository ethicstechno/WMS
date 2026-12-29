IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MaterialLoadingDetailsDelete')
BEGIN
	DROP PROCEDURE WMS_MaterialLoadingDetailsDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_MaterialLoadingDetailsDelete 
* PURPOSE	: For delete the user records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_MaterialLoadingDetailsDelete]
(
	@materialLoadingDetailsId NUMERIC(18,0),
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
	DECLARE @parentHistoryId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM MaterialLoadingDetails  WITH(NOLOCK) WHERE MaterialLoadingDetailsId =@materialLoadingDetailsId)
	BEGIN
		SELECT @parentHistoryId = ML.HistoryId,
		       @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM MaterialLoadingDetails MLD WITH(NOLOCK)
		LEFT JOIN MaterialLoading ML WITH(NOLOCK) ON ML.MaterialLoadingId = MLD.MaterialLoadingId
		WHERE MLD.MaterialLoadingDetailsId = @materialLoadingDetailsId;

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
			ShortCloseQty, SalesAdviceCancellationBatchWiseDetailsId, @parentHistoryId
		FROM MaterialLoadingDetails WITH(NOLOCK)
		WHERE MaterialLoadingDetailsId = @materialLoadingDetailsId;

		DELETE FROM MaterialLoadingDetails where MaterialLoadingDetailsId=@materialLoadingDetailsId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO