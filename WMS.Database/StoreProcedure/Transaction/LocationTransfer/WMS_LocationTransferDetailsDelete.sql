IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationTransferDetailsDelete')
BEGIN
	DROP PROCEDURE WMS_LocationTransferDetailsDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_LocationTransferDetailsDelete 
* PURPOSE	: For delete the user records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_LocationTransferDetailsDelete]
(
	@locationTransferDetailsId NUMERIC(18,0),
	@returnValue BIT OUT,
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
	DECLARE @sqlString NVARCHAR(max) =''
	DECLARE @parentHistoryId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM LocationTransferDetails  WITH(NOLOCK) WHERE LocationTransferDetailsId =@locationTransferDetailsId)
	BEGIN
		SELECT @parentHistoryId = LT.HistoryId,
		       @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM LocationTransferDetails LTD WITH(NOLOCK)
		LEFT JOIN LocationTransfer LT WITH(NOLOCK) ON LT.LocationTransferId = LTD.LocationTransferId
		WHERE LTD.LocationTransferDetailsId = @locationTransferDetailsId;

		INSERT INTO LocationTransferDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			LocationTransferDetailsId, LocationTransferId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DocumentDetailsId, DocumentType, DivisionMasterId, LocationTransferHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			LocationTransferDetailsId, LocationTransferId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DocumentDetailsId, DocumentType, DivisionMasterId, @parentHistoryId
		FROM LocationTransferDetails WITH(NOLOCK)
		WHERE LocationTransferDetailsId = @locationTransferDetailsId;
		SELECT @documentType = DocumentType
		FROM LocationTransferDetails
		WHERE LocationTransferDetailsId=@locationTransferDetailsId

	
		SELECT @documentType = DocumentType
		FROM LocationTransferDetails
		WHERE LocationTransferDetailsId=@locationTransferDetailsId
		
		IF LEN(@documentType)>0 -- CHANGE BY NISARGI 09102023
		BEGIN
			SET @sqlString = '
			UPDATE TD SET 
			TD.PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
			FROM '+@documentType+'Details TD
			INNER JOIN LocationTransferDetails LTD
			ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
			WHERE LTD.LocationTransferDetailsId =' + CONVERT(VARCHAR(18), @locationTransferDetailsId)
			
			EXEC (@sqlString)
		END

		DELETE FROM LocationTransferDetails WHERE LocationTransferDetailsId=@locationTransferDetailsId

		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO