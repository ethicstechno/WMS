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
	@fromdate date='2022-10-01',
	@todate date='2022-10-17',
	@companyMasterId numeric(18,0)=0,
	@categorymasterId numeric(18,0)=0
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

		SELECT 
		 *,2023 as YearId
		From StockReceipt SR With (Nolock)
			
		WHERE 
		SR.DocumentDate >=@fromdate AND
		SR.DocumentDate <= @todate  


	


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END

				   
		