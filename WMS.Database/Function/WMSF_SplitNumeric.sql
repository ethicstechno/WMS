USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'TF' AND name='WMSF_SplitNumeric')
BEGIN
	
	DROP FUNCTION WMSF_SplitNumeric

END
GO
/*******************************************************************
* PROCEDURE	: WMSF_SplitNumeric 
* PURPOSE	: For gets the user records 
* REMARKS	: 
* CREATED ON: 20.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE FUNCTION [dbo].[WMSF_SplitNumeric](
	@string varchar(max)
)
RETURNS @Split TABLE (
    String varchar(1000),
	Number varchar(1000)
)
AS
BEGIN
    
	DECLARE @l_Index int = 1
	DECLARE @l_String varchar(max) = ''
	DECLARE @l_Number varchar(max) = ''

	IF @string IS NOT NULL
	BEGIN

		WHILE @l_Index <= LEN( @string )
		BEGIN

			IF SUBSTRING(@string, @l_Index, 1) Like '[A-Za-z]'
			BEGIN

				SET @l_String = @l_String + SUBSTRING( @string, @l_Index, 1 )

			END
			ELSE IF SUBSTRING( @string, @l_Index, 1 ) Like '[0-9]'
			BEGIN

				SET @l_Number = @l_Number + SUBSTRING( @string, @l_Index, 1 )

			END
			SET @l_Index = @l_Index + 1
		END
	END

	INSERT INTO @Split
	SELECT 
	@l_String AS String,
	@l_Number AS Number
	
	RETURN

END

