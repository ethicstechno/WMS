USE [WMS]
GO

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
	@returnValue BIT OUT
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

	IF EXISTS (SELECT 1 FROM LocationTransferDetails  WITH(NOLOCK) WHERE LocationTransferDetailsId =@locationTransferDetailsId)
	BEGIN
		SELECT @documentType = DocumentType,@documentDetailsId = DocumentDetailsId FROM LocationTransferDetails
		WHERE LocationTransferDetailsId=@locationTransferDetailsId

		IF @documentType = 'LocationTransfer'
		BEGIN
			UPDATE LocationTransferDetails SET PendingQuantity = (PendingQuantity + Quantity)
			WHERE LocationTransferDetailsId =@documentDetailsId
		END
		ELSE
		BEGIN
				SET @sqlString = '
				UPDATE '+@documentType+'Details SET 
				PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
				FROM '+@documentType+'Details TD
				INNER JOIN LocationTransferDetails LTD
				ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
				WHERE LTD.LocationTransferDetailsId =' + CONVERT(VARCHAR(18), @locationTransferDetailsId)
				PRINT @sqlString
				EXEC (@sqlString)
		END
		DELETE FROM LocationTransferDetails WHERE LocationTransferDetailsId=@locationTransferDetailsId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END