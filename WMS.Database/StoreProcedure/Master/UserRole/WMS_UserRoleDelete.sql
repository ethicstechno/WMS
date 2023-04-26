USE [WMS]
GO


IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_UserRoleDelete')
BEGIN
	
	DROP PROCEDURE WMS_UserRoleDelete

END
GO
/*******************************************************************
* PROCEDURE	: WMS_UserRoleDelete 
* PURPOSE	: For delete the user role records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_UserRoleDelete
(
		@userRoleId NUMERIC(18,0),
		@returnValue BIT out
)
WITH ENCRYPTION
AS

BEGIN

	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF EXISTS (SELECT 1 FROM UserRole  WITH(NOLOCK) WHERE UserRoleId=@userRoleId)
	BEGIN
		DELETE FROM UserRoleDetails WHERE UserRoleId=@userRoleId
		DELETE FROM UserRole WHERE UserRoleId=@userRoleId		
		SET @returnValue=1	
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END