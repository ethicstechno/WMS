IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertProdRecAtJobWorkerInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_ItemConvertProdRecAtJobWorkerInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertProdRecAtJobWorkerInsertUpdate 
* PURPOSE	: For insert the ItemConvertProdRecAtJobWorker records 
* REMARKS	: 
* CREATED ON: 13.09.2023
* AUTHOR	: NISARGI PATEL
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertProdRecAtJobWorkerInsertUpdate]
(
	@itemConvertProdRecAtJobWorkerId NUMERIC(18,0),
	@companyMasterId NUMERIC(18,0),
	@branchGodownMasterId NUMERIC(18,0),
	@FromPalletMasterId NUMERIC(18,0),
	@toPalletMasterId NUMERIC(18,0),
	@fromLocationMasterId NUMERIC(18,0),
	@toLocationMasterId NUMERIC(18,0),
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
	

	IF NOT EXISTS (SELECT 1 FROM ItemConvertProdRecAtJobWorker WITH(NOLOCK) WHERE ItemConvertProdRecAtJobWorkerId = @itemConvertProdRecAtJobWorkerId)
	BEGIN
		IF ISNULL(@documentNo, 0) <= 0
		   OR EXISTS (
		       SELECT 1
		       FROM ItemConvertProdRecAtJobWorker WITH (NOLOCK)
		       WHERE CompanyMasterId = @companyMasterId
		         AND BranchGodownMasterId = @branchGodownMasterId
		         AND YearId = @yearId
		         AND DocumentNo = @documentNo
		   )
		BEGIN
			DECLARE @nextDocumentNo BIGINT = 0;
			EXEC [WMS_GetMaxDocumentNo] 'ItemConvertProdRecAtJobWorker', @companyMasterId, 0, @yearId, @nextDocumentNo OUTPUT, @branchGodownMasterId;
			SET @documentNo = @nextDocumentNo;
		END

		INSERT INTO ItemConvertProdRecAtJobWorker 
		(	
			CompanyMasterId,
			BranchGodownMasterId,
			FromPalletMasterId,
			ToPalletMasterId,
			FromLocationMasterId,
			ToLocationMasterId,
			DocumentDate,
			DocumentNo,
			EntryDateTime,
			EntryUserMasterId,
			EntryVersion,
			YearId
		)
		VALUES
		(	
			@companyMasterId,
			@branchGodownMasterId,
			@FromPalletMasterId,
			@toPalletMasterId,
			@fromLocationMasterId,
			@toLocationMasterId,
			@documentDate,
			@documentNo,			
			GETDATE(),
			@entryUserMasterId,
			@entryVersion,
			@yearId
		)

		SET @returnValue = @@IDENTITY
	END
	ELSE
	BEGIN
		INSERT INTO ItemConvertProdRecAtJobWorkerHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			ItemConvertProdRecAtJobWorkerId, CompanyMasterId, BranchGodownMasterId, FromPalletMasterId, ToPalletMasterId,
			FromLocationMasterId, ToLocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		)
		SELECT
			ISNULL(@entryUserMasterId, 0), GETDATE(), 'UPDATE', @actionReason,
			ItemConvertProdRecAtJobWorkerId, CompanyMasterId, BranchGodownMasterId, FromPalletMasterId, ToPalletMasterId,
			FromLocationMasterId, ToLocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		FROM ItemConvertProdRecAtJobWorker WITH(NOLOCK)
		WHERE ItemConvertProdRecAtJobWorkerId = @itemConvertProdRecAtJobWorkerId;

		SET @historyId = SCOPE_IDENTITY();

		UPDATE ItemConvertProdRecAtJobWorker 
		SET
			CompanyMasterId=@companyMasterId,
			BranchGodownMasterId = @branchGodownMasterId,
			FROMPalletMasterId= @FromPalletMasterId,
			ToPalletMasterId = @toPalletMasterId,
			FromLocationMasterId = @fromLocationMasterId,
			ToLocationMasterId = @toLocationMasterId,
			DocumentNo=@documentNo,
			DocumentDate=@documentDate,			
			EditUserMasterId=@entryUserMasterId,
			EditVersion=@entryVersion,
			EditDateTime=GETDATE(),
			YearId = @yearId,
			HistoryId = @historyId
			WHERE ItemConvertProdRecAtJobWorkerId=@itemConvertProdRecAtJobWorkerId 

			SET @returnValue = @itemConvertProdRecAtJobWorkerId

	END

	IF @detailsJson IS NOT NULL AND ISJSON(@detailsJson) = 1
	BEGIN
		SELECT
			ROW_NUMBER() OVER (ORDER BY CASE WHEN ISNULL(IsDeleted, 0) = 1 THEN 0 ELSE 1 END, (SELECT NULL)) AS RowNo,
			ISNULL(ItemConvertProdRecAtJobWorkerDetailsId, 0) AS ItemConvertProdRecAtJobWorkerDetailsId,
			ItemMasterId,
			ToItemMasterId,
			ISNULL(Quantity, 0) AS Quantity,
			ISNULL(InwardQuantity, 0) AS InwardQuantity,
			ISNULL(PreQuantity, 0) AS PreQuantity,
			ISNULL(PendingQuantity, 0) AS PendingQuantity,
			Unit,
			InwardUnit,
			BatchNo,
			InwardBatchNo,
			ISNULL(ReferanceBatchDetailsStockId, 0) AS ReferanceBatchDetailsStockId,
			ReferanceType,
			Remarks,
			ISNULL(DocumentDetailsId, 0) AS DocumentDetailsId,
			DocumentType,
			DivisionMasterId,
			PalletMasterId,
			LocationMasterId,
			ToPalletMasterId,
			ToLocationMasterId,
			ISNULL(IReferanceBatchDetailsStockId, 0) AS IReferanceBatchDetailsStockId,
			ISNULL(IsDeleted, 0) AS IsDeleted
		INTO #ICPJWDetails
		FROM OPENJSON(@detailsJson)
		WITH (
			ItemConvertProdRecAtJobWorkerDetailsId NUMERIC(18,0) '$.itemConvertProdRecAtJobWorkerDetailsId',
			ItemMasterId                           NUMERIC(18,0) '$.itemMasterId',
			ToItemMasterId                         NUMERIC(18,0) '$.toItemMasterId',
			Quantity                               NUMERIC(18,3) '$.quantity',
			InwardQuantity                         NUMERIC(18,3) '$.inwardQuantity',
			PreQuantity                            NUMERIC(18,3) '$.preQuantity',
			PendingQuantity                        NUMERIC(18,3) '$.pendingQuantity',
			Unit                                   VARCHAR(10)   '$.unit',
			InwardUnit                             VARCHAR(10)   '$.inwardUnit',
			BatchNo                                VARCHAR(10)   '$.batchNo',
			InwardBatchNo                          VARCHAR(10)   '$.inwardBatchNo',
			ReferanceBatchDetailsStockId           NUMERIC(18,0) '$.referanceBatchDetailsStockId',
			ReferanceType                          VARCHAR(100)  '$.referanceType',
			Remarks                                VARCHAR(250)  '$.remarks',
			DocumentDetailsId                      NUMERIC(18,0) '$.documentDetailsId',
			DocumentType                           VARCHAR(100)  '$.documentType',
			DivisionMasterId                       NUMERIC(18,0) '$.divisionMasterId',
			PalletMasterId                         NUMERIC(18,0) '$.palletMasterId',
			LocationMasterId                       NUMERIC(18,0) '$.locationMasterId',
			ToPalletMasterId                       NUMERIC(18,0) '$.toPalletMasterId',
			ToLocationMasterId                     NUMERIC(18,0) '$.toLocationMasterId',
			IReferanceBatchDetailsStockId          NUMERIC(18,0) '$.ireferanceBatchDetailsStockId',
			IsDeleted                              BIT           '$.isDeleted'
		);

		DECLARE @i INT = 1;
		DECLARE @maxRow INT = (SELECT COUNT(1) FROM #ICPJWDetails);
		DECLARE @dId NUMERIC(18,0),
				@itemId NUMERIC(18,0),
				@toItemId NUMERIC(18,0),
				@qty NUMERIC(18,3),
				@inwQty NUMERIC(18,3),
				@preQty NUMERIC(18,3),
				@pendQty NUMERIC(18,3),
				@unit VARCHAR(10),
				@inwUnit VARCHAR(10),
				@batchNo VARCHAR(10),
				@inwBatchNo VARCHAR(10),
				@refStockId NUMERIC(18,0),
				@refType VARCHAR(100),
				@remarks VARCHAR(250),
				@docDetId NUMERIC(18,0),
				@docType VARCHAR(100),
				@divId NUMERIC(18,0),
				@palId NUMERIC(18,0),
				@locId NUMERIC(18,0),
				@toPalId NUMERIC(18,0),
				@toLocId NUMERIC(18,0),
				@iRefStockId NUMERIC(18,0),
				@isDel BIT,
				@delOk BIT,
				@detRet NUMERIC(18,0);

		WHILE @i <= @maxRow
		BEGIN
			SELECT
				@dId = ItemConvertProdRecAtJobWorkerDetailsId,
				@itemId = ItemMasterId,
				@toItemId = ToItemMasterId,
				@qty = Quantity,
				@inwQty = InwardQuantity,
				@preQty = PreQuantity,
				@pendQty = PendingQuantity,
				@unit = Unit,
				@inwUnit = InwardUnit,
				@batchNo = BatchNo,
				@inwBatchNo = InwardBatchNo,
				@refStockId = ReferanceBatchDetailsStockId,
				@refType = ReferanceType,
				@remarks = Remarks,
				@docDetId = DocumentDetailsId,
				@docType = DocumentType,
				@divId = DivisionMasterId,
				@palId = PalletMasterId,
				@locId = LocationMasterId,
				@toPalId = ToPalletMasterId,
				@toLocId = ToLocationMasterId,
				@iRefStockId = IReferanceBatchDetailsStockId,
				@isDel = IsDeleted
			FROM #ICPJWDetails
			WHERE RowNo = @i;

			IF (@isDel = 1 OR @qty <= 0) AND @dId > 0
			BEGIN
				EXEC [WMS_ItemConvertProdRecAtJobWorkerDetailsDelete]
					@itemConvertProdRecAtJobWorkerDetailsId = @dId,
					@returnValue = @delOk OUT,
					@actionByUserMasterId = @entryUserMasterId,
					@actionReason = @actionReason;
			END
			ELSE IF @isDel = 0 AND @qty > 0
			BEGIN
				EXEC [WMS_ItemConvertProdRecAtJobWorkerDetailsInsertUpdate]
					@itemConvertProdRecAtJobWorkerDetailsId = @dId,
					@itemConvertProdRecAtJobWorkerId = @returnValue,
					@itemMasterId = @itemId,
					@toItemMasterId = @toItemId,
					@quantity = @qty,
					@inwardQuantity = @inwQty,
					@preQuantity = @preQty,
					@pendingQuantity = @pendQty,
					@unit = @unit,
					@inwardUnit = @inwUnit,
					@batchNo = @batchNo,
					@inwardBatchNo = @inwBatchNo,
					@referanceBatchDetailsStockId = @refStockId,
					@referanceType = @refType,
					@remarks = @remarks,
					@documentDetailsId = @docDetId,
					@documentType = @docType,
					@divisionMasterId = @divId,
					@palletMasterId = @palId,
					@locationMasterId = @locId,
					@toPalletMasterId = @toPalId,
					@toLocationMasterId = @toLocId,
					@iReferanceBatchDetailsStockId = @iRefStockId,
					@returnValue = @detRet OUT,
					@actionByUserMasterId = @entryUserMasterId,
					@actionReason = @actionReason;
			END

			SET @i = @i + 1;
		END

		DROP TABLE #ICPJWDetails;
	END

	
	RETURN @returnValue
	


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO