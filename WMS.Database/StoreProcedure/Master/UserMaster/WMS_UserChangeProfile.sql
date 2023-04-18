USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_UserChangeProfile')
BEGIN
	
	DROP PROCEDURE WMS_UserChangeProfile

END
GO
/*******************************************************************
* PROCEDURE	: WMS_UserChangeProfile 
* PURPOSE	: For change profile pic
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_UserChangeProfile
(
	@userMasterId NUMERIC(18,0),
	@profilePic VARCHAR(200),
	@returnValue NUMERIC(18,0) OUT
)

WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF EXISTS (SELECT 1 FROM UserMaster  WITH(NOLOCK) WHERE UserMasterId=@userMasterId)
	BEGIN
		UPDATE UserMaster SET ProfilePic = @profilePic WHERE UserMasterId=@userMasterId
		SET @returnValue=1	
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
