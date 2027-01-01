IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MaterialLoadingAdviceDetailsDataGet')
BEGIN
	
	DROP PROCEDURE WMS_MaterialLoadingAdviceDetailsDataGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_MaterialLoadingAdviceDetailsDataGet  8058,' ','2023-01-01','2023-07-30',37,'',7290,0,'',10053
* PURPOSE	: For get the MaterialLoading records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_MaterialLoadingAdviceDetailsDataGet]
(
	@accountMasterId NUMERIC(18,0),
	@docNo VARCHAR(100),
	@fromDate DATE='2023-04-01',
	@toDate DATE='2023-04-30',
	@palletMasterId NUMERIC(18,0),
	@batchno VARCHAR(30),
	@itemMasterId NUMERIC(18,0),
	@referanceBatchDetailsStockId NUMERIC(18,0),
	@referanceType VARCHAR(100),
	@materialLoadingId NUMERIC(18,0),
	@materialLoadingDetailsId NUMERIC(18,0),
	@categoryMasterId NUMERIC(18,0)
)
WITH ENCRYPTION
AS

BEGIN
	
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @sqlString NVARCHAR(max) =''
	Declare @PalletName varchar (100)
		
	IF @materialLoadingDetailsId > 0
	BEGIN
		SELECT TOP 1 @fromDate = SA.DocumentDate,@toDate = SA.DocumentDate,@materialLoadingId = MaterialLoadingId  
		FROM Munim003..SalesAdvice sa
		inner join Munim003..salesAdviceDetailsCalculation sdc
		on sa.salesadviceid = sdc.SalesAdviceId
		INNER JOIN MaterialLoadingDetails MLD
		ON SDC.SalesAdviceDetailsCalculationId = MLD.SalesAdviceDetailsCalculationId
		WHERE MLD.MaterialLoadingDetailsId = @materialLoadingDetailsId
	END
	
	Select @PalletName=PalletName From PalletMaster Where PalletMasterId=@palletMasterId
	
	
	IF @batchno = ''
	BEGIN
		SET @batchno = '%'
	END
		
		CREATE TABLE #tmp
		(
			Id INT NOT NULL IDENTITY(1,1),
			ItemMasterId NUMERIC(18,0),
			BatchNo VARCHAR(30),
			PendingQuantity NUMERIC(18,0),
			ReferanceBatchDetailsStockId NUMERIC(18,0),
			ReferanceType VARCHAR(100),
			PalletMasterId NUMERIC(18,0),
			LocationMasterId NUMERIC(18,0),
			PalletName VARCHAR(100),
			LocationName VARCHAR(100),
			DocumentDetailsId NUMERIC(18,0),
			DocumentType VARCHAR(100),
			DivisionMasterId NUMERIC(18,0)
		)

		INSERT INTO #tmp  
		SELECT SRD.ItemMasterId,SRD.BatchNo ,SRD.PendingQuantity 
		AS Quantity
		,SRD.ReferanceBatchDetailsStockId,SRD.ReferanceType,SRD.PalletMasterId,SRD.LocationMasterId,'',''
		,StockReceiptDetailsId,'StockReceipt',SR.DivisionMasterId
		FROM StockReceipt SR
		INNER JOIN StockReceiptDetails SRD
		ON SRD.StockReceiptId = SR.StockReceiptId 
		AND (SRD.PalletMasterId = @palletMasterId or 1=(Case when @palletMasterId=0 then 1 Else 0 End)) AND SRD.PendingQuantity > 0 AND BatchNo LIKE @batchno
		AND ItemMasterId = @itemMasterId --AND ReferanceBatchDetailsStockId = @referanceBatchDetailsStockId AND ReferanceType = @referanceType
		
		INSERT INTO #tmp  
		SELECT LTD.ItemMasterId,
		LTD.BatchNo ,LTD.PendingQuantity 
		AS Quantity
		,LTD.ReferanceBatchDetailsStockId,LTD.ReferanceType,LT.PalletMasterId,LT.ToLocationMasterId,'',''
		,LocationTransferDetailsId,'LocationTransfer',LTD.DivisionMasterId
		FROM LocationTransfer LT
		INNER JOIN LocationTransferDetails LTD
		ON LT.LocationTransferId = LTD.LocationTransferId 		
		AND (LT.PalletMasterId = @palletMasterId or 1=(Case when @palletMasterId=0 then 1 Else 0 End))  AND LTD.PendingQuantity > 0 AND BatchNo LIKE @batchno
		AND ItemMasterId = @itemMasterId --AND ReferanceBatchDetailsStockId = @referanceBatchDetailsStockId AND ReferanceType = @referanceType

		INSERT INTO #tmp  
		SELECT PTD.ItemMasterId,
		PTD.BatchNo,PTD.PendingQuantity 
		AS Quantity
		,PTD.ReferanceBatchDetailsStockId,PTD.ReferanceType,PT.ToPalletMasterId,PT.ToLocationMasterId,'',''
		,PalletTransferDetailsId,'PalletTransfer',PTD.DivisionMasterId
		FROM PalletTransfer PT
		INNER JOIN PalletTransferDetails PTD
		ON PTD.PalletTransferId = PT.PalletTransferId 		
		AND (PT.ToPalletMasterId = @palletMasterId or 1=(Case when @palletMasterId=0 then 1 Else 0 End))  AND PTD.PendingQuantity > 0 AND BatchNo LIKE @batchno
		AND ItemMasterId = @itemMasterId --AND ReferanceBatchDetailsStockId = @referanceBatchDetailsStockId AND ReferanceType = @referanceType

		INSERT INTO #tmp  
		SELECT  ICD.ItemMasterId,ICD.BatchNo,ICD.PendingQuantity  
		AS Quantity,
		ICD.ReferanceBatchDetailsStockId,ICD.ReferanceType,ICD.ToPalletMasterId,ICD.ToLocationMasterId,'',''
		,ItemConvertDetailsId,'ItemConvert',ICD.DivisionMasterId
		FROM ItemConvert IC
		INNER JOIN ItemConvertDetails  ICD 
		ON IC.ItemConvertId = ICD.ItemConvertId
		AND ItemMasterId = @itemMasterId AND PendingQuantity > 0  AND BatchNo LIKE @batchno
		AND (ICD.ToPalletMasterId = @palletMasterId or 1=(Case when @palletMasterId=0 then 1 Else 0 End)) 
		AND ICD.Transactiontype='I'	
		AND ICD.PendingQuantity > 0   
		
		INSERT INTO #tmp
		SELECT SRD.ItemMasterId,SRD.BatchNo ,SRD.PendingQuantity AS Quantity
		,SRD.ReferanceBatchDetailsStockId,SRD.ReferanceType,SRD.PalletMasterId,SRD.LocationMasterId,'',''
		,ProdRecAtJobWorkerDetailsId,'ProdRecAtJobWorker',SR.DivisionMasterId
		FROM ProdRecAtJobWorker SR
		INNER JOIN ProdRecAtJobWorkerDetails SRD
		ON SRD.ProdRecAtJobWorkerId = SR.ProdRecAtJobWorkerId
		AND (SRD.PalletMasterId = @palletMasterId or 1=(Case when @palletMasterId=0 then 1 Else 0 End)) AND SRD.PendingQuantity > 0 AND BatchNo LIKE @batchno
		AND ItemMasterId = @itemMasterId --AND ReferanceBatchDetailsStockId = @referanceBatchDetailsStockId AND ReferanceType = @referanceType
		
		INSERT INTO #tmp
		SELECT ICD.ItemMasterId,ICD.BatchNo,ICD.PendingQuantity AS Quantity,
		ICD.ReferanceBatchDetailsStockId,ICD.ReferanceType,ICD.ToPalletMasterId,ICD.ToLocationMasterId,'',''
		,ItemConvertProdRecAtJobWorkerDetailsId,'ItemConvertProdRecAtJobWorker',ICD.DivisionMasterId
		FROM ItemConvertProdRecAtJobWorker IC
		INNER JOIN ItemConvertProdRecAtJobWorkerDetails ICD on IC.ItemConvertProdRecAtJobWorkerId=ICD.ItemConvertProdRecAtJobWorkerId 
		AND ItemMasterId = @itemMasterId AND PendingQuantity > 0  AND BatchNo LIKE @batchno
		AND (ICD.ToPalletMasterId = @palletMasterId or 1=(Case when @palletMasterId=0 then 1 Else 0 End)) 
		AND ICD.Transactiontype='I'	
		AND ICD.PendingQuantity > 0 


		--SELECT * FROM #tmp
		INSERT INTO #tmp(ItemMasterId,BatchNo,PendingQuantity,ReferanceBatchDetailsStockId,ReferanceType
		,PalletMasterId,LocationMasterId,DocumentDetailsId,DocumentType,DivisionMasterId)  
		SELECT PD.ItemMasterId,PD.BatchNo ,0 AS Quantity
		,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId
		FROM 
		MaterialLoadingDetailsPalletLink P
		INNER JOIN StockReceiptDetails PD
		ON P.DocumentDetailsId = PD.StockReceiptDetailsId 
		AND P.DocumentType = 'StockReceipt'
		AND P.MaterialLoadingId  = @materialLoadingId AND PD.PendingQuantity = 0
		AND PD.ItemMasterId = @itemMasterId
		AND (P.PalletMasterId = @palletMasterId OR @palletMasterId = 0)
		AND PD.BatchNo LIKE @batchno
		GROUP BY PD.ItemMasterId,PD.BatchNo,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId

		--SELECT * FROM #tmp

		INSERT INTO #tmp(ItemMasterId,BatchNo,PendingQuantity,ReferanceBatchDetailsStockId,ReferanceType
		,PalletMasterId,LocationMasterId,DocumentDetailsId,DocumentType,DivisionMasterId)  
		SELECT PD.ItemMasterId,PD.BatchNo ,0 AS Quantity
		,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId
		FROM 
		MaterialLoadingDetailsPalletLink P
		INNER JOIN LocationTransferDetails PD
		ON P.DocumentDetailsId = PD.LocationTransferDetailsId 
		AND P.DocumentType = 'LocationTransfer'
		AND P.MaterialLoadingId  = @materialLoadingId AND PD.PendingQuantity = 0
		AND PD.ItemMasterId = @itemMasterId
		AND (P.PalletMasterId = @palletMasterId OR @palletMasterId = 0)
		AND PD.BatchNo LIKE @batchno
		GROUP BY PD.ItemMasterId,PD.BatchNo,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId

		INSERT INTO #tmp(ItemMasterId,BatchNo,PendingQuantity,ReferanceBatchDetailsStockId,ReferanceType
		,PalletMasterId,LocationMasterId,DocumentDetailsId,DocumentType,DivisionMasterId)    
		SELECT PD.ItemMasterId,PD.BatchNo,0 AS Quantity
		,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId
		FROM 
		MaterialLoadingDetailsPalletLink P
		INNER JOIN PalletTransferDetails PD
		ON P.DocumentDetailsId = PD.PalletTransferDetailsId 
		AND P.DocumentType = 'PalletTransfer'
		AND P.MaterialLoadingId  = @materialLoadingId AND PD.PendingQuantity = 0
		AND PD.ItemMasterId = @itemMasterId
		AND (P.PalletMasterId = @palletMasterId OR @palletMasterId = 0)
		AND PD.BatchNo LIKE @batchno
		GROUP BY PD.ItemMasterId,PD.BatchNo,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId

		INSERT INTO #tmp(ItemMasterId,BatchNo,PendingQuantity,ReferanceBatchDetailsStockId,ReferanceType
		,PalletMasterId,LocationMasterId,DocumentDetailsId,DocumentType,DivisionMasterId)  
		SELECT PD.ItemMasterId,PD.BatchNo,0 AS Quantity
		,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId
		FROM 
		MaterialLoadingDetailsPalletLink P
		INNER JOIN ItemConvertDetails PD
		ON P.DocumentDetailsId = PD.ItemConvertDetailsId 
		AND P.DocumentType = 'ItemConvert'  AND PD.Transactiontype = 'I'
		AND P.MaterialLoadingId  = @materialLoadingId AND PD.PendingQuantity = 0
		AND PD.ItemMasterId = @itemMasterId
		AND (P.PalletMasterId = @palletMasterId OR @palletMasterId = 0)
		AND PD.BatchNo LIKE @batchno
		GROUP BY PD.ItemMasterId,PD.BatchNo,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId

		INSERT INTO #tmp(ItemMasterId,BatchNo,PendingQuantity,ReferanceBatchDetailsStockId,ReferanceType
		,PalletMasterId,LocationMasterId,DocumentDetailsId,DocumentType,DivisionMasterId)  
		SELECT PD.ItemMasterId,PD.BatchNo ,0 AS Quantity
		,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId
		FROM 
		MaterialLoadingDetailsPalletLink P
		INNER JOIN ProdRecAtJobWorkerDetails PD
		ON P.DocumentDetailsId = PD.ProdRecAtJobWorkerDetailsId 
		AND P.DocumentType = 'ProdRecAtJobWorker'
		AND P.MaterialLoadingId  = @materialLoadingId AND PD.PendingQuantity = 0
		AND PD.ItemMasterId = @itemMasterId
		AND (P.PalletMasterId = @palletMasterId OR @palletMasterId = 0)
		AND PD.BatchNo LIKE @batchno
		GROUP BY PD.ItemMasterId,PD.BatchNo,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId


		INSERT INTO #tmp(ItemMasterId,BatchNo,PendingQuantity,ReferanceBatchDetailsStockId,ReferanceType
		,PalletMasterId,LocationMasterId,DocumentDetailsId,DocumentType,DivisionMasterId)  
		SELECT PD.ItemMasterId,PD.BatchNo,0 AS Quantity
		,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId
		FROM 
		MaterialLoadingDetailsPalletLink P
		INNER JOIN ItemConvertProdRecAtJobWorkerDetails PD
		ON P.DocumentDetailsId = PD.ItemConvertProdRecAtJobWorkerDetailsId 
		AND P.DocumentType = 'ItemConvertProdRecAtJobWorker'  AND PD.Transactiontype = 'I'
		AND P.MaterialLoadingId  = @materialLoadingId AND PD.PendingQuantity = 0
		AND PD.ItemMasterId = @itemMasterId
		AND (P.PalletMasterId = @palletMasterId OR @palletMasterId = 0)
		AND PD.BatchNo LIKE @batchno
		GROUP BY PD.ItemMasterId,PD.BatchNo,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId

		--SELECT * FROM #tmp

		UPDATE #tmp SET 
		PalletName = T2.PalletName,
		LocationName =	T2.LocationName
		FROM #tmp T1
		INNER JOIN(
		SELECT P.PalletName,L.LocationName,Id FROM #tmp T 
		LEFT JOIN PalletMaster P
		ON T.PalletMasterId = P.PalletMasterId
		LEFT JOIN LocationMaster L
		ON T.LocationMasterId = L.LocationMasterId
		) AS T2
		ON T1.Id = t2.Id
	
		SET @sqlString = 		
		'SELECT
		S.SalesAdviceId,
		SD.SalesAdviceDetailsId,
		SDC.SalesAdviceDetailsCalculationId,		
		CategoryName + '' / '' + CONVERT(VARCHAR(18),S.DocumentNo) AS AdviceNo,
		CONVERT(VARCHAR,S.DocumentDate, 105) AS AdviceDate,
		I.ItemCode + '' - '' + I.ItemName AS ItemName,
		SD.ItemMasterId,
		SDC.BatchNo,
		CURDOC.TotalDocQty - (ISNULL(MLDPL.LodingQty,0) + ISNULL(MLDPL.BreakageQty,0)) AS AllotedQty,
		T.PendingQuantity + CURDOC.TotalDocQty AS PendingQty, -----wms pending	
		CASE WHEN '+ CONVERT(VARCHAR(18),@materialLoadingDetailsId) +' > 0 
			THEN ((SDC.Quantity-SDC.CancelledQuantity)- ISNULL(TEMQTY.SavedLoadingQty,0) + ISNULL(TEMQTY.CurrDocSavedLoadingQty,0)) 
			WHEN '+ CONVERT(VARCHAR(18),@materialLoadingId) +' > 0 
			THEN ((SDC.Quantity-SDC.CancelledQuantity)- ISNULL(TEMQTY.SavedLoadingQty,0) + ISNULL(TEMQTY.CurrDocSavedQty,0)) 		
			ELSE (SDC.Quantity-SDC.CancelledQuantity)- ISNULL(TEMQTY.SavedLoadingQty,0) 
		END AS AdviceQty, -----munim pending
		CASE WHEN SDC.SalesAdviceDetailsCalculationId = ISNULL(MLDPL.SalesAdviceDetailsCalculationId,0) AND '+ CONVERT(VARCHAR(18),@materialLoadingId) +' > 0
			THEN ISNULL(MLDPL.LodingQty,0)
			ELSE 0 END AS LodingQty,
		CASE WHEN SDC.SalesAdviceDetailsCalculationId = ISNULL(MLDPL.SalesAdviceDetailsCalculationId,0) AND '+ CONVERT(VARCHAR(18),@materialLoadingId) +' > 0
			THEN ISNULL(MLDPL.BreakageQty,0) 
			ELSE 0 END AS BreakageQty,
		CASE WHEN T.PendingQuantity < SDC.PendingQuantity THEN T.PendingQuantity ELSE ((SDC.Quantity-SDC.CancelledQuantity) - ISNULL(TEMQTY.SavedLoadingQty,0)) END AS ValidQty,-- NOT USED
		T.PalletName,
		T.LocationName,
		T.PalletMasterId,
		T.LocationMasterId,
		T.DocumentDetailsId,
		T.DocumentType,
		T.DivisionMasterId, 
		REPLACE(SDC.TableName,''BatchDetails'','''') AS ReferanceType,
		SDC.ReferenceId AS ReferanceBatchDetailsStockId,
		ISNULL(MLDPL.MaterialLoadingDetailsPalletLinkId,0) AS MaterialLoadingDetailsPalletLinkId,
		ISNULL(MLDPL.MaterialLoadingDetailsId,0) AS MaterialLoadingDetailsId,
		ISNULL(MLDPL.MaterialLoadingId,0) AS MaterialLoadingId,
		(ISNULL(MLDPL.LodingQty,0) + ISNULL(MLDPL.BreakageQty,0) ) AS PreQuantity
		FROM Munim003..SalesAdvice S
		INNER JOIN  Munim003..SalesAdviceDetails SD
		ON S.SalesAdviceId = SD.SalesAdviceId'
		IF @accountMasterId > 0
		BEGIN
			SET @sqlString =  @sqlString + ' AND PartyAccountMasterId = ' + CONVERT(VARCHAR(18),@accountMasterId) + ''
		END
		IF LEN(@docNo) > 0
		BEGIN
			SET @sqlString =  @sqlString + ' AND DocumentNo = ''' + @docNo + ''''
		END
		IF @categoryMasterId > 0
		BEGIN
			SET @sqlString =  @sqlString + ' AND S.CategoryMasterId = ' + CONVERT(VARCHAR(18),@categoryMasterId) + ''
		END
		SET @sqlString =  @sqlString + '
		AND S.DocumentDate >=''' + CONVERT(VARCHAR(18),@Fromdate) + ''' 
		AND S.DocumentDate <=''' + CONVERT(VARCHAR(18),@todate) + '''
		AND ItemMasterId = '+ CONVERT(VARCHAR(18),@itemMasterId) +'		
		INNER JOIN Munim003..SalesAdviceDetailsCalculation SDC
		ON SD.SalesAdviceDetailsId = SDC.SalesAdviceDetailsId 
		LEFT JOIN (
					SELECT 
					 SalesAdviceDetailsCalculationId
					,SUM(LodingQty + BreakageQty) AS SavedQty
					,SUM(LodingQty) as SavedLoadingQty
					,SUM(CASE WHEN MaterialLoadingId='+ CONVERT(VARCHAR(18),@materialLoadingId) +' THEN (LodingQty) ELSE 0 END) AS CurrDocSavedQty
					,SUM(CASE WHEN MaterialLoadingdetailsId='+ CONVERT(VARCHAR(18),@materialLoadingDetailsId) +' THEN LodingQty ELSE 0 END) AS CurrDocSavedLoadingQty
					FROM MaterialLoadingdetails					 
					GROUP BY SalesAdviceDetailsCalculationId
				  ) AS TEMQTY ON TEMQTY.SalesAdviceDetailsCalculationId = SDC.SalesAdviceDetailsCalculationId 
		AND SDC.ReferenceId > 0 --AND SDC.PendingQuantity > 0
		INNER JOIN #tmp T ON SDC.ReferenceId = T.ReferanceBatchDetailsStockId 
		AND REPLACE(SDC.TableName,''BatchDetails'','''') COLLATE DATABASE_DEFAULT = T.ReferanceType COLLATE DATABASE_DEFAULT
		--ON SD.ItemMasterId = T.ItemMasterId AND T.BatchNo = SDC.BatchNo
		OUTER APPLY (
			SELECT ISNULL(SUM(ISNULL(LodingQty,0) + ISNULL(BreakageQty,0)), 0) AS TotalDocQty
			FROM MaterialLoadingDetailsPalletLink
			WHERE DocumentDetailsId = T.DocumentDetailsId
			AND DocumentType COLLATE DATABASE_DEFAULT = T.DocumentType COLLATE DATABASE_DEFAULT
			AND MaterialLoadingId = '+ CONVERT(VARCHAR(18),@materialLoadingId) +'
		) AS CURDOC
		LEFT JOIN(
			SELECT 
				MAX(MLDPL.MaterialLoadingDetailsPalletLinkId) AS MaterialLoadingDetailsPalletLinkId,
				MAX(MLDPL.MaterialLoadingDetailsId) AS MaterialLoadingDetailsId,
				MAX(MLDPL.MaterialLoadingId) AS MaterialLoadingId,
				MLD.SalesAdviceDetailsCalculationId,
				MLDPL.DocumentDetailsId,
				MLDPL.DocumentType,
				SUM(ISNULL(MLDPL.LodingQty,0)) AS LodingQty,
				SUM(ISNULL(MLDPL.BreakageQty,0)) AS BreakageQty
				FROM MaterialLoadingDetails MLD
				INNER JOIN MaterialLoadingDetailsPalletLink MLDPL
				ON MLD.MaterialLoadingDetailsId = MLDPL.MaterialLoadingDetailsId
				WHERE MLD.MaterialLoadingId='+ CONVERT(VARCHAR(18),@materialLoadingId) +'
				GROUP BY MLD.SalesAdviceDetailsCalculationId, MLDPL.DocumentDetailsId, MLDPL.DocumentType
		) AS MLDPL
		ON MLDPL.SalesAdviceDetailsCalculationId = SDC.SalesAdviceDetailsCalculationId 
		AND MLDPL.DocumentDetailsId = T.DocumentDetailsId 
		AND MLDPL.DocumentType COLLATE DATABASE_DEFAULT = T.DocumentType COLLATE DATABASE_DEFAULT				
		LEFT JOIN Munim003..CategoryMaster C
		ON S.CategoryMasterId = C.CategoryMasterId
		LEFT JOIN Munim003..DivisionMaster D
		ON S.DivisionMasterId = D.DivisionMasterId
		LEFT JOIN Munim003..ItemMaster I
		ON SD.ItemMasterId = I.ItemMasterId
		WHERE '
		IF @materialLoadingDetailsId > 0
		BEGIN
			SET @sqlString =  @sqlString + ' ((SDC.Quantity-SDC.CancelledQuantity)- ISNULL(TEMQTY.SavedLoadingQty,0) + ISNULL(TEMQTY.CurrDocSavedLoadingQty,0))  > 0 ' 
		END
		ELSE IF  @materialLoadingId > 0
		BEGIN
			SET @sqlString =  @sqlString + ' ((SDC.Quantity-SDC.CancelledQuantity)- ISNULL(TEMQTY.SavedLoadingQty,0) + ISNULL(TEMQTY.CurrDocSavedQty,0))  > 0 ' 
		END
		ELSE 
		BEGIN
			SET @sqlString =  @sqlString + ' ((SDC.Quantity-SDC.CancelledQuantity)- ISNULL(TEMQTY.SavedLoadingQty,0)) > 0 ' 
		END
		SET @sqlString =  @sqlString + ' ORDER BY SDC.SalesAdviceDetailsCalculationId'
		



	
		--PRINT (substring (@sqlString,1,4000))
		--PRINT (substring (@sqlString,4001,8000))
		EXEC (@sqlString)
	

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO