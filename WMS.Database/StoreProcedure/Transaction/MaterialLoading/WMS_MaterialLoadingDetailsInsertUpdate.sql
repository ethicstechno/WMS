IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MaterialLoadingDetailsInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_MaterialLoadingDetailsInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_MaterialLoadingDetailsInsertUpdate 
* PURPOSE	: For insert the MaterialLoading records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_MaterialLoadingDetailsInsertUpdate]
(
	@materialLoadingDetailsId NUMERIC(18,0),
	@materialLoadingId NUMERIC(18,0),
	@itemMasterId NUMERIC(18,0),
	@lodingQty NUMERIC(18,3),
	@breakageQty NUMERIC(18,3),
	@shortCloseQty NUMERIC(18,3),
	@unit VARCHAR(10),
	@batchNo VARCHAR(10),
	@salesAdviceDetailsId NUMERIC(18,0),
	@salesAdviceDetailsCalculationId NUMERIC(18,0),
	@divisionMasterId NUMERIC(18,0),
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
	DECLARE @parentHistoryId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;
	
	
	IF NOT EXISTS (SELECT 1 FROM MaterialLoadingDetails WITH(NOLOCK) WHERE MaterialLoadingDetailsId = @materialLoadingDetailsId)
	BEGIN
		INSERT INTO MaterialLoadingDetails 
		(
		MaterialLoadingId,
		ItemMasterId,
		LodingQty,
		BreakageQty,
		Unit,
		BatchNo,
		SalesAdviceDetailsId,
		SalesAdviceDetailsCalculationId,
		DivisionMasterId,
		ShortCloseQty
		)
		VALUES
		(
		@materialLoadingId,
		@itemMasterId,
		@lodingQty,
		@breakageQty,
		@unit,
		@batchNo,
		@salesAdviceDetailsId,
		@salesAdviceDetailsCalculationId,
		@divisionMasterId,
		@shortCloseQty
		)

		SET @returnValue = @@IDENTITY
	
	END
	ELSE
	BEGIN
		SELECT @parentHistoryId = ML.HistoryId,
		       @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM MaterialLoading ML WITH(NOLOCK)
		WHERE ML.MaterialLoadingId = @materialLoadingId;

		INSERT INTO MaterialLoadingDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			MaterialLoadingDetailsId, MaterialLoadingId, ItemMasterId, LodingQty, BreakageQty,
			Unit, BatchNo, SalesAdviceDetailsCalculationId, DivisionMasterId, SalesAdviceDetailsId,
			ShortCloseQty, SalesAdviceCancellationBatchWiseDetailsId, MaterialLoadingHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'UPDATE', @actionReason,
			MaterialLoadingDetailsId, MaterialLoadingId, ItemMasterId, LodingQty, BreakageQty,
			Unit, BatchNo, SalesAdviceDetailsCalculationId, DivisionMasterId, SalesAdviceDetailsId,
			ShortCloseQty, SalesAdviceCancellationBatchWiseDetailsId, @parentHistoryId
		FROM MaterialLoadingDetails WITH(NOLOCK)
		WHERE MaterialLoadingDetailsId = @materialLoadingDetailsId;

		UPDATE materialLoadingDetails
		SET
			MaterialLoadingId = @materialLoadingId,
			ItemMasterId = @itemMasterId,
			LodingQty = @lodingQty,
			BreakageQty = @breakageQty,
			Unit= @unit,
			BatchNo = @batchNo,
			SalesAdviceDetailsId = @salesAdviceDetailsId,
			SalesAdviceDetailsCalculationId = @salesAdviceDetailsCalculationId,
			DivisionMasterId = @divisionMasterId,
			ShortCloseQty = @shortCloseQty
			WHERE materialLoadingDetailsId=@materialLoadingDetailsId 	 	

			set @returnValue = @materialLoadingDetailsId
	END
	IF(@materialLoadingId > 0)
	BEGIN
	
			UPDATE ML SET FromDate = SA.DocumentDate, ToDate = SA.DocumentDate ,DocNo = sa.DocumentNo 
			FROM Munim003..SalesAdvice SA
			INNER JOIN Munim003..SalesAdviceDetailsCalculation SDC
			ON SA.salesadviceid = SDC.SalesAdviceId
			INNER JOIN MaterialLoadingDetails MLD
			ON SDC.SalesAdviceDetailsCalculationId = MLD.SalesAdviceDetailsCalculationId
			INNER JOIN MaterialLoading ML
			ON ML.MaterialLoadingId =MLD.MaterialLoadingId
			WHERE MLD.MaterialLoadingId = @materialLoadingId
		
	END

	
	
	Exec WMS_MunimSalesAdviceCancellationFromMaterialLoading @materialLoadingId,@returnValue
		


	RETURN @returnValue



	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO