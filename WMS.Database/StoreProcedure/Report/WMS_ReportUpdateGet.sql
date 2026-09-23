SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ReportUpdateGet')
BEGIN
	
	DROP PROCEDURE WMS_ReportUpdateGet

END
GO

CREATE PROCEDURE WMS_ReportUpdateGet
(
	@type varchar(50)
)

WITH ENCRYPTION
AS 
BEGIN

		SET NOCOUNT ON;   
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
        
        		SELECT * FROM ReportUpdate where DeActivated=0 and ReportName like @type
        
        SET NOCOUNT OFF

END
GO