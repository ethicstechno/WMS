USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_UserRoleObj')
BEGIN
	
	DROP PROCEDURE WMS_UserRoleObj

END
GO
/*******************************************************************
* PROCEDURE	: WMS_UserRoleObj 
* PURPOSE	: For gets the user records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_UserRoleObj
(
	@userRoleId NUMERIC(18,0)
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	SELECT * FROM UserRole
	WHERE UserRoleId = @userRoleId
	

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END