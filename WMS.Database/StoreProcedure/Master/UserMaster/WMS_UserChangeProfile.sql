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
	@returnValue NUMERIC(18,0) OUT,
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

	IF EXISTS (select 1 from UserMaster  WITH(NOLOCK) where UserMasterId=@userMasterId)
	BEGIN
		SET @effActionBy = ISNULL(@actionByUserMasterId, 0);

		INSERT INTO UserMasterHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			UserMasterId, UserRoleId, UserName, Password, AccountMasterId, CompanyMasterId,
			BranchGodownMasterId, GodownMasterId, ProfilePic, EntryUserMasterId, EntryDateTime,
			EntryVersion, EditUserMasterId, EditDateTime, EditVersion, DeActivated,
			RestrictedDivisionMasterId, HistoryId
		)
		SELECT
			@effActionBy, GETDATE(), 'UPDATE', ISNULL(@actionReason, 'ChangeProfile'),
			UserMasterId, UserRoleId, UserName, Password, AccountMasterId, CompanyMasterId,
			BranchGodownMasterId, GodownMasterId, ProfilePic, EntryUserMasterId, EntryDateTime,
			EntryVersion, EditUserMasterId, EditDateTime, EditVersion, DeActivated,
			RestrictedDivisionMasterId, HistoryId
		FROM UserMaster WITH(NOLOCK)
		WHERE UserMasterId = @userMasterId;

		SET @historyId = SCOPE_IDENTITY();

		UPDATE UserMaster SET ProfilePic = @profilePic, HistoryId = @historyId where UserMasterId=@userMasterId
		SET @returnValue=1
	
	END
	RETURN @returnValue

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO
