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
		@returnValue bit out,
		@actionByUserMasterId BIGINT = NULL,
		@actionReason VARCHAR(1000) = NULL
)
WITH ENCRYPTION
AS

BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @historyId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (select 1 from UserRole  WITH(NOLOCK) where UserRoleId=@userRoleId)
	BEGIN
		SET @effActionBy = ISNULL(@actionByUserMasterId, 0);

		INSERT INTO UserRoleHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			UserRoleId, UserRoleName, EntryUserMasterId, EntryDateTime, EntryVersion,
			EditUserMasterId, EditDateTime, EditVersion, DeActivated, HistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			UserRoleId, UserRoleName, EntryUserMasterId, EntryDateTime, EntryVersion,
			EditUserMasterId, EditDateTime, EditVersion, DeActivated, HistoryId
		FROM UserRole WITH(NOLOCK)
		WHERE UserRoleId = @userRoleId;

		SET @historyId = SCOPE_IDENTITY();

		INSERT INTO UserRoleDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			UserRoleDetailsId, UserRoleId, FormId, MenuType,
			AllowRights, AllowAdd, AllowView, AllowEdit, AllowDelete, UserRoleHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			UserRoleDetailsId, UserRoleId, FormId, MenuType,
			AllowRights, AllowAdd, AllowView, AllowEdit, AllowDelete, @historyId
		FROM UserRoleDetails WITH(NOLOCK)
		WHERE UserRoleId = @userRoleId;

		DELETE FROM UserRoleDetails where UserRoleId=@userRoleId
		DELETE FROM UserRole where UserRoleId=@userRoleId
		
		SET @returnValue=1
	
	END
	RETURN @returnValue

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO
