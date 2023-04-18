USE [WMS]
GO


IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationMasterGet')
BEGIN
	
	DROP PROCEDURE WMS_LocationMasterGet

END
GO

/*******************************************************************
* PROCEDURE	: WMS_LocationMasterGet 
* PURPOSE	: For gets the Location records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE WMS_LocationMasterGet

WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	SELECT LM.*,GM.GodownName FROM LocationMaster AS LM
	LEFT JOIN Munim002..GodownMaster AS GM
	ON LM.GodownMasterId = GM.GodownMasterId
	

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END