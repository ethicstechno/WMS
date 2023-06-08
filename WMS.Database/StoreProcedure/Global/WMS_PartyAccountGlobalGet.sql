USE [WMS]
GO


IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_PartyAccountGlobalGet')
BEGIN
	
	DROP PROCEDURE WMS_PartyAccountGlobalGet

END
GO

/*******************************************************************
* PROCEDURE	: WMS_PartyAccountGlobalGet 
* PURPOSE	: For gets the PartyAccount records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE WMS_PartyAccountGlobalGet
(
	@partyAccountName NVARCHAR(100)='',
	@type INT = 0 -- 0 all data, 1 activedata , 2 inactive
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @sqlQuery VARCHAR(MAX)=''
	DECLARE @conditionQuery VARCHAR(MAX)=''

	IF(len(@partyAccountName)>0)
	BEGIN
		SET @partyAccountName = ''''+@partyAccountName+'%'''
	END
	ELSE 
	BEGIN
		SET @partyAccountName='''%'''
	END

	if(@type=1)
	BEGIN
		SET @conditionQuery = ' AND DeActivated = 0'
	END
	ELSE if(@type=2)
	BEGIN
		SET @conditionQuery = ' AND DeActivated = 1'
	END

	SET @sqlQuery=  '
	SELECT TOP 100 *
	FROM Munim003..AccountMaster
	WHERE AccountIdentification = ''D'' AND
	(AccountName like  '+ @partyAccountName +' OR
	AccountCode like  '+ @partyAccountName +')'
	print @sqlQuery
		EXEC (@sqlQuery  + @conditionQuery)

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END