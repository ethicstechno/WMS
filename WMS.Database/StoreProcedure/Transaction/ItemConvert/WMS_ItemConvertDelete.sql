IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertDelete')
BEGIN
	DROP PROCEDURE WMS_ItemConvertDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertDelete 1,0
* PURPOSE	: For delete the ItemConvert records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertDelete]
(
	@itemConvertId NUMERIC(18,0),
	@returnValue bit OUT,
	@actionByUserMasterId BIGINT = NULL,
	@actionReason VARCHAR(1000) = NULL
)
WITH ENCRYPTION
AS

BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @documentType VARCHAR(50);
	DECLARE @documentDetailsId NUMERIC(18,0);
	DECLARE @sqlString NVARCHAR(max) =''
	DECLARE @inStockTransferBatchDetailsStockId DECIMAL(18,0) = 0
	DECLARE @outStockTransferBatchDetailsStockId DECIMAL(18,0) = 0
	DECLARE @outReferanceType varchar(100)
	DECLARE @outQuantity DECIMAL(18,3) = 0
	DECLARE @mstockTransferId DECIMAL(18,0) = 0
	Declare @l_Start int
	Declare @l_End int
	Declare @TempReferanceBatchDetailsStockId	DECIMAL(18,0)
	Declare @tempItemConvertDetailsId DECIMAL(18,0)
	DECLARE @mstockTransferDetailsId DECIMAL(18,0) = 0
	DECLARE @mStockTransferBatchDetailsId DECIMAL(18,0) = 0
	DECLARE @historyId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM ItemConvert  WITH(NOLOCK) WHERE ItemConvertId=@itemConvertId)
	BEGIN
		SET @effActionBy = ISNULL(@actionByUserMasterId, 0);

		INSERT INTO ItemConvertHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			ItemConvertId, CompanyMasterId, BranchGodownMasterId, FromPalletMasterId, ToPalletMasterId,
			FromLocationMasterId, ToLocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			ItemConvertId, CompanyMasterId, BranchGodownMasterId, FromPalletMasterId, ToPalletMasterId,
			FromLocationMasterId, ToLocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		FROM ItemConvert WITH(NOLOCK)
		WHERE ItemConvertId = @itemConvertId;

		SET @historyId = SCOPE_IDENTITY();

		INSERT INTO ItemConvertDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			ItemConvertDetailsId, ItemConvertId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, TransactionType,
			ParentItemConvertDetailsId, Remarks, DocumentDetailsId, DocumentType, DivisionMasterId,
			FromPalletMasterId, FromLocationMasterId, ToPalletMasterId, ToLocationMasterId,
			ItemConvertHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			ItemConvertDetailsId, ItemConvertId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, TransactionType,
			ParentItemConvertDetailsId, Remarks, DocumentDetailsId, DocumentType, DivisionMasterId,
			FromPalletMasterId, FromLocationMasterId, ToPalletMasterId, ToLocationMasterId,
			@historyId
		FROM ItemConvertDetails WITH(NOLOCK)
		WHERE ItemConvertId = @itemConvertId;
	
		Create Table #RefBatchDetailsStock
			(
				AutoId int IDENTITY(1, 1),
				itemConvertDetailsId Decimal(18,0),
				ReferanceBatchDetailsStockId Decimal(18,0),
				TransactionType Varchar(10)
			)
		Insert Into #RefBatchDetailsStock
		SELECT ItemConvertDetailsId,ReferanceBatchDetailsStockId,TransactionType
		FROM ItemConvertDetails
		Where TransactionType = 'O'
		And ItemConvertId = @itemConvertId

		SELECT 
		Distinct
		STBDS.StockTransferId
		Into #TempSTId
		FROM ItemConvertDetails ICD
		Inner Join Munim003..StockTransferBatchDetailsStock STBDS on ICD.ReferanceBatchDetailsStockId=STBDS.StockTransferBatchDetailsStockId and ICD.ReferanceType='StockTransfer'
		Where ItemConvertId=@itemConvertId
		AND TransactionType = 'I'


		SET @l_Start = 1
		SET @l_End = ( SELECT COUNT(1) FROM #RefBatchDetailsStock ) 



		WHILE(@l_Start<=@l_End)     -- For Loop 
			BEGIN
				-- Reset Value after every Detail Record deleted in loop
				Set @inStockTransferBatchDetailsStockId = 0
				Set @outStockTransferBatchDetailsStockId = 0
				Set @mStockTransferBatchDetailsId = 0
				Set @mStockTransferDetailsId = 0
				Select @tempItemConvertDetailsId = ItemConvertDetailsId 
				From #RefBatchDetailsStock Where AutoId=@l_Start	
				----- Set StockTransferBatchDetailsStockId For Inward
				SELECT @inStockTransferBatchDetailsStockId = ReferanceBatchDetailsStockId
				FROM ItemConvertDetails
				Where ParentItemConvertDetailsId = @tempItemConvertDetailsId
				AND TransactionType = 'I'
				----- Set StockTransferBatchDetailsStockId For OutWard
				SELECT @outStockTransferBatchDetailsStockId = ReferanceBatchDetailsStockId 
				,@outReferanceType = ReferanceType
				,@outQuantity = Quantity
				,@documentType = DocumentType
				,@documentDetailsId = DocumentDetailsId
				FROM ItemConvertDetails 
				WHERE ItemConvertDetailsId=@tempItemConvertDetailsId AND TransactionType = 'O'
	
				SELECT 
				@mStockTransferBatchDetailsId = M2SRBDS.StockTransferBatchDetailsId
				FROM Munim003.dbo.StockTransferBatchDetailsStock AS M2SRBDS 
				WHERE M2SRBDS.StockTransferBatchDetailsStockId = @inStockTransferBatchDetailsStockId
			
				SELECT 
				@mStockTransferDetailsId = M2SRBD.StockTransferDetailsId
				FROM Munim003.dbo.StockTransferBatchDetails AS M2SRBD				
				WHERE M2SRBD.StockTransferBatchDetailsID = @mStockTransferBatchDetailsId
				------ Set Header ID one time hear.
				------ B'ze after delete Detils record can't able to find Header ID
				If @mstockTransferId = 0	-- In Loop everytime no need to Set HeaderID
					Begin
						SELECT @mstockTransferId = StockTransferId
						FROM Munim003..StockTransferDetails 
						WHERE StockTransferDetailsId = @mStockTransferDetailsId
					END

				IF @inStockTransferBatchDetailsStockId > 0 and @outStockTransferBatchDetailsStockId > 0
					BEGIN						
						-- Update availableQty in Munim  StockReceipt/StockTransfer 
							SET @sqlString = 
							'UPDATE Munim003.dbo.' + @outReferanceType + 'BatchDetailsStock
							SET AvailableQuantity = (AvailableQuantity + ' + convert(varchar(50), @outQuantity) + ' )
							WHERE ' + + @outReferanceType + 'BatchDetailsStockId = ' + Convert(varchar(50), @outStockTransferBatchDetailsStockId)

							
							Exec  (@sqlString)
					END
				
				SET @l_Start = @l_Start + 1
			END -- For Loop 
		-- Delete From Munim  StockTransfer Detail Tables

		DELETE FROM Munim003..StockTransferBatchDetailsStock WHERE StockTransferId IN (Select StockTransferId From #TempSTId)
		DELETE FROM Munim003..StockTransferBatchDetailsUDF WHERE StockTransferId IN (Select StockTransferId From #TempSTId)
		DELETE FROM Munim003..StockTransferBatchDetails WHERE StockTransferId  IN (Select StockTransferId From #TempSTId)
		DELETE FROM Munim003..StockTransferDetailsUDF WHERE StockTransferId IN (Select StockTransferId From #TempSTId)
		DELETE FROM Munim003..StockTransferDetails WHERE StockTransferId  IN (Select StockTransferId From #TempSTId)

		DELETE FROM Munim003..StockTransferUDF WHERE StockTransferId  IN (Select StockTransferId From #TempSTId)
		DELETE FROM Munim003..StockTransfer WHERE StockTransferId  IN (Select StockTransferId From #TempSTId)

		-- Update PendingQty in WMS ( From DocumentType & ID )
		IF LEN(@documentType)>0 -- CHANGE BY NISARGI 09102023
		BEGIN
			SET @sqlString = '
			UPDATE TD SET 
			TD.PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
			FROM '+@documentType+'Details TD
			INNER JOIN ItemConvertDetails LTD
			ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
			WHERE LTD.ItemConvertId =' + CONVERT(VARCHAR(18), @itemConvertId)
			
			EXEC (@sqlString)
		END
		-- Delete From WMS ItemConvert/ItemConvertDetails
		DELETE FROM ItemConvertDetails where itemConvertId=@itemConvertId
		DELETE FROM ItemConvert where itemConvertId=@itemConvertId
		SET @returnValue=1
	END
	RETURN @returnValue

	DROP TABLE #TempSTId
	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO
