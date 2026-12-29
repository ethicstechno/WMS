IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_UserRoleDetailsDelete')
BEGIN
	
	DROP PROCEDURE WMS_UserRoleDetailsDelete

END
GO
/*******************************************************************
* PROCEDURE	: WMS_UserRoleDetailsDelete 
* PURPOSE	: For delete the user records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_UserRoleDetailsDelete(
		@userRoleId NUMERIC(18,0),
		@returnValue BIT out,
		@actionByUserMasterId BIGINT = NULL,
		@actionReason VARCHAR(1000) = NULL
)
WITH ENCRYPTION
AS

BEGIN

	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @parentHistoryId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM UserRoleDetails  WITH(NOLOCK) WHERE UserRoleId=@userRoleId)
	BEGIN
		SELECT @parentHistoryId = UR.HistoryId,
		       @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM UserRole UR WITH(NOLOCK)
		WHERE UR.UserRoleId = @userRoleId;

		INSERT INTO UserRoleDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			UserRoleDetailsId, UserRoleId, FormId, MenuType,
			AllowRights, AllowAdd, AllowView, AllowEdit, AllowDelete, UserRoleHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			UserRoleDetailsId, UserRoleId, FormId, MenuType,
			AllowRights, AllowAdd, AllowView, AllowEdit, AllowDelete, @parentHistoryId
		FROM UserRoleDetails WITH(NOLOCK)
		WHERE UserRoleId = @userRoleId;

		DELETE FROM UserRoleDetails WHERE UserRoleId=@userRoleId		
		SET @returnValue=1	
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END