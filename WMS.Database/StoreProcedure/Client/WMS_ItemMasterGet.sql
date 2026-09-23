SET ANSI_NULLS, QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE WMS_ItemMasterGet
(
	@ItemName nvarchar(100)='',
	@type int = 0 -- 0 all data, 1 activedata , 2 inactive
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;   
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
	
		exec (@sqlQuery  + @conditionQuery)

	SET NOCOUNT OFF

END
GO