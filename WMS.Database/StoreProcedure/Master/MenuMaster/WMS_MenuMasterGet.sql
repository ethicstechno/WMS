USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MenuMasterGet')
BEGIN
	
	DROP PROCEDURE WMS_MenuMasterGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_MenuMasterGet 
* PURPOSE	: For gets the user records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_MenuMasterGet
(
	@userRoleId NUMERIC(18,0)=11
)

WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @userrolename VARCHAR(100) = ''
	DECLARE @parentID NUMERIC(18,0) = 0


	SELECT @userrolename=UserRoleName FROM UserRole WHERE UserRoleId=@userRoleId
	
	CREATE Table #temp
	(
		MenuLevel SMALLINT,
		FormId NUMERIC(18,0),
		MenuText VARCHAR(100),
		MenuDescription  NVARCHAR(510),
		NavigationUrl NVARCHAR(510),
		ParentId INT ,
		DeActivated BIT,
		Controller NVARCHAR(510),
		Action NVARCHAR(510),
		Class NVARCHAR(100),
		ImageSrc NVARCHAR(200),
		DisplayRank INT,
		HasAccess BIT,
		UserRoleDetailsId NUMERIC(18,0),
		AllowRights BIT,
		AllowAdd BIT,
		AllowDelete BIT,
		AllowEdit BIT,
		AllowView BIT,
		MenuType CHAR(1)
	)

			INSERT INTO #temp
			SELECT 		
			M.MenuLevel,
			M.FormId,
			M.MenuText,
			M.MenuDescription,
			M.NavigationUrl,
			M.ParentId,
			M.DeActivated,
			M.Controller,
			M.Action,
			M.Class,
			M.ImageSrc,
			DisplayRank = ISNULL(M.DisplayRank,9999),    
			HasAccess= CASE WHEN @userrolename='admin' THEN 1   
                        WHEN @userrolename<>'admin' AND URD.FormId IS NOT NULL THEN 1  
                        ELSE 0 END,
			ISNULL(URD.UserRoleDetailsId,0) as UserRoleDetailsId,
			AllowRights = CASE WHEN @userrolename='admin' THEN 1 ELSE ISNULL(URD.AllowRights,0) END,
			AllowAdd = CASE WHEN @userrolename='admin' THEN 1 ELSE  ISNULL(URD.AllowAdd,0) END,
			AllowDelete = CASE WHEN @userrolename='admin' THEN 1 ELSE  ISNULL(URD.AllowDelete,0) END,
			AllowEdit = CASE WHEN @userrolename='admin' THEN 1 ELSE  ISNULL(URD.AllowEdit,0) END,
			AllowView = CASE WHEN @userrolename='admin' THEN 1 ELSE  ISNULL(URD.AllowView,0) END,
			'M' AS MenuType
			 FROM MenuMaster M  
			 LEFT JOIN UserRoleDetails URD 
			 ON URD.FormId=M.FormId AND URD.UserRoleId=@userRoleId  AND M.DeActivated=0 AND URD.MenuType ='M'
			 LEFT JOIN UserRole UR ON UR.UserRoleId=URD.UserRoleId

			--UNION 

			--SELECT 
			--3 as MenuLevel ,
			--ReportId as FormId,
			--ReportName MenuText,
			--ReportName MenuDescription,
			--'' NavigationUrl,
			--0 ParentId,
			--0 DeActivated,
			--'Report' Controller,
			--ReportName Action,
			--'' Class,
			--'' ImageSrc,
			--1 DisplayRank,
			--HasAccess = CASE WHEN @userrolename='admin' THEN 1   
   --                     WHEN @userrolename<>'admin' AND (URD.FormId) IS NOT NULL THEN 1  
   --                     ELSE 0 END,
			--ISNULL(URD.UserRoleDetailsId,0) as UserRoleDetailsId,
			--AllowRights = CASE WHEN @userrolename='admin' THEN 1 ELSE ISNULL(URD.AllowRights,0) END,
			--AllowAdd = CASE WHEN @userrolename='admin' THEN 1 ELSE  ISNULL(URD.AllowAdd,0) END,
			--AllowDelete = CASE WHEN @userrolename='admin' THEN 1 ELSE  ISNULL(URD.AllowDelete,0) END,
			--AllowEdit = CASE WHEN @userrolename='admin' THEN 1 ELSE  ISNULL(URD.AllowEdit,0) END,
			--AllowView = CASE WHEN @userrolename='admin' THEN 1 ELSE  ISNULL(URD.AllowView,0) END,
			-- 'R' AS MenuType
			-- FROM Report
			-- LEFT JOIN UserRoleDetails URD 
			-- ON URD.FormId=ReportId AND URD.UserRoleId=@userRoleId  AND DeActivated=0  AND URD.MenuType ='R'
			-- LEFT JOIN UserRole UR 
			-- ON UR.UserRoleId=URD.UserRoleId



			SELECT @parentID = FormId  FROM MenuMaster WHERE MenuText = 'Report'


			UPDATE #temp  SET ParentId=@parentID WHERE ParentId=0

			SELECT *,ROW_NUMBER() OVER (ORDER BY (SELECT 100)) row_num FROM #temp ORDER BY MenuType,FormId

			DROP TABLE #temp 


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
