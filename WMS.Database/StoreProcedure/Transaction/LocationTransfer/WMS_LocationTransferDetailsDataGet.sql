USE [WMS]
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationTransferDetailsDataGet')
BEGIN
	
	DROP PROCEDURE WMS_LocationTransferDetailsDataGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_LocationTransferDetailsDataGet  36,'ARH'
* PURPOSE	: For get the LocationTransfer records 
* REMARKS	: 
* CREATED ON: 25.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_LocationTransferDetailsDataGet]
(
	@palletMasterId NUMERIC(18,0),
	@itemName NVARCHAR(100)='',
	@distinct int = 0,
	@companyMasterId NUMERIC(18,0),
	@branchGodownMasterId NUMERIC(18,0),
	@fromdate VARCHAR(18) = '',
	@batchno NVARCHAR(50)=''
)
WITH ENCRYPTION
AS

BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		DECLARE @sqlQuery VARCHAR(MAX)=''
	
	IF(len(@itemName)>0)
	BEGIN
		set @itemName = ''''+@itemName+'%'''
	END
	ELSE 
	BEGIN
		set @itemName='''%'''
	END
	IF(len(@batchno)>0)
	BEGIN
		set @batchno = ''''+@batchno+'%'''
	END
	ELSE 
	BEGIN
		set @batchno='''%'''
	END
	
	Create Table #tmpPallet
	(
		DivisionMasterId numeric(18,0),
		ItemMasterId numeric(18,0),
		ToItemMasterId numeric(18,0),
		Quantity numeric(18,3),
		PendingQuantity numeric(18,3),
		Unit varchar(50),
		BatchNo varchar(50),
		InwardBatchNo varchar(50),
		DocumentDetailsId numeric(18,0),
		DocumentType varchar(100),
		ReferanceBatchDetailsStockId numeric(18,0),
		ReferanceType varchar(100)
	)

	
	IF(@palletMasterId = -1)
		BEGIN

		SELECT
		ItemMasterId,
		ItemName,
		ItemCode,
		0 AS ToItemMasterId,
		'' AS ToItemName,
		AllowableQuantity AS PendingQuantity,
		Unit,
		BatchNo,
		BatchNo AS InwardBatchNo,
		AllowableQuantity AS Quantity,
		UniqueBatchDetailsStockId as ReferanceBatchDetailsStockId,
		REPLACE(TableName,'BatchDetails','') AS ReferanceType,
		0 AS DocumentDetailsId,
		'' AS DocumentType 
		from Munim003..CMView_StockInwardBatchDetails 
		where AllowableQuantity > 0 
		AND UniqueBatchDetailsStockId NOT IN (SELECT ReferanceBatchDetailsStockId FROM StockReceiptDetails)
		AND UniqueBatchDetailsStockId NOT IN (SELECT ReferanceBatchDetailsStockId FROM PalletTransferDetails)
		AND  REPLACE(TableName,'BatchDetails','')  IN (SELECT ReferanceType FROM PalletTransferDetails)
		AND CompanyMasterId = @companyMasterId
		AND BranchGodownMasterId = @branchGodownMasterId
		AND (ItemName like   @itemName  OR ItemCode like @itemName )

	END
	ELSE
		BEGIN
	

			Insert Into #tmpPallet
			SELECT SRD.DivisionMasterId,SRD.ItemMasterId,0 AS ToItemMasterId,
			SRD.PendingQuantity,SRD.PendingQuantity  AS Quantity,SRD.Unit,SRD.BatchNo,SRD.BatchNo AS InwardBatchNo,
			SRD.StockReceiptDetailsId,'StockReceipt' AS DocumentType,
			SRD.ReferanceBatchDetailsStockId,SRD.ReferanceType		
			FROM StockReceipt SR
			INNER JOIN StockReceiptDetails SRD
			ON SRD.StockReceiptId = SR.StockReceiptId 
			AND (PalletMasterId = @palletMasterId  OR 1 = (Case when @palletMasterId=0 then 1 Else 0 End))  
			--AND PalletMasterId =  @palletMasterId 
			AND SRD.PendingQuantity > 0
			AND SR.CompanyMasterId = @companyMasterId
			AND SR.BranchGodownMasterId = @branchGodownMasterId
			AND (SR.DocumentDate <= @fromdate OR 1 = (CASE WHEN @fromdate = '' THEN 1 ELSE 0 END))
	
			Insert Into #tmpPallet	
			SELECT LTD.DivisionMasterId,LTD.ItemMasterId,0 AS ToItemMasterId,
			LTD.PendingQuantity,LTD.PendingQuantity AS Quantity,LTD.Unit,LTD.BatchNo,LTD.BatchNo AS InwardBatchNo,
			LTD.LocationTransferDetailsId,'LocationTransfer' AS DocumentType, 
			LTD.ReferanceBatchDetailsStockId,LTD.ReferanceType
			FROM LocationTransfer LT
			INNER JOIN LocationTransferDetails LTD
			ON LT.LocationTransferId = LTD.LocationTransferId 
			AND (PalletMasterId = @palletMasterId  OR 1 = (Case when @palletMasterId=0 then 1 Else 0 End))  
			--AND PalletMasterId =  @palletMasterId 
			AND LTD.PendingQuantity > 0
			AND LT.CompanyMasterId = @companyMasterId
			AND LT.BranchGodownMasterId = @branchGodownMasterId
			AND (LT.DocumentDate <= @fromdate OR 1 = (CASE WHEN @fromdate = '' THEN 1 ELSE 0 END))

			Insert Into #tmpPallet		
			SELECT PTD.DivisionMasterId,PTD.ItemMasterId,0 AS ToItemMasterId,
			PTD.PendingQuantity,PTD.PendingQuantity AS Quantity,PTD.Unit,PTD.BatchNo,PTD.BatchNo AS InwardBatchNo,
			PTD.PalletTransferDetailsId,'PalletTransfer' AS DocumentType, 
			PTD.ReferanceBatchDetailsStockId,PTD.ReferanceType
			FROM PalletTransfer PT
			INNER JOIN PalletTransferDetails PTD
			ON PTD.PalletTransferId = PT.PalletTransferId 
			AND (ToPalletMasterId = @palletMasterId  OR 1 = (Case when @palletMasterId=0 then 1 Else 0 End))  
			--AND ToPalletMasterId = @palletMasterId
			AND PTD.PendingQuantity > 0
			AND PT.CompanyMasterId = @companyMasterId
			AND PT.BranchGodownMasterId = @branchGodownMasterId
			AND (PT.DocumentDate <= @fromdate OR 1 = (CASE WHEN @fromdate = '' THEN 1 ELSE 0 END))

			Insert Into #tmpPallet		
			SELECT ICD3.DivisionMasterId,ICD3.ItemMasterId,0 AS ToItemMasterId,
			ICD3.PendingQuantity,ICD3.PendingQuantity AS Quantity,ICD3.Unit,ICD3.BatchNo,ICD3.BatchNo AS InwardBatchNo,
			ICD3.ItemConvertDetailsId AS DocumentDetailsId,'ItemConvert' AS DocumentType,  
			ICD3.ReferanceBatchDetailsStockId,ICD3.ReferanceType	
			FROM ItemConvert IC
			INNER JOIN ItemConvertDetails ICD3 on IC.ItemConvertId=ICD3.ItemConvertId and ICD3.Transactiontype='I'
			
			--INNER JOIN (
			--	SELECT ICD.DivisionMasterId,ICD.ItemMasterId,ICD.ItemConvertId,ICD.PendingQuantity,
			--		ICD.Unit,ICD.BatchNo,ICD.Quantity,ICD.ItemConvertDetailsId AS DocumentDetailsId,
			--		ICD.ReferanceBatchDetailsStockId,ICD.ReferanceType
			--	FROM ItemConvertDetails ICD 
			--	WHERE ICD.ParentItemConvertDetailsId = 0
			--		) AS ICD2
			--		ON IC.ItemConvertId = ICD2.ItemConvertId 
			--INNER JOIN (
			--	SELECT ICD.DivisionMasterId,ICD.ItemMasterId,ICD.ItemConvertId,ICD.ParentItemConvertDetailsId,
			--		ICD.PendingQuantity,ICD.Unit,ICD.BatchNo,ICD.PendingQuantity AS Quantity,
			--		ICD.ItemConvertDetailsId AS DocumentDetailsId,
			--		ICD.ReferanceBatchDetailsStockId,ICD.ReferanceType
			--	FROM ItemConvertDetails  ICD 
			--	WHERE ParentItemConvertDetailsId > 0
			--		) AS ICD3
			--		ON ICD3.ParentItemConvertDetailsId = ICD2.DocumentDetailsId
			
			WHERE ICD3.PendingQuantity > 0 
			AND (ToPalletMasterId = @palletMasterId  OR 1 = (Case when @palletMasterId=0 then 1 Else 0 End))  
			--AND ToPalletMasterId = @palletMasterId
			AND IC.CompanyMasterId = @companyMasterId
			AND IC.BranchGodownMasterId = @branchGodownMasterId
			AND (IC.DocumentDate <= @fromdate OR 1 = (CASE WHEN @fromdate = '' THEN 1 ELSE 0 END))
	
			IF @distinct = 0 
				Begin
					Set @sqlQuery = '
						Select DivisionMasterId,T.ItemMasterId,ToItemMasterId,
						IM.ItemName,IM.ItemCode,'''' As ToItemName,
						Quantity,PendingQuantity,T.Unit,T.BatchNo,InwardBatchNo,
						DocumentDetailsId,DocumentType,
						ReferanceBatchDetailsStockId,ReferanceType
						From #tmpPallet T
						INNER JOIN Munim003..ItemMaster IM
							ON T.ItemMasterId = IM.ItemMasterId
							AND (IM.ItemName like  '+ @itemName +' OR IM.ItemCode like  '+ @itemName +')
							AND (T.BatchNo LIKE '+ @batchno +' OR T.BatchNo LIKE '+ @batchno +')
						'
					END
			Else
				Set @sqlQuery = '
				Select Distinct T.ItemMasterId,IM.ItemName,IM.ItemCode
				From #tmpPallet T
				INNER JOIN Munim003..ItemMaster IM
					ON T.ItemMasterId = IM.ItemMasterId
					AND (IM.ItemName LIKE '+ @itemName +' OR IM.ItemCode LIKE '+ @itemName +')
					AND (T.BatchNo LIKE '+ @batchno +' OR T.BatchNo LIKE '+ @batchno +')
				'
			PRINT @sqlQuery
			EXEC (@sqlQuery)

		END


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END