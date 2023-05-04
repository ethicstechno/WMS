USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MaterialLoadingDelete')
BEGIN
	DROP PROCEDURE WMS_MaterialLoadingDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_MaterialLoadingDelete 1,0
* PURPOSE	: For delete the MaterialLoading records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_MaterialLoadingDelete]
(
	@materialLoadingId NUMERIC(18,0),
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

	IF EXISTS (SELECT 1 FROM MaterialLoading  WITH(NOLOCK) WHERE MaterialLoadingId=@materialLoadingId)
	BEGIN

		SELECT @documentType = DocumentType FROM MaterialLoadingDetails
		WHERE materialLoadingId=@materialLoadingId
		
		SET @sqlString = '
		UPDATE '+@documentType+'Details SET 
		PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
		FROM '+@documentType+'Details TD
		INNER JOIN MaterialLoadingDetails LTD
		ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
		WHERE LTD.MaterialLoadingId =' + CONVERT(VARCHAR(18), @materialLoadingId)
		PRINT @sqlString
		EXEC (@sqlString)

		DELETE FROM MaterialLoadingDetails where materialLoadingId=@materialLoadingId
		DELETE FROM MaterialLoading where materialLoadingId=@materialLoadingId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END