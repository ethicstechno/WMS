USE [WMS]
GO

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
		inner join munim003..salesAdviceDetailsCalculation sdc
		on sa.salesadviceid = sdc.SalesAdviceId
		INNER JOIN MaterialLoadingDetails MLD
		ON SDC.SalesAdviceDetailsCalculationId = MLD.SalesAdviceDetailsCalculationId
		WHERE MLD.MaterialLoadingDetailsId = @materialLoadingDetailsId
	END

	Select @PalletName=PalletName From PalletMaster Where PalletMasterId=@palletMasterId
	
	--exec WMS_MaterialLoadingAdviceDetailsDataGet @accountMasterId=N'15058',@docNo=N'1',@fromDate=N'2023-08-14',@toDate=N'2023-08-15',@palletMasterId=N'0',@batchno=N'',@itemMasterId=N'0',@referanceBatchDetailsStockId=N'0',@referanceType=N'',@materialLoadingDetailsId=N'0'
	
	IF @materialLoadingDetailsId = -1
	BEGIN
	 
			SELECT DISTINCT 1 AS ArrayCount,MLDPL.*,MLD.*,IM.ItemName
			,((SDC.Quantity+SDC.CancelledQuantity)) AS AdviceQty -----munim pending
			--,MLDPL.LodingQty AS AdviceQty	
			,(MLDPL.LodingQty + MLDPL.BreakageQty ) AS PreQuantity
			,PreTable.PendingQuantity + (MLDPL.LodingQty + MLDPL.BreakageQty ) AS ValidQty
			,PreTable.PendingQuantity + (MLDPL.LodingQty + MLDPL.BreakageQty ) AS PendingQty
			,D.DivisionName,SDC.DivisionMasterId,AdviceNo,AdviceDate,PalletName,LocationName
			
			FROM MaterialLoadingDetails MLD
			INNER JOIN MaterialLoadingDetailsPalletLink MLDPL
			ON MLD.MaterialLoadingDetailsId = MLDPL.MaterialLoadingDetailsId
			INNER JOIN PalletMaster P
			ON MLDPL.PalletMasterId = P.PalletMasterId
			INNER JOIN LocationMaster L
			ON MLDPL.LocationMasterId = L.LocationMasterId
			INNER JOIN	Munim003..ItemMaster IM 
			ON MLD.ItemMasterId=IM.ItemMasterId		
			INNER JOIN
			(
				SELECT DISTINCT CategoryName + ' / ' + CONVERT(VARCHAR(18),DocumentNo) AS AdviceNo,
				DocumentNo,DocumentDate AS AdviceDate,S.DivisionMasterId,SalesAdviceDetailsCalculationId
				,ReferenceId,PendingQuantity,Quantity,CancelledQuantity
				FROM  Munim003..SalesAdvice S
				INNER JOIN Munim003..SalesAdviceDetailsCalculation SDC
				ON S.SalesAdviceId = SDC.SalesAdviceId
				LEFT JOIN Munim003..CategoryMaster C
				ON S.CategoryMasterId = C.CategoryMasterId
			)SDC
			ON MLD.SalesAdviceDetailsCalculationId= SDC.SalesAdviceDetailsCalculationId
			INNER JOIN 
			(
				SELECT StockReceiptDetailsId AS DocumentDetailsId,PendingQuantity,'StockReceipt' AS DocumentType 
				FROM StockReceiptDetails
				UNION
				SELECT LocationTransferDetailsId AS DocumentDetailsId,PendingQuantity ,'LocationTransfer' AS DocumentType
				FROM LocationTransferDetails
				UNION
				SELECT PalletTransferDetailsId AS DocumentDetailsId,PendingQuantity,'PalletTransfer' AS DocumentType 
				FROM PalletTransferDetails
				UNION
				SELECT ItemConvertDetailsId AS DocumentDetailsId,PendingQuantity,'ItemConvert' AS DocumentType   
				FROM ItemConvertDetails
			) AS PreTable
			ON PreTable.DocumentDetailsId = MLDPL.DocumentDetailsId AND PreTable.DocumentType = MLDPL.DocumentType
			LEFT JOIN Munim003..DivisionMaster D
			ON MLD.DivisionMasterId = D.DivisionMasterId
			LEFT JOIN 
			(
				SELECT SalesAdviceDetailsCalculationId,SUM(LodingQty + BreakageQty) AS SavedQty
				FROM MaterialLoadingdetails
				GROUP BY SalesAdviceDetailsCalculationId
			) AS TEMQTY ON TEMQTY.SalesAdviceDetailsCalculationId = SDC.SalesAdviceDetailsCalculationId 
			AND SDC.ReferenceId > 0
			WHERE MLD.MaterialLoadingDetailsId = @materialLoadingDetailsId

	END
	ELSE
	BEGIN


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
		SELECT SRD.ItemMasterId,SRD.BatchNo ,SRD.PendingQuantity + ISNULL(MLDPL.LodingQty,0) +  ISNULL(MLDPL.BreakageQty,0) AS Quantity
		,SRD.ReferanceBatchDetailsStockId,SRD.ReferanceType,SR.PalletMasterId,SR.LocationMasterId,'',''
		,StockReceiptDetailsId,'StockReceipt',SR.DivisionMasterId
		FROM StockReceipt SR
		INNER JOIN StockReceiptDetails SRD
		ON SRD.StockReceiptId = SR.StockReceiptId 
		AND (SR.PalletMasterId = @palletMasterId or 1=(Case when @palletMasterId=0 then 1 Else 0 End)) AND SRD.PendingQuantity > 0 AND BatchNo LIKE @batchno
		AND ItemMasterId = @itemMasterId --AND ReferanceBatchDetailsStockId = @referanceBatchDetailsStockId AND ReferanceType = @referanceType
		LEFT JOIN MaterialLoadingDetailsPalletLink MLDPL
		ON SRD.StockReceiptDetailsId = MLDPL.DocumentDetailsId AND MLDPL.DocumentType = 'StockReceipt'
		
		INSERT INTO #tmp  
		SELECT LTD.ItemMasterId,
		LTD.BatchNo ,LTD.PendingQuantity + ISNULL(MLDPL.LodingQty,0) +  ISNULL(MLDPL.BreakageQty,0) AS Quantity
		,LTD.ReferanceBatchDetailsStockId,LTD.ReferanceType,LT.PalletMasterId,LT.ToLocationMasterId,'',''
		,LocationTransferDetailsId,'LocationTransfer',LTD.DivisionMasterId
		FROM LocationTransfer LT
		INNER JOIN LocationTransferDetails LTD
		ON LT.LocationTransferId = LTD.LocationTransferId 		
		AND (LT.PalletMasterId = @palletMasterId or 1=(Case when @palletMasterId=0 then 1 Else 0 End))  AND LTD.PendingQuantity > 0 AND BatchNo LIKE @batchno
		AND ItemMasterId = @itemMasterId --AND ReferanceBatchDetailsStockId = @referanceBatchDetailsStockId AND ReferanceType = @referanceType
		LEFT JOIN MaterialLoadingDetailsPalletLink MLDPL
		ON LTD.LocationTransferDetailsId = MLDPL.DocumentDetailsId AND MLDPL.DocumentType = 'LocationTransfer'

		INSERT INTO #tmp  
		SELECT PTD.ItemMasterId,
		PTD.BatchNo,PTD.PendingQuantity + ISNULL(MLDPL.LodingQty,0) +  ISNULL(MLDPL.BreakageQty,0) AS Quantity
		,PTD.ReferanceBatchDetailsStockId,PTD.ReferanceType,PT.ToPalletMasterId,PT.ToLocationMasterId,'',''
		,PalletTransferDetailsId,'PalletTransfer',PTD.DivisionMasterId
		FROM PalletTransfer PT
		INNER JOIN PalletTransferDetails PTD
		ON PTD.PalletTransferId = PT.PalletTransferId 		
		AND (PT.ToPalletMasterId = @palletMasterId or 1=(Case when @palletMasterId=0 then 1 Else 0 End))  AND PTD.PendingQuantity > 0 AND BatchNo LIKE @batchno
		AND ItemMasterId = @itemMasterId --AND ReferanceBatchDetailsStockId = @referanceBatchDetailsStockId AND ReferanceType = @referanceType
		LEFT JOIN MaterialLoadingDetailsPalletLink MLDPL
		ON PTD.PalletTransferDetailsId = MLDPL.DocumentDetailsId AND MLDPL.DocumentType = 'PalletTransfer'

		INSERT INTO #tmp  
		SELECT  ICD.ItemMasterId,ICD.BatchNo,ICD.PendingQuantity + ISNULL(MLDPL.LodingQty,0) +  ISNULL(MLDPL.BreakageQty,0) AS Quantity,
		ICD.ReferanceBatchDetailsStockId,ICD.ReferanceType,IC.ToPalletMasterId,IC.ToLocationMasterId,'',''
		,ItemConvertDetailsId,'ItemConvert',ICD.DivisionMasterId
		FROM ItemConvert IC
		INNER JOIN ItemConvertDetails  ICD 
		ON IC.ItemConvertId = ICD.ItemConvertId
		LEFT JOIN MaterialLoadingDetailsPalletLink MLDPL
		ON ICD.ItemConvertDetailsId = MLDPL.DocumentDetailsId AND MLDPL.DocumentType = 'ItemConvert'		
		WHERE ParentItemConvertDetailsId > 0
		AND ItemMasterId = @itemMasterId AND PendingQuantity > 0  AND BatchNo LIKE @batchno
		AND (IC.ToPalletMasterId = @palletMasterId or 1=(Case when @palletMasterId=0 then 1 Else 0 End))  --AND ReferanceBatchDetailsStockId = @referanceBatchDetailsStockId AND ReferanceType = @referanceType

		INSERT INTO #tmp(ItemMasterId,BatchNo,PendingQuantity,ReferanceBatchDetailsStockId,ReferanceType
		,PalletMasterId,LocationMasterId,DocumentDetailsId,DocumentType,DivisionMasterId)  
		SELECT PD.ItemMasterId,PD.BatchNo ,SUM(ISNULL(P.LodingQty,0)) +  SUM(ISNULL(P.BreakageQty,0)) AS Quantity
		,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId
		FROM 
		MaterialLoadingDetailsPalletLink P
		INNER JOIN StockReceiptDetails PD
		ON P.DocumentDetailsId = PD.StockReceiptDetailsId 
		AND P.DocumentType = 'StockReceipt'
		WHERE MaterialLoadingId  = @materialLoadingId AND PD.PendingQuantity = 0
		GROUP BY PD.ItemMasterId,PD.BatchNo,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId

		INSERT INTO #tmp(ItemMasterId,BatchNo,PendingQuantity,ReferanceBatchDetailsStockId,ReferanceType
		,PalletMasterId,LocationMasterId,DocumentDetailsId,DocumentType,DivisionMasterId)  
		SELECT PD.ItemMasterId,PD.BatchNo ,SUM(ISNULL(P.LodingQty,0)) +  SUM(ISNULL(P.BreakageQty,0)) AS Quantity
		,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId
		FROM 
		MaterialLoadingDetailsPalletLink P
		INNER JOIN LocationTransferDetails PD
		ON P.DocumentDetailsId = PD.LocationTransferDetailsId 
		AND P.DocumentType = 'LocationTransfer'
		WHERE MaterialLoadingId  = @materialLoadingId AND PD.PendingQuantity = 0
		GROUP BY PD.ItemMasterId,PD.BatchNo,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId

		INSERT INTO #tmp(ItemMasterId,BatchNo,PendingQuantity,ReferanceBatchDetailsStockId,ReferanceType
		,PalletMasterId,LocationMasterId,DocumentDetailsId,DocumentType,DivisionMasterId)    
		SELECT PD.ItemMasterId,PD.BatchNo,SUM(ISNULL(P.LodingQty,0)) +  SUM(ISNULL(P.BreakageQty,0)) AS Quantity
		,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId
		FROM 
		MaterialLoadingDetailsPalletLink P
		INNER JOIN PalletTransferDetails PD
		ON P.DocumentDetailsId = PD.PalletTransferDetailsId 
		AND P.DocumentType = 'PalletTransfer'
		WHERE MaterialLoadingId  = @materialLoadingId AND PD.PendingQuantity = 0
		GROUP BY PD.ItemMasterId,PD.BatchNo,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId

		INSERT INTO #tmp(ItemMasterId,BatchNo,PendingQuantity,ReferanceBatchDetailsStockId,ReferanceType
		,PalletMasterId,LocationMasterId,DocumentDetailsId,DocumentType,DivisionMasterId)  
		SELECT PD.ItemMasterId,PD.BatchNo,SUM(ISNULL(P.LodingQty,0)) +  SUM(ISNULL(P.BreakageQty,0)) AS Quantity
		,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId
		FROM 
		MaterialLoadingDetailsPalletLink P
		INNER JOIN ItemConvertDetails PD
		ON P.DocumentDetailsId = PD.ItemConvertDetailsId 
		AND P.DocumentType = 'ItemConvert'  AND PD.Transactiontype = 'I'
		WHERE MaterialLoadingId  = @materialLoadingId AND PD.PendingQuantity = 0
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
		SDC.SalesAdviceDetailsCalculationId,		
		CategoryName + '' / '' + CONVERT(VARCHAR(18),DocumentNo) AS AdviceNo,
		CONVERT(VARCHAR,DocumentDate, 105) AS AdviceDate,
		I.ItemCode + '' - '' + I.ItemName AS ItemName,
		SD.ItemMasterId,
		SDC.BatchNo,
		CASE WHEN '+ CONVERT(VARCHAR(18),@materialLoadingId) +' > 0 THEN
		ISNULL((
		SELECT SUM(ISNULL(LodingQty,0)) + SUM(ISNULL(BreakageQty,0)) 
		FROM MaterialLoadingDetailsPalletLink WHERE DocumentDetailsId =T.DocumentDetailsId AND  DocumentType = T.DocumentType		
		),0) - (ISNULL(MLDPL.LodingQty,0) + ISNULL(MLDPL.BreakageQty,0))
		ELSE
		0
		END
		AS AllotedQty,
		CASE WHEN '+ CONVERT(VARCHAR(18),@materialLoadingId) +' > 0 THEN
		ISNULL(T.PendingQuantity,0)  
		ELSE
		ISNULL(T.PendingQuantity,0)  - ISNULL((
		SELECT SUM(ISNULL(LodingQty,0)) + SUM(ISNULL(BreakageQty,0)) 
		FROM MaterialLoadingDetailsPalletLink WHERE DocumentDetailsId =T.DocumentDetailsId AND  DocumentType = T.DocumentType		
		),0) - (ISNULL(MLDPL.LodingQty,0) + ISNULL(MLDPL.BreakageQty,0))
		END
		--AS T.PendingQuantity  
		AS PendingQty, -----wms pending
		CASE WHEN  '+ CONVERT(VARCHAR(18),@materialLoadingId) +' > 0 THEN
		((SDC.Quantity+SDC.CancelledQuantity)- ISNULL(SavedQty,0) + TotalLodingQty) 
		ELSE
		((SDC.Quantity+SDC.CancelledQuantity) - ISNULL(SavedQty,0)) 
		END  AS AdviceQty, -----munim pending
		CASE WHEN SDC.SalesAdviceDetailsCalculationId = MLDPL.SalesAdviceDetailsCalculationId AND '+ CONVERT(VARCHAR(18),@materialLoadingId) +' > 0
		THEN ISNULL(MLDPL.LodingQty,0)
		ELSE 0 END AS LodingQty,
		CASE WHEN SDC.SalesAdviceDetailsCalculationId = MLDPL.SalesAdviceDetailsCalculationId AND '+ CONVERT(VARCHAR(18),@materialLoadingId) +' > 0
		THEN ISNULL(MLDPL.BreakageQty,0) 
		ELSE 0 END AS BreakageQty,
		CASE WHEN T.PendingQuantity < SDC.PendingQuantity THEN T.PendingQuantity ELSE ((SDC.Quantity+SDC.CancelledQuantity) - ISNULL(SavedQty,0)) END AS ValidQty,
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
		(MLDPL.LodingQty + MLDPL.BreakageQty ) AS PreQuantity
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
		SET @sqlString =  @sqlString + ' AND DocumentDate >=''' + CONVERT(VARCHAR(18),@Fromdate) + ''' 
		AND DocumentDate <=''' + CONVERT(VARCHAR(18),@todate) + '''
		AND ItemMasterId = '+ CONVERT(VARCHAR(18),@itemMasterId) +'		
		INNER JOIN Munim003..SalesAdviceDetailsCalculation SDC
		ON SD.SalesAdviceDetailsId = SDC.SalesAdviceDetailsId 
		LEFT JOIN (
					SELECT SalesAdviceDetailsCalculationId,SUM(LodingQty + BreakageQty) AS SavedQty
					FROM MaterialLoadingdetails
					GROUP BY SalesAdviceDetailsCalculationId
				  ) AS TEMQTY ON TEMQTY.SalesAdviceDetailsCalculationId = SDC.SalesAdviceDetailsCalculationId 
		AND SDC.ReferenceId > 0 --AND SDC.PendingQuantity > 0
		INNER JOIN #tmp T ON SDC.ReferenceId = T.ReferanceBatchDetailsStockId 
		AND REPLACE(SDC.TableName,''BatchDetails'','''') = T.ReferanceType
		--ON SD.ItemMasterId = T.ItemMasterId AND T.BatchNo = SDC.BatchNo
		LEFT JOIN(
			SELECT 
				MLDPL.MaterialLoadingDetailsPalletLinkId,
				MLDPL.MaterialLoadingDetailsId,
				MLDPL.MaterialLoadingId,
				MLD.SalesAdviceDetailsCalculationId,
				MLDPL.DocumentDetailsId,
				MLDPL.DocumentType,
				MLDPL.LodingQty,
				MLDPL.BreakageQty
				FROM MaterialLoadingDetails MLD
				INNER JOIN MaterialLoadingDetailsPalletLink MLDPL
				ON MLD.MaterialLoadingDetailsId = MLDPL.MaterialLoadingDetailsId
				
		) AS MLDPL
		ON MLDPL.SalesAdviceDetailsCalculationId = SDC.SalesAdviceDetailsCalculationId 
		AND MLDPL.DocumentDetailsId = T.DocumentDetailsId 
		AND MLDPL.DocumentType = T.DocumentType	
		LEFT JOIN(
			SELECT 
				MLD.SalesAdviceDetailsCalculationId,			
				SUM(MLDPL.LodingQty) TotalLodingQty,
				SUM(MLDPL.BreakageQty) TotalBreakageQty
				FROM MaterialLoadingDetails MLD
				INNER JOIN MaterialLoadingDetailsPalletLink MLDPL
				ON MLD.MaterialLoadingDetailsId = MLDPL.MaterialLoadingDetailsId
				GROUP BY SalesAdviceDetailsCalculationId				
		) AS MLDPL1
		ON MLDPL1.SalesAdviceDetailsCalculationId = SDC.SalesAdviceDetailsCalculationId 	
		LEFT JOIN Munim003..CategoryMaster C
		ON S.CategoryMasterId = C.CategoryMasterId
		LEFT JOIN Munim003..DivisionMaster D
		ON S.DivisionMasterId = D.DivisionMasterId
		LEFT JOIN Munim003..ItemMaster I
		ON SD.ItemMasterId = I.ItemMasterId
		WHERE '
		IF @materialLoadingDetailsId > 0
		BEGIN
			SET @sqlString =  @sqlString + ' ((SDC.Quantity+SDC.CancelledQuantity)) > 0 ' 
		END
		ELSE
		BEGIN
			SET @sqlString =  @sqlString + ' ((SDC.Quantity+SDC.CancelledQuantity) - ISNULL(SavedQty,0)) > 0 ' 
		END
		SET @sqlString =  @sqlString + ' ORDER BY SDC.SalesAdviceDetailsCalculationId'
		



	
		PRINT @sqlString
		EXEC (@sqlString)
	END

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END