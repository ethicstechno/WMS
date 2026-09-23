SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ReportUpdateParameterGet')
BEGIN
	
	DROP PROCEDURE WMS_ReportUpdateParameterGet

END
GO

CREATE PROCEDURE WMS_ReportUpdateParameterGet
(
	@type varchar(50)
)

WITH ENCRYPTION
AS 
BEGIN

		SET NOCOUNT ON;    
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

		SELECT * FROM ReportUpdateparameter RP
		INNER JOIN ReportUpdate R On R.ReportUpdateId = RP.ReportUpdateId
		where DeActivated=0 and ReportName like @type
		ORDER BY RP.ParameterOrder

		SET NOCOUNT OFF

END
GO
