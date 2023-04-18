USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_GetDropDown')
BEGIN
	
	DROP PROCEDURE WMS_GetDropDown

END
GO
/*******************************************************************
* PROCEDURE	: WMS_GetDropDown 
* PURPOSE	: For gets the  records duplicate or not
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_GetDropDown(
@type VARCHAR(50)
)

WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF @type = 'GodownMaster'
	BEGIN
			SELECT GodownMasterId AS Id,GodownName AS Name 
			FROM Munim002..GodownMaster
	END
	ELSE IF @type = 'BranchGodownMaster'
	BEGIN
			SELECT BranchGodownMasterId AS Id,GodownName AS Name 
			FROM Munim002..GodownMaster
	END
	ELSE IF @type = 'AccountMaster'
	BEGIN
			SELECT  AM.AccountName AS Name,AM.AccountMasterId AS Id
			FROM Munim002..AccountMaster AM 
			INNER JOIN Munim002..UserMaster UM 
			ON UM.AccountMasterId=AM.AccountMasterId AND AM.AccountIdentification = 'E' AND UM.DeActiveted = 0 
			INNER JOIN Munim002..AccountMasterEmployeeDetails AME  
			ON AME.AccountMasterId=AM.AccountMasterId AND AME.LeavingDate IS  NULL 
	END
	ELSE IF @type = 'CompanyMaster'
	BEGIN
			SELECT  CompanyName AS Name,CompanyMasterId AS Id
			FROM Munim002..CompanyMaster  
	END

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
