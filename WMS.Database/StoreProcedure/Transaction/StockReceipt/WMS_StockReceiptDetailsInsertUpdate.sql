IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_StockReceiptDetailsInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_StockReceiptDetailsInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_StockReceiptDetailsInsertUpdate 
* PURPOSE	: For insert the StockReceipt records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_StockReceiptDetailsInsertUpdate]
(
	@stockReceiptDetailsId NUMERIC(18,0),
	@stockReceiptId NUMERIC(18,0),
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
	
	Select @godownMasterId=GodownMasterId From LocationMaster Where LocationMasterId=@locationMasterId		----Change by Nitin 19102023

	IF NOT EXISTS (SELECT 1 FROM StockReceiptDetails WITH(NOLOCK) WHERE StockReceiptDetailsId = @stockReceiptDetailsId)
	BEGIN
		INSERT INTO StockReceiptDetails 
		(
		StockReceiptId,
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
		@stockReceiptId,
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

		
		EXEC	@return_value = [WMS_MunimStockReceiptInsertUpdate]
		@stockReceiptDetailsId = @stockReceiptDetailsId,
		@stockReceiptId = @stockReceiptId,
		@itemMasterId = @itemMasterId,
		@quantity = @quantity,
		@unit = @unit,
		@batchNo = @batchNo,	
		@remarks = @remarks,
		@godownMasterId = @godownMasterId,
		@partyAccountMasterId = @partyAccountMasterId

		UPDATE StockReceiptDetails SET ReferanceBatchDetailsStockId = @return_value, ReferanceType ='StockReceipt'
		WHERE StockReceiptDetailsId = @returnValue
	END
	ELSE
	BEGIN
		SELECT @parentHistoryId = SR.HistoryId,
		       @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM StockReceipt SR WITH(NOLOCK)
		WHERE SR.StockReceiptId = @stockReceiptId;

		INSERT INTO StockReceiptDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			StockReceiptDetailsId, StockReceiptId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DivisionMasterId, PalletMasterId, LocationMasterId, BatchStatus, StockReceiptHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'UPDATE', @actionReason,
			StockReceiptDetailsId, StockReceiptId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DivisionMasterId, PalletMasterId, LocationMasterId, BatchStatus, @parentHistoryId
		FROM StockReceiptDetails WITH(NOLOCK)
		WHERE StockReceiptDetailsId = @stockReceiptDetailsId;

		SET @previousQuantity =  (SELECT top 1 Quantity FROM stockReceiptDetails WHERE stockReceiptDetailsId=@stockReceiptDetailsId	)


		UPDATE StockReceiptDetails
		SET
			StockReceiptId = @stockReceiptId,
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
			WHERE StockReceiptDetailsId=@stockReceiptDetailsId			

			set @returnValue = @stockReceiptDetailsId

			SET @differenceQuantity = ( @quantity - @previousQuantity)


			EXEC	@return_value = [WMS_MunimStockReceiptInsertUpdate]
			@stockReceiptDetailsId = @stockReceiptDetailsId,
			@stockReceiptId = @stockReceiptId,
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