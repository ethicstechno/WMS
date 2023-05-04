USE [WMS]
GO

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

	IF EXISTS (SELECT 1 FROM MaterialLoadingDetails  WITH(NOLOCK) WHERE MaterialLoadingDetailsId =@materialLoadingDetailsId)
	BEGIN
		
		SELECT @documentType = DocumentType,@documentDetailsId = DocumentDetailsId FROM MaterialLoadingDetails
		WHERE MaterialLoadingDetailsId=@materialLoadingDetailsId
		
		IF @documentType = 'MaterialLoading'
		BEGIN
			UPDATE MaterialLoadingDetails SET PendingQuantity = (PendingQuantity + Quantity)
			WHERE MaterialLoadingDetailsId =@documentDetailsId
		END
		ELSE
		BEGIN
			SET @sqlString = '
			UPDATE '+@documentType+'Details SET 
			PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
			FROM '+@documentType+'Details TD
			INNER JOIN MaterialLoadingDetails LTD
			ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
			WHERE LTD.MaterialLoadingDetailsId =' + CONVERT(VARCHAR(18), @materialLoadingDetailsId)
			PRINT @sqlString
			EXEC (@sqlString)
		END

		DELETE FROM MaterialLoadingDetails where MaterialLoadingDetailsId=@materialLoadingDetailsId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END