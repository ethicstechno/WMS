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
	DECLARE @sqlString NVARCHAR(max) =''
	DECLARE @documentType VARCHAR(50);
	DECLARE @count int;
	DECLARE @Counter INT 
	SET @Counter=1

	IF EXISTS (SELECT 1 FROM MaterialLoadingDetails  WITH(NOLOCK) WHERE MaterialLoadingDetailsId =@materialLoadingDetailsId)
	BEGIN
		
		CREATE TABLE #TMP(
	Id int IDENTITY(1,1),
	DocumentType varchar(100)
	)
	
	INSERT INTO #TMP
	SELECT DISTINCT DocumentType 
	FROM MaterialLoadingDetailsPalletLink
	WHERE MaterialLoadingDetailsId=@materialLoadingDetailsId

	SELECT @count = MAX(Id) FROM #TMP
		
		WHILE ( @Counter <= @count)
		BEGIN

			SELECT  @documentType = DocumentType 
			FROM #TMP WHERE Id = @Counter

			SET @sqlString = '
			UPDATE TD SET 
			TD.PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
			FROM '+@documentType+'Details TD
			INNER JOIN MaterialLoadingDetailsPalletLink LTD
			ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
			WHERE LTD.MaterialLoadingDetailsId =' + CONVERT(VARCHAR(18), @materialLoadingDetailsId)

			PRINT @sqlString
			EXEC (@sqlString)
			SET @Counter  = @Counter  + 1
		END


		DELETE FROM MaterialLoadingDetailsPalletLink where MaterialLoadingDetailsId=@materialLoadingDetailsId
		DELETE FROM MaterialLoadingDetails where MaterialLoadingDetailsId=@materialLoadingDetailsId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END