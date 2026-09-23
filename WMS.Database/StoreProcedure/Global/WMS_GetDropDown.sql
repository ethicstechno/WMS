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
	@searchcretiria NVARCHAR(100) = ''
	
)

WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;   
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @sqlString VARCHAR(MAX)=''
	Declare @RestrictedDivisionMasterId varchar (1000)
	Select @RestrictedDivisionMasterId=RestrictedDivisionMasterId From UserMaster Where UserMasterId=@userMasterId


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
