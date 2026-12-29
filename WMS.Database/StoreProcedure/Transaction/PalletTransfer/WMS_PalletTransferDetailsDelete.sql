IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_PalletTransferDetailsDelete')
BEGIN
	DROP PROCEDURE WMS_PalletTransferDetailsDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_PalletTransferDetailsDelete 
* PURPOSE	: For delete the user records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_PalletTransferDetailsDelete]
(
	@palletTransferDetailsId NUMERIC(18,0),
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
	DECLARE @parentHistoryId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM PalletTransferDetails  WITH(NOLOCK) WHERE PalletTransferDetailsId =@palletTransferDetailsId)
	BEGIN
		SELECT @parentHistoryId = PT.HistoryId,
		       @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM PalletTransferDetails PTD WITH(NOLOCK)
		LEFT JOIN PalletTransfer PT WITH(NOLOCK) ON PT.PalletTransferId = PTD.PalletTransferId
		WHERE PTD.PalletTransferDetailsId = @palletTransferDetailsId;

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
			DocumentDetailsId, DocumentType, DivisionMasterId, @parentHistoryId
		FROM PalletTransferDetails WITH(NOLOCK)
		WHERE PalletTransferDetailsId = @palletTransferDetailsId;
		
		SELECT @documentType = DocumentType
		FROM PalletTransferDetails
		WHERE PalletTransferDetailsId=@palletTransferDetailsId
		
		IF LEN(@documentType)>0 ---Change by Nitin 190923
		BEGIN
		
			SET @sqlString = '
			UPDATE TD SET 
			TD.PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
			FROM '+@documentType+'Details TD
			INNER JOIN PalletTransferDetails LTD
			ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
			WHERE LTD.PalletTransferDetailsId =' + CONVERT(VARCHAR(18), @palletTransferDetailsId)
			
			EXEC (@sqlString)
			
		END
		

		DELETE FROM PalletTransferDetails where PalletTransferDetailsId=@palletTransferDetailsId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO