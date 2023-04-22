USE [WMS]
GO


IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_PalletMasterGet')
BEGIN
	
	DROP PROCEDURE WMS_PalletMasterGet

END
GO

/*******************************************************************
* PROCEDURE	: WMS_PalletMasterGet 
* PURPOSE	: For gets the Pallet records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE WMS_PalletMasterGet
(
	@palletName nvarchar(100)='',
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

	IF(len(@palletName)>0)
	BEGIN
		set @palletName = ''''+@palletName+'%'''
	END
	ELSE 
	BEGIN
		set @palletName='''%'''
	END

	if(@type=1)
	BEGIN
		SET @conditionQuery = ' AND PM.DeActivated = 0'
	END
	ELSE if(@type=2)
	BEGIN
		SET @conditionQuery = ' AND PM.DeActivated = 1'
	END

	SET @sqlQuery=  '
	SELECT PM.* FROM PalletMaster AS PM
	WHERE PM.PalletName like  '+ @palletName +' OR
	PM.PalletCode like  '+ @palletName +''
	--print @sqlQuery
		exec (@sqlQuery  + @conditionQuery)


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END