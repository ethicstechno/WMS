USE [WMS]
GO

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
	@unit VARCHAR(10),
	@batchNo VARCHAR(10),
	@salesAdviceDetailsCalculationId NUMERIC(18,0),
	@divisionMasterId NUMERIC(18,0),--
	@returnValue NUMERIC(18,0) OUT
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	
	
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
		SalesAdviceDetailsCalculationId,
		DivisionMasterId
		)
		VALUES
		(
		@materialLoadingId,
		@itemMasterId,
		@lodingQty,
		@breakageQty,
		@unit,
		@batchNo,
		@salesAdviceDetailsCalculationId,
		@divisionMasterId
		)

		SET @returnValue = @@IDENTITY
	
	END
	ELSE
	BEGIN

		UPDATE materialLoadingDetails
		SET
			MaterialLoadingId = @materialLoadingId,
			ItemMasterId = @itemMasterId,
			LodingQty = @lodingQty,
			BreakageQty = @breakageQty,
			Unit= @unit,
			BatchNo = @batchNo,
			SalesAdviceDetailsCalculationId = @salesAdviceDetailsCalculationId,
			DivisionMasterId = @divisionMasterId
			WHERE materialLoadingDetailsId=@materialLoadingDetailsId 	 	

			set @returnValue = @materialLoadingDetailsId
	END
	
		

	RETURN @returnValue



	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END