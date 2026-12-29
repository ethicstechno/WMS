IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_UserMasterDelete')
BEGIN
	
	DROP PROCEDURE WMS_UserMasterDelete

END
GO
/*******************************************************************
* PROCEDURE	: WMS_UserMasterDelete 
* PURPOSE	: For delete the user records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_UserMasterDelete
(
	@userMasterId NUMERIC(18,0),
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
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			UserMasterId, UserRoleId, UserName, Password, AccountMasterId, CompanyMasterId,
			BranchGodownMasterId, GodownMasterId, ProfilePic, EntryUserMasterId, EntryDateTime,
			EntryVersion, EditUserMasterId, EditDateTime, EditVersion, DeActivated,
			RestrictedDivisionMasterId, HistoryId
		FROM UserMaster WITH(NOLOCK)
		WHERE UserMasterId = @userMasterId;

		DELETE FROM UserMaster WHERE UserMasterId=@userMasterId
		SET @returnValue=1
	
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO
