USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_StockReceiptGet')
BEGIN
	
	DROP PROCEDURE WMS_StockReceiptGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_StockReceiptGet 
* PURPOSE	: For get the StockReceipt records 
* REMARKS	: 
* CREATED ON: 21.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_StockReceiptGet]
(
	@FROMdate date='2023-04-01',
	@todate date='2023-04-30',
	@categorymasterId NUMERIC(18,0)=0,
	@locationMasterId NUMERIC(18,0)=0,
	@palletMasterId NUMERIC(18,0)=0,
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
		SR.StockReceiptId,
		SR.DocumentNo,CONVERT(VARCHAR,SR.DocumentDate, 34) AS DocumentDate,
		LM.LocationName,PM.PalletName,IM.ItemName,SR1.UsedQuantity		
		FROM StockReceipt SR With (Nolock)
		LEFT JOIN StockReceiptDetails SRD
		ON SR.StockReceiptId = SRD.StockReceiptId
		LEFT JOIN  ( 
		SELECT  
		ISNULL(SUM(Quantity),0) - ISNULL(SUM(PendingQuantity),0) AS UsedQuantity
		,StockReceiptId
		FROM StockReceiptDetails 
		GROUP BY StockReceiptId
		)SR1
		ON SR1.StockReceiptId = SRD.StockReceiptId
		LEFT JOIN LocationMaster LM
		ON SR.LocationMasterId = LM.LocationMasterId
		LEFT JOIN PalletMaster PM
		ON SR.PalletMasterId = PM.PalletMasterId
		LEFT JOIN Munim002..ItemMaster IM
		ON SRD.ItemMasterId = IM.ItemMasterId
		WHERE 
		SR.DocumentDate >=''' + CONVERT(VARCHAR(18),@FROMdate) + ''' AND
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
		SET @sqlString = @sqlString + ' GROUP BY SR.StockReceiptId,
		SR.DocumentNo,SR.DocumentDate,LM.LocationName,PM.PalletName,IM.ItemName,SR1.UsedQuantity'

		PRINT @sqlString
		EXEC (@sqlString)


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END

				   
		