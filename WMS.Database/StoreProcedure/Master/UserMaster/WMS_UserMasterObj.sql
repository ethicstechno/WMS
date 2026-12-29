IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_UserMasterObj')
BEGIN
	
	DROP PROCEDURE WMS_UserMasterObj

END
GO

/*******************************************************************
* PROCEDURE	: WMS_UserMasterObj 
* PURPOSE	: For gets the user records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_UserMasterObj
(
	@userMasterId NUMERIC(18,0)
)

WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

		SELECT
			UM.*,
			UR.UserRoleName,
			AM.AccountName AS EmployeeName,
			CM.CompanyName,
			BG.GodownName  AS BranchGodownName,
			GM.GodownName
		FROM dbo.UserMaster UM WITH (NOLOCK)
		LEFT JOIN dbo.UserRole UR              WITH (NOLOCK) ON UM.UserRoleId           = UR.UserRoleId
		LEFT JOIN Munim003..AccountMaster AM   WITH (NOLOCK) ON UM.AccountMasterId      = AM.AccountMasterId
		LEFT JOIN Munim003..CompanyMaster CM   WITH (NOLOCK) ON UM.CompanyMasterId      = CM.CompanyMasterId
		LEFT JOIN Munim003..GodownMaster BG    WITH (NOLOCK) ON UM.BranchGodownMasterId = BG.GodownMasterId
		LEFT JOIN Munim003..GodownMaster GM    WITH (NOLOCK) ON UM.GodownMasterId       = GM.GodownMasterId
		WHERE UM.UserMasterId = @userMasterId

	SET NOCOUNT OFF

END
GO