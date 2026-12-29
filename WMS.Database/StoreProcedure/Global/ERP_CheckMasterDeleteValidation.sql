IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='ERP_CheckMasterDeleteValidation')
BEGIN
	
	DROP PROCEDURE ERP_CheckMasterDeleteValidation

END
GO
/*******************************************************************
* PROCEDURE	: WMS_CheckMasterDeleteValidation 
* PURPOSE	: For gets the user records 
* REMARKS	: 
* CREATED ON: 26.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE  PROCEDURE ERP_CheckMasterDeleteValidation
(
	@tableName varchar(MAX),
	@ignoreTablelist varchar(max),
	@referenceId numeric(18,0),
	@returnValue numeric(18,0) out
)
WITH ENCRYPTION
AS
BEGIN
	
		
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	
	
	CREATE TABLE #temp(  
		ID INT IDENTITY(1, 1),   
		TableName VARCHAR(MAX),
		ColumName VARCHAR(MAX),
	)  

	INSERT INTO #temp
	SELECT ST.name as TableName ,SC.name as ColumnName  FROM sys.tables AS ST 
	INNER JOIN sys.columns AS SC 
	ON SC.object_id = ST.object_id
	WHERE (SC.name like '%'+@tableName+'Id')
	AND ST.type_desc = 'USER_TABLE'
	AND ST.name NOT LIKE '%History'
	AND ST.Name not in (
	SELECT * FROM WMSF_Split(@ignoreTablelist,','))

	DECLARE @NumberofRow INT= (select COUNT(*) from #temp) 
	DECLARE @inirow INT=1;  


	WHILE @inirow<= @NumberofRow  
	BEGIN

		DECLARE @table VARCHAR(MAX)=(select TableName from #temp where ID=@inirow)  
		DECLARE @columName VARCHAR(MAX)=(select ColumName from #temp where ID=@inirow)  
		DECLARE @sql NVARCHAR(MAX) = '';
		SET @sql = @sql + 
		'SELECT @Status = CASE WHEN Count(1) > 0 THEN '+ convert(varchar(18), 1)+' ELSE '+ convert(varchar(18), 0)+' END FROM '+@table+' WHERE '+ @columName + ' = ''' + convert(varchar(18), @referenceId)+''''
		--PRINT @sql
		exec sp_executesql @sql,N'@Status int out', @returnValue out
	
		IF(@returnValue=1)
		BEGIN
			Break;
		END

		SET @inirow = @inirow + 1; 
	END;

	
	IF OBJECT_ID('tempdb..#temp') IS NOT NULL
    DROP TABLE #temp
    
	RETURN @returnValue

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO
