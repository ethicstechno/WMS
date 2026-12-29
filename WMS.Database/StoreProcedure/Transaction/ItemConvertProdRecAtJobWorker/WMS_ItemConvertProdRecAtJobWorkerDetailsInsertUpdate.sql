IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertProdRecAtJobWorkerDetailsInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_ItemConvertProdRecAtJobWorkerDetailsInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertProdRecAtJobWorkerDetailsInsertUpdate 
* PURPOSE	: For insert the ItemConvertProdRecAtJobWorker records 
* REMARKS	: 
* CREATED ON: 13.09.2023
* AUTHOR	: NISARGI PATEL
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertProdRecAtJobWorkerDetailsInsertUpdate]
(
	@itemConvertProdRecAtJobWorkerDetailsId NUMERIC(18,0),
	@itemConvertProdRecAtJobWorkerId NUMERIC(18,0),
	@itemMasterId NUMERIC(18,0),
	@toItemMasterId NUMERIC(18,0),
	@quantity NUMERIC(18,3),
	@inwardQuantity NUMERIC(18,3),
	@preQuantity NUMERIC(18,3),
	@pendingQuantity NUMERIC(18,3),
	@unit VARCHAR(10),
	@inwardUnit VARCHAR(10),
	@batchNo VARCHAR(10), 
	@inwardBatchNo VARCHAR(10),
	@referanceBatchDetailsStockId  NUMERIC(18,0),
	@referanceType VARCHAR(100),
	@remarks  VARCHAR(250),
	@documentDetailsId NUMERIC(18,0),
	@documentType VARCHAR(100),
	@divisionMasterId NUMERIC(18,0),
	@palletMasterId NUMERIC(18,0),
	@locationMasterId NUMERIC(18,0),
	@toPalletMasterId NUMERIC(18,0),
	@toLocationMasterId NUMERIC(18,0),
	@iReferanceBatchDetailsStockId NUMERIC(18,0),
	@returnValue NUMERIC(18,0) OUT,
	@actionByUserMasterId BIGINT = NULL,
	@actionReason VARCHAR(1000) = NULL
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE	@return_value NUMERIC(18,0)
	DECLARE @parentHistoryId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;
	DECLARE @InwardId NUMERIC(18,0) = 0
	DECLARE @itemConvertProdRecAtJobWorkerDetailsId1  NUMERIC(18,0) = 0
	DECLARE @inwardPreviousQty Decimal(18, 3) = 0
	
	
    Declare @Munim_AvailableQuantity numeric (18,3) 
	Declare @Munim_AllotedAvailableQuantity numeric (18,3)
	Declare @Munim_FreeQuantity numeric (18,3)
	Declare @WMS_AvailableQuantity numeric (18,3) 
	Declare @SQLQuery varchar (max)
	
	
	Create Table #TempAllotedDetails
	(
	 TableName varchar (100)
	,ReferenceId numeric (18,0)
	,Munim_AvailableQuantity numeric (18,3)
	,Munim_AllotedAvailableQuantity numeric (18,3)	
	,WMS_AvailableQuantity  numeric (18,3)	
	)
	Set @SQLQuery='
	Insert Into #TempAllotedDetails
	Select 
		 '''+@referanceType+''' as TableName
		,'+CONVERT(varchar(20),@referanceBatchDetailsStockId)+' as ReferenceId
		,AvailableQuantity as Munim_AvailableQuantity
		,AllotedAvailableQuantity as Munim_AllotedAvailableQuantity
		,0.000 as WMS_AvailableQuantity
	From Munim003..'+@referanceType+'BatchDetailsStock 
	Where 
	'+@referanceType+'BatchDetailsStockId='+CONVERT(varchar(20),@referanceBatchDetailsStockId)+''
	
	Exec (@SQLQuery)
	
	Select @Munim_AvailableQuantity=Munim_AvailableQuantity,@Munim_AllotedAvailableQuantity=Munim_AllotedAvailableQuantity,@Munim_FreeQuantity=Munim_AvailableQuantity-Munim_AllotedAvailableQuantity From #TempAllotedDetails 
	
	IF NOT EXISTS (SELECT 1 FROM ItemConvertProdRecAtJobWorkerDetails WITH(NOLOCK) WHERE ItemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId)
	BEGIN

		INSERT INTO ItemConvertProdRecAtJobWorkerDetails 
		(
		ItemConvertProdRecAtJobWorkerId,
		ItemMasterId,
		Quantity,
		PendingQuantity,
		Unit,
		BatchNo,
		ReferanceBatchDetailsStockId,
		ReferanceType,
		TransactionType,
		ParentItemConvertProdRecAtJobWorkerDetailsId,
		Remarks,
		DocumentDetailsId,
		DocumentType,
		DivisionMasterId,
		FromPalletMasterId,
		FromLocationMasterId,
		ToPalletMasterId,
		ToLocationMasterId
		)
		VALUES
		(
		@itemConvertProdRecAtJobWorkerId,
		@itemMasterId,
		@quantity,
		@quantity,
		@unit,
		@batchNo,
		@referanceBatchDetailsStockId,
		@referanceType,
		'O',
		0,
		@remarks,
		@documentDetailsId,
		@documentType,
		@divisionMasterId,
		@palletMasterId,
		@locationMasterId,
		@toPalletMasterId,
		@toLocationMasterId
		)

		SET @returnValue = @@IDENTITY


		INSERT INTO ItemConvertProdRecAtJobWorkerDetails 
		(
		ItemConvertProdRecAtJobWorkerId,
		ItemMasterId,
		Quantity,
		PendingQuantity,
		Unit,
		BatchNo,
		ReferanceBatchDetailsStockId,
		ReferanceType,
		TransactionType,
		ParentItemConvertProdRecAtJobWorkerDetailsId,
		Remarks,
		DocumentDetailsId,
		DocumentType,
		DivisionMasterId,
		FromPalletMasterId,
		FromLocationMasterId,
		ToPalletMasterId,
		ToLocationMasterId
		)
		VALUES
		(
		@itemConvertProdRecAtJobWorkerId,
		@toItemMasterId,
		@inwardQuantity,
		@inwardQuantity,
		@inwardUnit,
		@inwardBatchNo,
		@iReferanceBatchDetailsStockId,
		'ProdRecAtJobWorker',
		'I',
		@returnValue,
		@remarks,
		@documentDetailsId,
		@documentType,
		@divisionMasterId,
		@palletMasterId,
		@locationMasterId,
		@toPalletMasterId,
		@toLocationMasterId
		)
		SET @InwardId = @@IDENTITY

		EXEC @return_value = [WMS_MunimItemConvertProdRecAtJobWorkerInsertUpdate]
		@referanceType = @referanceType,
		@referanceBatchDetailsStockId = @referanceBatchDetailsStockId,
		@itemConvertProdRecAtJobWorkerId = @itemConvertProdRecAtJobWorkerId,
		@itemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId,
		@itemMasterIdInward = @toItemMasterId,
		@itemMasterIdOutaward = @itemMasterId,
		@quantity = @quantity,
		@inwardQuantity = @inwardQuantity,
		@previousQuantity = @preQuantity,
		@unit = @unit,
		@inwardUnit =@inwardUnit,
		@batchNo = @batchNo,
		@inwardBatchNo = @inwardBatchNo,
		@divisionMasterId =@divisionMasterId,
		@remarks = @remarks,
		@inwardId = @InwardId,
		@inwardPreviousQty = @inwardPreviousQty

		UPDATE ItemConvertProdRecAtJobWorkerDetails SET ReferanceBatchDetailsStockId = @return_value, ReferanceType ='ProdRecAtJobWorker'
		WHERE ItemConvertProdRecAtJobWorkerDetailsId = @InwardId
		
		
	END
	ELSE
	BEGIN
		SELECT @parentHistoryId = ICP.HistoryId,
		       @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM ItemConvertProdRecAtJobWorker ICP WITH(NOLOCK)
		WHERE ICP.ItemConvertProdRecAtJobWorkerId = @itemConvertProdRecAtJobWorkerId;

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
			ISNULL(@effActionBy, 0), GETDATE(), 'UPDATE', @actionReason,
			ItemConvertProdRecAtJobWorkerDetailsId, ItemConvertProdRecAtJobWorkerId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, TransactionType,
			ParentItemConvertProdRecAtJobWorkerDetailsId, Remarks, DocumentDetailsId, DocumentType, DivisionMasterId,
			FromPalletMasterId, FromLocationMasterId, ToPalletMasterId, ToLocationMasterId,
			@parentHistoryId
		FROM ItemConvertProdRecAtJobWorkerDetails WITH(NOLOCK)
		WHERE ItemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId OR ParentItemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId;

		SELECT @InwardId = itemConvertProdRecAtJobWorkerDetailsId,@inwardPreviousQty = Quantity  
		FROM itemConvertProdRecAtJobWorkerDetails
		WHERE  ParentItemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId	

	UPDATE itemConvertProdRecAtJobWorkerDetails
		SET
			Quantity = @quantity,
			PendingQuantity = @quantity - (quantity - PendingQuantity),
			Unit= @unit,
			BatchNo = @batchNo,
			ReferanceBatchDetailsStockId = @referanceBatchDetailsStockId,
			ReferanceType = @referanceType,
			Remarks = @remarks,
			FromPalletMasterId = @palletMasterId,
			FromLocationMasterId = @locationMasterId,
			ToPalletMasterId = @toPalletMasterId,
			ToLocationMasterId = @toLocationMasterId
			--DocumentDetailsId = @documentDetailsId,
			--DocumentType = @documentType,
			--DivisionMasterId = @divisionMasterId
			WHERE itemConvertProdRecAtJobWorkerDetailsId=@itemConvertProdRecAtJobWorkerDetailsId  	

	UPDATE itemConvertProdRecAtJobWorkerDetails
		SET
			Quantity = @inwardQuantity,
			PendingQuantity = @inwardQuantity - (quantity - PendingQuantity),
			Unit= @inwardUnit,
			BatchNo = @inwardBatchNo,
			--ReferanceBatchDetailsStockId = @iReferanceBatchDetailsStockId,
			ReferanceType = 'ProdRecAtJobWorker',			-- @referanceType,
			Remarks = @remarks,
			FromPalletMasterId = @palletMasterId,
			FromLocationMasterId = @locationMasterId,
			ToPalletMasterId = @toPalletMasterId,
			ToLocationMasterId = @toLocationMasterId
			--DocumentDetailsId = @documentDetailsId,
			--DocumentType = @documentType,
			--DivisionMasterId = @divisionMasterId
			WHERE  ParentItemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId	
	
	

		EXEC @return_value = [WMS_MunimItemConvertProdRecAtJobWorkerInsertUpdate]
		@referanceType = @referanceType,
		@referanceBatchDetailsStockId = @referanceBatchDetailsStockId,
		@itemConvertProdRecAtJobWorkerId = @itemConvertProdRecAtJobWorkerId,
		@itemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId,
		@itemMasterIdInward = @toItemMasterId,
		@itemMasterIdOutaward = @itemMasterId,
		@quantity = @quantity,
		@inwardQuantity = @inwardQuantity,
		@previousQuantity = @preQuantity,
		@unit = @unit,
		@inwardUnit =@inwardUnit,
		@batchNo = @batchNo,
		@inwardBatchNo = @inwardBatchNo,
		@divisionMasterId =@divisionMasterId,
		@remarks = @remarks,
		@inwardId = @InwardId,
		@inwardPreviousQty = @inwardPreviousQty

	SET @returnValue = @itemConvertProdRecAtJobWorkerDetailsId
			
	END
	
		IF @returnValue > 0
		BEGIN  
			 IF  @documentType = 'ItemConvertProdRecAtJobWorker'
			BEGIN
				UPDATE ItemConvertProdRecAtJobWorkerDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
				WHERE ItemConvertProdRecAtJobWorkerDetailsId = @documentDetailsId 

				IF @itemConvertProdRecAtJobWorkerDetailsId > 0
				BEGIN
					UPDATE ItemConvertProdRecAtJobWorkerDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
					WHERE ParentItemConvertProdRecAtJobWorkerDetailsId = @documentDetailsId				
				END
				IF (SELECT PendingQuantity From ItemConvertProdRecAtJobWorkerDetails where ItemConvertProdRecAtJobWorkerDetailsId=@documentDetailsId)<0
				BEGIN 					
					RAISERROR('Pallet stock is used by other users please reselect it!',16,3);				
				END

			END
			ELSE IF  @documentType = 'ItemConvert'
			BEGIN
				UPDATE ItemConvertDetails SET  pendingQuantity = (pendingQuantity + @preQuantity) - (@quantity)
				WHERE ItemConvertDetailsId = @documentDetailsId OR ParentItemConvertDetailsId = @documentDetailsId
				
				IF (SELECT PendingQuantity From ItemConvertDetails where ItemConvertDetailsId=@documentDetailsId)<0
				BEGIN 					
					RAISERROR('Pallet stock is used by other users please reselect it!',16,3);				
				END
			END
			ELSE
			BEGIN

				IF @documentType<>'' ---CHANGE BY NISARGI 09102023
				BEGIN

					DECLARE @sqlString NVARCHAR(max) =''
					SET @sqlString = '
					UPDATE  '+@documentType+'Details 
					SET PendingQuantity = (PendingQuantity + ' + CONVERT(VARCHAR(18), @preQuantity) + ') - ' + CONVERT(VARCHAR(18), @quantity) + '
					WHERE '+@documentType+'DetailsId =' + CONVERT(VARCHAR(18), @documentDetailsId)
				
					
					EXEC  (@sqlString)

					DECLARE @tmpPndQty DECIMAL(18,3) = 0			
					DECLARE @XX INT = 0

					SET @sqlString = 'Select @tmpPndQty = PendingQuantity From ' +@documentType+'Details where ' + @documentType + 'DetailsId =' + CONVERT(VARCHAR(18), @documentDetailsId)

					EXEC sp_executesql @sqlString, N'@tmpPndQty int out', @tmpPndQty OUT

					IF(@tmpPndQty)<0
					BEGIN 					
						RAISERROR('stock is used by other users please reselect it!',16,3);				
					END	
					
				END
			END

			
		END

		Select 
		@WMS_AvailableQuantity=SUM(SID.AvailableQuantity)
		From RptView_StockInwardDetails SID 
		Inner Join #TempAllotedDetails TAD on Replace(SID.TableName,'BatchDetails','') COLLATE DATABASE_DEFAULT =TAD.TableName and SID.ReferenceId=TAD.ReferenceId
		
				
		--Print (@WMS_AvailableQuantity)
		--Print (@Munim_AvailableQuantity)
		--Print (@Munim_FreeQuantity)
		
		Declare @ErrorMSG varchar (1000)
		
		If Isnull(@WMS_AvailableQuantity,0)<Isnull(@Munim_AllotedAvailableQuantity,0)
		Begin
			
			Set @ErrorMSG='Cant allow to convert more than '+CONVERT(varchar(20),Isnull(@Munim_FreeQuantity,0))+' Qty of Batch No :'+@batchNo+' and Pallet No bcoz other qty is alloted in advice'
			RAISERROR(@ErrorMSG,16,3);	
		
		End
		
		

	RETURN @returnValue



	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO