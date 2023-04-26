USE [WMS]
GO


IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_UserMasterGet')
BEGIN
	
	DROP PROCEDURE WMS_UserMasterGet

END
GO

/*******************************************************************
* PROCEDURE	: WMS_UserMasterGet 
* PURPOSE	: For gets the user records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE WMS_UserMasterGet

WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	SELECT UM.*,UR.UserRoleName FROM UserMaster AS UM
	LEFT JOIN UserRole UR
	ON UM.UserRoleId = UR.UserRoleId
	

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END