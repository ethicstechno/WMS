USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertDetailsDelete')
BEGIN
	DROP PROCEDURE WMS_ItemConvertDetailsDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertDetailsDelete 
* PURPOSE	: For delete the user records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertDetailsDelete]
(
	@itemConvertDetailsId NUMERIC(18,0),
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

	IF EXISTS (SELECT 1 FROM ItemConvertDetails  WITH(NOLOCK) WHERE ItemConvertDetailsId =@itemConvertDetailsId)
	BEGIN
		
		SELECT @documentType = DocumentType FROM ItemConvertDetails
		WHERE ItemConvertDetailsId=@itemConvertDetailsId
		
		SET @sqlString = '
		UPDATE '+@documentType+'Details SET 
		PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
		FROM '+@documentType+'Details TD
		INNER JOIN ItemConvertDetails LTD
		ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
		WHERE LTD.ItemConvertDetailsId =' + CONVERT(VARCHAR(18), @itemConvertDetailsId)
		PRINT @sqlString
		EXEC (@sqlString)

		DELETE FROM ItemConvertDetails where ItemConvertDetailsId=@itemConvertDetailsId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END