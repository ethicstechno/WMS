SET ANSI_NULLS, QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[RptSp_ItemSizeMasterGet]
(
	@criteria varchar(max)='',
	@userMasterId decimal = 0
)

AS 
BEGIN

        SET NOCOUNT ON;  
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
       
	    Declare @query nvarchar(max)
		if(LEN(@criteria)>0)

		BEGIN
			SET @criteria = ' AND ' + @criteria 
		END
		
		set @query = 'Select distinct ItemMasterId as [Value] ,Itg_size as DisplayName from 
		munim003..ItemMasterParameterizedDetails where ItemMasterId in (select distinct ItemMasterId from StockReceiptDetails)
		and 1=1 '+ @criteria+' Order by Itg_size'
		exec sp_executesql @query

		SET NOCOUNT OFF

END

GO