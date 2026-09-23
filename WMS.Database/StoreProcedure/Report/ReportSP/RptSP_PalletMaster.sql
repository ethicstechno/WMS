IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='RptSP_PalletMaster')
BEGIN
	
	DROP PROCEDURE RptSP_PalletMaster

END
/****** Object:  StoredProcedure [dbo].[RptSP_PalletMaster]    Script Date: 9/2/2023 4:29:18 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[RptSP_PalletMaster]
(
	@criteria varchar(max)='%',
	@userMasterId decimal = 0
)
---exec RptSP_StockReport @criteria=N' AND DocumentDate >=''2022-12-01'' AND DocumentDate <=''2022-12-29''',@userMasterId=1
AS 
Begin

	SET NOCOUNT ON;   
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	  
	Declare @SQLQuery varchar (Max)

	

	Set @SQLQuery='
		SELECT * FROM PalletMaster  WHERE 1=1 ' +@criteria

	
	Exec  (@SQLQuery)

	SET NOCOUNT OFF

	
End

--exec RptSP_PalletMaster @criteria=N' AND DocumentDate >=''2023-01-01'' AND DocumentDate <=''2023-01-18''',@userMasterId=1
