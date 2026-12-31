IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_GetMaxDocumentNo')
BEGIN
	
	DROP PROCEDURE WMS_GetMaxDocumentNo

END
GO
/*******************************************************************
* PROCEDURE	: WMS_GetMaxDocumentNo 
* PURPOSE	: For gets the user records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [WMS_GetMaxDocumentNo]
(
	@tableName VARCHAR(50),
	@companyMasterId NUMERIC(18,0),
	@categoryMasterId NUMERIC(18,0),
	@yearId NUMERIC(18,0),
	@maxNo bigINT OUTPUT,
	@branchGodownMasterId NUMERIC(18,0) = 0
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;  
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED



		DECLARE @sqlString NVARCHAR(max) =''
		DECLARE @params NVARCHAR(MAX) 
	
		IF @categoryMasterId = 0
		BEGIN
			SET @params = '@companyMasterId NUMERIC(18,0),@branchGodownMasterId NUMERIC(18,0),@yearId NUMERIC(18,0),@maxDoc bigINT =0 OUTPUT'

		SET @sqlString = '
		SELECT
		@maxDoc = ISNULL(MAX(DocumentNo), 0) + 1
		FROM '+ @tableName +'
		 WHERE  
		CompanyMasterId = @companyMasterId
		AND (BranchGodownMasterId = @branchGodownMasterId)
		AND YearId = @yearId '

		

		EXECUTE sp_executesql @sqlString, @params , @companyMasterId=@companyMasterId,@branchGodownMasterId=@branchGodownMasterId,@yearId=@yearId, @maxDoc = @maxNo out
		
		END
		ELSE
		BEGIN

		SET @params  = '@companyMasterId NUMERIC(18,0),@branchGodownMasterId NUMERIC(18,0), @categoryMasterId NUMERIC(18,0),@yearId NUMERIC(18,0),@maxDoc bigINT =0 OUTPUT'

		SET @sqlString = '
		SELECT
		@maxDoc = ISNULL(MAX(DocumentNo), 0) + 1
		FROM '+ @tableName +'
		 WHERE CategoryMasterId = @categoryMasterId  AND 
		CompanyMasterId = @companyMasterId
		AND (BranchGodownMasterId = @branchGodownMasterId)
		AND YearId = @yearId '

		

		EXECUTE sp_executesql @sqlString, @params , @companyMasterId=@companyMasterId,@branchGodownMasterId=@branchGodownMasterId,@categoryMasterId=@categoryMasterId,@yearId=@yearId, @maxDoc = @maxNo out
		
	--RETURN @maxNo
		END

	SET NOCOUNT OFF

END
GO