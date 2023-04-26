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
	@fromdate date='2023-04-01',
	@todate date='2023-04-30',
	@currentLocationMasterId numeric(18,0)=0,
	@tolocationMasterId numeric(18,0)=0,
	@palletMasterId numeric(18,0)=0,
	@itemMasterId numeric(18,0)=0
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
		SR.DocumentNo,CONVERT(VARCHAR,SR.DocumentDate, 34) AS DocumentDate,
		LM.LocationName AS FromLocationName,LM1.LocationName AS ToLocationName,PM.PalletName,IM.ItemName,
		ISNULL(SUM(SRD.PendingQuantity),0) AS PendingQuantity,ISNULL(SUM(SRD.Quantity),0) AS Quantity
		FROM LocationTransfer SR With (Nolock)
		LEFT JOIN LocationTransferDetails SRD
		ON SR.LocationTransferId = SRD.LocationTransferId
		LEFT JOIN LocationMaster LM
		ON SR.CurrentLocationMasterId = LM.LocationMasterId
		LEFT JOIN LocationMaster LM1
		ON SR.ToLocationMasterId = LM1.LocationMasterId
		LEFT JOIN PalletMaster PM
		ON SR.PalletMasterId = PM.PalletMasterId
		LEFT JOIN Munim002..ItemMaster IM
		ON SRD.ItemMasterId = IM.ItemMasterId
		WHERE 
		SR.DocumentDate >=''' + CONVERT(VARCHAR(18),@fromdate) + ''' AND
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
		SET @sqlString = @sqlString + ' GROUP BY SR.LocationTransferId,
		SR.DocumentNo,SR.DocumentDate,LM.LocationName,LM1.LocationName,PM.PalletName,IM.ItemName'

		PRINT @sqlString
		EXEC (@sqlString)


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END

				   
		