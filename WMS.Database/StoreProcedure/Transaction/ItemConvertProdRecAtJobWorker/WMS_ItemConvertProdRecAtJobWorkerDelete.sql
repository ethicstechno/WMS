IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertProdRecAtJobWorkerDelete')
BEGIN
	DROP PROCEDURE WMS_ItemConvertProdRecAtJobWorkerDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertProdRecAtJobWorkerDelete 1,0
* PURPOSE	: For delete the ItemConvertProdRecAtJobWorker records 
* REMARKS	: 
* CREATED ON: 13.09.2023		-- HV/18.09.2023
* AUTHOR	: NISARGI PATEL
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertProdRecAtJobWorkerDelete]
(
	@itemConvertProdRecAtJobWorkerId NUMERIC(18,0),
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
	DECLARE @inProdRecAtJobWorkerBatchDetailsStockId DECIMAL(18,0) = 0
	DECLARE @outProdRecAtJobWorkerBatchDetailsStockId DECIMAL(18,0) = 0
	DECLARE @outReferanceType varchar(100)
	DECLARE @outQuantity DECIMAL(18,3) = 0
	DECLARE @mProdRecAtJobWorkerId DECIMAL(18,0) = 0
	Declare @l_Start int
	Declare @l_End int
	Declare @TempReferanceBatchDetailsStockId	DECIMAL(18,0)
	Declare @tempItemConvertProdRecAtJobWorkerDetailsId DECIMAL(18,0)
	DECLARE @mProdRecAtJobWorkerDetailsId DECIMAL(18,0) = 0
	DECLARE @mProdRecAtJobWorkerBatchDetailsId DECIMAL(18,0) = 0
	DECLARE @historyId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM ItemConvertProdRecAtJobWorker  WITH(NOLOCK) WHERE ItemConvertProdRecAtJobWorkerId=@itemConvertProdRecAtJobWorkerId)
	BEGIN
		SET @effActionBy = ISNULL(@actionByUserMasterId, 0);

		INSERT INTO ItemConvertProdRecAtJobWorkerHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			ItemConvertProdRecAtJobWorkerId, CompanyMasterId, BranchGodownMasterId, FromPalletMasterId, ToPalletMasterId,
			FromLocationMasterId, ToLocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			ItemConvertProdRecAtJobWorkerId, CompanyMasterId, BranchGodownMasterId, FromPalletMasterId, ToPalletMasterId,
			FromLocationMasterId, ToLocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		FROM ItemConvertProdRecAtJobWorker WITH(NOLOCK)
		WHERE ItemConvertProdRecAtJobWorkerId = @itemConvertProdRecAtJobWorkerId;

		SET @historyId = SCOPE_IDENTITY();

		INSERT INTO ItemConvertProdRecAtJobWorkerDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			ItemConvertProdRecAtJobWorkerDetailsId, ItemConvertProdRecAtJobWorkerId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, TransactionType,
			ParentItemConvertProdRecAtJobWorkerDetailsId, Remarks, DocumentDetailsId, DocumentType, DivisionMasterId,
			FromPalletMasterId, FromLocationMasterId, ToPalletMasterId, ToLocationMasterId,
			ItemConvertProdRecAtJobWorkerHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			ItemConvertProdRecAtJobWorkerDetailsId, ItemConvertProdRecAtJobWorkerId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, TransactionType,
			ParentItemConvertProdRecAtJobWorkerDetailsId, Remarks, DocumentDetailsId, DocumentType, DivisionMasterId,
			FromPalletMasterId, FromLocationMasterId, ToPalletMasterId, ToLocationMasterId,
			@historyId
		FROM ItemConvertProdRecAtJobWorkerDetails WITH(NOLOCK)
		WHERE ItemConvertProdRecAtJobWorkerId = @itemConvertProdRecAtJobWorkerId;
	
		Create Table #RefBatchDetailsStock
			(
				AutoId int IDENTITY(1, 1),
				itemConvertProdRecAtJobWorkerDetailsId Decimal(18,0),
				ReferanceBatchDetailsStockId Decimal(18,0),
				TransactionType Varchar(10)
			)
		Insert Into #RefBatchDetailsStock
		SELECT ItemConvertProdRecAtJobWorkerDetailsId,ReferanceBatchDetailsStockId,TransactionType
		FROM ItemConvertProdRecAtJobWorkerDetails
		Where TransactionType = 'O'
		And ItemConvertProdRecAtJobWorkerId = @itemConvertProdRecAtJobWorkerId

		SELECT 
		Distinct 
		STBDS.ProdRecAtJobWorkerID
		Into #TempId
		FROM ItemConvertProdRecAtJobWorkerDetails ICD
		Inner Join Munim003..ProdRecAtJobWorkerBatchDetailsStock STBDS 
		on ICD.ReferanceBatchDetailsStockId=STBDS.ProdRecAtJobworkerBatchDetailsStockId and ICD.ReferanceType='ProdRecAtJobWorker'
		Where ItemConvertProdRecAtJobWorkerId=@itemConvertProdRecAtJobWorkerId
		AND TransactionType = 'I'
		
		SET @l_Start = 1
		SET @l_End = ( SELECT COUNT(1) FROM #RefBatchDetailsStock ) 
		WHILE(@l_Start<=@l_End)     -- For Loop 
			BEGIN
				-- Reset Value after every Detail Record deleted in loop
				Set @inProdRecAtJobWorkerBatchDetailsStockId = 0
				Set @outProdRecAtJobWorkerBatchDetailsStockId = 0
				Set @mProdRecAtJobWorkerBatchDetailsId = 0
				Set @mProdRecAtJobWorkerDetailsId = 0
				Select @tempItemConvertProdRecAtJobWorkerDetailsId = ItemConvertProdRecAtJobWorkerDetailsId 
				From #RefBatchDetailsStock Where AutoId=@l_Start	
				----- Set ProdRecAtJobWorkerBatchDetailsStockId For Inward
				SELECT @inProdRecAtJobWorkerBatchDetailsStockId = ReferanceBatchDetailsStockId
				FROM ItemConvertProdRecAtJobWorkerDetails
				Where ParentItemConvertProdRecAtJobWorkerDetailsId = @tempItemConvertProdRecAtJobWorkerDetailsId
				AND TransactionType = 'I'
				----- Set ProdRecAtJobWorkerBatchDetailsStockId For OutWard
				SELECT @outProdRecAtJobWorkerBatchDetailsStockId = ReferanceBatchDetailsStockId 
				,@outReferanceType = ReferanceType
				,@outQuantity = Quantity
				,@documentType = DocumentType
				,@documentDetailsId = DocumentDetailsId
				FROM ItemConvertProdRecAtJobWorkerDetails 
				WHERE ItemConvertProdRecAtJobWorkerDetailsId=@tempItemConvertProdRecAtJobWorkerDetailsId AND TransactionType = 'O'
	
				SELECT 
				@mProdRecAtJobWorkerBatchDetailsId = M2SRBDS.ProdRecAtJobWorkerBatchDetailsId
				FROM Munim003.dbo.ProdRecAtJobWorkerBatchDetailsStock AS M2SRBDS 
				WHERE M2SRBDS.ProdRecAtJobWorkerBatchDetailsStockId = @inProdRecAtJobWorkerBatchDetailsStockId
			
				SELECT 
				@mProdRecAtJobWorkerDetailsId = M2SRBD.ProdRecAtJobWorkerDetailsId
				FROM Munim003.dbo.ProdRecAtJobWorkerBatchDetails AS M2SRBD				
				WHERE M2SRBD.ProdRecAtJobWorkerBatchDetailsID = @mProdRecAtJobWorkerBatchDetailsId
				------ Set Header ID one time hear.
				------ B'ze after delete Detils record can't able to find Header ID
				If @mProdRecAtJobWorkerId = 0	-- In Loop everytime no need to Set HeaderID
					Begin
						SELECT @mProdRecAtJobWorkerId = ProdRecAtJobWorkerId
						FROM Munim003..ProdRecAtJobWorkerDetails 
						WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId
					END

				IF @inProdRecAtJobWorkerBatchDetailsStockId > 0 and @outProdRecAtJobWorkerBatchDetailsStockId > 0
					BEGIN						
						-- Update availableQty in Munim  ProdRecAtJobWorker 
							SET @sqlString = 
							'UPDATE Munim003.dbo.' + @outReferanceType + 'BatchDetailsStock
							SET AvailableQuantity = (AvailableQuantity + ' + convert(varchar(50), @outQuantity) + ' )
							WHERE ' + + @outReferanceType + 'BatchDetailsStockId = ' + Convert(varchar(50), @outProdRecAtJobWorkerBatchDetailsStockId)

							
							Exec  (@sqlString)
					END
				
				SET @l_Start = @l_Start + 1
			END -- For Loop 
		-- Delete From Munim  ProdRecAtJobWorker Detail Tables
		DELETE FROM Munim003..ProdRecAtJobWorkerBatchDetailsStock WHERE ProdRecAtJobWorkerId  IN (Select ProdRecAtJobWorkerID From #TempId)
		DELETE FROM Munim003..ProdRecAtJobWorkerBatchDetailsUDF WHERE ProdRecAtJobWorkerId  IN (Select ProdRecAtJobWorkerID From #TempId)
		DELETE FROM Munim003..ProdRecAtJobWorkerBatchDetails WHERE ProdRecAtJobWorkerId  IN (Select ProdRecAtJobWorkerID From #TempId)
		DELETE FROM Munim003..ProdRecAtJobWorkerDetailsUDF WHERE ProdRecAtJobWorkerId  IN (Select ProdRecAtJobWorkerID From #TempId)
		DELETE FROM Munim003..ProdRecAtJobWorkerDetails WHERE ProdRecAtJobWorkerId  IN (Select ProdRecAtJobWorkerID From #TempId)	
		DELETE FROM Munim003..ProdRecAtJobWorkerUDF WHERE ProdRecAtJobWorkerId  IN (Select ProdRecAtJobWorkerID From #TempId)
		DELETE FROM Munim003..ProdRecAtJobWorker WHERE ProdRecAtJobWorkerId  IN (Select ProdRecAtJobWorkerID From #TempId)

		-- Update PendingQty in WMS ( From DocumentType & ID )
		IF LEN(@documentType)>0 -- CHANGE BY NISARGI 09102023
		BEGIN
			SET @sqlString = '
			UPDATE TD SET 
			TD.PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
			FROM '+@documentType+'Details TD
			INNER JOIN ItemConvertProdRecAtJobWorkerDetails LTD
			ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
			WHERE LTD.ItemConvertProdRecAtJobWorkerId =' + CONVERT(VARCHAR(18), @itemConvertProdRecAtJobWorkerId)
			
			EXEC (@sqlString)
		END
		-- Delete From WMS ItemConvertProdRecAtJobWorker/ItemConvertProdRecAtJobWorkerDetails
		DELETE FROM ItemConvertProdRecAtJobWorkerDetails where itemConvertProdRecAtJobWorkerId=@itemConvertProdRecAtJobWorkerId
		DELETE FROM ItemConvertProdRecAtJobWorker where itemConvertProdRecAtJobWorkerId=@itemConvertProdRecAtJobWorkerId
		SET @returnValue=1
	END
	RETURN @returnValue

	DROP TABLE #TempId
	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO