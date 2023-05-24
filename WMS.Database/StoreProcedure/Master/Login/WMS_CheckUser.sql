USE [WMS]
GO
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_CheckUser')
BEGIN
	
	DROP PROCEDURE WMS_CheckUser

END
GO
/*******************************************************************
* PROCEDURE	: WMS_CheckUser 
* PURPOSE	: For check the user  
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_CheckUser(
	@userName VARCHAR(50),
	@passWord NVARCHAR(50)
)

WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF @userName IS NOT NULL AND @passWord IS NOT NULL
	BEGIN
	 	SELECT UM.*,ISNULL(GM.GodownName,'') AS GodownName
		,ISNULL(BM.GodownName,'') AS BranchGodownName
		,ISNULL(CM.CompanyName,'') AS CompanyName
		FROM UserMaster UM
		LEFT JOIN Munim003..GodownMaster GM
		ON UM.GodownMasterId = GM.GodownMasterId
		LEFT JOIN Munim003..CompanyMaster CM
		ON UM.CompanyMasterId = CM.CompanyMasterId
		LEFT JOIN Munim003..GodownMaster BM
		ON UM.BranchGodownMasterId = BM.GodownMasterId
		WHERE UM.UserName = @userName AND UM.Password = @passWord
	END
	ELSE IF @userName IS NOT NULL
	BEGIN
	 	SELECT UM.*,ISNULL(GM.GodownName,'') AS GodownName
		,ISNULL(BM.GodownName,'') AS BranchGodownName
		,ISNULL(CM.CompanyName,'') AS CompanyName
		FROM UserMaster UM
		LEFT JOIN Munim003..GodownMaster GM
		ON UM.GodownMasterId = GM.GodownMasterId
		LEFT JOIN Munim003..CompanyMaster CM
		ON UM.CompanyMasterId = CM.CompanyMasterId
		LEFT JOIN Munim003..GodownMaster BM
		ON UM.BranchGodownMasterId = BM.GodownMasterId
		WHERE UM.UserName = @userName
	END
	ELSE IF @passWord IS NOT NULL
	BEGIN
	 	SELECT UM.*,ISNULL(GM.GodownName,'') AS GodownName
		,ISNULL(BM.GodownName,'') AS BranchGodownName
		,ISNULL(CM.CompanyName,'') AS CompanyName
		FROM UserMaster UM
		LEFT JOIN Munim003..GodownMaster GM
		ON UM.GodownMasterId = GM.GodownMasterId
		LEFT JOIN Munim003..CompanyMaster CM
		ON UM.CompanyMasterId = CM.CompanyMasterId
		LEFT JOIN Munim003..GodownMaster BM
		ON UM.BranchGodownMasterId = BM.GodownMasterId
		WHERE UM.Password = @passWord
	END


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
