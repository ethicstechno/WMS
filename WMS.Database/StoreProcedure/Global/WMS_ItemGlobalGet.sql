IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemGlobalGet')
BEGIN
	
	DROP PROCEDURE WMS_ItemGlobalGet

END
GO

/*******************************************************************
* PROCEDURE	: WMS_ItemGlobalGet 'HO00000509',1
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
	@ItemName NVARCHAR(100)='',
	@type INT = 0 -- 0 all data, 1 activedata , 2 inactive
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @sqlQuery VARCHAR(MAX)=''
	DECLARE @conditionQuery VARCHAR(MAX)=''

	IF(len(@ItemName)>0)
	BEGIN
		SET @ItemName = ''''+@ItemName+'%'''
	END
	ELSE 
	BEGIN
		SET @ItemName='''%'''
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
	SELECT TOP 100 --*
	ItemMasterId
	,ProductCode
	,ItemCode
	,(case when productcode<>''''  then ( ''('' + ProductCode+ '') '' + ItemName) else ItemName end) as  ItemName
	,unit
	FROM Munim003..ItemMaster
	WHERE 
	ItemCode Like ''FG%'' and
	ItemMasterId Not in (Select RestrictedObjectId From Munim003..RestrictionMaster where RestrictFormId=22 and FormId=12) and
	ItemName like  '+ @Itemname +' OR
	ItemCode like  '+ @Itemname +'
	OR 	ProductCode like  '+ @Itemname +''
	
	EXEC (@sqlQuery  + @conditionQuery)

	SET NOCOUNT OFF


END
GO
