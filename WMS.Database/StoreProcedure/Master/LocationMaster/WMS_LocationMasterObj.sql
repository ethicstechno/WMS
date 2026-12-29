IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationMasterObj')
BEGIN
	
	DROP PROCEDURE WMS_LocationMasterObj

END
GO

/*******************************************************************
* PROCEDURE	: WMS_LocationMasterObj 
* PURPOSE	: For gets the Location records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_LocationMasterObj
(
	@locationMasterId NUMERIC(18,0)
)

WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;  
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

		SELECT LM.*, ISNULL(GM.GodownName, '') AS GodownName
		FROM LocationMaster LM WITH (NOLOCK)
		LEFT JOIN Munim003..GodownMaster GM WITH (NOLOCK) ON GM.GodownMasterId = LM.GodownMasterId
		WHERE LM.LocationMasterId = @locationMasterId

	SET NOCOUNT OFF

END
GO