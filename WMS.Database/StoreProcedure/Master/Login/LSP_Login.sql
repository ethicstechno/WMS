SET ANSI_NULLS, QUOTED_IDENTIFIER ON
GO
/*******************************************************************
* PROCEDURE	: LSP_Login
* PURPOSE	: For gets the particular records according to the supplied parameter.
* REMARKS	: 
* CREATED ON: 06-07-2018 12:40 PM
* BugID		: 
* AUTHOR	: Satasiya.Atul
********************************************************************/
CREATE PROCEDURE [dbo].[LSP_Login]      
(      
	@accountMasterId numeric(18,0),
	@userMasterId numeric(18,0)
)
WITH ENCRYPTION      
AS      
BEGIN

	
	SET NOCOUNT ON   

	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	
	IF (@accountMasterId = 0 AND @userMasterId > 0)   -- Condition For First Time Login
	BEGIN

			IF ( ( SELECT AM.AccountIdentification FROM UserMaster UM
		INNER JOIN AccountMaster AM
		ON UM.AccountMasterId = AM.AccountMasterId
		WHERE UM.UserMasterId = @userMasterId ) = 'E' ) -- Employee StockiestMasterReport Get Employee's Customer List
		BEGIN 

			DECLARE @l_accountmasterid numeric(18,0)
			SELECT @l_accountmasterid = AccountMasterId From UserMaster WHERE UserMasterId = @userMasterId
		
			;WITH AccountCTE(AccountName, AccountMasterId , ReportingToAccountMasterId) As
			(
			SELECT AccountName, AccountMasterId , ReportingToAccountMasterId
			FROM AccountMaster		
			WHERE ReportingToAccountMasterId = @l_accountmasterid OR AccountMasterId = @l_accountmasterid
			UNION ALL
			SELECT AM.AccountName, AM.AccountMasterId ,AM.ReportingToAccountMasterId
			FROM AccountMaster AM 
			INNER JOIN AccountCTE AM1 
			ON AM.ReportingToAccountMasterId = AM1.AccountMasterId			
			)
			SELECT DISTINCT * 
			INTO #CMHT_AccountCTE 
			FROM AccountCTE

			--Update Multiple HQName Name in User Master
			
			DECLARE @MultipleHqName Varchar(MAX)
			DECLARE @Designation Varchar(50)
			SELECT @Designation = UDF_Designation_6 From AccountMasterUDF WHERE AccountMasterId = @l_accountmasterid
			IF (@Designation = 'ZSM' or @Designation = 'RSM' or @Designation = 'ASM')
			BEGIN

				SELECT  @MultipleHqName = REPLACE(STUFF((SELECT  ',' + S.HQNAME FROM
				(select Distinct AMU.UDF_HQName_6 AS HQNAME
				FROM #CMHT_AccountCTE AM2
				INNER JOIN AccountMasterUDF AMU
				ON AM2.AccountMasterId = AMU.AccountMasterId
				AND AMU.UDF_HQName_6 not like '%amp'
				) AS S						
				FOR XML PATH('')), 1, 1, ''),'&amp;','&')
				UPDATE UserMasterUDF set UDF_MultipleHqName = substring(@MultipleHqName,0,2000) where UserMasterid = @userMasterId

			END
			--Update Multiple HQName Name in User Master

			SELECT 
			( AM.AccountName + ' (' + EMU.UDF_HQName_3 + ')' ) AS AccountName,	
			AM.AccountMasterId,
			'' AS ReportDescription,
			'' AS ReportPath,
			'' AS EmployeeAccountMasterId,
			'' AS EmployeeAccountName,		
			EMU.UDF_HQName_3,
			AM.AccountCode AS ReportAccountCode,
			AM.AccountName AS ReportAccountName,
			AM.Phone1 AS Mobile,
			CASE WHEN AM.Deactivated = 0 THEN 'YES' ELSE 'NO' END Active
			FROM #CMHT_AccountCTE AM2
			INNER JOIN AccountMasterUDF AMU
			ON AM2.AccountMasterId = AMU.AccountMasterId						
			INNER JOIN AccountMasterUDF EMU	
			ON EMU.UDF_HQName_3 = AMU.UDF_HQName_6
			INNER JOIN AccountMaster AM
			ON AM.AccountMasterId = EMU.AccountMasterId
			INNER JOIN SalesInvoice SI
			ON AM.AccountMasteriD = SI.PartyAccountMasterID
			AND SI.DocumentDate >= DATEADD(MONTH, DATEDIFF(MONTH,0,DATEADD(m, -12, CURRENT_TIMESTAMP)), 0)	
			WHERE LEN(AMU.UDF_HQName_6) > 0	
			AND LEN(AM.Email) > 0
			UNION
			SELECT 
			( AM.AccountName + ' (' + EMU.UDF_HQName_6 + ')' ) AS AccountName,	
			AM.AccountMasterId,
			'' AS ReportDescription,
			'' AS ReportPath,
			'' AS EmployeeAccountMasterId,
			'' AS EmployeeAccountName,		
			EMU.UDF_HQName_6,
			AM.AccountCode AS ReportAccountCode,
			AM.AccountName AS ReportAccountName,
			AM.Phone1 AS Mobile,
			CASE WHEN AM.Deactivated = 0 THEN 'YES' ELSE 'NO' END Active
			FROM AccountMaster AM		
			INNER JOIN AccountMasterUDF EMU
			ON EMU.AccountMasterId = AM.AccountMasterId 
			WHERE AM.AccountMasterId = @l_accountmasterid
			AND LEN(AM.Email) > 0
			UNION
            SELECT 
            ( AM.AccountName + ' (' + EMU.UDF_HQName_6 + ')' ) AS AccountName,                       
            AM.AccountMasterID,
            '' AS ReportDescription,
            '' AS ReportPath,
            '' AS EmployeeAccountMasterId,
            '' AS EmployeeAccountName,                             
            EMU.UDF_HQName_6,
			AM2.AccountCode AS ReportAccountCode,
			AM2.AccountName AS ReportAccountName,
			AM2.Phone1 AS Mobile,
			CASE WHEN AM2.Deactivated = 0 THEN 'YES' ELSE 'NO' END Active
            FROM #CMHT_AccountCTE AM                 
            INNER JOIN AccountMasterUDF EMU
            ON EMU.AccountMasterId = AM.AccountMasterId     
            INNER JOIN AccountMaster AM2
            ON AM2.AccountMasterId = AM.AccountMasterId
			INNER JOIN AccountMasterEmployeeDetails AMED
			ON AMED.AccountMasterId = AM.AccountMasterId
            WHERE LEN(AM2.Email) > 0
			--AND AMED.LeavingDate IS NULL(HqName not come in Route module for Head when BE is vaccant.)
			UNION

			SELECT 
			( GM.GodownName + ' ( Branch )' ) AS AccountName,
			GM.GodownMasterId AS AccountMasterID,
			'' AS ReportDescription,
			'' AS ReportPath,
			'' AS EmployeeAccountMasterId,
			'' AS EmployeeAccountName,
			'' AS UDF_HQName_3,
			GM.GodownCode AS ReportAccountCode,
			GM.GodownName AS ReportAccountName,
			'' AS Mobile,
			CASE WHEN 0 = 0 THEN 'YES' ELSE 'NO' END Active
				FROM (
						SELECT CASE WHEN Split.id.value ( '.', 'VARCHAR ( MAX )' ) = '' 
						THEN
							  0 
						ELSE 
							Convert( NUMERIC(18, 0),Split.id.value ('.', 'VARCHAR ( MAX )' )) 
						END AS BranchGodownMasterId  
						FROM (
								SELECT 
								UserMasterId,
								CONVERT ( XML,'<M>' + REPLACE ( BranchIdsForIndent, ',','</M><M>' ) + '</M>' ) AS BranchIdsForIndent
								FROM (  SELECT 
										UserMasterId,
										UDF_BranchIdsForIndent_26 AS BranchIdsForIndent
										FROM UserMasterUDF UMU
										WHERE UMU.UserMasterId = @userMasterId--30442
								) BranchIds 
						) AS SplitedBranchIds
						CROSS APPLY BranchIdsForIndent.nodes('/M') AS Split( id )
				  ) BGM
				  INNER JOIN GodownMaster GM 
				  ON GM.GodownMasterId = BGM.BranchGodownMasterId
			ORDER BY AccountName
			
		END
		ELSE  -- Get Customer's same phone no list
		BEGIN
			
			SELECT 
			( AM.AccountName + ' (' + AMU.UDF_HQName_3 + ')' )  AS AccountName,	
			AM.AccountMasterId,
			'' AS ReportDescription,
			'' AS ReportPath,
			'' AS EmployeeAccountMasterId,
			'' AS EmployeeAccountName,		
			AMU.UDF_HQName_3,
			AM1.AccountCode AS ReportAccountCode,
			AM1.AccountName AS ReportAccountName,
			AM1.Phone1 AS Mobile,
			CASE WHEN AM1.Deactivated = 0 THEN 'YES' ELSE 'NO' END Active
			FROM UserMaster UM
			INNER JOIN AccountMaster AM1
			ON AM1.AccountMasterId = UM.AccountMasterId
			INNER JOIN AccountMaster AM
			ON AM.Phone1 = AM1.Phone1
			INNER JOIN AccountMasterUDF AMU
			ON AMU.AccountMasterId = AM.AccountMasterId
			WHERE UM.UserMasterId = @userMasterId
			AND LEN(AM1.Phone1) > 0	
			AND LEN(AM.Email) > 0
			ORDER BY ( AM.AccountName + ' (' + AMU.UDF_HQName_3 + ')' )

		END
		--print '1'
	END
	ELSE  -- Condition For Get Report Path After combo fill 
	BEGIN
	--print '1'
		SELECT 
		'' AS AccountName,
		0 AS AccountMasterId,
		UMWMA.ReportDescription,
		UMWMA.ReportPath,
		AM.AccountMasterId AS EmployeeAccountMasterId,
		AM.AccountName AS EmployeeAccountName,
		'' HQName		 
		FROM UserMasterWiseMobileAccessRights UMWMA
		INNER JOIN UserMaster UM 
		ON UMWMA.UserMasterid = UM.UserMasterId
		INNER JOIN AccountMaster AM 
		ON UM.AccountMasterId = AM.AccountMasterId
		INNER JOIN AccountMasterUDF AMUDF
		ON AM.AccountMasterId = AMUDF.AccountMasterId
		WHERE UMWMA.UserMasterid = @userMasterId
		AND UMWMA.ReportType = 2 		
		ORDER BY UMWMA.ReportDescription

	END
	
	IF OBJECT_ID('tempdb.dbo.#CMHT_AccountCTE','U') IS NOT NULL 
	BEGIN
		
		DROP TABLE #CMHT_AccountCTE

	END

	SET NOCOUNT OFF    



END
GO