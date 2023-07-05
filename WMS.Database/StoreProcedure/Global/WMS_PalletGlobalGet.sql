USE [WMS]
GO


IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_PalletGlobalGet')
BEGIN
	
	DROP PROCEDURE WMS_PalletGlobalGet

END
GO

/*******************************************************************
* PROCEDURE	: WMS_PalletGlobalGet '',1,0
* PURPOSE	: For gets the Pallet records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE WMS_PalletGlobalGet
(
	@palletName NVARCHAR(100)='',
	@type INT = 0, -- 0 all data, 1 activedata , 2 inactive
	@dataFlag int = 0 -- 0 from master, 1 logic wise

)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	
	DECLARE @sqlQuery VARCHAR(MAX)=''
	DECLARE @conditionQuery VARCHAR(MAX)=''

	IF(len(@palletName)>0)
	BEGIN
		set @palletName = ''''+@palletName+'%'''
	END
	ELSE 
	BEGIN
		set @palletName='''%'''
	END

	if(@type=1)
	BEGIN
		SET @conditionQuery = ' AND PM.DeActivated = 0'
	END
	ELSE if(@type=2)
	BEGIN
		SET @conditionQuery = ' AND PM.DeActivated = 1'
	END
	

	--print @sqlQuery
	IF @dataFlag = 0
	BEGIN
			SET @sqlQuery=  '
			SELECT DISTINCT PM.*,ISNULL(SR.LocationMasterId,0) AS LocationMasterId,
			ISNULL(LM.LocationName,'''') AS LocationName,'''' AS PrevLocationName,
			LM.GodownMasterId,GM.GodownName 
			FROM PalletMaster AS PM
			LEFT JOIN 
			(	
			SELECT PalletMasterId,LocationMasterId FROM StockReceipt SR
			INNER JOIN StockReceiptDetails SRD
			ON SRD.StockReceiptId = SR.StockReceiptId AND PendingQuantity > 0
			UNION
			SELECT PalletMasterId,ToLocationMasterId AS LocationMasterId FROM LocationTransfer LT
			INNER JOIN LocationTransferDetails LTD
			ON LT.LocationTransferId = LTD.LocationTransferId AND PendingQuantity > 0
			UNION
			SELECT ToPalletMasterId AS PalletMasterId,ToLocationMasterId AS LocationMasterId 
			FROM PalletTransfer PT
			INNER JOIN PalletTransferDetails PTD
			ON PT.PalletTransferId = PTD.PalletTransferId AND PendingQuantity > 0
			UNION
			SELECT ToPalletMasterId AS PalletMasterId,ToLocationMasterId AS LocationMasterId 
			FROM ItemConvert IC
			INNER JOIN ItemConvertDetails ICD
			ON IC.ItemConvertId = ICD.ItemConvertId WHERE TransactionType = ''I'' AND PendingQuantity > 0
			)
			 SR
			ON PM.PalletMasterId = SR.PalletMasterId
			LEFT JOIN LocationMaster LM
			ON SR.LocationMasterId = LM.LocationMasterId
			LEFT JOIN Munim003..GodownMaster AS GM
			ON LM.GodownMasterId = GM.GodownMasterId
			WHERE (PM.PalletName like  '+ @palletName +' OR
			PM.PalletCode like  '+ @palletName +') '
	END
	ELSE
	BEGIN
		SET @sqlQuery=  '
			SELECT DISTINCT PM.*,ISNULL(SR.LocationMasterId,0) AS LocationMasterId,
			ISNULL(LM.LocationName,'''') AS LocationName,ISNULL(LM1.LocationName,'''') AS PrevLocationName,
			GM.GodownName,GM.GodownMasterId 
			FROM PalletMaster AS PM
			INNER JOIN StockReceipt SR
			ON PM.PalletMasterId = SR.PalletMasterId '+@conditionQuery+' AND
			(PM.PalletName like  '+ @palletName +' OR PM.PalletCode like  '+ @palletName +')
			INNER JOIN StockReceiptDetails SRD
			ON SRD.StockReceiptId = SR.StockReceiptId AND PendingQuantity > 0
			INNER JOIN LocationMaster LM
			ON SR.LocationMasterId = LM.LocationMasterId
			LEFT JOIN 
			(	
			SELECT PalletMasterId,LocationMasterId FROM StockReceipt SR
			INNER JOIN StockReceiptDetails SRD
			ON SRD.StockReceiptId = SR.StockReceiptId AND PendingQuantity > 0
			UNION
			SELECT PalletMasterId,ToLocationMasterId AS LocationMasterId FROM LocationTransfer LT
			INNER JOIN LocationTransferDetails LTD
			ON LT.LocationTransferId = LTD.LocationTransferId AND PendingQuantity > 0
			UNION
			SELECT ToPalletMasterId AS PalletMasterId,ToLocationMasterId AS LocationMasterId 
			FROM PalletTransfer PT
			INNER JOIN PalletTransferDetails PTD
			ON PT.PalletTransferId = PTD.PalletTransferId AND PendingQuantity > 0
			UNION
			SELECT ToPalletMasterId AS PalletMasterId,ToLocationMasterId AS LocationMasterId 
			FROM ItemConvert IC
			INNER JOIN ItemConvertDetails ICD
			ON IC.ItemConvertId = ICD.ItemConvertId WHERE TransactionType = ''I'' AND PendingQuantity > 0
			)
			 SR1
			ON PM.PalletMasterId = SR1.PalletMasterId
			LEFT JOIN LocationMaster LM1
			ON SR1.LocationMasterId = LM1.LocationMasterId
			LEFT JOIN Munim003..GodownMaster AS GM
			ON LM.GodownMasterId = GM.GodownMasterId
	
			UNION

			SELECT DISTINCT PM.*,ISNULL(LT.ToLocationMasterId,0) AS LocationMasterId,
			ISNULL(LM.LocationName,'''') AS LocationName,ISNULL(LM1.LocationName,'''') AS PrevLocationName,
			GM.GodownName,GM.GodownMasterId 
			FROM PalletMaster AS PM
			INNER JOIN LocationTransfer LT
			ON PM.PalletMasterId = LT.PalletMasterId '+@conditionQuery+' AND
			(PM.PalletName like  '+ @palletName +' OR PM.PalletCode like  '+ @palletName +')
			INNER JOIN LocationTransferDetails LTD
			ON LTD.LocationTransferId = LT.LocationTransferId AND PendingQuantity > 0
			INNER JOIN LocationMaster LM
			ON LT.ToLocationMasterId = LM.LocationMasterId
			INNER JOIN LocationMaster LM1
			ON LT.CurrentLocationMasterId = LM1.LocationMasterId
			LEFT JOIN Munim003..GodownMaster AS GM
			ON LM.GodownMasterId = GM.GodownMasterId

			UNION 

			SELECT DISTINCT PM.*,ISNULL(PT.ToLocationMasterId,0) AS LocationMasterId,
			ISNULL(LM.LocationName,'''') AS LocationName,ISNULL(LM1.LocationName,'''') AS PrevLocationName,
			GM.GodownName,GM.GodownMasterId 
			FROM PalletMaster AS PM
			INNER JOIN PalletTransfer PT
			ON PM.PalletMasterId = PT.ToPalletMasterId '+@conditionQuery+' AND 
			(PM.PalletName like  '+ @palletName +' OR PM.PalletCode like  '+ @palletName +')
			INNER JOIN PalletTransferDetails PTD
			ON PTD.PalletTransferId = PT.PalletTransferId AND PendingQuantity > 0
			INNER JOIN LocationMaster LM
			ON PT.ToLocationMasterId = LM.LocationMasterId
			INNER JOIN LocationMaster LM1
			ON PT.FromLocationMasterId = LM1.LocationMasterId
			LEFT JOIN Munim003..GodownMaster AS GM
			ON LM.GodownMasterId = GM.GodownMasterId
			
			UNION 

			SELECT DISTINCT PM.*,ISNULL(IC.ToLocationMasterId,0) AS LocationMasterId,
			ISNULL(LM.LocationName,'''') AS LocationName,ISNULL(LM1.LocationName,'''') AS PrevLocationName,
			GM.GodownName,GM.GodownMasterId 
			FROM PalletMaster AS PM
			INNER JOIN ItemConvert IC
			ON PM.PalletMasterId = IC.ToPalletMasterId '+@conditionQuery+' AND 
			(PM.PalletName like  '+ @palletName +' OR PM.PalletCode like  '+ @palletName +')
			INNER JOIN ItemConvertDetails ICD
			ON ICD.ItemConvertId = IC.ItemConvertId AND PendingQuantity > 0
			INNER JOIN LocationMaster LM
			ON IC.ToLocationMasterId = LM.LocationMasterId
			INNER JOIN LocationMaster LM1
			ON IC.FromLocationMasterId = LM1.LocationMasterId
			LEFT JOIN Munim003..GodownMaster AS GM
			ON LM.GodownMasterId = GM.GodownMasterId
			'
	END

	PRINT @sqlQuery + @conditionQuery
	EXEC (@sqlQuery  + @conditionQuery)


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END