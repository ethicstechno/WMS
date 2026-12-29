IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_PalletTransferDelete')
BEGIN
	DROP PROCEDURE WMS_PalletTransferDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_PalletTransferDelete 
* PURPOSE	: For delete the PalletTransfer records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_PalletTransferDelete]
(
	@palletTransferId NUMERIC(18,0),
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

	IF EXISTS (SELECT 1 FROM PalletTransfer  WITH(NOLOCK) WHERE PalletTransferId=@palletTransferId)
	BEGIN
		SET @effActionBy = ISNULL(@actionByUserMasterId, 0);

		INSERT INTO PalletTransferHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			PalletTransferId, CompanyMasterId, BranchGodownMasterId, FromPalletMasterId, ToPalletMasterId,
			FromLocationMasterId, ToLocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			PalletTransferId, CompanyMasterId, BranchGodownMasterId, FromPalletMasterId, ToPalletMasterId,
			FromLocationMasterId, ToLocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		FROM PalletTransfer WITH(NOLOCK)
		WHERE PalletTransferId = @palletTransferId;

		SET @historyId = SCOPE_IDENTITY();

		INSERT INTO PalletTransferDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			PalletTransferDetailsId, PalletTransferId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DocumentDetailsId, DocumentType, DivisionMasterId, PalletTransferHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			PalletTransferDetailsId, PalletTransferId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DocumentDetailsId, DocumentType, DivisionMasterId, @historyId
		FROM PalletTransferDetails WITH(NOLOCK)
		WHERE PalletTransferId = @palletTransferId;

		SELECT @documentType = DocumentType
		FROM PalletTransferDetails
		WHERE palletTransferId=@palletTransferId
		
		IF LEN(@documentType)>0   ----Change by Nitin 190923
		BEGIN
		
		SET @sqlString = '
		UPDATE TD SET 
		TD.PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
		FROM '+@documentType+'Details TD
		INNER JOIN PalletTransferDetails LTD
		ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
		WHERE LTD.PalletTransferId =' + CONVERT(VARCHAR(18), @palletTransferId)
		
		EXEC (@sqlString)
		
		END

		DELETE FROM PalletTransferDetails where palletTransferId=@palletTransferId
		DELETE FROM PalletTransfer where palletTransferId=@palletTransferId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO
