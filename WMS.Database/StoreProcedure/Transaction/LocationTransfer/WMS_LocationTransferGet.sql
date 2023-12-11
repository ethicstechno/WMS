USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationTransferGet')
BEGIN
	
	DROP PROCEDURE WMS_LocationTransferGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_LocationTransferGet 
* PURPOSE	: For get the LocationTransfer records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_LocationTransferGet]
(
	@Fromdate DATE='2023-05-01',
	@todate DATE='2023-05-30',
	@currentLocationMasterId NUMERIC(18,0)=0,
	@tolocationMasterId NUMERIC(18,0)=0,
	@palletMasterId NUMERIC(18,0)=0,
	@itemMasterId NUMERIC(18,0)=0,
	@companyMasterId NUMERIC(18,0)=0,
	@branchGodownMasterId NUMERIC(18,0)=0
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
		SR.LocationTransferId,
		SR.DocumentNo,CONVERT(VARCHAR,SR.DocumentDate, 105) AS DocumentDate,
		LM.LocationName AS FROMLocationName,LM1.LocationName AS ToLocationName,PM.PalletName,--IM.ItemName,
		SR1.UsedQuantity
		,(SELECT SUM(Quantity) FROM LocationTransferDetails WHERE LocationTransferId = SR.LocationTransferId) AS TotalQuantity
		FROM LocationTransfer SR With (Nolock)
		--LEFT JOIN LocationTransferDetails SRD
		--ON SR.LocationTransferId = SRD.LocationTransferId
		LEFT JOIN  ( 
		SELECT  
		ISNULL(SUM(Quantity),0) - ISNULL(SUM(PendingQuantity),0) AS UsedQuantity
		,LocationTransferId
		FROM LocationTransferDetails
		GROUP BY LocationTransferId
		)SR1
		ON SR1.LocationTransferId = SR.LocationTransferId
		LEFT JOIN LocationMaster LM
		ON SR.CurrentLocationMasterId = LM.LocationMasterId
		LEFT JOIN LocationMaster LM1
		ON SR.ToLocationMasterId = LM1.LocationMasterId
		LEFT JOIN PalletMaster PM
		ON SR.PalletMasterId = PM.PalletMasterId
		--LEFT JOIN Munim003..ItemMaster IM
		--ON SRD.ItemMasterId = IM.ItemMasterId
		WHERE 
		SR.CompanyMasterId = ' +  CONVERT(VARCHAR(18),@companyMasterId) +' AND
		SR.BranchGodownMasterId = ' +  CONVERT(VARCHAR(18),@branchGodownMasterId) +' AND
		SR.DocumentDate >=''' + CONVERT(VARCHAR(18),@Fromdate) + ''' AND
		SR.DocumentDate <=''' + CONVERT(VARCHAR(18),@todate) +''''

		IF @currentLocationMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.CurrentLocationMasterId = ' +  CONVERT(VARCHAR(18),@currentLocationMasterId)
		END
		IF @tolocationMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.ToLocationMasterId = ' +  CONVERT(VARCHAR(18),@tolocationMasterId) 
		END
		IF @palletMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.PalletMasterId = ' +  CONVERT(VARCHAR(18),@palletMasterId) 
		END
		IF @itemMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SRD.ItemMasterId = ' +  CONVERT(VARCHAR(18),@itemMasterId) 
		END
		
		PRINT @sqlString
		EXEC (@sqlString)


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END

				   
		