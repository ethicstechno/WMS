IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_UserChangePassword')
BEGIN
	
	DROP PROCEDURE WMS_UserChangePassword

END
GO
/*******************************************************************
* PROCEDURE	: WMS_UserChangePassword 
* PURPOSE	: For update the user  change pass 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_UserChangePassword
(
	@userMasterId NUMERIC(18,0),
	@newPassword VARCHAR(100),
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

	IF EXISTS (SELECT 1 FROM UserMaster  WITH(NOLOCK) WHERE UserMasterId=@userMasterId)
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
			@effActionBy, GETDATE(), 'UPDATE', ISNULL(@actionReason, 'ChangePassword'),
			UserMasterId, UserRoleId, UserName, Password, AccountMasterId, CompanyMasterId,
			BranchGodownMasterId, GodownMasterId, ProfilePic, EntryUserMasterId, EntryDateTime,
			EntryVersion, EditUserMasterId, EditDateTime, EditVersion, DeActivated,
			RestrictedDivisionMasterId, HistoryId
		FROM UserMaster WITH(NOLOCK)
		WHERE UserMasterId = @userMasterId;

		SET @historyId = SCOPE_IDENTITY();

		UPDATE UserMaster SET Password = @newPassword, HistoryId = @historyId WHERE UserMasterId=@userMasterId
		SET @returnValue=1	
	END

	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

