USE [WMS]
GO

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
	@LocationMasterId NUMERIC(18,0)
)

WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

		SELECT * FROM LocationMaster WHERE LocationMasterId=@LocationMasterId

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END