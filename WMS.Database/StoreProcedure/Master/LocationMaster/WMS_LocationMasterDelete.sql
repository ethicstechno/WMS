USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationMasterDelete')
BEGIN
	
	DROP PROCEDURE WMS_LocationMasterDelete

END
GO
/*******************************************************************
* PROCEDURE	: WMS_LocationMasterDelete 
* PURPOSE	: For delete the Location records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_LocationMasterDelete
(
	@locationMasterId NUMERIC(18,0),
	@returnValue NUMERIC(18,0) OUT
)

WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF EXISTS (SELECT 1 FROM LocationMaster  WITH(NOLOCK) WHERE LocationMasterId=@locationMasterId)
	BEGIN
		DELETE FROM LocationMaster WHERE LocationMasterId=@locationMasterId
		SET @returnValue=1
	
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
