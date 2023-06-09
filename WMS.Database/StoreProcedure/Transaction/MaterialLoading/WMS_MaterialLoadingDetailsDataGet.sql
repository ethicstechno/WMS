USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MaterialLoadingDetailsDataGet')
BEGIN
	
	DROP PROCEDURE WMS_MaterialLoadingDetailsDataGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_MaterialLoadingDetailsDataGet  0
* PURPOSE	: For get the MaterialLoading records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_MaterialLoadingDetailsDataGet]
(
	@accountMasterId NUMERIC(18,0),
	@itemMasterId NUMERIC(18,0),
	@itemName VARCHAR(100),
	@itemCode VARCHAR(10),
	@BatchNo VARCHAR(30),
	@pendingQuantity NUMERIC(18,0)
)
WITH ENCRYPTION
AS

BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	
	SELECT IM.ItemMasterId,IM.ItemName,
	CASE WHEN SD.PendingQuantity > @pendingQuantity THEN @pendingQuantity ELSE SD.PendingQuantity END AS Quantity,
	CASE WHEN SD.PendingQuantity > @pendingQuantity THEN @pendingQuantity ELSE SD.PendingQuantity END AS PendingQuantity
	,SD.Unit,SDC.BatchNo,SDC.SalesAdviceDetailsCalculationId,TEMP.DocumentType,TEMP.DocumentDetailsId
	,TEMP.DivisionMasterId,TEMP.ReferanceBatchDetailsStockId,TEMP.ReferanceType
	FROM Munim003..SalesAdvice S
	INNER JOIN  Munim003..SalesAdviceDetails SD
	ON S.SalesAdviceId = SD.SalesAdviceId AND  SD.PendingQuantity > 0
	AND PartyAccountMasterId = @accountMasterId AND ItemMasterId = @itemMasterId
	INNER JOIN  Munim003..ItemMaster IM
	ON IM.ItemMasterId = SD.ItemMasterId
	INNER JOIN Munim003..SalesAdviceDetailsCalculation SDC
	ON SD.SalesAdviceDetailsId = SDC.SalesAdviceDetailsId AND SDC.BatchNo = @BatchNo
	INNER JOIN
	(
		SELECT StockReceiptDetailsId AS DocumentDetailsId,'StockReceipt' AS DocumentType,ItemMasterId,BatchNo
		,DivisionMasterId,ReferanceBatchDetailsStockId,ReferanceType
		FROM StockReceiptDetails
		WHERE pendingquantity > 0 AND ItemMasterId = @itemMasterId
		UNION
		SELECT LocationTransferDetailsId AS DocumentDetailsId,'LocationTransfer',ItemMasterId,BatchNo
		,DivisionMasterId,ReferanceBatchDetailsStockId,ReferanceType
		FROM LocationTransferDetails
		WHERE pendingquantity > 0 AND ItemMasterId = @itemMasterId
		UNION
		SELECT PalletTransferDetailsId AS DocumentDetailsId,'PalletTransfer',ItemMasterId,BatchNo
		,DivisionMasterId,ReferanceBatchDetailsStockId,ReferanceType
		FROM PalletTransferDetails
		WHERE pendingquantity > 0 AND ItemMasterId = @itemMasterId
		UNION
		SELECT ItemConvertDetailsId AS DocumentDetailsId,'ItemConvert',ItemMasterId,BatchNo
		,DivisionMasterId,ReferanceBatchDetailsStockId,ReferanceType
		FROM ItemConvertDetails
		WHERE pendingquantity > 0 AND ItemMasterId = @itemMasterId
	) TEMP
	ON   SDC.BatchNo = TEMP.BatchNo AND TEMP.ItemMasterId = SD.itemMasterId
	WHERE SDC.SalesAdviceDetailsCalculationId NOT IN ( 
		SELECT SalesAdviceDetailsCalculationId FROM MaterialLoadingDetails 
	)
	

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END