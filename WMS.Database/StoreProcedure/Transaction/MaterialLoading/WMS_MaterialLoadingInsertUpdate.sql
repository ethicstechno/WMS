IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MaterialLoadingInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_MaterialLoadingInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_MaterialLoadingInsertUpdate 
* PURPOSE	: For insert the MaterialLoading records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_MaterialLoadingInsertUpdate]
(
	@materialLoadingId NUMERIC(18,0),
	@companyMasterId NUMERIC(18,0),
	@branchGodownMasterId NUMERIC(18,0),
	@palletMasterId NUMERIC(18,0),
	@partyAccountMasterId NUMERIC(18,0),
	@locationMasterId NUMERIC(18,0),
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
	

	IF NOT EXISTS (SELECT 1 FROM MaterialLoading WITH(NOLOCK) WHERE MaterialLoadingId = @materialLoadingId)
	BEGIN
		IF ISNULL(@documentNo, 0) <= 0
		   OR EXISTS (
		       SELECT 1
		       FROM MaterialLoading WITH (NOLOCK)
		       WHERE CompanyMasterId = @companyMasterId
		         AND BranchGodownMasterId = @branchGodownMasterId
		         AND YearId = @yearId
		         AND DocumentNo = @documentNo
		   )
		BEGIN
			DECLARE @nextDocumentNo BIGINT = 0;
			EXEC [WMS_GetMaxDocumentNo] 'MaterialLoading', @companyMasterId, 0, @yearId, @nextDocumentNo OUTPUT, @branchGodownMasterId;
			SET @documentNo = @nextDocumentNo;
		END

		INSERT INTO MaterialLoading 
		(	
			CompanyMasterId,
			BranchGodownMasterId,
			PartyAccountMasterId,
			PalletMasterId,
			LocationMasterId,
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
			@partyAccountMasterId,
			@palletMasterId,
			@locationMasterId,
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
		INSERT INTO MaterialLoadingHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			MaterialLoadingId, CompanyMasterId, BranchGodownMasterId, PartyAccountMasterId,
			PalletMasterId, LocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			FromDate, ToDate, DocNo, HistoryId
		)
		SELECT
			ISNULL(@entryUserMasterId, 0), GETDATE(), 'UPDATE', @actionReason,
			MaterialLoadingId, CompanyMasterId, BranchGodownMasterId, PartyAccountMasterId,
			PalletMasterId, LocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			FromDate, ToDate, DocNo, HistoryId
		FROM MaterialLoading WITH(NOLOCK)
		WHERE MaterialLoadingId = @materialLoadingId;

		SET @historyId = SCOPE_IDENTITY();

		UPDATE MaterialLoading 
		SET
			CompanyMasterId=@companyMasterId,
			BranchGodownMasterId = @branchGodownMasterId,
			PartyAccountMasterId= @partyAccountMasterId,
			PalletMasterId = @palletMasterId,
			LocationMasterId = @locationMasterId,
			DocumentNo=@documentNo,
			DocumentDate=@documentDate,	
			EditUserMasterId=@entryUserMasterId,
			EditVersion=@entryVersion,
			EditDateTime=GETDATE(),
			YearId = @yearId,
			HistoryId = @historyId
			WHERE MaterialLoadingId=@materialLoadingId 

			SET @returnValue = @materialLoadingId

	END

	IF @detailsJson IS NOT NULL AND ISJSON(@detailsJson) = 1
	BEGIN
		SELECT
			ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS RowNo,
			ISNULL(MaterialLoadingDetailsId, 0) AS MaterialLoadingDetailsId,
			ItemMasterId,
			ISNULL(LodingQty, 0) AS LodingQty,
			ISNULL(BreakageQty, 0) AS BreakageQty,
			ISNULL(ShortCloseQty, 0) AS ShortCloseQty,
			Unit,
			BatchNo,
			ISNULL(SalesAdviceDetailsId, 0) AS SalesAdviceDetailsId,
			ISNULL(SalesAdviceDetailsCalculationId, 0) AS SalesAdviceDetailsCalculationId,
			DivisionMasterId,
			PalletLinkJson
		INTO #MLDetails
		FROM OPENJSON(@detailsJson)
		WITH (
			MaterialLoadingDetailsId        NUMERIC(18,0) '$.materialLoadingDetailsId',
			ItemMasterId                    NUMERIC(18,0) '$.itemMasterId',
			LodingQty                       NUMERIC(18,3) '$.lodingQty',
			BreakageQty                     NUMERIC(18,3) '$.breakageQty',
			ShortCloseQty                   NUMERIC(18,3) '$.shortCloseQty',
			Unit                            VARCHAR(10)   '$.unit',
			BatchNo                         VARCHAR(10)   '$.batchNo',
			SalesAdviceDetailsId            NUMERIC(18,0) '$.salesAdviceDetailsId',
			SalesAdviceDetailsCalculationId NUMERIC(18,0) '$.salesAdviceDetailsCalculationId',
			DivisionMasterId                NUMERIC(18,0) '$.divisionMasterId',
			PalletLinkJson                  NVARCHAR(MAX) '$.materialLoadingDetailsPalletLink' AS JSON
		);

		DECLARE @i INT = 1, @maxRow INT = (SELECT COUNT(1) FROM #MLDetails);
		DECLARE @dId NUMERIC(18,0), @itemId NUMERIC(18,0), @lodingQty NUMERIC(18,3),
				@breakageQty NUMERIC(18,3), @shortCloseQty NUMERIC(18,3), @unit VARCHAR(10),
				@batchNo VARCHAR(10), @saDetId NUMERIC(18,0), @saCalcId NUMERIC(18,0),
				@divId NUMERIC(18,0), @linksJson NVARCHAR(MAX), @detRet NUMERIC(18,0), @delOk BIT;

		WHILE @i <= @maxRow
		BEGIN
			SELECT
				@dId = MaterialLoadingDetailsId,
				@itemId = ItemMasterId,
				@lodingQty = LodingQty,
				@breakageQty = BreakageQty,
				@shortCloseQty = ShortCloseQty,
				@unit = Unit,
				@batchNo = BatchNo,
				@saDetId = SalesAdviceDetailsId,
				@saCalcId = SalesAdviceDetailsCalculationId,
				@divId = DivisionMasterId,
				@linksJson = PalletLinkJson
			FROM #MLDetails
			WHERE RowNo = @i;

			EXEC [WMS_MaterialLoadingDetailsInsertUpdate]
				@materialLoadingDetailsId = @dId,
				@materialLoadingId = @returnValue,
				@itemMasterId = @itemId,
				@lodingQty = @lodingQty,
				@breakageQty = @breakageQty,
				@shortCloseQty = @shortCloseQty,
				@unit = @unit,
				@batchNo = @batchNo,
				@salesAdviceDetailsId = @saDetId,
				@salesAdviceDetailsCalculationId = @saCalcId,
				@divisionMasterId = @divId,
				@returnValue = @detRet OUT,
				@actionByUserMasterId = @entryUserMasterId,
				@actionReason = @actionReason;

			IF @linksJson IS NOT NULL AND ISJSON(@linksJson) = 1
			BEGIN
				SELECT
					ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS LRowNo,
					ISNULL(MaterialLoadingDetailsPalletLinkId, 0) AS MaterialLoadingDetailsPalletLinkId,
					ISNULL(PalletMasterId, 0) AS PalletMasterId,
					ISNULL(LocationMasterId, 0) AS LocationMasterId,
					ISNULL(DocumentDetailsId, 0) AS DocumentDetailsId,
					DocumentType,
					ISNULL(ReferanceBatchDetailsStockId, 0) AS ReferanceBatchDetailsStockId,
					ReferanceType,
					ISNULL(Quantity, 0) AS Quantity,
					ISNULL(LodingQty, 0) AS LodingQty,
					ISNULL(BreakageQty, 0) AS BreakageQty,
					ISNULL(PreQuantity, 0) AS PreQuantity
				INTO #MLPalletLinks
				FROM OPENJSON(@linksJson)
				WITH (
					MaterialLoadingDetailsPalletLinkId NUMERIC(18,0) '$.materialLoadingDetailsPalletLinkId',
					PalletMasterId                     NUMERIC(18,3) '$.palletMasterId',
					LocationMasterId                   NUMERIC(18,3) '$.locationMasterId',
					DocumentDetailsId                  NUMERIC(18,3) '$.documentDetailsId',
					DocumentType                       VARCHAR(100)  '$.documentType',
					ReferanceBatchDetailsStockId       NUMERIC(18,0) '$.referanceBatchDetailsStockId',
					ReferanceType                      VARCHAR(100)  '$.referanceType',
					Quantity                           NUMERIC(18,3) '$.quantity',
					LodingQty                          NUMERIC(18,3) '$.lodingQty',
					BreakageQty                        NUMERIC(18,3) '$.breakageQty',
					PreQuantity                        NUMERIC(18,3) '$.preQuantity'
				);

				DECLARE @j INT = 1, @maxLink INT = (SELECT COUNT(1) FROM #MLPalletLinks);
				DECLARE @lId NUMERIC(18,0), @lPalId NUMERIC(18,3), @lLocId NUMERIC(18,3),
						@lDocDetId NUMERIC(18,3), @lDocType VARCHAR(100), @lRefStockId NUMERIC(18,0),
						@lRefType VARCHAR(100), @lQty NUMERIC(18,3), @lLoadQty NUMERIC(18,3),
						@lBrkQty NUMERIC(18,3), @lPreQty NUMERIC(18,3), @linkRet NUMERIC(18,0);

				WHILE @j <= @maxLink
				BEGIN
					SELECT
						@lId = MaterialLoadingDetailsPalletLinkId,
						@lPalId = PalletMasterId,
						@lLocId = LocationMasterId,
						@lDocDetId = DocumentDetailsId,
						@lDocType = DocumentType,
						@lRefStockId = ReferanceBatchDetailsStockId,
						@lRefType = ReferanceType,
						@lQty = Quantity,
						@lLoadQty = LodingQty,
						@lBrkQty = BreakageQty,
						@lPreQty = PreQuantity
					FROM #MLPalletLinks
					WHERE LRowNo = @j;

					EXEC [WMS_MaterialLoadingDetailsPalletLinkInsertUpdate]
						@materialLoadingDetailsPalletLinkId = @lId,
						@materialLoadingDetailsId = @detRet,
						@materialLoadingId = @returnValue,
						@palletMasterId = @lPalId,
						@locationMasterId = @lLocId,
						@documentDetailsId = @lDocDetId,
						@documentType = @lDocType,
						@referanceBatchDetailsStockId = @lRefStockId,
						@referanceType = @lRefType,
						@quantity = @lQty,
						@lodingQty = @lLoadQty,
						@breakageQty = @lBrkQty,
						@preQuantity = @lPreQty,
						@returnValue = @linkRet OUT,
						@actionByUserMasterId = @entryUserMasterId,
						@actionReason = @actionReason;

					IF @lQty <= 0
					BEGIN
						EXEC [WMS_MaterialLoadingAdviceDetailsDelete]
							@materialLoadingDetailsPalletLinkId = @linkRet,
							@returnValue = @delOk OUT,
							@actionByUserMasterId = @entryUserMasterId,
							@actionReason = @actionReason;
					END

					SET @j = @j + 1;
				END

				DROP TABLE #MLPalletLinks;
			END

			IF @lodingQty <= 0 AND @breakageQty <= 0
			BEGIN
				EXEC [WMS_MaterialLoadingDetailsDelete]
					@materialLoadingDetailsId = @detRet,
					@returnValue = @delOk OUT,
					@actionByUserMasterId = @entryUserMasterId,
					@actionReason = @actionReason;
			END

			SET @i = @i + 1;
		END

		DROP TABLE #MLDetails;
	END

	
	RETURN @returnValue
	


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO
