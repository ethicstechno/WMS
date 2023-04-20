USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_AutoGenerateCode')
BEGIN
	
	DROP PROCEDURE WMS_AutoGenerateCode

END
GO
/*******************************************************************
* PROCEDURE	: WMS_AutoGenerateCode 
* PURPOSE	: For gets the user records 
* REMARKS	: 
* CREATED ON: 20.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_AutoGenerateCode
(
	@formId smallint = 0
)
WITH ENCRYPTION
AS
BEGIN
	
		
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	
	DECLARE @l_Code varchar(10) = ''
	DECLARE @l_String VARCHAR(10) = ''
	DECLARE @l_Number VARCHAR(10) = ''
	DECLARE @l_MaxNumber INT 
	DECLARE @l_NewCode VARCHAR(10) = ''

	SELECT 
	@l_Code = Code
	FROM MasterCode
	WHERE FormId = @formId

	IF ISNULL(@l_Code,'') <> ''
	BEGIN

		SELECT 
		@l_String = String,
		@l_Number = Number 
		FROM dbo.WMSF_SplitNumeric(@l_Code)

		IF ISNULL(@l_Number,'') = ''
		BEGIN

			SET @l_Number = REPLACE(STR(0,(10 - LEN(@l_Code))),' ','0')

		END

		SET @l_MaxNumber = CAST(@l_Number AS INT) + 1
		SET @l_NewCode = REPLACE(STR(@l_MaxNumber,LEN(@l_Number)),' ','0')

		IF @l_NewCode NOT LIKE '%*%'
		BEGIN

			IF LEN(@l_String + @l_NewCode) > 10
			BEGIN

				SELECT '' AS NewCode, CAST(0 AS BIT) AS Valid, 'Code Maximum Length exceeded' AS Error

			END
			ELSE
			BEGIN

				SELECT @l_String + @l_NewCode AS NewCode, CAST(1 AS BIT) AS Valid, '' AS Error

			END

		END
		ELSE 
		BEGIN

			SELECT '' AS NewCode, CAST(0 AS BIT) AS Valid, 'Code Maximum Length exceeded' AS Error

		END

	END
	ELSE
	BEGIN

		SELECT '' AS NewCode, CAST(0 AS BIT) AS Valid, 'Code is blank. please set first.' AS Error

	END
	
	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
