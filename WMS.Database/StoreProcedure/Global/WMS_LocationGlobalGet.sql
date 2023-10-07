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
	@locationName NVARCHAR(100)='',
	@type INT = 0, -- 0 all data, 1 activedata , 2 inactive
	@godownMasterId NUMERIC(18,0) = 0,
	@branchGodownMasterId NUMERIC(18,0) = 0,
	@palletMasterId NUMERIC(18,0) = 0
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @sqlQuery VARCHAR(MAX)=''
	DECLARE @conditionQuery VARCHAR(MAX)=''

	IF(len(@locationName)>0)
	BEGIN
		SET @locationName = ''''+@locationName+'%'''
	END
	ELSE 
	BEGIN
		SET @locationName='''%'''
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


		SELECT @IsExist = (1) FROM StockReceiptDetails  WHERE PalletMasterId = @palletMasterId -- add for location not search
 
 
		 IF(@IsExist = 1 and @palletMasterId > 0)
		 BEGIN
			 SET @sqlQuery=  'SELECT DISTINCT LM.*,GM.GodownName 
			 FROM StockReceiptdetails SR

			 LEFT JOIN LocationMaster LM
			 ON SR.LocationMasterId = LM.LocationMasterId
			 LEFT JOIN Munim003..GodownMaster AS GM
			 ON LM.GodownMasterId = GM.GodownMasterId
			 WHERE (LM.LocationName like  '+ @locationname +' OR
			 LM.LocationCode like  '+ @locationname +'
			 ) AND PalletMasterId = ' + CONVERT(VARCHAR(18),@palletMasterId)
		 END
		 --ELSE IF @godownMasterId > 0
		 --BEGIN
			--SET @sqlQuery=  'SELECT LM.*,GM.GodownName 
			--FROM  LocationMaster LM
			--LEFT JOIN Munim003..GodownMaster AS GM
			--ON LM.GodownMasterId = GM.GodownMasterId
			--WHERE (LM.LocationName like  '+ @locationname +' OR
			--LM.LocationCode like  '+ @locationname +'
			--) '+ @conditionQuery +' AND LM.GodownMasterId = '+ CONVERT(VARCHAR(18),@godownMasterId)
		 --END
		 ELSE
		 BEGIN
			SET @sqlQuery=  '
			SELECT LM.*,GM.GodownName FROM LocationMaster AS LM
			LEFT JOIN Munim003..GodownMaster AS GM
			ON LM.GodownMasterId = GM.GodownMasterId
			WHERE (LM.LocationName like  '+ @locationname +' OR
			LM.LocationCode like  '+ @locationname +')'
			IF (@godownMasterId > 0)
			BEGIN
				SET @sqlQuery = @sqlQuery + ' AND LM.GodownMasterId = ' + CONVERT(VARCHAR(18),@godownMasterId)
			END
			ELSE --IF (@branchGodownMasterId > 0)
			BEGIN
				SET @sqlQuery = @sqlQuery + ' AND GM.BranchGodownMasterId = ' + CONVERT(VARCHAR(18),@branchGodownMasterId)
			END

			--SET @sqlQuery=  '
			--SELECT LM.*,GM.GodownName FROM LocationMaster AS LM
			--LEFT JOIN Munim003..GodownMaster AS GM
			--ON LM.GodownMasterId = GM.GodownMasterId
			--WHERE (LM.LocationName like  '+ @locationname +' OR
			--LM.LocationCode like  '+ @locationname +')'+ @conditionQuery 
		 END


	--SET @sqlQuery=  '
	--SELECT LM.*,GM.GodownName FROM LocationMaster AS LM
	--LEFT JOIN Munim003..GodownMaster AS GM
	--ON LM.GodownMasterId = GM.GodownMasterId
	--WHERE LM.LocationName like  '+ @locationname +' OR
	--LM.LocationCode like  '+ @locationname +''
		PRINT @sqlQuery
		EXEC (@sqlQuery  + @conditionQuery)

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END