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
		@userRoleId numeric(18,0),
		@returnValue bit out
)
WITH ENCRYPTION
AS

BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF EXISTS (select 1 from UserRole  WITH(NOLOCK) where UserRoleId=@userRoleId)
	BEGIN
		DELETE FROM UserRoleDetails where UserRoleId=@userRoleId
		DELETE FROM UserRole where UserRoleId=@userRoleId
		
		SET @returnValue=1
	
	END
	RETURN @returnValue

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO
