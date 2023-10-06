USE [WMS]
GO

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
	@returnValue bit OUT
)
WITH ENCRYPTION
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @documentType VARCHAR(50);
	DECLARE @sqlString NVARCHAR(max) =''

	IF EXISTS (SELECT 1 FROM PalletTransfer  WITH(NOLOCK) WHERE PalletTransferId=@palletTransferId)
	BEGIN

		SELECT @documentType = DocumentType
		FROM PalletTransferDetails
		WHERE palletTransferId=@palletTransferId
		
		If len(@documentType)>0   ----Change by Nitin 190923
		Begin
		
		SET @sqlString = '
		UPDATE TD SET 
		TD.PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
		FROM '+@documentType+'Details TD
		INNER JOIN PalletTransferDetails LTD
		ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
		WHERE LTD.PalletTransferId =' + CONVERT(VARCHAR(18), @palletTransferId)
		PRINT @sqlString
		EXEC (@sqlString)
		
		End

		DELETE FROM PalletTransferDetails where palletTransferId=@palletTransferId
		DELETE FROM PalletTransfer where palletTransferId=@palletTransferId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO