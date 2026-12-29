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
	@type INT = 0, -- 0 all data, 1 activedata , 2 inactive
	@PageNumber INT = NULL,
	@PageSize INT = NULL,
	@TotalRecords INT = 0 OUTPUT
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @sqlQuery VARCHAR(MAX)=''
	DECLARE @conditionQuery VARCHAR(MAX)=''
	DECLARE @RawItemName NVARCHAR(100) = ISNULL(@ItemName, '')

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
	
	IF (@PageNumber IS NOT NULL AND @PageSize IS NOT NULL AND @PageNumber > 0 AND @PageSize > 0)
	BEGIN
		DECLARE @ItemPattern NVARCHAR(102) = CASE WHEN LEN(@RawItemName) > 0 THEN @RawItemName + '%' ELSE '%' END;
		DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;

		SELECT @TotalRecords = COUNT(1)
		FROM Munim003..ItemMaster WITH (NOLOCK)
		WHERE (
				(ItemCode LIKE 'FG%'
				 AND ItemMasterId NOT IN (SELECT RestrictedObjectId FROM Munim003..RestrictionMaster WITH (NOLOCK) WHERE RestrictFormId = 22 AND FormId = 12)
				 AND ItemName LIKE @ItemPattern)
			 OR ItemCode LIKE @ItemPattern
			 OR ProductCode LIKE @ItemPattern
		)
		AND (@type = 0 OR (@type = 1 AND DeActivated = 0) OR (@type = 2 AND DeActivated = 1));

		SELECT
			ItemMasterId,
			ProductCode,
			ItemCode,
			(CASE WHEN ProductCode <> '' THEN ('(' + ProductCode + ') ' + ItemName) ELSE ItemName END) AS ItemName,
			unit
		FROM Munim003..ItemMaster WITH (NOLOCK)
		WHERE (
				(ItemCode LIKE 'FG%'
				 AND ItemMasterId NOT IN (SELECT RestrictedObjectId FROM Munim003..RestrictionMaster WITH (NOLOCK) WHERE RestrictFormId = 22 AND FormId = 12)
				 AND ItemName LIKE @ItemPattern)
			 OR ItemCode LIKE @ItemPattern
			 OR ProductCode LIKE @ItemPattern
		)
		AND (@type = 0 OR (@type = 1 AND DeActivated = 0) OR (@type = 2 AND DeActivated = 1))
		ORDER BY ItemMasterId
		OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
	END
	ELSE
	BEGIN
		EXEC (@sqlQuery + @conditionQuery)
	END

	SET NOCOUNT OFF


END
GO
