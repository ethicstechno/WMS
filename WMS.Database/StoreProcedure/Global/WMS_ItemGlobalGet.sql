USE [WMS]
GO


IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemGlobalGet')
BEGIN
	
	DROP PROCEDURE WMS_ItemGlobalGet

END
GO

/*******************************************************************
* PROCEDURE	: WMS_ItemGlobalGet 
* PURPOSE	: For gets the Item records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE WMS_ItemGlobalGet
(
	@ItemName nvarchar(100)='',
	@type int = 0 -- 0 all data, 1 activedata , 2 inactive
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @sqlQuery varchar(MAX)=''
	DECLARE @conditionQuery varchar(MAX)=''

	IF(len(@ItemName)>0)
	BEGIN
		set @ItemName = ''''+@ItemName+'%'''
	END
	ELSE 
	BEGIN
		set @ItemName='''%'''
	END

	if(@type=1)
	BEGIN
		SET @conditionQuery = ' AND DeActivated = 0'
	END
	ELSE if(@type=2)
	BEGIN
		SET @conditionQuery = ' AND DeActivated = 1'
	END

	SET @sqlQuery=  '
	SELECT TOP 100 *
	FROM Munim002..ItemMaster
	WHERE ItemName like  '+ @Itemname +' OR
	ItemCode like  '+ @Itemname +''
	--print @sqlQuery
		exec (@sqlQuery  + @conditionQuery)

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END