IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationTransferDelete')
BEGIN
	DROP PROCEDURE WMS_LocationTransferDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_LocationTransferDelete 
* PURPOSE	: For delete the LocationTransfer records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_LocationTransferDelete]
(
	@locationTransferId NUMERIC(18,0),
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
	DECLARE @sqlString NVARCHAR(max) =''
	DECLARE @historyId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM LocationTransfer  WITH(NOLOCK) WHERE LocationTransferId=@locationTransferId)
	BEGIN
		SET @effActionBy = ISNULL(@actionByUserMasterId, 0);

		INSERT INTO LocationTransferHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			LocationTransferId, CompanyMasterId, BranchGodownMasterId, GodownMasterId,
			CurrentLocationMasterId, ToLocationMasterId, PalletMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			LocationTransferId, CompanyMasterId, BranchGodownMasterId, GodownMasterId,
			CurrentLocationMasterId, ToLocationMasterId, PalletMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		FROM LocationTransfer WITH(NOLOCK)
		WHERE LocationTransferId = @locationTransferId;

		SET @historyId = SCOPE_IDENTITY();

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
			DocumentDetailsId, DocumentType, DivisionMasterId, @historyId
		FROM LocationTransferDetails WITH(NOLOCK)
		WHERE LocationTransferId = @locationTransferId;

		SELECT @documentType = DocumentType
		FROM LocationTransferDetails
		WHERE LocationTransferId=@locationTransferId
		
		IF LEN(@documentType)>0 -- CHANGE BY NISARGI 09102023
		BEGIN
		
			SET @sqlString = '
			UPDATE TD SET 
			TD.PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
			FROM '+@documentType+'Details TD
			INNER JOIN LocationTransferDetails LTD
			ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
			WHERE LTD.LocationTransferId =' + CONVERT(VARCHAR(18), @locationTransferId)
			
			EXEC (@sqlString)

		END

		DELETE FROM LocationTransferDetails WHERE LocationTransferId=@locationTransferId
		DELETE FROM LocationTransfer WHERE LocationTransferId=@locationTransferId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO