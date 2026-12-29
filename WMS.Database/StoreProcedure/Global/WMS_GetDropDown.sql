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
	@formId SMALLINT,
	@userMasterId NUMERIC(18,0),
	@type VARCHAR(50),
	@searchcretiria NVARCHAR(100) = '',
	@SearchText NVARCHAR(100) = NULL,
	@PageNumber INT = NULL,
	@PageSize INT = NULL,
	@TotalRecords INT = 0 OUTPUT
)

WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;   
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @sqlString VARCHAR(MAX)=''
	Declare @RestrictedDivisionMasterId varchar (1000)
	Select @RestrictedDivisionMasterId=RestrictedDivisionMasterId From UserMaster Where UserMasterId=@userMasterId

	IF @PageNumber IS NOT NULL AND @PageSize IS NOT NULL
	BEGIN
		IF @PageNumber < 1 SET @PageNumber = 1;
		IF @PageSize < 1 SET @PageSize = 20;
		IF @PageSize > 200 SET @PageSize = 200;

		DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
		DECLARE @SearchPattern NVARCHAR(102) = CASE WHEN NULLIF(LTRIM(RTRIM(@SearchText)), '') IS NOT NULL
													THEN '%' + LTRIM(RTRIM(@SearchText)) + '%'
													ELSE NULL END;

		CREATE TABLE #DropRows
		(
			Id   NVARCHAR(100),
			Name NVARCHAR(300)
		);

		IF @type = 'GodownMaster'
		BEGIN
			SET @sqlString = '
			INSERT INTO #DropRows (Id, Name)
			SELECT CAST(GodownMasterId AS NVARCHAR(100)), GodownName
			FROM Munim003..GodownMaster WITH (NOLOCK)
			WHERE Type = ''G'' AND GodownLevel = 0 ' + ISNULL(@searchcretiria, '');
			EXEC (@sqlString);
		END
		ELSE IF @type = 'BranchGodownMaster'
		BEGIN
			INSERT INTO #DropRows (Id, Name)
			SELECT CAST(GodownMasterID AS NVARCHAR(100)), GodownName
			FROM Munim003..GodownMaster WITH (NOLOCK)
			WHERE Type = 'B' AND GodownLevel = 1;
		END
		ELSE IF @type = 'AccountMaster'
		BEGIN
			INSERT INTO #DropRows (Id, Name)
			SELECT CAST(AM.AccountMasterId AS NVARCHAR(100)), AM.AccountName
			FROM Munim003..AccountMaster AM WITH (NOLOCK)
			INNER JOIN Munim003..UserMaster UM WITH (NOLOCK)
				ON UM.AccountMasterId = AM.AccountMasterId AND AM.AccountIdentification = 'E' AND UM.DeActiveted = 0
			INNER JOIN Munim003..AccountMasterEmployeeDetails AME WITH (NOLOCK)
				ON AME.AccountMasterId = AM.AccountMasterId AND AME.LeavingDate IS NULL;
		END
		ELSE IF @type = 'CompanyMaster'
		BEGIN
			INSERT INTO #DropRows (Id, Name)
			SELECT CAST(CompanyMasterId AS NVARCHAR(100)), CompanyName
			FROM Munim003..CompanyMaster WITH (NOLOCK);
		END
		ELSE IF @type = 'CategoryMaster'
		BEGIN
			IF @formId = 8
			BEGIN
				INSERT INTO #DropRows (Id, Name)
				SELECT CAST(CategoryMasterId AS NVARCHAR(100)), CategoryName
				FROM Munim003..CategoryMaster WITH (NOLOCK)
				WHERE ApplicableFormId = 213 AND CategoryName = 'FG' AND @userMasterId <> 20
				UNION ALL
				SELECT CAST(CategoryMasterId AS NVARCHAR(100)), CategoryName
				FROM Munim003..CategoryMaster WITH (NOLOCK)
				WHERE ApplicableFormId = 213 AND CategoryName = 'FG.' AND @userMasterId = 20;
			END
			IF @formId = 15
			BEGIN
				INSERT INTO #DropRows (Id, Name)
				SELECT CAST(CategoryMasterId AS NVARCHAR(100)), CategoryName
				FROM Munim003..CategoryMaster WITH (NOLOCK)
				WHERE ApplicableFormId = 375;
			END
		END
		ELSE IF @type = 'SalesAdviceCategoryMaster'
		BEGIN
			INSERT INTO #DropRows (Id, Name)
			SELECT CAST(CategoryMasterId AS NVARCHAR(100)), CategoryName
			FROM Munim003..CategoryMaster WITH (NOLOCK)
			WHERE ApplicableFormId IN (212, 2172);
		END
		ELSE IF @type = 'DivisionMaster'
		BEGIN
			IF @formId <> 3
			BEGIN
				SET @sqlString = '
				INSERT INTO #DropRows (Id, Name)
				SELECT CAST(DivisionMasterId AS NVARCHAR(100)), DivisionName
				FROM Munim003..DivisionMaster WITH (NOLOCK)
				WHERE DivisionMasterId NOT IN (' + ISNULL(NULLIF(@RestrictedDivisionMasterId, ''), '0') + ')
				  AND DivisionMasterId IN (1,9,18,19,20,22,24)';
				EXEC (@sqlString);
			END
			ELSE
			BEGIN
				INSERT INTO #DropRows (Id, Name)
				SELECT CAST(DivisionMasterId AS NVARCHAR(100)), DivisionName
				FROM Munim003..DivisionMaster WITH (NOLOCK)
				WHERE DivisionMasterId IN (1,9,18,19,20,22,24);
			END
		END
		ELSE IF @type = 'PartyAccountMaster'
		BEGIN
			IF @formId = 8
			BEGIN
				INSERT INTO #DropRows (Id, Name)
				SELECT CAST(AccountMasterId AS NVARCHAR(100)), AccountName
				FROM Munim003..AccountMaster WITH (NOLOCK)
				WHERE AccountIdentification = 'C' AND AccountMasterId = 4411;
			END
			IF @formId = 15
			BEGIN
				INSERT INTO #DropRows (Id, Name)
				SELECT CAST(AccountMasterId AS NVARCHAR(100)), AccountName
				FROM Munim003..AccountMaster WITH (NOLOCK)
				WHERE AccountIdentification = 'C';
			END
		END
		ELSE IF @type = 'UserRole'
		BEGIN
			INSERT INTO #DropRows (Id, Name)
			SELECT CAST(UserRoleId AS NVARCHAR(100)), UserRoleName
			FROM dbo.UserRole WITH (NOLOCK);
		END
		ELSE IF @type = 'BatchStatus'
		BEGIN
			INSERT INTO #DropRows (Id, Name)
			VALUES ('CLEAR', 'CLEAR'), ('HOLD', 'HOLD');
		END

		SELECT @TotalRecords = COUNT(1)
		FROM #DropRows
		WHERE (@SearchPattern IS NULL OR ISNULL(Name, '') LIKE @SearchPattern);

		SELECT Id, Name
		FROM #DropRows
		WHERE (@SearchPattern IS NULL OR ISNULL(Name, '') LIKE @SearchPattern)
		ORDER BY Name ASC
		OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
		OPTION (RECOMPILE);

		DROP TABLE #DropRows;
		SET NOCOUNT OFF;
		RETURN;
	END


	IF @type = 'GodownMaster'
	BEGIN
			SET @sqlString = '
			SELECT GodownMasterId AS Id,GodownName AS Name 
			FROM Munim003..GodownMaster
			WHERE Type = ''G'' And GodownLevel = 0 '+@searchcretiria+'  ORDER BY GodownName'
			
			EXEC (@sqlString)
	END
	ELSE IF @type = 'BranchGodownMaster'
	BEGIN
			SELECT GodownMasterID AS Id,GodownName AS Name 
			FROM Munim003..GodownMaster
			WHERE Type = 'B' And GodownLevel = 1
			ORDER BY GodownName
	END 
	ELSE IF @type = 'AccountMaster'
	BEGIN
			SELECT  AM.AccountName AS Name,AM.AccountMasterId AS Id
			FROM Munim003..AccountMaster AM 
			INNER JOIN Munim003..UserMaster UM 
			ON UM.AccountMasterId=AM.AccountMasterId AND AM.AccountIdentification = 'E'  AND UM.DeActiveted = 0 
			INNER JOIN Munim003..AccountMasterEmployeeDetails AME  
			ON AME.AccountMasterId=AM.AccountMasterId AND AME.LeavingDate IS  NULL 
			ORDER BY AccountName
	END
	ELSE IF @type = 'CompanyMaster'
	BEGIN
			SELECT  CompanyName AS Name,CompanyMasterId AS Id
			FROM Munim003..CompanyMaster
			ORDER BY CompanyName
	END
	ELSE IF @type = 'CategoryMaster'
	BEGIN
	IF @formId = 8 --'StockReceipt'
		BEGIN
		SELECT CategoryName AS Name,CategoryMasterId AS Id 
		FROM Munim003..CategoryMaster WHERE ApplicableFormId = 213 and CategoryName='FG' and @userMasterId<>20
		union all
		SELECT CategoryName AS Name,CategoryMasterId AS Id 
		FROM Munim003..CategoryMaster WHERE ApplicableFormId = 213 and CategoryName='FG.' and @userMasterId=20
		

			--SELECT CategoryName AS Name,CategoryMasterId AS Id 
			--FROM Munim003..CategoryMaster WHERE ApplicableFormId = 213 and CategoryName='FG'
			--ORDER BY CategoryName
		END
		IF @formId = 15 --'ProdRecAtJobWorker'
		BEGIN
			SELECT CategoryName AS Name,CategoryMasterId AS Id 
			FROM Munim003..CategoryMaster WHERE ApplicableFormId = 375 --and CategoryName='FG'
			ORDER BY CategoryName
		END

			
	END
	ELSE IF @type = 'SalesAdviceCategoryMaster'
	BEGIN
			SELECT CategoryName AS Name,CategoryMasterId AS Id 
			FROM Munim003..CategoryMaster WHERE ApplicableFormId in(212 ,2172)
			ORDER BY CategoryName
	END
	ELSE IF @type = 'DivisionMaster'
	BEGIN
		If @formId<>3
		Begin
		
			SET @sqlString = '
			SELECT DivisionName AS Name,DivisionMasterId AS Id 
			FROM Munim003..DivisionMaster Where DivisionMasterId not in ('+@RestrictedDivisionMasterId+')
			and DivisionMasterId  in (1,9,18,19,20,22,24)
			ORDER BY DivisionName'
			
			Exec  (@sqlString)
			
		End
		Else
		Begin
			SET @sqlString = '
			SELECT DivisionName AS Name,DivisionMasterId AS Id 
			FROM Munim003..DivisionMaster where  DivisionMasterId  in (1,9,18,19,20,22,24)
			ORDER BY DivisionName'
			
			Exec  (@sqlString)
		End
		
	END
	ELSE IF @type = 'PartyAccountMaster'
	BEGIN
		IF @formId = 8 --'StockReceipt'
		BEGIN
			SELECT AccountName AS Name,AccountMasterId AS Id 
			FROM Munim003..AccountMaster WHERE AccountIdentification = 'C' AND AccountMasterId = 4411
			ORDER BY AccountName
		END
		IF @formId = 15 --'ProdRecAtJobWorker'
		BEGIN
			SELECT AccountName AS Name,AccountMasterId AS Id 
			FROM Munim003..AccountMaster WHERE AccountIdentification = 'C' 
			ORDER BY AccountName
		END
	END
	ELSE IF @type = 'BatchStatus'
	BEGIN
			SELECT 'CLEAR' AS Name,'CLEAR' AS Id 
			UNION
			SELECT 'HOLD' AS Name,'HOLD' AS Id 
	END

	SET NOCOUNT OFF


END
GO
