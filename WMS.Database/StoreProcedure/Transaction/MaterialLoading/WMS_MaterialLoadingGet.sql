USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MaterialLoadingGet')
BEGIN
	
	DROP PROCEDURE WMS_MaterialLoadingGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_MaterialLoadingGet
* PURPOSE	: For get the MaterialLoading records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_MaterialLoadingGet]
(
	@Fromdate date='2023-04-01',
	@todate date='2023-04-30',
	@palletMasterId NUMERIC(18,0)=0,
	@locationMasterId NUMERIC(18,0)=0,
	@partyAccountMasterId NUMERIC(18,0)=0
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @sqlString NVARCHAR(max) =''

	SET @sqlString = '
		SELECT 
		SR.MaterialLoadingId,AM.AccountName,
		SR.DocumentNo,CONVERT(VARCHAR,SR.DocumentDate, 34) AS DocumentDate--,
		--LM.LocationName,PM.PalletName,IM.ItemName,SR1.UsedQuantity
		FROM MaterialLoading SR With (Nolock)
		--LEFT JOIN MaterialLoadingDetails SRD
		--ON SR.MaterialLoadingId = SRD.MaterialLoadingId
		LEFT JOIN  ( 
		SELECT  
		ISNULL(SUM(Quantity),0) - ISNULL(SUM(PendingQuantity),0) AS UsedQuantity
		,MaterialLoadingId
		FROM MaterialLoadingDetails 
		GROUP BY MaterialLoadingId
		)SR1
		ON SR1.MaterialLoadingId = SR.MaterialLoadingId
		--LEFT JOIN LocationMaster LM
		--ON SR.LocationMasterId = LM.LocationMasterId		
		--LEFT JOIN PalletMaster PM
		--ON SR.PalletMasterId = PM.PalletMasterId
		--LEFT JOIN Munim003..ItemMaster IM
		--ON SRD.ItemMasterId = IM.ItemMasterId
		LEFT JOIN Munim003..AccountMaster AM
		ON SR.PartyAccountMasterId = AM.AccountMasterId
		WHERE  
		SR.DocumentDate >=''' + CONVERT(VARCHAR(18),@Fromdate) + ''' AND
		SR.DocumentDate <=''' + CONVERT(VARCHAR(18),@todate) +''''

		--IF @palletMasterId > 0
		--BEGIN
		--SET @sqlString = @sqlString + '
		--AND SR.PalletMasterId = ' +  CONVERT(VARCHAR(18),@palletMasterId)
		--END
		--IF @locationMasterId > 0
		--BEGIN
		--SET @sqlString = @sqlString + '
		--AND SR.LocationMasterId= ' +  CONVERT(VARCHAR(18),@locationMasterId) 
		--END
		IF @partyAccountMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.PartyAccountMasterId = ' +  CONVERT(VARCHAR(18),@partyAccountMasterId) 
		END
		
	

		PRINT @sqlString
		EXEC (@sqlString)


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END

				   
		