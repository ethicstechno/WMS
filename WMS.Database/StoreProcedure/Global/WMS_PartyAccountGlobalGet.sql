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
	@type INT = 0, -- 0 all data, 1 activedata , 2 inactive
	@PageNumber INT = NULL,
	@PageSize INT = NULL,
	@TotalRecords INT = 0 OUTPUT
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;  
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @sqlQuery VARCHAR(MAX)=''
	DECLARE @conditionQuery VARCHAR(MAX)=''
	DECLARE @RawPartyName NVARCHAR(100) = ISNULL(@partyAccountName, '')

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
	
	IF (@PageNumber IS NOT NULL AND @PageSize IS NOT NULL AND @PageNumber > 0 AND @PageSize > 0)
	BEGIN
		DECLARE @PartyPattern NVARCHAR(102) = CASE WHEN LEN(@RawPartyName) > 0 THEN @RawPartyName + '%' ELSE '%' END;
		DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;

		SELECT @TotalRecords = COUNT(1)
		FROM Munim003..AccountMaster WITH (NOLOCK)
		WHERE AccountIdentification = 'D'
		  AND (AccountName LIKE @PartyPattern OR AccountCode LIKE @PartyPattern)
		  AND (@type = 0 OR (@type = 1 AND DeActivated = 0) OR (@type = 2 AND DeActivated = 1));

		SELECT *
		FROM Munim003..AccountMaster WITH (NOLOCK)
		WHERE AccountIdentification = 'D'
		  AND (AccountName LIKE @PartyPattern OR AccountCode LIKE @PartyPattern)
		  AND (@type = 0 OR (@type = 1 AND DeActivated = 0) OR (@type = 2 AND DeActivated = 1))
		ORDER BY AccountMasterId
		OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
	END
	ELSE
	BEGIN
		EXEC (@sqlQuery + @conditionQuery)
	END

	SET NOCOUNT OFF

END
GO