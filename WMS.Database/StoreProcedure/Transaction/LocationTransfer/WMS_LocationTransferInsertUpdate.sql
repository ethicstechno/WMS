IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationTransferInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_LocationTransferInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_LocationTransferInsertUpdate 
* PURPOSE	: For insert the LocationTransfer records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_LocationTransferInsertUpdate]
(
	@locationTransferId NUMERIC(18,0),
	@companyMasterId NUMERIC(18,0),
	@branchGodownMasterId NUMERIC(18,0),
	@godownMasterId NUMERIC(18,0),
	@currentLocationMasterId NUMERIC(18,0),
	@toLocationMasterId NUMERIC(18,0),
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
	

	IF NOT EXISTS (SELECT 1 FROM locationTransfer WITH(NOLOCK) WHERE locationTransferId = @locationTransferId)
	BEGIN
		IF ISNULL(@documentNo, 0) <= 0
		   OR EXISTS (
		       SELECT 1
		       FROM LocationTransfer WITH (NOLOCK)
		       WHERE CompanyMasterId = @companyMasterId
		         AND BranchGodownMasterId = @branchGodownMasterId
		         AND YearId = @yearId
		         AND DocumentNo = @documentNo
		   )
		BEGIN
			DECLARE @nextDocumentNo BIGINT = 0;
			EXEC [WMS_GetMaxDocumentNo] 'LocationTransfer', @companyMasterId, 0, @yearId, @nextDocumentNo OUTPUT, @branchGodownMasterId;
			SET @documentNo = @nextDocumentNo;
		END

		INSERT INTO LocationTransfer 
		(	
			CompanyMasterId,
			BranchGodownMasterId,
			GodownMasterId,
			CurrentLocationMasterId,
			ToLocationMasterId,
			PalletMasterId,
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
			@godownMasterId,
			@currentLocationMasterId,
			@toLocationMasterId,
			@palletMasterId,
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
		INSERT INTO LocationTransferHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			LocationTransferId, CompanyMasterId, BranchGodownMasterId, GodownMasterId,
			CurrentLocationMasterId, ToLocationMasterId, PalletMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		)
		SELECT
			ISNULL(@entryUserMasterId, 0), GETDATE(), 'UPDATE', @actionReason,
			LocationTransferId, CompanyMasterId, BranchGodownMasterId, GodownMasterId,
			CurrentLocationMasterId, ToLocationMasterId, PalletMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		FROM LocationTransfer WITH(NOLOCK)
		WHERE LocationTransferId = @locationTransferId;

		SET @historyId = SCOPE_IDENTITY();

		UPDATE locationTransfer 
		SET
			CompanyMasterId=@companyMasterId,
			BranchGodownMasterId = @branchGodownMasterId,
			GodownMasterId= @godownMasterId,
			CurrentLocationMasterId = @currentLocationMasterId,
			ToLocationMasterId = @toLocationMasterId,
			PalletMasterId = @palletMasterId,
			DocumentNo=@documentNo,
			DocumentDate=@documentDate,			
			EditUserMasterId=@entryUserMasterId,
			EditVersion=@entryVersion,
			EditDateTime=GETDATE(),
			YearId = @yearId,
			HistoryId = @historyId
			WHERE locationTransferId=@locationTransferId

			SET @returnValue = @locationTransferId

	END	

	IF @detailsJson IS NOT NULL AND ISJSON(@detailsJson) = 1
	BEGIN
		SELECT
			ROW_NUMBER() OVER (ORDER BY CASE WHEN ISNULL(IsDeleted, 0) = 1 THEN 0 ELSE 1 END, (SELECT NULL)) AS RowNo,
			ISNULL(LocationTransferDetailsId, 0) AS LocationTransferDetailsId,
			ItemMasterId,
			ISNULL(Quantity, 0) AS Quantity,
			ISNULL(PreQuantity, 0) AS PreQuantity,
			ISNULL(PendingQuantity, 0) AS PendingQuantity,
			Unit,
			BatchNo,
			ISNULL(ReferanceBatchDetailsStockId, 0) AS ReferanceBatchDetailsStockId,
			ReferanceType,
			Remarks,
			ISNULL(DocumentDetailsId, 0) AS DocumentDetailsId,
			DocumentType,
			DivisionMasterId,
			ISNULL(IsDeleted, 0) AS IsDeleted
		INTO #LTDetails
		FROM OPENJSON(@detailsJson)
		WITH (
			LocationTransferDetailsId    NUMERIC(18,0) '$.locationTransferDetailsId',
			ItemMasterId                 NUMERIC(18,0) '$.itemMasterId',
			Quantity                     NUMERIC(18,3) '$.quantity',
			PreQuantity                  NUMERIC(18,3) '$.preQuantity',
			PendingQuantity              NUMERIC(18,3) '$.pendingQuantity',
			Unit                         VARCHAR(10)   '$.unit',
			BatchNo                      VARCHAR(10)   '$.batchNo',
			ReferanceBatchDetailsStockId NUMERIC(18,0) '$.referanceBatchDetailsStockId',
			ReferanceType                VARCHAR(100)  '$.referanceType',
			Remarks                      VARCHAR(250)  '$.remarks',
			DocumentDetailsId            NUMERIC(18,0) '$.documentDetailsId',
			DocumentType                 VARCHAR(100)  '$.documentType',
			DivisionMasterId             NUMERIC(18,0) '$.divisionMasterId',
			IsDeleted                    BIT           '$.isDeleted'
		);

		DECLARE @i INT = 1;
		DECLARE @maxRow INT = (SELECT COUNT(1) FROM #LTDetails);
		DECLARE @dId NUMERIC(18,0),
				@itemId NUMERIC(18,0),
				@qty NUMERIC(18,3),
				@preQty NUMERIC(18,3),
				@pendQty NUMERIC(18,3),
				@unit VARCHAR(10),
				@batchNo VARCHAR(10),
				@refStockId NUMERIC(18,0),
				@refType VARCHAR(100),
				@remarks VARCHAR(250),
				@docDetId NUMERIC(18,0),
				@docType VARCHAR(100),
				@divId NUMERIC(18,0),
				@isDel BIT,
				@delOk BIT,
				@detRet NUMERIC(18,0);

		WHILE @i <= @maxRow
		BEGIN
			SELECT
				@dId = LocationTransferDetailsId,
				@itemId = ItemMasterId,
				@qty = Quantity,
				@preQty = PreQuantity,
				@pendQty = PendingQuantity,
				@unit = Unit,
				@batchNo = BatchNo,
				@refStockId = ReferanceBatchDetailsStockId,
				@refType = ReferanceType,
				@remarks = Remarks,
				@docDetId = DocumentDetailsId,
				@docType = DocumentType,
				@divId = DivisionMasterId,
				@isDel = IsDeleted
			FROM #LTDetails
			WHERE RowNo = @i;

			IF (@isDel = 1 OR @qty <= 0) AND @dId > 0
			BEGIN
				EXEC [WMS_LocationTransferDetailsDelete]
					@locationTransferDetailsId = @dId,
					@returnValue = @delOk OUT,
					@actionByUserMasterId = @entryUserMasterId,
					@actionReason = @actionReason;
			END
			ELSE IF @isDel = 0 AND @qty > 0
			BEGIN
				EXEC [WMS_LocationTransferDetailsInsertUpdate]
					@locationTransferDetailsId = @dId,
					@locationTransferId = @returnValue,
					@itemMasterId = @itemId,
					@quantity = @qty,
					@preQuantity = @preQty,
					@pendingQuantity = @pendQty,
					@unit = @unit,
					@batchNo = @batchNo,
					@referanceBatchDetailsStockId = @refStockId,
					@referanceType = @refType,
					@remarks = @remarks,
					@documentDetailsId = @docDetId,
					@documentType = @docType,
					@divisionMasterId = @divId,
					@returnValue = @detRet OUT,
					@actionByUserMasterId = @entryUserMasterId,
					@actionReason = @actionReason;
			END

			SET @i = @i + 1;
		END

		DROP TABLE #LTDetails;
	END

	RETURN @returnValue
	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO