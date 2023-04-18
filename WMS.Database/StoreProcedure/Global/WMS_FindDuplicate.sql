USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_FindDuplicate')
BEGIN
	
	DROP PROCEDURE WMS_FindDuplicate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_FindDuplicate 
* PURPOSE	: For gets the  records duplicate or not
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_FindDuplicate(
@name VARCHAR(100),
@type VARCHAR(50)
)

WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF @type = 'UserMaster'
	BEGIN
		SELECT * FROM UserMaster WHERE lower(UserName) = @name
	END


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
