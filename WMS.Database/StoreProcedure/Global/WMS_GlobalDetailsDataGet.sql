IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_GlobalDetailsDataGet')
BEGIN
	
	DROP PROCEDURE WMS_GlobalDetailsDataGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_GlobalDetailsDataGet  36,'ARH'
* PURPOSE	: For get the LocationTransfer records 
* REMARKS	: 
* CREATED ON: 25.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_GlobalDetailsDataGet]
(
	@formId SMALLINT,
	@palletMasterId NUMERIC(18,0),
	@itemName NVARCHAR(100)='',
	@distinct int = 0,
	@companyMasterId NUMERIC(18,0),
	@branchGodownMasterId NUMERIC(18,0),
	@usermasterid NUMERIC(18,0)=0,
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
		PalletMasterId numeric(18,0),
		LocationMasterId numeric(18,0),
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

		Insert Into #tmpPallet
		SELECT 
			0 AS PalletMasterId,
			0 AS LocationMasterId,
			 V.DivisionMasterId
			,V.ItemMasterId
			,0 AS ToItemMasterId
			,V.AllowableQuantity AS PendingQuantity
			,V.AllowableQuantity AS Quantity
			,V.Unit
			,V.BatchNo
			,V.BatchNo AS InwardBatchNo
			,0 AS DocumentDetailsId 
			,'' AS DocumentType
			,V.UniqueBatchDetailsStockId AS ReferanceBatchDetailsStockId
			,Replace(V.TableName,'BatchDetails','') AS ReferanceType	
		From Munim003..CMView_StockInwardBatchDetails V
		Left Join (		
						Select ReferanceBatchDetailsStockId as ReferenceId,ReferanceType+'BatchDetails' as ReferanceType From StockReceiptDetails 
						Union All 
						Select ReferanceBatchDetailsStockId as ReferenceId,ReferanceType+'BatchDetails' as ReferanceType From PalletTransferDetails Where DocumentType='' --Change by Nitin 190923
						Union All
						Select ReferanceBatchDetailsStockId as ReferenceId,ReferanceType+'BatchDetails' as ReferanceType From ItemConvertDetails where TransactionType='I'
						
				  ) as X on V.TableName=X.ReferanceType and V.UniqueBatchDetailsStockId=X.ReferenceId
		where V.AllowableQuantity > 0 
		--AND V.TableName Not In ('StockReceiptBatchDetails')
		AND V.CompanyMasterId = @companyMasterId
		AND V.BranchGodownMasterId = @branchGodownMasterId
		AND V.ItemCode Like 'FG%' 
		AND ((case when v.productcode<>''  then ( '(' + v.ProductCode+ ') ' + v.ItemName) else v.ItemName end) like  Replace(@itemName,'''','')  OR ItemCode like Replace(@itemName,'''','') )
		AND X.ReferenceId Is Null
		AND V.BatchNo like Replace(@batchno,'''','') 
		
		Set @sqlQuery = '
						SELECT 
							 T.DivisionMasterId
							,T.ItemMasterId
							,ToItemMasterId
							,IM.ItemName
							,IM.ItemCode
							,'''' As ToItemName
							,Quantity
							,PendingQuantity
							,T.Unit
							,T.BatchNo
							,InwardBatchNo
							,DocumentDetailsId
							,DocumentType
							,ReferanceBatchDetailsStockId
							,ReferanceType
							,DM.DivisionName
							FROM #tmpPallet T
							INNER JOIN Munim003..ItemMaster IM
							ON T.ItemMasterId = IM.ItemMasterId
							AND ((case when im.productcode<>''''  then ( ''('' + im.ProductCode+ '') '' + im.ItemName) else im.ItemName end) like  '+ @itemName +' OR IM.ItemCode like  '+ @itemName +')
							AND (T.BatchNo LIKE '+ @batchno +' OR T.BatchNo LIKE '+ @batchno +')
							INNER JOIN Munim003..DivisionMaster DM
							ON T.DivisionMasterId = DM.DivisionMasterId
						'
		
		EXEC (@sqlQuery)
		

	END
	ELSE
		BEGIN	

		
			INSERT INTO #tmpPallet
			SELECT SRD.PalletMasterId,SRD.LocationMasterId,SRD.DivisionMasterId,SRD.ItemMasterId,0 AS ToItemMasterId,
			SRD.PendingQuantity,SRD.PendingQuantity  AS Quantity,SRD.Unit,SRD.BatchNo,SRD.BatchNo AS InwardBatchNo,
			SRD.StockReceiptDetailsId,'StockReceipt' AS DocumentType,
			SRD.ReferanceBatchDetailsStockId,SRD.ReferanceType		
			FROM StockReceipt SR
			INNER JOIN StockReceiptDetails SRD
			ON SRD.StockReceiptId = SR.StockReceiptId 
			AND (SRD.PalletMasterId = @palletMasterId  OR 1 = (Case when @palletMasterId=0 then 1 Else 0 End))   -- DETAIL COMPARE
			AND SRD.PendingQuantity > 0
			AND SR.CompanyMasterId = @companyMasterId
			AND SR.BranchGodownMasterId = @branchGodownMasterId
			AND (SR.DocumentDate <= @fromdate OR 1 = (CASE WHEN @fromdate = '' THEN 1 ELSE 0 END))
			AND(SRD.ReferanceType = 'ProdRecAtJobWorker' OR 1=(Case when @formId=16 then 0 Else 1 End))
			AND(SRD.ReferanceType != 'ProdRecAtJobWorker' OR 1=(Case when @formId=11 then 0 Else 1 End))
			
			INSERT INTO #tmpPallet
			SELECT LT.PalletMasterId,LT.ToLocationMasterId,LTD.DivisionMasterId,LTD.ItemMasterId,0 AS ToItemMasterId,
			LTD.PendingQuantity,LTD.PendingQuantity AS Quantity,LTD.Unit,LTD.BatchNo,LTD.BatchNo AS InwardBatchNo,
			LTD.LocationTransferDetailsId,'LocationTransfer' AS DocumentType, 
			LTD.ReferanceBatchDetailsStockId,LTD.ReferanceType
			FROM LocationTransfer LT
			INNER JOIN LocationTransferDetails LTD
			ON LT.LocationTransferId = LTD.LocationTransferId 
			AND (LT.PalletMasterId = @palletMasterId  OR 1 = (Case when @palletMasterId=0 then 1 Else 0 End))
			AND LTD.PendingQuantity > 0
			AND LT.CompanyMasterId = @companyMasterId
			AND LT.BranchGodownMasterId = @branchGodownMasterId
			AND (LT.DocumentDate <= @fromdate OR 1 = (CASE WHEN @fromdate = '' THEN 1 ELSE 0 END))
			AND(LTD.ReferanceType = 'ProdRecAtJobWorker' OR 1=(Case when @formId=16 then 0 Else 1 End))
			AND(LTD.ReferanceType != 'ProdRecAtJobWorker' OR 1=(Case when @formId=11 then 0 Else 1 End))

			INSERT INTO #tmpPallet
			SELECT PT.ToPalletMasterId,PT.ToLocationMasterId,PTD.DivisionMasterId,PTD.ItemMasterId,0 AS ToItemMasterId,
			PTD.PendingQuantity,PTD.PendingQuantity AS Quantity,PTD.Unit,PTD.BatchNo,PTD.BatchNo AS InwardBatchNo,
			PTD.PalletTransferDetailsId,'PalletTransfer' AS DocumentType, 
			PTD.ReferanceBatchDetailsStockId,PTD.ReferanceType
			FROM PalletTransfer PT
			INNER JOIN PalletTransferDetails PTD
			ON PTD.PalletTransferId = PT.PalletTransferId 
			AND (PT.ToPalletMasterId = @palletMasterId  OR 1 = (Case when @palletMasterId=0 then 1 Else 0 End))  
			AND PTD.PendingQuantity > 0
			AND PT.CompanyMasterId = @companyMasterId
			AND PT.BranchGodownMasterId = @branchGodownMasterId
			AND (PT.DocumentDate <= @fromdate OR 1 = (CASE WHEN @fromdate = '' THEN 1 ELSE 0 END))
			AND(PTD.ReferanceType = 'ProdRecAtJobWorker' OR 1=(Case when @formId=16 then 0 Else 1 End))
			AND(PTD.ReferanceType != 'ProdRecAtJobWorker' OR 1=(Case when @formId=11 then 0 Else 1 End))

			INSERT INTO #tmpPallet
			SELECT ICD3.ToPalletMasterId,ICD3.ToLocationMasterId,ICD3.DivisionMasterId,ICD3.ItemMasterId,0 AS ToItemMasterId,
			ICD3.PendingQuantity,ICD3.PendingQuantity AS Quantity,ICD3.Unit,ICD3.BatchNo,ICD3.BatchNo AS InwardBatchNo,
			ICD3.ItemConvertDetailsId AS DocumentDetailsId,'ItemConvert' AS DocumentType,  
			ICD3.ReferanceBatchDetailsStockId,ICD3.ReferanceType	
			FROM ItemConvert IC
			INNER JOIN ItemConvertDetails ICD3 on IC.ItemConvertId=ICD3.ItemConvertId AND ICD3.Transactiontype='I'			
			WHERE ICD3.PendingQuantity > 0 
			AND (ICD3.ToPalletMasterId = @palletMasterId  OR 1 = (Case when @palletMasterId=0 then 1 Else 0 End))
			AND IC.CompanyMasterId = @companyMasterId
			AND IC.BranchGodownMasterId = @branchGodownMasterId
			AND (IC.DocumentDate <= @fromdate OR 1 = (CASE WHEN @fromdate = '' THEN 1 ELSE 0 END))
			AND(ICD3.ReferanceType = 'ProdRecAtJobWorker' OR 1=(Case when @formId=16 then 0 Else 1 End))
			AND(ICD3.ReferanceType != 'ProdRecAtJobWorker' OR 1=(Case when @formId=11 then 0 Else 1 End))

			INSERT INTO #tmpPallet
			SELECT SRD.PalletMasterId,SRD.LocationMasterId,SRD.DivisionMasterId,SRD.ItemMasterId,0 AS ToItemMasterId,
			SRD.PendingQuantity,SRD.PendingQuantity  AS Quantity,SRD.Unit,SRD.BatchNo,SRD.BatchNo AS InwardBatchNo,
			SRD.ProdRecAtJobWorkerDetailsId,'ProdRecAtJobWorker' AS DocumentType,
			SRD.ReferanceBatchDetailsStockId,SRD.ReferanceType		
			FROM ProdRecAtJobWorker SR
			INNER JOIN ProdRecAtJobWorkerDetails SRD
			ON SRD.ProdRecAtJobWorkerId = SR.ProdRecAtJobWorkerId 
			AND (SRD.PalletMasterId = @palletMasterId  OR 1 = (Case when @palletMasterId=0 then 1 Else 0 End))  -- DETAIL TABLE COMPARE
			AND SRD.PendingQuantity > 0
			AND SR.CompanyMasterId = @companyMasterId
			AND SR.BranchGodownMasterId = @branchGodownMasterId
			AND (SR.DocumentDate <= @fromdate OR 1 = (CASE WHEN @fromdate = '' THEN 1 ELSE 0 END))
			AND(SRD.ReferanceType = 'ProdRecAtJobWorker' OR 1=(Case when @formId=16 then 0 Else 1 End))
			AND(SRD.ReferanceType != 'ProdRecAtJobWorker' OR 1=(Case when @formId=11 then 0 Else 1 End))

			INSERT INTO #tmpPallet
			SELECT ICD3.ToPalletMasterId,ICD3.ToLocationMasterId,ICD3.DivisionMasterId,ICD3.ItemMasterId,0 AS ToItemMasterId,
			ICD3.PendingQuantity,ICD3.PendingQuantity AS Quantity,ICD3.Unit,ICD3.BatchNo,ICD3.BatchNo AS InwardBatchNo,
			ICD3.ParentItemConvertProdRecAtJobWorkerDetailsId AS DocumentDetailsId,'ItemConvertProdRecAtJobWorker' AS DocumentType,  
			ICD3.ReferanceBatchDetailsStockId,ICD3.ReferanceType	
			FROM ItemConvertProdRecAtJobWorker IC
			INNER JOIN ItemConvertProdRecAtJobWorkerDetails ICD3 on IC.ItemConvertProdRecAtJobWorkerId=ICD3.ItemConvertProdRecAtJobWorkerId 
			AND ICD3.Transactiontype='I'			
			WHERE ICD3.PendingQuantity > 0 
			AND (ICD3.ToPalletMasterId = @palletMasterId  OR 1 = (Case when @palletMasterId=0 then 1 Else 0 End))
			AND IC.CompanyMasterId = @companyMasterId
			AND IC.BranchGodownMasterId = @branchGodownMasterId
			AND (IC.DocumentDate <= @fromdate OR 1 = (CASE WHEN @fromdate = '' THEN 1 ELSE 0 END))
			AND(ICD3.ReferanceType = 'ProdRecAtJobWorker' OR 1=(Case when @formId=16 then 0 Else 1 End))
			AND(ICD3.ReferanceType != 'ProdRecAtJobWorker' OR 1=(Case when @formId=11 then 0 Else 1 End))
				
			IF @distinct = 0 
				Begin
					Set @sqlQuery = '
						Select LM.LocationName,PM.PalletName,T.PalletMasterId,T.LocationMasterId,T.DivisionMasterId,DM.DivisionName,T.ItemMasterId,ToItemMasterId,
						(case when im.productcode<>''''  then ( ''('' + im.ProductCode+ '') '' + im.ItemName) else im.ItemName end) ItemName
						,IM.ItemCode,'''' As ToItemName,
						Quantity,PendingQuantity,T.Unit,T.BatchNo,InwardBatchNo,
						DocumentDetailsId,DocumentType,
						ReferanceBatchDetailsStockId,ReferanceType
						From #tmpPallet T
						INNER JOIN Munim003..ItemMaster IM
							ON T.ItemMasterId = IM.ItemMasterId
							AND ((case when im.productcode<>''''  then ( ''('' + im.ProductCode+ '') '' + im.ItemName) else im.ItemName end) like  '+ @itemName +' OR IM.ItemCode like  '+ @itemName +')
							AND (T.BatchNo LIKE '+ @batchno +' OR T.BatchNo LIKE '+ @batchno +')
						INNER JOIN Munim003..DivisionMaster DM
						ON T.DivisionMasterId = DM.DivisionMasterId
						INNER JOIN LocationMaster LM
						ON T.LocationMasterId = LM.LocationMasterId
						INNER JOIN PalletMaster PM
						ON T.PalletMasterId = PM.PalletMasterId
						'
					END
			Else
				Set @sqlQuery = '
				Select Distinct T.ItemMasterId
				,(case when im.productcode<>''''  then ( ''('' + im.ProductCode+ '') '' + im.ItemName) else im.ItemName end) ItemName
				,IM.ItemCode
				From #tmpPallet T
				INNER JOIN Munim003..ItemMaster IM
					ON T.ItemMasterId = IM.ItemMasterId
					AND ((case when im.productcode<>''''  then ( ''('' + im.ProductCode+ '') '' + im.ItemName) else im.ItemName end) LIKE '+ @itemName +' OR IM.ItemCode LIKE '+ @itemName +')
					AND (T.BatchNo LIKE '+ @batchno +' OR T.BatchNo LIKE '+ @batchno +')
				'
			
			EXEC (@sqlQuery)

		END


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO