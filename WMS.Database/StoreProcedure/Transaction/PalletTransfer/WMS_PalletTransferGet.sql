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
	@fromdate date='2023-04-01',
	@todate date='2023-04-30',
	@categorymasterId numeric(18,0)=0,
	@locationMasterId numeric(18,0)=0,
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
		SR.PalletTransferId,
		SR.DocumentNo,CONVERT(VARCHAR,SR.DocumentDate, 34) AS DocumentDate,
		LM.LocationName,PM.PalletName,IM.ItemName,
		ISNULL(SUM(SRD.PendingQuantity),0) AS PendingQuantity,ISNULL(SUM(SRD.Quantity),0) AS Quantity
		FROM PalletTransfer SR With (Nolock)
		LEFT JOIN PalletTransferDetails SRD
		ON SR.PalletTransferId = SRD.PalletTransferId
		LEFT JOIN LocationMaster LM
		ON SR.LocationMasterId = LM.LocationMasterId
		LEFT JOIN PalletMaster PM
		ON SR.PalletMasterId = PM.PalletMasterId
		LEFT JOIN Munim002..ItemMaster IM
		ON SRD.ItemMasterId = IM.ItemMasterId
		WHERE 
		SR.DocumentDate >=''' + CONVERT(VARCHAR(18),@fromdate) + ''' AND
		SR.DocumentDate <=''' + CONVERT(VARCHAR(18),@todate) +''''

		IF @categorymasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.CategoryMasterId = ' +  CONVERT(VARCHAR(18),@categorymasterId)
		END
		IF @locationMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.LocationMasterId = ' +  CONVERT(VARCHAR(18),@locationMasterId) 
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
		SET @sqlString = @sqlString + ' GROUP BY SR.PalletTransferId,
		SR.DocumentNo,SR.DocumentDate,LM.LocationName,PM.PalletName,IM.ItemName'

		PRINT @sqlString
		EXEC (@sqlString)


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END

				   
		