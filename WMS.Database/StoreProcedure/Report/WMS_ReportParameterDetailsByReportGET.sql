SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ReportParameterDetailsByReportGET')
BEGIN
	
	DROP PROCEDURE WMS_ReportParameterDetailsByReportGET

END
GO

CREATE PROCEDURE WMS_ReportParameterDetailsByReportGET
(
	@type varchar(50)
)

WITH ENCRYPTION
AS 
BEGIN

		SET NOCOUNT ON;   
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
        
        		SELECT * FROM Reportparameterdetails RP
        		INNER JOIN Report R On R.ReportId = RP.ReportId
        		where DeActivated=0 and ReportName like @type
        		ORDER BY RP.ParameterOrder
        
        SET NOCOUNT OFF

END
GO
