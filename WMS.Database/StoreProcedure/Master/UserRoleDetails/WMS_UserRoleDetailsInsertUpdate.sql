IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_UserRoleDetailsInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_UserRoleDetailsInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_UserRoleDetailsInsertUpdate 
* PURPOSE	: For insert the user role records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_UserRoleDetailsInsertUpdate(
	@userRoleDetailsId NUMERIC(18,0),
	@userRoleId NUMERIC(18,0),
	@formId NUMERIC(18,0),
	@allowRights BIT,
	@allowAdd BIT,
	@allowView BIT,
	@allowEdit BIT,
	@allowDelete BIT,
	@menuType CHAR(1),
	@returnValue NUMERIC(18,0) out,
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


	IF NOT EXISTS (SELECT 1 FROM UserRoleDetails WITH(NOLOCK) WHERE FormId = (SELECT ParentID FROM MenuMaster WHERE FormId = @formId AND UserRoleId = @userRoleId))
	BEGIN

		DECLARE @parentID NUMERIC(18,0) = 0
		
		SELECT @parentID = ParentID FROM MenuMaster WHERE FormId = @formId


		INSERT INTO UserRoleDetails (
		UserRoleId,
		FormId,
		AllowRights,
		AllowAdd,
		AllowView,
		AllowEdit,
		AllowDelete,
		MenuType
		)
		SELECT 
		@userRoleId as UserRoleId,
		FormId,
		1 AllowRights,
		1 AllowAdd,
		1 AllowView,
		1 AllowEdit,
		1 AllowDelete,
		Case when  MenuText ='Report' THEN 'R' ELSE @menuType END MenuType
		FROM MenuMaster WHERE FormId = @parentID
	 
	

	END


	IF NOT EXISTS (SELECT 1 FROM UserRoleDetails WITH(NOLOCK) WHERE UserRoleDetailsId = @userRoleDetailsId)
	BEGIN
	 
	 INSERT INTO UserRoleDetails (
	 UserRoleId,
	 FormId,
	 AllowRights,
	 AllowAdd,
	 AllowView,
	 AllowEdit,
	 AllowDelete,
	 MenuType
	 )values
	 (@userRoleId,
	 @formId,
	 @allowRights,
	 @allowAdd,
	 @allowView,
	 @allowEdit,
	 @allowDelete,
	 @menuType
	 )
	
	SET @returnValue = @@IDENTITY
	
	END
	ELSE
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
		ISNULL(@effActionBy, 0), GETDATE(), 'UPDATE', @actionReason,
		UserRoleDetailsId, UserRoleId, FormId, MenuType,
		AllowRights, AllowAdd, AllowView, AllowEdit, AllowDelete, @parentHistoryId
	FROM UserRoleDetails WITH(NOLOCK)
	WHERE UserRoleDetailsId = @userRoleDetailsId;

	UPDATE UserRoleDetails 
	SET
	UserRoleId=@userRoleId,
	AllowAdd=@allowAdd,
	AllowDelete=@allowDelete,
	AllowEdit=@allowEdit,
	AllowRights=@allowRights,
	AllowView=@allowView,
	MenuType = @menuType
	WHERE
	UserRoleDetailsId=@userRoleDetailsId

	SET @returnValue = @userRoleDetailsId
	END

	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO