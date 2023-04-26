USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'TF' AND name='WMSF_Split')
BEGIN
	
	DROP FUNCTION WMSF_Split

END
GO
/*******************************************************************
* PROCEDURE	: WMSF_Split 
* PURPOSE	: For gets the user records 
* REMARKS	: 
* CREATED ON: 26.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE FUNCTION WMSF_Split(
	@string varchar(MAX), 
	@delimiter char(1)
)
RETURNS @Split TABLE (
    SplitedValue Varchar(1000)
)
AS
BEGIN
    
	
	INSERT INTO @Split
	SELECT
	Split.item.value('.', 'VARCHAR(1000)') AS SplitedValue  
	FROM  
	(
		SELECT CAST ('<M>' + REPLACE(@string, @delimiter, '</M><M>') + '</M>' AS XML) AS SplitedValues  
	) AS A CROSS APPLY SplitedValues.nodes ('/M') AS Split(item) 

	RETURN

END

