IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_UserRoleInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_UserRoleInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_UserRoleInsertUpdate 
* PURPOSE	: For insert update  the user role records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_UserRoleInsertUpdate(
	@userRoleId NUMERIC(18,0),
	@userRoleName VARCHAR(100),
	@entryUserMasterId NUMERIC(18,0),
	@entryVersion VARCHAR(12),
	@deActivated BIT,
	@returnValue NUMERIC(18,0) out,
	@actionReason VARCHAR(1000) = NULL

)

WITH ENCRYPTION
AS
BEGIN

	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @historyId BIGINT = NULL;

	IF NOT EXISTS (SELECT 1 FROM UserRole WITH(NOLOCK) WHERE UserRoleId = @userRoleId)
	BEGIN

	INSERT INTO UserRole (
	UserRoleName,
	EntryUserMasterId,
	EntryDateTime,
	EntryVersion,
	DeActivated
	)
	VALUES (
	@userRoleName,
	@entryUserMasterId,
	GETDATE(),
	@entryVersion,
	@deActivated
	)
	SET @returnValue = @@IDENTITY
	
	END
	ELSE
	BEGIN
	INSERT INTO UserRoleHistory
	(
		ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
		UserRoleId, UserRoleName, EntryUserMasterId, EntryDateTime, EntryVersion,
		EditUserMasterId, EditDateTime, EditVersion, DeActivated, HistoryId
	)
	SELECT
		ISNULL(@entryUserMasterId, 0), GETDATE(), 'UPDATE', @actionReason,
		UserRoleId, UserRoleName, EntryUserMasterId, EntryDateTime, EntryVersion,
		EditUserMasterId, EditDateTime, EditVersion, DeActivated, HistoryId
	FROM UserRole WITH(NOLOCK)
	WHERE UserRoleId = @userRoleId;

	SET @historyId = SCOPE_IDENTITY();

	UPDATE UserRole SET 
	UserRoleName = @userRoleName,
	EditDateTime=GETDATE(),
	EditUserMasterId=@entryUserMasterId,
	EditVersion=@entryVersion,
	DeActivated=@deActivated,
	HistoryId=@historyId
	WHERE UserRoleId = @userRoleId

	SET @returnValue = @userRoleId

	END

	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO