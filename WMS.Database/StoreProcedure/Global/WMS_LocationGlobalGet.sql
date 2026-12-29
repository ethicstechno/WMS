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
	@palletMasterId NUMERIC(18,0) = 0,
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
	DECLARE @RawLocationName NVARCHAR(100) = ISNULL(@locationName, '')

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


		SELECT @IsExist = (1) FROM RptView_StockInwardDetails  WHERE PalletMasterId = @palletMasterId and AvailableQuantity>0 -- add for location not search
 
 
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
		
		IF (@PageNumber IS NOT NULL AND @PageSize IS NOT NULL AND @PageNumber > 0 AND @PageSize > 0)
		BEGIN
			DECLARE @LocPattern NVARCHAR(102) = CASE WHEN LEN(@RawLocationName) > 0 THEN @RawLocationName + '%' ELSE '%' END;
			DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;

			IF (@IsExist = 1 AND @palletMasterId > 0)
			BEGIN
				SELECT @TotalRecords = COUNT(DISTINCT LM.LocationMasterId)
				FROM StockReceiptdetails SR WITH (NOLOCK)
				LEFT JOIN LocationMaster LM WITH (NOLOCK) ON SR.LocationMasterId = LM.LocationMasterId
				LEFT JOIN Munim003..GodownMaster AS GM WITH (NOLOCK) ON LM.GodownMasterId = GM.GodownMasterId
				WHERE (LM.LocationName LIKE @LocPattern OR LM.LocationCode LIKE @LocPattern)
				  AND SR.PalletMasterId = @palletMasterId
				  AND (@type = 0 OR (@type = 1 AND LM.DeActivated = 0) OR (@type = 2 AND LM.DeActivated = 1));

				SELECT DISTINCT LM.*, GM.GodownName
				FROM StockReceiptdetails SR WITH (NOLOCK)
				LEFT JOIN LocationMaster LM WITH (NOLOCK) ON SR.LocationMasterId = LM.LocationMasterId
				LEFT JOIN Munim003..GodownMaster AS GM WITH (NOLOCK) ON LM.GodownMasterId = GM.GodownMasterId
				WHERE (LM.LocationName LIKE @LocPattern OR LM.LocationCode LIKE @LocPattern)
				  AND SR.PalletMasterId = @palletMasterId
				  AND (@type = 0 OR (@type = 1 AND LM.DeActivated = 0) OR (@type = 2 AND LM.DeActivated = 1))
				ORDER BY LM.LocationMasterId
				OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
			END
			ELSE
			BEGIN
				SELECT @TotalRecords = COUNT(1)
				FROM LocationMaster AS LM WITH (NOLOCK)
				LEFT JOIN Munim003..GodownMaster AS GM WITH (NOLOCK) ON LM.GodownMasterId = GM.GodownMasterId
				WHERE (LM.LocationName LIKE @LocPattern OR LM.LocationCode LIKE @LocPattern)
				  AND ((@godownMasterId > 0 AND LM.GodownMasterId = @godownMasterId) OR (@godownMasterId <= 0 AND GM.BranchGodownMasterId = @branchGodownMasterId))
				  AND (@type = 0 OR (@type = 1 AND LM.DeActivated = 0) OR (@type = 2 AND LM.DeActivated = 1));

				SELECT LM.*, GM.GodownName
				FROM LocationMaster AS LM WITH (NOLOCK)
				LEFT JOIN Munim003..GodownMaster AS GM WITH (NOLOCK) ON LM.GodownMasterId = GM.GodownMasterId
				WHERE (LM.LocationName LIKE @LocPattern OR LM.LocationCode LIKE @LocPattern)
				  AND ((@godownMasterId > 0 AND LM.GodownMasterId = @godownMasterId) OR (@godownMasterId <= 0 AND GM.BranchGodownMasterId = @branchGodownMasterId))
				  AND (@type = 0 OR (@type = 1 AND LM.DeActivated = 0) OR (@type = 2 AND LM.DeActivated = 1))
				ORDER BY LM.LocationMasterId
				OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
			END
		END
		ELSE
		BEGIN
			EXEC (@sqlQuery + @conditionQuery)
		END

	SET NOCOUNT OFF


END
GO