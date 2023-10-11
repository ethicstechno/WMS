USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_UserMasterInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_UserMasterInsertUpdate

END
GO

/*******************************************************************
* PROCEDURE	: WMS_UserMasterInsertUpdate 
* PURPOSE	: For insert the user records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
* Modified By : Pavan Chauhan 
* Modified On : 10.10.2023
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE WMS_UserMasterInsertUpdate
(
	@userMasterId NUMERIC(18,0),
	@userRoleId NUMERIC(18,0),
	@username VARCHAR(50),
	@password VARCHAR(50),
	@accountMasterId NUMERIC(18,0),
	@companyMasterId NUMERIC(18,0),
	@branchGodownMasterId NUMERIC(18,0),
	@godownMasterId NUMERIC(18,0),
	@restrictedDivisionMasterId VARCHAR(25), -- pavan 20231010
	@entryUserMasterId NUMERIC(18,0),
	@entryVersion VARCHAR(12),
	@deActivated BIT,
	@returnValue NUMERIC(18,0) OUT
)

WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF NOT EXISTS (SELECT * FROM UserMaster WHERE UserMasterId = @userMasterId)
	BEGIN

		INSERT INTO UserMaster(
			 UserRoleId
			,UserName
			,Password
			,AccountMasterId
			,CompanyMasterId
			,BranchGodownMasterId
			,GodownMasterId
			,RestrictedDivisionMasterId -- pavan 20231010
			,EntryUserMasterId
			,EntryDateTime
			,EntryVersion
			,DeActivated
		) VALUES
		(
			@userRoleId
			,@username
			,@password
			,@accountMasterId
			,@companyMasterId
			,@branchGodownMasterId
			,@godownMasterId
			,@restrictedDivisionMasterId -- pavan 20231010
			,@entryUserMasterId
			,GETDATE()
			,@entryVersion
			,@deActivated
		)

		SET @returnValue = @@IDENTITY
	END
	ELSE
	BEGIN
		
		UPDATE UserMaster SET
			 UserRoleId = @userRoleId
			,UserName = @username
			,Password = @password
			,AccountMasterId = @accountMasterId
			,CompanyMasterId = @companyMasterId
			,BranchGodownMasterId = @branchGodownMasterId
			,GodownMasterId = @godownMasterId
			,RestrictedDivisionMasterId = @restrictedDivisionMasterId -- pavan 20231010
			,EditUserMasterId = @entryUserMasterId
			,EditDateTime = GETDATE()
			,EditVersion = @entryVersion
			,DeActivated = @deActivated
		WHERE UserMasterId = @userMasterId

		SET @returnValue = @userMasterId
	END

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
