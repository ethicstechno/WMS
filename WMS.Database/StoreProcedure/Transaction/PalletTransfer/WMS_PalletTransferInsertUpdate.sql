IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_PalletTransferInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_PalletTransferInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_PalletTransferInsertUpdate 
* PURPOSE	: For insert the PalletTransfer records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_PalletTransferInsertUpdate]
(
	@palletTransferId NUMERIC(18,0),
	@companyMasterId NUMERIC(18,0),
	@branchGodownMasterId NUMERIC(18,0),
	@FROMPalletMasterId NUMERIC(18,0),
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
	

	IF NOT EXISTS (SELECT 1 FROM PalletTransfer WITH(NOLOCK) WHERE PalletTransferId = @palletTransferId)
	BEGIN
		IF ISNULL(@documentNo, 0) <= 0
		   OR EXISTS (
		       SELECT 1
		       FROM PalletTransfer WITH (NOLOCK)
		       WHERE CompanyMasterId = @companyMasterId
		         AND BranchGodownMasterId = @branchGodownMasterId
		         AND YearId = @yearId
		         AND DocumentNo = @documentNo
		   )
		BEGIN
			DECLARE @nextDocumentNo BIGINT = 0;
			EXEC [WMS_GetMaxDocumentNo] 'PalletTransfer', @companyMasterId, 0, @yearId, @nextDocumentNo OUTPUT, @branchGodownMasterId;
			SET @documentNo = @nextDocumentNo;
		END

		INSERT INTO PalletTransfer 
		(	
			CompanyMasterId,
			BranchGodownMasterId,
			FROMPalletMasterId,
			ToPalletMasterId,
			FROMLocationMasterId,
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
			@FROMPalletMasterId,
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
		INSERT INTO PalletTransferHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			PalletTransferId, CompanyMasterId, BranchGodownMasterId, FromPalletMasterId, ToPalletMasterId,
			FromLocationMasterId, ToLocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		)
		SELECT
			ISNULL(@entryUserMasterId, 0), GETDATE(), 'UPDATE', @actionReason,
			PalletTransferId, CompanyMasterId, BranchGodownMasterId, FromPalletMasterId, ToPalletMasterId,
			FromLocationMasterId, ToLocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		FROM PalletTransfer WITH(NOLOCK)
		WHERE PalletTransferId = @palletTransferId;

		SET @historyId = SCOPE_IDENTITY();

		UPDATE PalletTransfer 
		SET
			CompanyMasterId=@companyMasterId,
			BranchGodownMasterId = @branchGodownMasterId,
			FROMPalletMasterId= @FROMPalletMasterId,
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
			WHERE PalletTransferId=@palletTransferId

			SET @returnValue = @palletTransferId

	END

	IF @detailsJson IS NOT NULL AND ISJSON(@detailsJson) = 1
	BEGIN
		SELECT
			ROW_NUMBER() OVER (ORDER BY CASE WHEN ISNULL(IsDeleted, 0) = 1 THEN 0 ELSE 1 END, (SELECT NULL)) AS RowNo,
			ISNULL(PalletTransferDetailsId, 0) AS PalletTransferDetailsId,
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
		INTO #PTDetails
		FROM OPENJSON(@detailsJson)
		WITH (
			PalletTransferDetailsId      NUMERIC(18,0) '$.palletTransferDetailsId',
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
		DECLARE @maxRow INT = (SELECT COUNT(1) FROM #PTDetails);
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
				@dId = PalletTransferDetailsId,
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
			FROM #PTDetails
			WHERE RowNo = @i;

			IF (@isDel = 1 OR @qty <= 0) AND @dId > 0
			BEGIN
				EXEC [WMS_PalletTransferDetailsDelete]
					@palletTransferDetailsId = @dId,
					@returnValue = @delOk OUT,
					@actionByUserMasterId = @entryUserMasterId,
					@actionReason = @actionReason;
			END
			ELSE IF @isDel = 0 AND @qty > 0
			BEGIN
				EXEC [WMS_PalletTransferDetailsInsertUpdate]
					@palletTransferDetailsId = @dId,
					@palletTransferId = @returnValue,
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

		DROP TABLE #PTDetails;
	END

	
	RETURN @returnValue
	


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO