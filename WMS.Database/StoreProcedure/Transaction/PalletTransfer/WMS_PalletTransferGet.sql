USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_PalletTransferGet')
BEGIN
	
	DROP PROCEDURE WMS_PalletTransferGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_PalletTransferGet 
* PURPOSE	: For get the PalletTransfer records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_PalletTransferGet]
(
	@FROMdate date='2023-04-01',
	@todate date='2023-04-30',
	@FROMPalletMasterId NUMERIC(18,0)=0,
	@toPalletMasterId NUMERIC(18,0)=0,
	@locationMasterId NUMERIC(18,0)=0,
	@itemMasterId NUMERIC(18,0)=0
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
		SR.PalletTransferId,
		SR.DocumentNo,CONVERT(VARCHAR,SR.DocumentDate, 34) AS DocumentDate,
		LM.LocationName,PM.PalletName AS FROMPalletName,PM1.PalletName AS ToPalletName,IM.ItemName,
		ISNULL(SUM(SRD.PendingQuantity),0) AS PendingQuantity,ISNULL(SUM(SRD.Quantity),0) AS Quantity
		FROM PalletTransfer SR With (Nolock)
		LEFT JOIN PalletTransferDetails SRD
		ON SR.PalletTransferId = SRD.PalletTransferId
		LEFT JOIN LocationMaster LM
		ON SR.LocationMasterId = LM.LocationMasterId
		LEFT JOIN PalletMaster PM
		ON SR.FROMPalletMasterId = PM.PalletMasterId
		LEFT JOIN PalletMaster PM1
		ON SR.ToPalletMasterId = PM1.PalletMasterId
		LEFT JOIN Munim002..ItemMaster IM
		ON SRD.ItemMasterId = IM.ItemMasterId
		WHERE 
		SR.DocumentDate >=''' + CONVERT(VARCHAR(18),@FROMdate) + ''' AND
		SR.DocumentDate <=''' + CONVERT(VARCHAR(18),@todate) +''''

		IF @FROMPalletMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.FROMPalletMasterId = ' +  CONVERT(VARCHAR(18),@FROMPalletMasterId)
		END
		IF @toPalletMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.ToPalletMasterId= ' +  CONVERT(VARCHAR(18),@toPalletMasterId) 
		END
		IF @locationMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.LocationMasterId = ' +  CONVERT(VARCHAR(18),@locationMasterId) 
		END
		
		IF @itemMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SRD.ItemMasterId = ' +  CONVERT(VARCHAR(18),@itemMasterId) 
		END
		SET @sqlString = @sqlString + ' GROUP BY SR.PalletTransferId,
		SR.DocumentNo,SR.DocumentDate,LM.LocationName,PM.PalletName,PM1.PalletName,IM.ItemName'

		PRINT @sqlString
		EXEC (@sqlString)


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END

				   
		