USE [WMS]
GO


IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationMasterGet')
BEGIN
	
	DROP PROCEDURE WMS_LocationMasterGet

END
GO

/*******************************************************************
* PROCEDURE	: WMS_LocationMasterGet 
* PURPOSE	: For gets the Location records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE WMS_LocationMasterGet
(
	@locationName nvarchar(100)='',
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

	IF(len(@locationName)>0)
	BEGIN
		set @locationName = ''''+@locationName+'%'''
	END
	ELSE 
	BEGIN
		set @locationName='''%'''
	END

	if(@type=1)
	BEGIN
		SET @conditionQuery = ' AND LM.DeActivated = 0'
	END
	ELSE if(@type=2)
	BEGIN
		SET @conditionQuery = ' AND LM.DeActivated = 1'
	END

	SET @sqlQuery=  '
	SELECT LM.*,GM.GodownName FROM LocationMaster AS LM
	LEFT JOIN Munim002..GodownMaster AS GM
	ON LM.GodownMasterId = GM.GodownMasterId
	WHERE LM.LocationName like  '+ @locationname +' OR
	LM.LocationCode like  '+ @locationname +''
	--print @sqlQuery
		exec (@sqlQuery  + @conditionQuery)

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END