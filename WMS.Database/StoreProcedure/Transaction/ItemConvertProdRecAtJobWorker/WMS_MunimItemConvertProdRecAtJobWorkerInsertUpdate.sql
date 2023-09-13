use wms  --  29.08.2023
go

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MunimItemConvertProdRecAtJobWorkerInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_MunimItemConvertProdRecAtJobWorkerInsertUpdate

END
GO

CREATE PROCEDURE WMS_MunimItemConvertProdRecAtJobWorkerInsertUpdate
(	
	@referanceType varchar(100),
	@referanceBatchDetailsStockId NUMERIC(18,0),
	@itemConvertProdRecAtJobWorkerId NUMERIC(18,0),
	@itemConvertProdRecAtJobWorkerDetailsId NUMERIC(18,0),
	@itemMasterIdInward NUMERIC(18,0),
	@itemMasterIdOutaward NUMERIC(18,0),
	@quantity NUMERIC(18,3),
	@inwardQuantity NUMERIC(18,3),
	@previousQuantity NUMERIC(18,3),
	@unit VARCHAR(10),
	@inwardUnit VARCHAR(10),
	@batchNo VARCHAR(10),
	@inwardBatchNo VARCHAR(10),
	@divisionMasterId NUMERIC(18,0),
	@remarks VARCHAR(250),
	@returnValue NUMERIC(18,0) OUT
)

WITH ENCRYPTION
AS
BEGIN
		
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	-- declare local variable
	DECLARE @companyMasterId NUMERIC(18, 0) = 0
	DECLARE	@branchGodownMasterId NUMERIC(18, 0) = 0
	DECLARE	@categoryMasterId NUMERIC(18, 0) = 0 -- Set default at found last entry
	DECLARE	@documentDate date = GETDATE()
	DECLARE	@entryComputer VARCHAR(50) = 'WMS'
	DECLARE	@godownMasterIdInward NUMERIC(18, 0) = 0 
	DECLARE	@godownMasterIdOutward NUMERIC(18, 0) = 0
	DECLARE	@mStockTransferId NUMERIC(18, 0) = 0
	DECLARE	@addNewTransferInward BIT = 0
	DECLARE	@addNewTransferOutward BIT = 0
	DECLARE	@addNewTransferHeader BIT = 0			-- HV/26.08.2023
	DECLARE @documentNo NUMERIC(18, 0) = 0	
	DECLARE @yearId NUMERIC(18, 0) = 0 
	DECLARE @transactionCurrencySetupId NUMERIC(18, 0) = 0 	
	DECLARE @condition VARCHAR(2000) = ''
	DECLARE @mStockTransferDetailsId NUMERIC(18, 0)= 0
	DECLARE	@mOutwardStockTransferDetailsId NUMERIC(18, 0) = 0
	DECLARE @transactionMode VARCHAR(2) = ''
	DECLARE @mStockTransferBatchDetailsId NUMERIC(18, 0)= 0
	DECLARE @mTotalDetailsQuantity NUMERIC(18, 3)= 0
	DECLARE @mTotalItemAmount NUMERIC(18, 2) = 0
	DECLARE @mSerialNo NUMERIC(18, 0) = 0
	DECLARE @mConversionFactor NUMERIC(28, 15) = 0
	DECLARE @currentDate datetime = GETDATE()
	-- DECLARE @referanceBatchDetailsStockId NUMERIC(18, 0) = 0
	DECLARE @referenceId NUMERIC(18,0) = 0 
	DECLARE	@serialNo NUMERIC(18,0) = 0
	DECLARE	@fromCase NUMERIC(18,0) = 1 
	DECLARE	@toCase NUMERIC(18,0) = 1 
	DECLARE	@manufacturingDate date = null
	DECLARE	@expiryDate date = null 
	--DECLARE @divisionMasterId NUMERIC(18, 0) = 0  -- Set default at found last entry
	DECLARE	@companyCurrencyRate NUMERIC(18, 4) = 1
	DECLARE	@branchCurrencyRate NUMERIC(18, 4) = 1	
	DECLARE @entryUserMasterId NUMERIC(18,0) = 0
	DECLARE @rateCalculationFormula VARCHAR(20) = '<BR>'	
	DECLARE @mStockTransferBatchDetailsStockId NUMERIC(18, 0) = 0 

	DECLARE @inwardStockTransferBatchDetailsStockId NUMERIC(18, 0) = 010101 
	DECLARE @inwardAvailableQty Decimal(18, 3) = 0 
	DECLARE @inwardPreviousQty Decimal(18, 3) = 0		-- For Edit Mode (Already Saved Qty for Inward )
	-- DECLARE @outwardStockTransferBatchDetailsStockId NUMERIC(18, 0) = 0 


	
	SET @returnValue =  ISNULL(@inwardStockTransferBatchDetailsStockId,0)

	IF OBJECT_ID(N'tempdb..#WMS_CompanyWiseYearId') IS NOT NULL
	BEGIN

		DROP TABLE #WMS_CompanyWiseYearId

	END

	IF OBJECT_ID(N'tempdb..#WMS_MaxDocumentNo') IS NOT NULL
	BEGIN

		DROP TABLE #WMS_MaxDocumentNo

	END

END
GO
