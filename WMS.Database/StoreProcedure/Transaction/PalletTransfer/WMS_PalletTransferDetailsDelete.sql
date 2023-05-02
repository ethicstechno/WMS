USE [WMS]
GO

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
	@returnValue bit OUT
)
WITH ENCRYPTION
AS
BEGIN

	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @documentType VARCHAR(50);
	DECLARE @documentDetailsId NUMERIC(18,0)
	DECLARE @sqlString NVARCHAR(max) =''

	IF EXISTS (SELECT 1 FROM PalletTransferDetails  WITH(NOLOCK) WHERE PalletTransferDetailsId =@palletTransferDetailsId)
	BEGIN
		
		SELECT @documentType = DocumentType,@documentDetailsId = DocumentDetailsId FROM PalletTransferDetails
		WHERE PalletTransferDetailsId=@palletTransferDetailsId
		
		IF @documentType = 'PalletTransfer'
		BEGIN
			UPDATE PalletTransferDetails SET PendingQuantity = (PendingQuantity + Quantity)
			WHERE PalletTransferDetailsId =@documentDetailsId
		END
		ELSE
		BEGIN
			SET @sqlString = '
			UPDATE '+@documentType+'Details SET 
			PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
			FROM '+@documentType+'Details TD
			INNER JOIN PalletTransferDetails LTD
			ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
			WHERE LTD.PalletTransferDetailsId =' + CONVERT(VARCHAR(18), @palletTransferDetailsId)
			PRINT @sqlString
			EXEC (@sqlString)
		END

		DELETE FROM PalletTransferDetails where PalletTransferDetailsId=@palletTransferDetailsId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END