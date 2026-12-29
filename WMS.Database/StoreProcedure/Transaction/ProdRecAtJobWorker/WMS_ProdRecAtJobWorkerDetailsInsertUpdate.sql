IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ProdRecAtJobWorkerDetailsInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_ProdRecAtJobWorkerDetailsInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_ProdRecAtJobWorkerDetailsInsertUpdate 
* PURPOSE	: For insert the ProdRecAtJobWorker records 
* REMARKS	: 
* CREATED ON: 13.09.2023
* AUTHOR	: NISARGI PATEL
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ProdRecAtJobWorkerDetailsInsertUpdate]
(
	@prodRecAtJobWorkerDetailsId NUMERIC(18,0),
	@prodRecAtJobWorkerId NUMERIC(18,0),
	@itemMasterId NUMERIC(18,0),
	@quantity NUMERIC(18,3),
	@pendingQuantity NUMERIC(18,3),
	@preQuantity NUMERIC(18,3),
	@unit VARCHAR(10),
	@batchNo VARCHAR(10),
	@referanceBatchDetailsStockId  NUMERIC(18,0),
	@referanceType VARCHAR(100),
	@remarks  VARCHAR(250),
	@divisionMasterId NUMERIC(18,0),
	@godownMasterId NUMERIC(18,0),
	@partyAccountMasterId NUMERIC(18,0),
	@palletMasterId NUMERIC(18,0),
	@locationMasterId NUMERIC(18,0),
	@batchStatus VARCHAR(25),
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
		DECLARE	@return_value NUMERIC(18,0) = 0
	DECLARE @parentHistoryId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;
		
	DECLARE @previousQuantity numeric(18,3) = 0 -- new added
	DECLARE @differenceQuantity numeric(18,3) = 0 -- new added
	
	Select @godownMasterId=GodownMasterId From LocationMaster Where LocationMasterId=@locationMasterId  ----Change by Nitin 19102023

	IF NOT EXISTS (SELECT 1 FROM ProdRecAtJobWorkerDetails WITH(NOLOCK) WHERE ProdRecAtJobWorkerDetailsId = @prodRecAtJobWorkerDetailsId)
	BEGIN
		INSERT INTO ProdRecAtJobWorkerDetails 
		(
		ProdRecAtJobWorkerId,
		ItemMasterId,
		Quantity,
		PendingQuantity,
		Unit,
		BatchNo,
		ReferanceBatchDetailsStockId,
		ReferanceType,
		Remarks,
		DivisionMasterId,
		PalletMasterId,
		LocationMasterId,
		BatchStatus
		)
		VALUES
		(
		@prodRecAtJobWorkerId,
		@itemMasterId,
		@quantity,
		@quantity,
		@unit,
		@batchNo,
		@referanceBatchDetailsStockId,
		@referanceType,
		@remarks,
		@divisionMasterId,
		@palletMasterId,
		@locationMasterId,
		@batchStatus
		)

		SET @returnValue = @@IDENTITY

		EXEC	@return_value = [WMS_MunimProdRecAtJobWorkerInsertUpdate]
		@prodRecAtJobWorkerDetailsId = @prodRecAtJobWorkerDetailsId,
		@prodRecAtJobWorkerId = @prodRecAtJobWorkerId,
		@itemMasterId = @itemMasterId,
		@quantity = @quantity,
		@unit = @unit,
		@batchNo = @batchNo,	
		@remarks = @remarks,
		@godownMasterId = @godownMasterId,
		@partyAccountMasterId = @partyAccountMasterId

		UPDATE ProdRecAtJobWorkerDetails SET ReferanceBatchDetailsStockId = @return_value, ReferanceType ='ProdRecAtJobWorker'
		WHERE ProdRecAtJobWorkerDetailsId = @returnValue
	END
	ELSE
	BEGIN
		SELECT @parentHistoryId = PR.HistoryId,
		       @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM ProdRecAtJobWorker PR WITH(NOLOCK)
		WHERE PR.ProdRecAtJobWorkerId = @prodRecAtJobWorkerId;

		INSERT INTO ProdRecAtJobWorkerDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			ProdRecAtJobWorkerDetailsId, ProdRecAtJobWorkerId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DivisionMasterId, PalletMasterId, LocationMasterId, BatchStatus, ProdRecAtJobWorkerHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'UPDATE', @actionReason,
			ProdRecAtJobWorkerDetailsId, ProdRecAtJobWorkerId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DivisionMasterId, PalletMasterId, LocationMasterId, BatchStatus, @parentHistoryId
		FROM ProdRecAtJobWorkerDetails WITH(NOLOCK)
		WHERE ProdRecAtJobWorkerDetailsId = @prodRecAtJobWorkerDetailsId;

		SET @previousQuantity =  (SELECT top 1 Quantity FROM prodRecAtJobWorkerDetails WHERE prodRecAtJobWorkerDetailsId=@prodRecAtJobWorkerDetailsId	)


		UPDATE ProdRecAtJobWorkerDetails
		SET
			ProdRecAtJobWorkerId = @prodRecAtJobWorkerId,
			ItemMasterId = @itemMasterId,
			Quantity = @quantity,
			PendingQuantity =@pendingQuantity + (@quantity - @preQuantity),
			Unit = @unit,
			BatchNo = @batchNo,
			ReferanceBatchDetailsStockId = @referanceBatchDetailsStockId,
			ReferanceType = @referanceType,
			Remarks = @remarks,
			DivisionMasterId = @divisionMasterId,
			PalletMasterId=@palletMasterId,
			LocationMasterId=@locationMasterId,
			BatchStatus=@batchStatus
			WHERE ProdRecAtJobWorkerDetailsId=@prodRecAtJobWorkerDetailsId			

			set @returnValue = @prodRecAtJobWorkerDetailsId

			SET @differenceQuantity = ( @quantity - @previousQuantity)


			EXEC	@return_value = [WMS_MunimProdRecAtJobWorkerInsertUpdate]
			@prodRecAtJobWorkerDetailsId = @prodRecAtJobWorkerDetailsId,
			@prodRecAtJobWorkerId = @prodRecAtJobWorkerId,
			@itemMasterId = @itemMasterId,
			@quantity = @differenceQuantity,
			@unit = @unit,
			@batchNo = @batchNo,	
			@remarks = @remarks,
			@godownMasterId = @godownMasterId,
			@partyAccountMasterId = @partyAccountMasterId
	END


	RETURN @returnValue



	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO