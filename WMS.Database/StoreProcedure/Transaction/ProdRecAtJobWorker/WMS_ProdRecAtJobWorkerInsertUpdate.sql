IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ProdRecAtJobWorkerInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_ProdRecAtJobWorkerInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_ProdRecAtJobWorkerInsertUpdate 
* PURPOSE	: For insert the ProdRecAtJobWorker records 
* REMARKS	: 
* CREATED ON: 13.09.2023
* AUTHOR	: NISARGI PATEL
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ProdRecAtJobWorkerInsertUpdate]
(
	@prodRecAtJobWorkerId NUMERIC(18,0),
	@companyMasterId NUMERIC(18,0),
	@branchGodownMasterId NUMERIC(18,0),
	@godownMasterId NUMERIC(18,0),
	@categoryMasterId NUMERIC(18,0),
	@divisionMasterId NUMERIC(18,0),
	@partyAccountMasterId NUMERIC(18,0),
	@locationMasterId NUMERIC(18,0),
	@palletMasterId NUMERIC(18,0),	
	@documentNo NUMERIC(18,0),
	@documentDate DATE,	
	@yearId INT,
	@entryUserMasterId NUMERIC(18,0),
	@entryVersion VARCHAR(12),
	@returnValue NUMERIC(18,0) OUT,
	@actionReason VARCHAR(1000) = NULL,
	@detailsJson NVARCHAR(MAX) = NULL
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @historyId BIGINT = NULL;
	

	IF NOT EXISTS (SELECT 1 FROM prodRecAtJobWorker WITH(NOLOCK) WHERE prodRecAtJobWorkerId = @prodRecAtJobWorkerId)
	BEGIN
		IF ISNULL(@documentNo, 0) <= 0
		   OR EXISTS (
		       SELECT 1
		       FROM prodRecAtJobWorker WITH (NOLOCK)
		       WHERE CompanyMasterId = @companyMasterId
		         AND BranchGodownMasterId = @branchGodownMasterId
		         AND CategoryMasterId = @categoryMasterId
		         AND YearId = @yearId
		         AND DocumentNo = @documentNo
		   )
		BEGIN
			DECLARE @nextDocumentNo BIGINT = 0;
			EXEC [WMS_GetMaxDocumentNo] 'ProdRecAtJobWorker', @companyMasterId, @categoryMasterId, @yearId, @nextDocumentNo OUTPUT, @branchGodownMasterId;
			SET @documentNo = @nextDocumentNo;
		END

		INSERT INTO prodRecAtJobWorker 
		(	
			CompanyMasterId,
			BranchGodownMasterId,
			GodownMasterId,
			CategoryMasterId,
			DivisionMasterId,
			LocationMasterId,
			PalletMasterId,
			DocumentDate,
			DocumentNo,
			EntryDateTime,
			EntryUserMasterId,
			EntryVersion,
			YearId,
			PartyAccountMasterId
		)
		VALUES
		(	
			@companyMasterId,
			@branchGodownMasterId,
			@godownMasterId,
			@categoryMasterId ,
			@divisionMasterId,
			@locationMasterId,
			@palletMasterId,
			@documentDate,
			@documentNo,			
			GETDATE(),
			@entryUserMasterId,
			@entryVersion,
			@yearId,
			@partyAccountMasterId
		)

		SET @returnValue = @@IDENTITY
	END
	ELSE
	BEGIN
		INSERT INTO ProdRecAtJobWorkerHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			ProdRecAtJobWorkerId, CompanyMasterId, BranchGodownMasterId, GodownMasterId, CategoryMasterId,
			DivisionMasterId, LocationMasterId, PalletMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			PartyAccountMasterId, HistoryId
		)
		SELECT
			ISNULL(@entryUserMasterId, 0), GETDATE(), 'UPDATE', @actionReason,
			ProdRecAtJobWorkerId, CompanyMasterId, BranchGodownMasterId, GodownMasterId, CategoryMasterId,
			DivisionMasterId, LocationMasterId, PalletMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			PartyAccountMasterId, HistoryId
		FROM ProdRecAtJobWorker WITH(NOLOCK)
		WHERE ProdRecAtJobWorkerId = @prodRecAtJobWorkerId;

		SET @historyId = SCOPE_IDENTITY();

		UPDATE prodRecAtJobWorker 
		SET
			CompanyMasterId=@companyMasterId,
			BranchGodownMasterId = @branchGodownMasterId,
			GodownMasterId= @godownMasterId,
			DivisionMasterId = @divisionMasterId,
			LocationMasterId = @locationMasterId,
			PalletMasterId = @palletMasterId,
			CategoryMasterId=@categoryMasterId,
			DocumentNo=@documentNo,
			DocumentDate=@documentDate,			
			EditUserMasterId=@entryUserMasterId,
			EditVersion=@entryVersion,
			EditDateTime=GETDATE(),
			YearId = @yearId,
			PartyAccountMasterId = @partyAccountMasterId,
			HistoryId = @historyId
			WHERE prodRecAtJobWorkerId=@prodRecAtJobWorkerId

			set @returnValue = @prodRecAtJobWorkerId

	END

	IF @detailsJson IS NOT NULL AND ISJSON(@detailsJson) = 1
	BEGIN
		SELECT
			ROW_NUMBER() OVER (ORDER BY CASE WHEN ISNULL(IsDeleted, 0) = 1 THEN 0 ELSE 1 END, (SELECT NULL)) AS RowNo,
			ISNULL(ProdRecAtJobWorkerDetailsId, 0) AS ProdRecAtJobWorkerDetailsId,
			ItemMasterId,
			ISNULL(Quantity, 0) AS Quantity,
			ISNULL(PendingQuantity, 0) AS PendingQuantity,
			ISNULL(PreQuantity, 0) AS PreQuantity,
			Unit,
			BatchNo,
			ISNULL(ReferanceBatchDetailsStockId, 0) AS ReferanceBatchDetailsStockId,
			ReferanceType,
			Remarks,
			DivisionMasterId,
			PalletMasterId,
			LocationMasterId,
			BatchStatus,
			ISNULL(IsDeleted, 0) AS IsDeleted
		INTO #PRDetails
		FROM OPENJSON(@detailsJson)
		WITH (
			ProdRecAtJobWorkerDetailsId  NUMERIC(18,0) '$.prodRecAtJobWorkerDetailsId',
			ItemMasterId                 NUMERIC(18,0) '$.itemMasterId',
			Quantity                     NUMERIC(18,3) '$.quantity',
			PendingQuantity              NUMERIC(18,3) '$.pendingQuantity',
			PreQuantity                  NUMERIC(18,3) '$.preQuantity',
			Unit                         VARCHAR(10)   '$.unit',
			BatchNo                      VARCHAR(10)   '$.batchNo',
			ReferanceBatchDetailsStockId NUMERIC(18,0) '$.referanceBatchDetailsStockId',
			ReferanceType                VARCHAR(100)  '$.referanceType',
			Remarks                      VARCHAR(250)  '$.remarks',
			DivisionMasterId             NUMERIC(18,0) '$.divisionMasterId',
			PalletMasterId               NUMERIC(18,0) '$.palletMasterId',
			LocationMasterId             NUMERIC(18,0) '$.locationMasterId',
			BatchStatus                  VARCHAR(25)   '$.batchStatus',
			IsDeleted                    BIT           '$.isDeleted'
		);

		DECLARE @i INT = 1;
		DECLARE @maxRow INT = (SELECT COUNT(1) FROM #PRDetails);
		DECLARE @dId NUMERIC(18,0),
				@itemId NUMERIC(18,0),
				@qty NUMERIC(18,3),
				@pendQty NUMERIC(18,3),
				@preQty NUMERIC(18,3),
				@unit VARCHAR(10),
				@batchNo VARCHAR(10),
				@refStockId NUMERIC(18,0),
				@refType VARCHAR(100),
				@remarks VARCHAR(250),
				@divId NUMERIC(18,0),
				@palId NUMERIC(18,0),
				@locId NUMERIC(18,0),
				@batchStatus VARCHAR(25),
				@isDel BIT,
				@delOk BIT,
				@detRet NUMERIC(18,0);

		WHILE @i <= @maxRow
		BEGIN
			SELECT
				@dId = ProdRecAtJobWorkerDetailsId,
				@itemId = ItemMasterId,
				@qty = Quantity,
				@pendQty = PendingQuantity,
				@preQty = PreQuantity,
				@unit = Unit,
				@batchNo = BatchNo,
				@refStockId = ReferanceBatchDetailsStockId,
				@refType = ReferanceType,
				@remarks = Remarks,
				@divId = DivisionMasterId,
				@palId = PalletMasterId,
				@locId = LocationMasterId,
				@batchStatus = BatchStatus,
				@isDel = IsDeleted
			FROM #PRDetails
			WHERE RowNo = @i;

			IF (@isDel = 1 OR @qty <= 0) AND @dId > 0
			BEGIN
				EXEC [WMS_ProdRecAtJobWorkerDetailsDelete]
					@prodRecAtJobWorkerDetailsId = @dId,
					@returnValue = @delOk OUT,
					@actionByUserMasterId = @entryUserMasterId,
					@actionReason = @actionReason;
			END
			ELSE IF @isDel = 0 AND @qty > 0
			BEGIN
				EXEC [WMS_ProdRecAtJobWorkerDetailsInsertUpdate]
					@prodRecAtJobWorkerDetailsId = @dId,
					@prodRecAtJobWorkerId = @returnValue,
					@itemMasterId = @itemId,
					@quantity = @qty,
					@pendingQuantity = @pendQty,
					@preQuantity = @preQty,
					@unit = @unit,
					@batchNo = @batchNo,
					@referanceBatchDetailsStockId = @refStockId,
					@referanceType = @refType,
					@remarks = @remarks,
					@divisionMasterId = @divId,
					@godownMasterId = @godownMasterId,
					@partyAccountMasterId = @partyAccountMasterId,
					@palletMasterId = @palId,
					@locationMasterId = @locId,
					@batchStatus = @batchStatus,
					@returnValue = @detRet OUT,
					@actionByUserMasterId = @entryUserMasterId,
					@actionReason = @actionReason;
			END

			SET @i = @i + 1;
		END

		DROP TABLE #PRDetails;
	END

	
	RETURN @returnValue
	


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO