USE [WMS]
GO


IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationGlobalGet')
BEGIN
	
	DROP PROCEDURE WMS_LocationGlobalGet

END
GO

/*******************************************************************
* PROCEDURE	: WMS_LocationGlobalGet 
* PURPOSE	: For gets the Location records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE WMS_LocationGlobalGet
(
	@locationName nvarchar(100)='',
	@type int = 0, -- 0 all data, 1 activedata , 2 inactive
	@godownMasterId numeric(18,0) = 0,
	@branchGodownMasterId numeric(18,0) = 0,
	@palletMasterId numeric(18,0) = 0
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

	DECLARE @IsExist int = 0


		SELECT @IsExist = (1) from StockReceipt  where PalletMasterId = @palletMasterId
 
 
		 IF(@IsExist = 1)
		 BEGIN
			 SET @sqlQuery=  'SELECT DISTINCT LM.*,GM.GodownName 
			 FROM StockReceipt SR
			 LEFT JOIN LocationMaster LM
			 ON SR.LocationMasterId = LM.LocationMasterId
			 LEFT JOIN Munim002..GodownMaster AS GM
			 ON LM.GodownMasterId = GM.GodownMasterId
			 WHERE (LM.LocationName like  '+ @locationname +' OR
			 LM.LocationCode like  '+ @locationname +'
			 )AND PalletMasterId = ' + CONVERT(varchar(18),@palletMasterId)
		 END
		 ELSE IF @godownMasterId > 0
		 BEGIN
			SET @sqlQuery=  'SELECT LM.*,GM.GodownName 
			FROM  LocationMaster LM
			LEFT JOIN Munim002..GodownMaster AS GM
			ON LM.GodownMasterId = GM.GodownMasterId
			WHERE (LM.LocationName like  '+ @locationname +' OR
			LM.LocationCode like  '+ @locationname +'
			) AND LM.GodownMasterId = '+ CONVERT(varchar(18),@godownMasterId)
		 END
		 ELSE
		 BEGIN
			SET @sqlQuery=  '
			SELECT LM.*,GM.GodownName FROM LocationMaster AS LM
			LEFT JOIN Munim002..GodownMaster AS GM
			ON LM.GodownMasterId = GM.GodownMasterId
			WHERE LM.LocationName like  '+ @locationname +' OR
			LM.LocationCode like  '+ @locationname +''
		 END


	--SET @sqlQuery=  '
	--SELECT LM.*,GM.GodownName FROM LocationMaster AS LM
	--LEFT JOIN Munim002..GodownMaster AS GM
	--ON LM.GodownMasterId = GM.GodownMasterId
	--WHERE LM.LocationName like  '+ @locationname +' OR
	--LM.LocationCode like  '+ @locationname +''
	print @sqlQuery
		exec (@sqlQuery  + @conditionQuery)

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END