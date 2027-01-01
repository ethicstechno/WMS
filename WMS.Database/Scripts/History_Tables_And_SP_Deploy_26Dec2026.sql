-- =============================================================================
-- WMS History Tables, ALTER TABLE, and 40 Updated Stored Procedures Deploy Script
-- Generated: 26-12-2026
-- Pattern: EthicsConnect History (UPDATE & DELETE only)
-- Execution Order:
--   1. Missing Base Table: MaterialLoadingDetailsPalletLink
--   2. ALTER TABLE: Add HistoryId to 11 Main/Header/Master Tables
--   3. ALTER TABLE: Add 28 Missing LocalDB Columns to 10 Base Tables
--   4. CREATE TABLE: 20 History Tables
--   5. DROP & CREATE: 40 Updated Stored Procedures
-- =============================================================================

-- =============================================================================
-- SECTION 1: CREATE Missing Base Table (1 Table)
-- =============================================================================
IF OBJECT_ID('dbo.MaterialLoadingDetailsPalletLink', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[MaterialLoadingDetailsPalletLink](
	[MaterialLoadingDetailsPalletLinkId] [numeric](18, 0) IDENTITY(1,1) NOT NULL,
	[MaterialLoadingDetailsId] [numeric](18, 0) NOT NULL,
	[MaterialLoadingId] [numeric](18, 0) NOT NULL,
	[PalletMasterId] [numeric](18, 0) NOT NULL,
	[LocationMasterId] [numeric](18, 0) NOT NULL,
	[DocumentDetailsId] [decimal](18, 0) NULL,
	[DocumentType] [varchar](100) NULL,
	[ReferanceBatchDetailsStockId] [numeric](18, 0) NOT NULL,
	[ReferanceType] [varchar](100) NULL,
	[Quantity] [numeric](18, 3) NOT NULL,
	[LodingQty] [numeric](18, 2) NULL,
	[BreakageQty] [numeric](18, 2) NULL,
 CONSTRAINT [PK_MaterialLoadingDetailsPalletLink_MaterialLoadingDetailsPalletLinkID] PRIMARY KEY CLUSTERED 
(
	[MaterialLoadingDetailsPalletLinkId] ASC
)WITH (PAD_INDEX = ON, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 85, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[MaterialLoadingDetailsPalletLink] ADD  CONSTRAINT [DF_MaterialLoadingDetailsPalletLink_MaterialLoadingDetailsId]  DEFAULT ((0)) FOR [MaterialLoadingDetailsId]

ALTER TABLE [dbo].[MaterialLoadingDetailsPalletLink] ADD  CONSTRAINT [DF_MaterialLoadingDetailsPalletLink_MaterialLoadingId]  DEFAULT ((0)) FOR [MaterialLoadingId]

ALTER TABLE [dbo].[MaterialLoadingDetailsPalletLink] ADD  CONSTRAINT [DF_MaterialLoadingDetailsPalletLink_PalletMasterId]  DEFAULT ((0)) FOR [PalletMasterId]

ALTER TABLE [dbo].[MaterialLoadingDetailsPalletLink] ADD  CONSTRAINT [DF_MaterialLoadingDetailsPalletLink_LocationMasterId]  DEFAULT ((0)) FOR [LocationMasterId]

ALTER TABLE [dbo].[MaterialLoadingDetailsPalletLink] ADD  CONSTRAINT [DF_MaterialLoadingDetailsPalletLink_DocumentDetailsId]  DEFAULT ((0)) FOR [DocumentDetailsId]

ALTER TABLE [dbo].[MaterialLoadingDetailsPalletLink] ADD  CONSTRAINT [DF_MaterialLoadingDetailsPalletLink_DocumentType]  DEFAULT (space((0))) FOR [DocumentType]

ALTER TABLE [dbo].[MaterialLoadingDetailsPalletLink] ADD  CONSTRAINT [DF_MaterialLoadingDetailsPalletLink_ReferanceBatchDetailsStockId]  DEFAULT ((0)) FOR [ReferanceBatchDetailsStockId]

ALTER TABLE [dbo].[MaterialLoadingDetailsPalletLink] ADD  CONSTRAINT [DF_MaterialLoadingDetailsPalletLink_ReferanceType]  DEFAULT (space((0))) FOR [ReferanceType]

ALTER TABLE [dbo].[MaterialLoadingDetailsPalletLink] ADD  CONSTRAINT [DF_MaterialLoadingDetailsPalletLink_Quantity]  DEFAULT ((0)) FOR [Quantity]

ALTER TABLE [dbo].[MaterialLoadingDetailsPalletLink] ADD  CONSTRAINT [DF_MaterialLoadingDetailsPalletLink_LodingQty]  DEFAULT ((0)) FOR [LodingQty]

ALTER TABLE [dbo].[MaterialLoadingDetailsPalletLink] ADD  CONSTRAINT [DF_MaterialLoadingDetailsPalletLink_BreakageQty]  DEFAULT ((0)) FOR [BreakageQty]
END
GO

-- =============================================================================
-- SECTION 2: ALTER TABLE - Add HistoryId to 11 Main/Header/Master Tables
-- SECTION 3: ALTER TABLE - Add 28 Missing LocalDB Columns to 10 Base Tables
-- =============================================================================
-- ALTER TABLE: Add HistoryId column to main/header/master tables (11 tables)
IF COL_LENGTH('dbo.ItemConvert', 'HistoryId') IS NULL
    ALTER TABLE [dbo].[ItemConvert] ADD [HistoryId] [bigint] NULL;
GO
IF COL_LENGTH('dbo.ItemConvertProdRecAtJobWorker', 'HistoryId') IS NULL
    ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorker] ADD [HistoryId] [bigint] NULL;
GO
IF COL_LENGTH('dbo.LocationTransfer', 'HistoryId') IS NULL
    ALTER TABLE [dbo].[LocationTransfer] ADD [HistoryId] [bigint] NULL;
GO
IF COL_LENGTH('dbo.MaterialLoading', 'HistoryId') IS NULL
    ALTER TABLE [dbo].[MaterialLoading] ADD [HistoryId] [bigint] NULL;
GO
IF COL_LENGTH('dbo.PalletTransfer', 'HistoryId') IS NULL
    ALTER TABLE [dbo].[PalletTransfer] ADD [HistoryId] [bigint] NULL;
GO
IF COL_LENGTH('dbo.ProdRecAtJobWorker', 'HistoryId') IS NULL
    ALTER TABLE [dbo].[ProdRecAtJobWorker] ADD [HistoryId] [bigint] NULL;
GO
IF COL_LENGTH('dbo.StockReceipt', 'HistoryId') IS NULL
    ALTER TABLE [dbo].[StockReceipt] ADD [HistoryId] [bigint] NULL;
GO
IF COL_LENGTH('dbo.LocationMaster', 'HistoryId') IS NULL
    ALTER TABLE [dbo].[LocationMaster] ADD [HistoryId] [bigint] NULL;
GO
IF COL_LENGTH('dbo.PalletMaster', 'HistoryId') IS NULL
    ALTER TABLE [dbo].[PalletMaster] ADD [HistoryId] [bigint] NULL;
GO
IF COL_LENGTH('dbo.UserMaster', 'HistoryId') IS NULL
    ALTER TABLE [dbo].[UserMaster] ADD [HistoryId] [bigint] NULL;
GO
IF COL_LENGTH('dbo.UserRole', 'HistoryId') IS NULL
    ALTER TABLE [dbo].[UserRole] ADD [HistoryId] [bigint] NULL;
GO

-- ALTER TABLE: Add missing LocalDB columns to main/detail tables (10 tables)
-- ItemConvertDetails
IF COL_LENGTH('dbo.ItemConvertDetails', 'FromPalletMasterId') IS NULL
    ALTER TABLE [dbo].[ItemConvertDetails] ADD [FromPalletMasterId] [numeric](18, 0) NULL;
GO
IF COL_LENGTH('dbo.ItemConvertDetails', 'FromLocationMasterId') IS NULL
    ALTER TABLE [dbo].[ItemConvertDetails] ADD [FromLocationMasterId] [numeric](18, 0) NULL;
GO
IF COL_LENGTH('dbo.ItemConvertDetails', 'ToPalletMasterId') IS NULL
    ALTER TABLE [dbo].[ItemConvertDetails] ADD [ToPalletMasterId] [numeric](18, 0) NULL;
GO
IF COL_LENGTH('dbo.ItemConvertDetails', 'ToLocationMasterId') IS NULL
    ALTER TABLE [dbo].[ItemConvertDetails] ADD [ToLocationMasterId] [numeric](18, 0) NULL;
GO

-- ItemConvertProdRecAtJobWorkerDetails
IF COL_LENGTH('dbo.ItemConvertProdRecAtJobWorkerDetails', 'FromPalletMasterId') IS NULL
    ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetails] ADD [FromPalletMasterId] [numeric](18, 0) NULL;
GO
IF COL_LENGTH('dbo.ItemConvertProdRecAtJobWorkerDetails', 'FromLocationMasterId') IS NULL
    ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetails] ADD [FromLocationMasterId] [numeric](18, 0) NULL;
GO
IF COL_LENGTH('dbo.ItemConvertProdRecAtJobWorkerDetails', 'ToPalletMasterId') IS NULL
    ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetails] ADD [ToPalletMasterId] [numeric](18, 0) NULL;
GO
IF COL_LENGTH('dbo.ItemConvertProdRecAtJobWorkerDetails', 'ToLocationMasterId') IS NULL
    ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetails] ADD [ToLocationMasterId] [numeric](18, 0) NULL;
GO

-- LocationMaster
IF COL_LENGTH('dbo.LocationMaster', 'EntryComputer') IS NULL
    ALTER TABLE [dbo].[LocationMaster] ADD [EntryComputer] [varchar](25) NOT NULL DEFAULT ('');
GO
IF COL_LENGTH('dbo.LocationMaster', 'EditComputer') IS NULL
    ALTER TABLE [dbo].[LocationMaster] ADD [EditComputer] [varchar](25) NOT NULL DEFAULT ('');
GO
IF COL_LENGTH('dbo.LocationMaster', 'QRCodeUrl') IS NULL
    ALTER TABLE [dbo].[LocationMaster] ADD [QRCodeUrl] [varchar](1000) NULL;
GO

-- PalletMaster
IF COL_LENGTH('dbo.PalletMaster', 'EntryComputer') IS NULL
    ALTER TABLE [dbo].[PalletMaster] ADD [EntryComputer] [varchar](25) NOT NULL DEFAULT ('');
GO
IF COL_LENGTH('dbo.PalletMaster', 'EditComputer') IS NULL
    ALTER TABLE [dbo].[PalletMaster] ADD [EditComputer] [varchar](25) NOT NULL DEFAULT ('');
GO
IF COL_LENGTH('dbo.PalletMaster', 'QRCodeUrl') IS NULL
    ALTER TABLE [dbo].[PalletMaster] ADD [QRCodeUrl] [varchar](1000) NULL;
GO

-- MaterialLoading
IF COL_LENGTH('dbo.MaterialLoading', 'FromDate') IS NULL
    ALTER TABLE [dbo].[MaterialLoading] ADD [FromDate] [date] NULL;
GO
IF COL_LENGTH('dbo.MaterialLoading', 'ToDate') IS NULL
    ALTER TABLE [dbo].[MaterialLoading] ADD [ToDate] [date] NULL;
GO
IF COL_LENGTH('dbo.MaterialLoading', 'DocNo') IS NULL
    ALTER TABLE [dbo].[MaterialLoading] ADD [DocNo] [varchar](100) NULL;
GO

-- MaterialLoadingDetails
IF COL_LENGTH('dbo.MaterialLoadingDetails', 'SalesAdviceDetailsId') IS NULL
    ALTER TABLE [dbo].[MaterialLoadingDetails] ADD [SalesAdviceDetailsId] [numeric](18, 0) NULL;
GO
IF COL_LENGTH('dbo.MaterialLoadingDetails', 'ShortCloseQty') IS NULL
    ALTER TABLE [dbo].[MaterialLoadingDetails] ADD [ShortCloseQty] [numeric](18, 3) NULL;
GO
IF COL_LENGTH('dbo.MaterialLoadingDetails', 'SalesAdviceCancellationBatchWiseDetailsId') IS NULL
    ALTER TABLE [dbo].[MaterialLoadingDetails] ADD [SalesAdviceCancellationBatchWiseDetailsId] [numeric](18, 0) NULL;
GO

-- ProdRecAtJobWorkerDetails
IF COL_LENGTH('dbo.ProdRecAtJobWorkerDetails', 'PalletMasterId') IS NULL
    ALTER TABLE [dbo].[ProdRecAtJobWorkerDetails] ADD [PalletMasterId] [numeric](18, 0) NULL;
GO
IF COL_LENGTH('dbo.ProdRecAtJobWorkerDetails', 'LocationMasterId') IS NULL
    ALTER TABLE [dbo].[ProdRecAtJobWorkerDetails] ADD [LocationMasterId] [numeric](18, 0) NULL;
GO
IF COL_LENGTH('dbo.ProdRecAtJobWorkerDetails', 'BatchStatus') IS NULL
    ALTER TABLE [dbo].[ProdRecAtJobWorkerDetails] ADD [BatchStatus] [varchar](25) NULL;
GO

-- StockReceipt
IF COL_LENGTH('dbo.StockReceipt', 'PartyAccountMasterId') IS NULL
    ALTER TABLE [dbo].[StockReceipt] ADD [PartyAccountMasterId] [numeric](18, 0) NULL;
GO

-- StockReceiptDetails
IF COL_LENGTH('dbo.StockReceiptDetails', 'PalletMasterId') IS NULL
    ALTER TABLE [dbo].[StockReceiptDetails] ADD [PalletMasterId] [numeric](18, 0) NULL;
GO
IF COL_LENGTH('dbo.StockReceiptDetails', 'LocationMasterId') IS NULL
    ALTER TABLE [dbo].[StockReceiptDetails] ADD [LocationMasterId] [numeric](18, 0) NULL;
GO
IF COL_LENGTH('dbo.StockReceiptDetails', 'BatchStatus') IS NULL
    ALTER TABLE [dbo].[StockReceiptDetails] ADD [BatchStatus] [varchar](25) NULL;
GO

-- UserMaster
IF COL_LENGTH('dbo.UserMaster', 'RestrictedDivisionMasterId') IS NULL
    ALTER TABLE [dbo].[UserMaster] ADD [RestrictedDivisionMasterId] [varchar](25) NULL;
GO


-- =============================================================================
-- SECTION 4: CREATE 20 History Tables (idempotent with IF OBJECT_ID IS NULL)
-- =============================================================================

-- Table: dbo.ItemConvertHistory
IF OBJECT_ID('dbo.ItemConvertHistory', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[ItemConvertHistory](
	[ItemConvertHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[ItemConvertId] [numeric](18, 0) NOT NULL,
	[CompanyMasterId] [numeric](18, 0) NOT NULL,
	[BranchGodownMasterId] [numeric](18, 0) NOT NULL,
	[FromPalletMasterId] [numeric](18, 0) NOT NULL,
	[ToPalletMasterId] [numeric](18, 0) NOT NULL,
	[FromLocationMasterId] [numeric](18, 0) NOT NULL,
	[ToLocationMasterId] [numeric](18, 0) NOT NULL,
	[DocumentDate] [date] NULL,
	[DocumentNo] [int] NOT NULL,
	[YearId] [int] NOT NULL,
	[EntryDateTime] [datetime] NULL,
	[EntryUserMasterId] [numeric](18, 0) NOT NULL,
	[EntryVersion] [varchar](12) NOT NULL,
	[EditDateTime] [datetime] NULL,
	[EditUserMasterId] [numeric](18, 0) NOT NULL,
	[EditVersion] [varchar](12) NOT NULL,
	[HistoryId] [bigint] NULL,
 CONSTRAINT [PK_ItemConvertHistory] PRIMARY KEY CLUSTERED 
(
	[ItemConvertHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[ItemConvertHistory] ADD CONSTRAINT [DF_ItemConvertHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
END
GO

-- Table: dbo.ItemConvertDetailsHistory
IF OBJECT_ID('dbo.ItemConvertDetailsHistory', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[ItemConvertDetailsHistory](
	[ItemConvertDetailsHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[ItemConvertDetailsId] [numeric](18, 0) NOT NULL,
	[ItemConvertId] [numeric](18, 0) NOT NULL,
	[ItemMasterId] [numeric](18, 0) NOT NULL,
	[Quantity] [decimal](18, 3) NOT NULL,
	[PendingQuantity] [decimal](18, 3) NOT NULL,
	[Unit] [varchar](10) NOT NULL,
	[BatchNo] [varchar](10) NOT NULL,
	[ReferanceBatchDetailsStockId] [numeric](18, 0) NOT NULL,
	[ReferanceType] [varchar](100) NULL,
	[TransactionType] [varchar](1) NOT NULL,
	[ParentItemConvertDetailsId] [numeric](18, 0) NOT NULL,
	[Remarks] [varchar](250) NOT NULL,
	[DocumentDetailsId] [decimal](18, 0) NULL,
	[DocumentType] [varchar](100) NULL,
	[DivisionMasterId] [numeric](18, 0) NOT NULL,
	[FromPalletMasterId] [numeric](18, 0) NULL,
	[FromLocationMasterId] [numeric](18, 0) NULL,
	[ToPalletMasterId] [numeric](18, 0) NULL,
	[ToLocationMasterId] [numeric](18, 0) NULL,
	[ItemConvertHistoryId] [bigint] NULL,
 CONSTRAINT [PK_ItemConvertDetailsHistory] PRIMARY KEY CLUSTERED 
(
	[ItemConvertDetailsHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[ItemConvertDetailsHistory] ADD CONSTRAINT [DF_ItemConvertDetailsHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
END
GO

-- Table: dbo.ItemConvertProdRecAtJobWorkerHistory
IF OBJECT_ID('dbo.ItemConvertProdRecAtJobWorkerHistory', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[ItemConvertProdRecAtJobWorkerHistory](
	[ItemConvertProdRecAtJobWorkerHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[ItemConvertProdRecAtJobWorkerId] [numeric](18, 0) NOT NULL,
	[CompanyMasterId] [numeric](18, 0) NOT NULL,
	[BranchGodownMasterId] [numeric](18, 0) NOT NULL,
	[FromPalletMasterId] [numeric](18, 0) NOT NULL,
	[ToPalletMasterId] [numeric](18, 0) NOT NULL,
	[FromLocationMasterId] [numeric](18, 0) NOT NULL,
	[ToLocationMasterId] [numeric](18, 0) NOT NULL,
	[DocumentDate] [date] NULL,
	[DocumentNo] [int] NOT NULL,
	[YearId] [int] NOT NULL,
	[EntryDateTime] [datetime] NULL,
	[EntryUserMasterId] [numeric](18, 0) NOT NULL,
	[EntryVersion] [varchar](12) NOT NULL,
	[EditDateTime] [datetime] NULL,
	[EditUserMasterId] [numeric](18, 0) NOT NULL,
	[EditVersion] [varchar](12) NOT NULL,
	[HistoryId] [bigint] NULL,
 CONSTRAINT [PK_ItemConvertProdRecAtJobWorkerHistory] PRIMARY KEY CLUSTERED 
(
	[ItemConvertProdRecAtJobWorkerHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorkerHistory] ADD CONSTRAINT [DF_ItemConvertProdRecAtJobWorkerHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
END
GO

-- Table: dbo.ItemConvertProdRecAtJobWorkerDetailsHistory
IF OBJECT_ID('dbo.ItemConvertProdRecAtJobWorkerDetailsHistory', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetailsHistory](
	[ItemConvertProdRecAtJobWorkerDetailsHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[ItemConvertProdRecAtJobWorkerDetailsId] [numeric](18, 0) NOT NULL,
	[ItemConvertProdRecAtJobWorkerId] [numeric](18, 0) NOT NULL,
	[ItemMasterId] [numeric](18, 0) NOT NULL,
	[Quantity] [decimal](18, 3) NOT NULL,
	[PendingQuantity] [decimal](18, 3) NOT NULL,
	[Unit] [varchar](10) NOT NULL,
	[BatchNo] [varchar](10) NOT NULL,
	[ReferanceBatchDetailsStockId] [numeric](18, 0) NOT NULL,
	[ReferanceType] [varchar](100) NULL,
	[TransactionType] [varchar](1) NOT NULL,
	[ParentItemConvertProdRecAtJobWorkerDetailsId] [numeric](18, 0) NOT NULL,
	[Remarks] [varchar](250) NOT NULL,
	[DocumentDetailsId] [decimal](18, 0) NULL,
	[DocumentType] [varchar](100) NULL,
	[DivisionMasterId] [numeric](18, 0) NOT NULL,
	[FromPalletMasterId] [numeric](18, 0) NULL,
	[FromLocationMasterId] [numeric](18, 0) NULL,
	[ToPalletMasterId] [numeric](18, 0) NULL,
	[ToLocationMasterId] [numeric](18, 0) NULL,
	[ItemConvertProdRecAtJobWorkerHistoryId] [bigint] NULL,
 CONSTRAINT [PK_ItemConvertProdRecAtJobWorkerDetailsHistory] PRIMARY KEY CLUSTERED 
(
	[ItemConvertProdRecAtJobWorkerDetailsHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetailsHistory] ADD CONSTRAINT [DF_ItemConvertProdRecAtJobWorkerDetailsHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
END
GO

-- Table: dbo.LocationTransferHistory
IF OBJECT_ID('dbo.LocationTransferHistory', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[LocationTransferHistory](
	[LocationTransferHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[LocationTransferId] [numeric](18, 0) NOT NULL,
	[CompanyMasterId] [numeric](18, 0) NOT NULL,
	[BranchGodownMasterId] [numeric](18, 0) NOT NULL,
	[GodownMasterId] [numeric](18, 0) NOT NULL,
	[CurrentLocationMasterId] [numeric](18, 0) NOT NULL,
	[ToLocationMasterId] [numeric](18, 0) NOT NULL,
	[PalletMasterId] [numeric](18, 0) NOT NULL,
	[DocumentDate] [date] NULL,
	[DocumentNo] [int] NOT NULL,
	[YearId] [int] NOT NULL,
	[EntryDateTime] [datetime] NULL,
	[EntryUserMasterId] [numeric](18, 0) NOT NULL,
	[EntryVersion] [varchar](12) NOT NULL,
	[EditDateTime] [datetime] NULL,
	[EditUserMasterId] [numeric](18, 0) NOT NULL,
	[EditVersion] [varchar](12) NOT NULL,
	[HistoryId] [bigint] NULL,
 CONSTRAINT [PK_LocationTransferHistory] PRIMARY KEY CLUSTERED 
(
	[LocationTransferHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[LocationTransferHistory] ADD CONSTRAINT [DF_LocationTransferHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
END
GO

-- Table: dbo.LocationTransferDetailsHistory
IF OBJECT_ID('dbo.LocationTransferDetailsHistory', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[LocationTransferDetailsHistory](
	[LocationTransferDetailsHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[LocationTransferDetailsId] [numeric](18, 0) NOT NULL,
	[LocationTransferId] [numeric](18, 0) NOT NULL,
	[ItemMasterId] [numeric](18, 0) NOT NULL,
	[Quantity] [decimal](18, 3) NOT NULL,
	[PendingQuantity] [decimal](18, 3) NOT NULL,
	[Unit] [varchar](10) NOT NULL,
	[BatchNo] [varchar](10) NOT NULL,
	[ReferanceBatchDetailsStockId] [numeric](18, 0) NOT NULL,
	[ReferanceType] [varchar](100) NULL,
	[Remarks] [varchar](250) NOT NULL,
	[DocumentDetailsId] [decimal](18, 0) NULL,
	[DocumentType] [varchar](100) NULL,
	[DivisionMasterId] [numeric](18, 0) NOT NULL,
	[LocationTransferHistoryId] [bigint] NULL,
 CONSTRAINT [PK_LocationTransferDetailsHistory] PRIMARY KEY CLUSTERED 
(
	[LocationTransferDetailsHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[LocationTransferDetailsHistory] ADD CONSTRAINT [DF_LocationTransferDetailsHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
END
GO

-- Table: dbo.MaterialLoadingHistory
IF OBJECT_ID('dbo.MaterialLoadingHistory', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[MaterialLoadingHistory](
	[MaterialLoadingHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[MaterialLoadingId] [numeric](18, 0) NOT NULL,
	[CompanyMasterId] [numeric](18, 0) NOT NULL,
	[BranchGodownMasterId] [numeric](18, 0) NOT NULL,
	[PartyAccountMasterId] [numeric](18, 0) NOT NULL,
	[PalletMasterId] [numeric](18, 0) NOT NULL,
	[LocationMasterId] [numeric](18, 0) NOT NULL,
	[DocumentDate] [date] NULL,
	[DocumentNo] [int] NOT NULL,
	[YearId] [int] NOT NULL,
	[EntryDateTime] [datetime] NULL,
	[EntryUserMasterId] [numeric](18, 0) NOT NULL,
	[EntryVersion] [varchar](12) NOT NULL,
	[EditDateTime] [datetime] NULL,
	[EditUserMasterId] [numeric](18, 0) NOT NULL,
	[EditVersion] [varchar](12) NOT NULL,
	[FromDate] [date] NULL,
	[ToDate] [date] NULL,
	[DocNo] [varchar](100) NULL,
	[HistoryId] [bigint] NULL,
 CONSTRAINT [PK_MaterialLoadingHistory] PRIMARY KEY CLUSTERED 
(
	[MaterialLoadingHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[MaterialLoadingHistory] ADD CONSTRAINT [DF_MaterialLoadingHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
END
GO

-- Table: dbo.MaterialLoadingDetailsHistory
IF OBJECT_ID('dbo.MaterialLoadingDetailsHistory', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[MaterialLoadingDetailsHistory](
	[MaterialLoadingDetailsHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[MaterialLoadingDetailsId] [numeric](18, 0) NOT NULL,
	[MaterialLoadingId] [numeric](18, 0) NOT NULL,
	[ItemMasterId] [numeric](18, 0) NOT NULL,
	[LodingQty] [decimal](18, 3) NOT NULL,
	[BreakageQty] [decimal](18, 3) NOT NULL,
	[Unit] [varchar](10) NOT NULL,
	[BatchNo] [varchar](10) NOT NULL,
	[SalesAdviceDetailsCalculationId] [decimal](18, 0) NULL,
	[DivisionMasterId] [numeric](18, 0) NOT NULL,
	[SalesAdviceDetailsId] [numeric](18, 0) NULL,
	[ShortCloseQty] [numeric](18, 3) NULL,
	[SalesAdviceCancellationBatchWiseDetailsId] [numeric](18, 0) NULL,
	[MaterialLoadingHistoryId] [bigint] NULL,
 CONSTRAINT [PK_MaterialLoadingDetailsHistory] PRIMARY KEY CLUSTERED 
(
	[MaterialLoadingDetailsHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[MaterialLoadingDetailsHistory] ADD CONSTRAINT [DF_MaterialLoadingDetailsHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
END
GO

-- Table: dbo.MaterialLoadingDetailsPalletLinkHistory
IF OBJECT_ID('dbo.MaterialLoadingDetailsPalletLinkHistory', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[MaterialLoadingDetailsPalletLinkHistory](
	[MaterialLoadingDetailsPalletLinkHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[MaterialLoadingDetailsPalletLinkId] [numeric](18, 0) NOT NULL,
	[MaterialLoadingDetailsId] [numeric](18, 0) NOT NULL,
	[MaterialLoadingId] [numeric](18, 0) NOT NULL,
	[PalletMasterId] [numeric](18, 0) NOT NULL,
	[LocationMasterId] [numeric](18, 0) NOT NULL,
	[DocumentDetailsId] [decimal](18, 0) NULL,
	[DocumentType] [varchar](100) NULL,
	[ReferanceBatchDetailsStockId] [numeric](18, 0) NOT NULL,
	[ReferanceType] [varchar](100) NULL,
	[Quantity] [numeric](18, 3) NOT NULL,
	[LodingQty] [numeric](18, 2) NULL,
	[BreakageQty] [numeric](18, 2) NULL,
	[MaterialLoadingDetailsHistoryId] [bigint] NULL,
 CONSTRAINT [PK_MaterialLoadingDetailsPalletLinkHistory] PRIMARY KEY CLUSTERED 
(
	[MaterialLoadingDetailsPalletLinkHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[MaterialLoadingDetailsPalletLinkHistory] ADD CONSTRAINT [DF_MaterialLoadingDetailsPalletLinkHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
END
GO

-- Table: dbo.PalletTransferHistory
IF OBJECT_ID('dbo.PalletTransferHistory', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PalletTransferHistory](
	[PalletTransferHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[PalletTransferId] [numeric](18, 0) NOT NULL,
	[CompanyMasterId] [numeric](18, 0) NOT NULL,
	[BranchGodownMasterId] [numeric](18, 0) NOT NULL,
	[FromPalletMasterId] [numeric](18, 0) NOT NULL,
	[ToPalletMasterId] [numeric](18, 0) NOT NULL,
	[FromLocationMasterId] [numeric](18, 0) NOT NULL,
	[ToLocationMasterId] [numeric](18, 0) NOT NULL,
	[DocumentDate] [date] NULL,
	[DocumentNo] [int] NOT NULL,
	[YearId] [int] NOT NULL,
	[EntryDateTime] [datetime] NULL,
	[EntryUserMasterId] [numeric](18, 0) NOT NULL,
	[EntryVersion] [varchar](12) NOT NULL,
	[EditDateTime] [datetime] NULL,
	[EditUserMasterId] [numeric](18, 0) NOT NULL,
	[EditVersion] [varchar](12) NOT NULL,
	[HistoryId] [bigint] NULL,
 CONSTRAINT [PK_PalletTransferHistory] PRIMARY KEY CLUSTERED 
(
	[PalletTransferHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[PalletTransferHistory] ADD CONSTRAINT [DF_PalletTransferHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
END
GO

-- Table: dbo.PalletTransferDetailsHistory
IF OBJECT_ID('dbo.PalletTransferDetailsHistory', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PalletTransferDetailsHistory](
	[PalletTransferDetailsHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[PalletTransferDetailsId] [numeric](18, 0) NOT NULL,
	[PalletTransferId] [numeric](18, 0) NOT NULL,
	[ItemMasterId] [numeric](18, 0) NOT NULL,
	[Quantity] [decimal](18, 3) NOT NULL,
	[PendingQuantity] [decimal](18, 3) NOT NULL,
	[Unit] [varchar](10) NOT NULL,
	[BatchNo] [varchar](10) NOT NULL,
	[ReferanceBatchDetailsStockId] [numeric](18, 0) NOT NULL,
	[ReferanceType] [varchar](100) NULL,
	[Remarks] [varchar](250) NOT NULL,
	[DocumentDetailsId] [decimal](18, 0) NULL,
	[DocumentType] [varchar](100) NULL,
	[DivisionMasterId] [numeric](18, 0) NOT NULL,
	[PalletTransferHistoryId] [bigint] NULL,
 CONSTRAINT [PK_PalletTransferDetailsHistory] PRIMARY KEY CLUSTERED 
(
	[PalletTransferDetailsHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[PalletTransferDetailsHistory] ADD CONSTRAINT [DF_PalletTransferDetailsHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
END
GO

-- Table: dbo.ProdRecAtJobWorkerHistory
IF OBJECT_ID('dbo.ProdRecAtJobWorkerHistory', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[ProdRecAtJobWorkerHistory](
	[ProdRecAtJobWorkerHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[ProdRecAtJobWorkerId] [numeric](18, 0) NOT NULL,
	[CompanyMasterId] [numeric](18, 0) NOT NULL,
	[BranchGodownMasterId] [numeric](18, 0) NOT NULL,
	[GodownMasterId] [numeric](18, 0) NOT NULL,
	[CategoryMasterId] [numeric](18, 0) NOT NULL,
	[DivisionMasterId] [numeric](18, 0) NOT NULL,
	[LocationMasterId] [numeric](18, 0) NOT NULL,
	[PalletMasterId] [numeric](18, 0) NOT NULL,
	[PartyAccountMasterId] [numeric](18, 0) NOT NULL,
	[DocumentDate] [date] NULL,
	[DocumentNo] [int] NOT NULL,
	[YearId] [int] NOT NULL,
	[EntryDateTime] [datetime] NULL,
	[EntryUserMasterId] [numeric](18, 0) NOT NULL,
	[EntryVersion] [varchar](12) NOT NULL,
	[EditDateTime] [datetime] NULL,
	[EditUserMasterId] [numeric](18, 0) NOT NULL,
	[EditVersion] [varchar](12) NOT NULL,
	[HistoryId] [bigint] NULL,
 CONSTRAINT [PK_ProdRecAtJobWorkerHistory] PRIMARY KEY CLUSTERED 
(
	[ProdRecAtJobWorkerHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[ProdRecAtJobWorkerHistory] ADD CONSTRAINT [DF_ProdRecAtJobWorkerHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
END
GO

-- Table: dbo.ProdRecAtJobWorkerDetailsHistory
IF OBJECT_ID('dbo.ProdRecAtJobWorkerDetailsHistory', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[ProdRecAtJobWorkerDetailsHistory](
	[ProdRecAtJobWorkerDetailsHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[ProdRecAtJobWorkerDetailsId] [numeric](18, 0) NOT NULL,
	[ProdRecAtJobWorkerId] [numeric](18, 0) NOT NULL,
	[ItemMasterId] [numeric](18, 0) NOT NULL,
	[Quantity] [decimal](18, 3) NOT NULL,
	[PendingQuantity] [decimal](18, 3) NOT NULL,
	[Unit] [varchar](10) NOT NULL,
	[BatchNo] [varchar](10) NOT NULL,
	[ReferanceBatchDetailsStockId] [numeric](18, 0) NOT NULL,
	[ReferanceType] [varchar](100) NULL,
	[Remarks] [varchar](250) NOT NULL,
	[DivisionMasterId] [numeric](18, 0) NOT NULL,
	[PalletMasterId] [numeric](18, 0) NULL,
	[LocationMasterId] [numeric](18, 0) NULL,
	[BatchStatus] [varchar](25) NULL,
	[ProdRecAtJobWorkerHistoryId] [bigint] NULL,
 CONSTRAINT [PK_ProdRecAtJobWorkerDetailsHistory] PRIMARY KEY CLUSTERED 
(
	[ProdRecAtJobWorkerDetailsHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[ProdRecAtJobWorkerDetailsHistory] ADD CONSTRAINT [DF_ProdRecAtJobWorkerDetailsHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
END
GO

-- Table: dbo.StockReceiptHistory
IF OBJECT_ID('dbo.StockReceiptHistory', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[StockReceiptHistory](
	[StockReceiptHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[StockReceiptId] [numeric](18, 0) NOT NULL,
	[CompanyMasterId] [numeric](18, 0) NOT NULL,
	[BranchGodownMasterId] [numeric](18, 0) NOT NULL,
	[GodownMasterId] [numeric](18, 0) NOT NULL,
	[CategoryMasterId] [numeric](18, 0) NOT NULL,
	[DivisionMasterId] [numeric](18, 0) NOT NULL,
	[LocationMasterId] [numeric](18, 0) NOT NULL,
	[PalletMasterId] [numeric](18, 0) NOT NULL,
	[DocumentDate] [date] NULL,
	[DocumentNo] [int] NOT NULL,
	[YearId] [int] NOT NULL,
	[EntryDateTime] [datetime] NULL,
	[EntryUserMasterId] [numeric](18, 0) NOT NULL,
	[EntryVersion] [varchar](12) NOT NULL,
	[EditDateTime] [datetime] NULL,
	[EditUserMasterId] [numeric](18, 0) NOT NULL,
	[EditVersion] [varchar](12) NOT NULL,
	[PartyAccountMasterId] [numeric](18, 0) NULL,
	[HistoryId] [bigint] NULL,
 CONSTRAINT [PK_StockReceiptHistory] PRIMARY KEY CLUSTERED 
(
	[StockReceiptHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[StockReceiptHistory] ADD CONSTRAINT [DF_StockReceiptHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
END
GO

-- Table: dbo.StockReceiptDetailsHistory
IF OBJECT_ID('dbo.StockReceiptDetailsHistory', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[StockReceiptDetailsHistory](
	[StockReceiptDetailsHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[StockReceiptDetailsId] [numeric](18, 0) NOT NULL,
	[StockReceiptId] [numeric](18, 0) NOT NULL,
	[ItemMasterId] [numeric](18, 0) NOT NULL,
	[Quantity] [decimal](18, 3) NOT NULL,
	[PendingQuantity] [decimal](18, 3) NOT NULL,
	[Unit] [varchar](10) NOT NULL,
	[BatchNo] [varchar](10) NOT NULL,
	[ReferanceBatchDetailsStockId] [numeric](18, 0) NOT NULL,
	[ReferanceType] [varchar](100) NULL,
	[Remarks] [varchar](250) NOT NULL,
	[DivisionMasterId] [numeric](18, 0) NOT NULL,
	[PalletMasterId] [numeric](18, 0) NULL,
	[LocationMasterId] [numeric](18, 0) NULL,
	[BatchStatus] [varchar](25) NULL,
	[StockReceiptHistoryId] [bigint] NULL,
 CONSTRAINT [PK_StockReceiptDetailsHistory] PRIMARY KEY CLUSTERED 
(
	[StockReceiptDetailsHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[StockReceiptDetailsHistory] ADD CONSTRAINT [DF_StockReceiptDetailsHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
END
GO

-- Table: dbo.LocationMasterHistory
IF OBJECT_ID('dbo.LocationMasterHistory', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[LocationMasterHistory](
	[LocationMasterHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[LocationMasterId] [numeric](18, 0) NOT NULL,
	[GodownMasterId] [numeric](18, 0) NOT NULL,
	[LocationCode] [char](10) NOT NULL,
	[LocationName] [varchar](50) NOT NULL,
	[DeActivated] [bit] NOT NULL,
	[EntryComputer] [varchar](25) NOT NULL,
	[EntryDateTime] [datetime] NULL,
	[EntryUserMasterId] [numeric](18, 0) NOT NULL,
	[EntryVersion] [varchar](12) NOT NULL,
	[EditComputer] [varchar](25) NOT NULL,
	[EditDateTime] [datetime] NULL,
	[EditUserMasterId] [numeric](18, 0) NOT NULL,
	[EditVersion] [varchar](12) NOT NULL,
	[QRCodeUrl] [varchar](1000) NULL,
	[HistoryId] [bigint] NULL,
 CONSTRAINT [PK_LocationMasterHistory] PRIMARY KEY CLUSTERED 
(
	[LocationMasterHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[LocationMasterHistory] ADD CONSTRAINT [DF_LocationMasterHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
END
GO

-- Table: dbo.PalletMasterHistory
IF OBJECT_ID('dbo.PalletMasterHistory', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[PalletMasterHistory](
	[PalletMasterHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[PalletMasterId] [numeric](18, 0) NOT NULL,
	[PalletCode] [char](10) NOT NULL,
	[PalletName] [varchar](50) NOT NULL,
	[DeActivated] [bit] NOT NULL,
	[EntryComputer] [varchar](25) NOT NULL,
	[EntryDateTime] [datetime] NULL,
	[EntryUserMasterId] [numeric](18, 0) NOT NULL,
	[EntryVersion] [varchar](12) NOT NULL,
	[EditComputer] [varchar](25) NOT NULL,
	[EditDateTime] [datetime] NULL,
	[EditUserMasterId] [numeric](18, 0) NOT NULL,
	[EditVersion] [varchar](12) NOT NULL,
	[QRCodeUrl] [varchar](1000) NULL,
	[HistoryId] [bigint] NULL,
 CONSTRAINT [PK_PalletMasterHistory] PRIMARY KEY CLUSTERED 
(
	[PalletMasterHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[PalletMasterHistory] ADD CONSTRAINT [DF_PalletMasterHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
END
GO

-- Table: dbo.UserMasterHistory
IF OBJECT_ID('dbo.UserMasterHistory', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[UserMasterHistory](
	[UserMasterHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[UserMasterId] [numeric](18, 0) NOT NULL,
	[UserRoleId] [numeric](18, 0) NOT NULL,
	[UserName] [varchar](50) NOT NULL,
	[Password] [nvarchar](50) NOT NULL,
	[AccountMasterId] [numeric](18, 0) NOT NULL,
	[CompanyMasterId] [numeric](18, 0) NOT NULL,
	[BranchGodownMasterId] [numeric](18, 0) NOT NULL,
	[GodownMasterId] [numeric](18, 0) NOT NULL,
	[EntryUserMasterId] [numeric](18, 0) NOT NULL,
	[EntryDateTime] [datetime] NOT NULL,
	[EntryVersion] [varchar](12) NOT NULL,
	[EditUserMasterId] [numeric](18, 0) NULL,
	[EditDateTime] [datetime] NULL,
	[EditVersion] [varchar](12) NOT NULL,
	[DeActivated] [bit] NULL,
	[ProfilePic] [varchar](200) NULL,
	[RestrictedDivisionMasterId] [varchar](25) NULL,
	[HistoryId] [bigint] NULL,
 CONSTRAINT [PK_UserMasterHistory] PRIMARY KEY CLUSTERED 
(
	[UserMasterHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[UserMasterHistory] ADD CONSTRAINT [DF_UserMasterHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
END
GO

-- Table: dbo.UserRoleHistory
IF OBJECT_ID('dbo.UserRoleHistory', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[UserRoleHistory](
	[UserRoleHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[UserRoleId] [numeric](18, 0) NOT NULL,
	[UserRoleName] [varchar](100) NOT NULL,
	[EntryUserMasterId] [numeric](18, 0) NOT NULL,
	[EntryDateTime] [datetime] NOT NULL,
	[EntryVersion] [varchar](12) NOT NULL,
	[EditUserMasterId] [numeric](18, 0) NULL,
	[EditDateTime] [datetime] NULL,
	[EditVersion] [varchar](12) NOT NULL,
	[DeActivated] [bit] NULL,
	[HistoryId] [bigint] NULL,
 CONSTRAINT [PK_UserRoleHistory] PRIMARY KEY CLUSTERED 
(
	[UserRoleHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[UserRoleHistory] ADD CONSTRAINT [DF_UserRoleHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
END
GO

-- Table: dbo.UserRoleDetailsHistory
IF OBJECT_ID('dbo.UserRoleDetailsHistory', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[UserRoleDetailsHistory](
	[UserRoleDetailsHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[UserRoleDetailsId] [numeric](18, 0) NOT NULL,
	[UserRoleId] [numeric](18, 0) NOT NULL,
	[FormId] [numeric](18, 0) NOT NULL,
	[AllowRights] [bit] NULL,
	[AllowAdd] [bit] NULL,
	[AllowView] [bit] NULL,
	[AllowEdit] [bit] NULL,
	[AllowDelete] [bit] NULL,
	[MenuType] [char](1) NOT NULL,
	[UserRoleHistoryId] [bigint] NULL,
 CONSTRAINT [PK_UserRoleDetailsHistory] PRIMARY KEY CLUSTERED 
(
	[UserRoleDetailsHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[UserRoleDetailsHistory] ADD CONSTRAINT [DF_UserRoleDetailsHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
END
GO

-- =============================================================================
-- SECTION 5: 40 Updated Stored Procedures (DROP & CREATE)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- SP 1/42: Transaction\PalletTransfer\WMS_PalletTransferInsertUpdate.sql
-- -----------------------------------------------------------------------------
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

-- -----------------------------------------------------------------------------
-- SP 2/42: Transaction\PalletTransfer\WMS_PalletTransferDelete.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_PalletTransferDelete')
BEGIN
	DROP PROCEDURE WMS_PalletTransferDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_PalletTransferDelete 
* PURPOSE	: For delete the PalletTransfer records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_PalletTransferDelete]
(
	@palletTransferId NUMERIC(18,0),
	@returnValue bit OUT,
	@actionByUserMasterId BIGINT = NULL,
	@actionReason VARCHAR(1000) = NULL
)
WITH ENCRYPTION
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @documentType VARCHAR(50);
	DECLARE @sqlString NVARCHAR(max) =''
	DECLARE @historyId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM PalletTransfer  WITH(NOLOCK) WHERE PalletTransferId=@palletTransferId)
	BEGIN
		SET @effActionBy = ISNULL(@actionByUserMasterId, 0);

		INSERT INTO PalletTransferHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			PalletTransferId, CompanyMasterId, BranchGodownMasterId, FromPalletMasterId, ToPalletMasterId,
			FromLocationMasterId, ToLocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			PalletTransferId, CompanyMasterId, BranchGodownMasterId, FromPalletMasterId, ToPalletMasterId,
			FromLocationMasterId, ToLocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		FROM PalletTransfer WITH(NOLOCK)
		WHERE PalletTransferId = @palletTransferId;

		SET @historyId = SCOPE_IDENTITY();

		INSERT INTO PalletTransferDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			PalletTransferDetailsId, PalletTransferId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DocumentDetailsId, DocumentType, DivisionMasterId, PalletTransferHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			PalletTransferDetailsId, PalletTransferId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DocumentDetailsId, DocumentType, DivisionMasterId, @historyId
		FROM PalletTransferDetails WITH(NOLOCK)
		WHERE PalletTransferId = @palletTransferId;

		SELECT @documentType = DocumentType
		FROM PalletTransferDetails
		WHERE palletTransferId=@palletTransferId
		
		IF LEN(@documentType)>0   ----Change by Nitin 190923
		BEGIN
		
		SET @sqlString = '
		UPDATE TD SET 
		TD.PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
		FROM '+@documentType+'Details TD
		INNER JOIN PalletTransferDetails LTD
		ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
		WHERE LTD.PalletTransferId =' + CONVERT(VARCHAR(18), @palletTransferId)
		
		EXEC (@sqlString)
		
		END

		DELETE FROM PalletTransferDetails where palletTransferId=@palletTransferId
		DELETE FROM PalletTransfer where palletTransferId=@palletTransferId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 3/42: Transaction\PalletTransfer\WMS_PalletTransferDetailsInsertUpdate.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_PalletTransferDetailsInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_PalletTransferDetailsInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_PalletTransferDetailsInsertUpdate 
* PURPOSE	: For insert the PalletTransfer records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_PalletTransferDetailsInsertUpdate]
(
	@palletTransferDetailsId NUMERIC(18,0),
	@palletTransferId NUMERIC(18,0),
	@itemMasterId NUMERIC(18,0),
	@quantity NUMERIC(18,3),
	@preQuantity NUMERIC(18,3),
	@pendingQuantity NUMERIC(18,3),
	@unit VARCHAR(10),
	@batchNo VARCHAR(10),
	@referanceBatchDetailsStockId  NUMERIC(18,0),
	@referanceType VARCHAR(100),
	@remarks  VARCHAR(250),
	@documentDetailsId NUMERIC(18,0),
	@documentType VARCHAR(100),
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
	
	
	IF NOT EXISTS (SELECT 1 FROM PalletTransferDetails WITH(NOLOCK) WHERE PalletTransferDetailsId = @palletTransferDetailsId)
	BEGIN
		INSERT INTO PalletTransferDetails 
		(
		PalletTransferId,
		ItemMasterId,
		Quantity,
		PendingQuantity,
		Unit,
		BatchNo,
		ReferanceBatchDetailsStockId,
		ReferanceType,
		Remarks,
		DocumentDetailsId,
		DocumentType,
		DivisionMasterId
		)
		VALUES
		(
		@palletTransferId,
		@itemMasterId,
		@quantity,
		@quantity,
		@unit,
		@batchNo,
		@referanceBatchDetailsStockId,
		@referanceType,
		@remarks,
		@documentDetailsId,
		@documentType,
		@divisionMasterId
		)

		SET @returnValue = @@IDENTITY
	
	END
	ELSE
	BEGIN
		SELECT @parentHistoryId = PT.HistoryId,
		       @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM PalletTransfer PT WITH(NOLOCK)
		WHERE PT.PalletTransferId = @palletTransferId;

		INSERT INTO PalletTransferDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			PalletTransferDetailsId, PalletTransferId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DocumentDetailsId, DocumentType, DivisionMasterId, PalletTransferHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'UPDATE', @actionReason,
			PalletTransferDetailsId, PalletTransferId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DocumentDetailsId, DocumentType, DivisionMasterId, @parentHistoryId
		FROM PalletTransferDetails WITH(NOLOCK)
		WHERE PalletTransferDetailsId = @palletTransferDetailsId;

		UPDATE palletTransferDetails
		SET
			PalletTransferId = @palletTransferId,
			ItemMasterId = @itemMasterId,
			Quantity = @quantity,
			PendingQuantity = @quantity - (quantity - PendingQuantity),
			Unit= @unit,
			BatchNo = @batchNo,
			ReferanceBatchDetailsStockId = @referanceBatchDetailsStockId,
			ReferanceType = @referanceType,
			Remarks = @remarks,
			DocumentDetailsId = @documentDetailsId,
			DocumentType = @documentType,
			DivisionMasterId = @divisionMasterId
			WHERE palletTransferDetailsId=@palletTransferDetailsId			

			set @returnValue = @palletTransferDetailsId
	END
	IF @returnValue > 0
		BEGIN  
			
			IF  @documentType = 'ItemConvertProdRecAtJobWorker'
			BEGIN
				UPDATE ItemConvertProdRecAtJobWorkerDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
				WHERE ItemConvertProdRecAtJobWorkerDetailsId = @documentDetailsId 
				OR ParentItemConvertProdRecAtJobWorkerDetailsId = @documentDetailsId				
				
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
				
				IF @documentType<>'' ---Change by Nitin 190923
				BEGIN
				
					DECLARE @sqlString NVARCHAR(max) =''
					SET @sqlString = '
					UPDATE  '+@documentType+'Details 
					SET PendingQuantity = (PendingQuantity + ' + CONVERT(VARCHAR(18), @preQuantity) + ') - ' + CONVERT(VARCHAR(18), @quantity) + '
					WHERE '+@documentType+'DetailsId =' + CONVERT(VARCHAR(18), @documentDetailsId)
					
					EXEC (@sqlString)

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
			--IF @documentType = 'StockReceipt'
			--BEGIN
			--	UPDATE StockReceiptDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
			--	WHERE StockReceiptDetailsId = @documentDetailsId
			--END
			--ELSE IF @documentType = 'LocationTransfer'
			--BEGIN
			--	UPDATE LocationTransferDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
			--	WHERE LocationTransferDetailsId = @documentDetailsId
			--END
			--ELSE IF  @documentType = 'PalletTransfer'
			--BEGIN
			--	UPDATE PalletTransferDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
			--	WHERE PalletTransferDetailsId = @documentDetailsId
			--END
			--ELSE IF  @documentType = 'ItemConvert'
			--BEGIN
			--	UPDATE ItemConvertDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
			--	WHERE ItemConvertDetailsId = @documentDetailsId OR ParentItemConvertDetailsId = @documentDetailsId
			--END
		END
	RETURN @returnValue



	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 4/42: Transaction\PalletTransfer\WMS_PalletTransferDetailsDelete.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_PalletTransferDetailsDelete')
BEGIN
	DROP PROCEDURE WMS_PalletTransferDetailsDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_PalletTransferDetailsDelete 
* PURPOSE	: For delete the user records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_PalletTransferDetailsDelete]
(
	@palletTransferDetailsId NUMERIC(18,0),
	@returnValue bit OUT,
	@actionByUserMasterId BIGINT = NULL,
	@actionReason VARCHAR(1000) = NULL
)
WITH ENCRYPTION
AS
BEGIN

	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @documentType VARCHAR(50);
	DECLARE @documentDetailsId NUMERIC(18,0);
	DECLARE @preQuantity NUMERIC(18,0)
	DECLARE @sqlString NVARCHAR(max) =''
	DECLARE @parentHistoryId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM PalletTransferDetails  WITH(NOLOCK) WHERE PalletTransferDetailsId =@palletTransferDetailsId)
	BEGIN
		SELECT @parentHistoryId = PT.HistoryId,
		       @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM PalletTransferDetails PTD WITH(NOLOCK)
		LEFT JOIN PalletTransfer PT WITH(NOLOCK) ON PT.PalletTransferId = PTD.PalletTransferId
		WHERE PTD.PalletTransferDetailsId = @palletTransferDetailsId;

		INSERT INTO PalletTransferDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			PalletTransferDetailsId, PalletTransferId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DocumentDetailsId, DocumentType, DivisionMasterId, PalletTransferHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			PalletTransferDetailsId, PalletTransferId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DocumentDetailsId, DocumentType, DivisionMasterId, @parentHistoryId
		FROM PalletTransferDetails WITH(NOLOCK)
		WHERE PalletTransferDetailsId = @palletTransferDetailsId;
		
		SELECT @documentType = DocumentType
		FROM PalletTransferDetails
		WHERE PalletTransferDetailsId=@palletTransferDetailsId
		
		IF LEN(@documentType)>0 ---Change by Nitin 190923
		BEGIN
		
			SET @sqlString = '
			UPDATE TD SET 
			TD.PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
			FROM '+@documentType+'Details TD
			INNER JOIN PalletTransferDetails LTD
			ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
			WHERE LTD.PalletTransferDetailsId =' + CONVERT(VARCHAR(18), @palletTransferDetailsId)
			
			EXEC (@sqlString)
			
		END
		

		DELETE FROM PalletTransferDetails where PalletTransferDetailsId=@palletTransferDetailsId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 5/42: Transaction\LocationTransfer\WMS_LocationTransferInsertUpdate.sql
-- -----------------------------------------------------------------------------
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

-- -----------------------------------------------------------------------------
-- SP 6/42: Transaction\LocationTransfer\WMS_LocationTransferDelete.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationTransferDelete')
BEGIN
	DROP PROCEDURE WMS_LocationTransferDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_LocationTransferDelete 
* PURPOSE	: For delete the LocationTransfer records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_LocationTransferDelete]
(
	@locationTransferId NUMERIC(18,0),
	@returnValue bit OUT,
	@actionByUserMasterId BIGINT = NULL,
	@actionReason VARCHAR(1000) = NULL
)
WITH ENCRYPTION
AS

BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @documentType VARCHAR(50);
	DECLARE @sqlString NVARCHAR(max) =''
	DECLARE @historyId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM LocationTransfer  WITH(NOLOCK) WHERE LocationTransferId=@locationTransferId)
	BEGIN
		SET @effActionBy = ISNULL(@actionByUserMasterId, 0);

		INSERT INTO LocationTransferHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			LocationTransferId, CompanyMasterId, BranchGodownMasterId, GodownMasterId,
			CurrentLocationMasterId, ToLocationMasterId, PalletMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			LocationTransferId, CompanyMasterId, BranchGodownMasterId, GodownMasterId,
			CurrentLocationMasterId, ToLocationMasterId, PalletMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		FROM LocationTransfer WITH(NOLOCK)
		WHERE LocationTransferId = @locationTransferId;

		SET @historyId = SCOPE_IDENTITY();

		INSERT INTO LocationTransferDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			LocationTransferDetailsId, LocationTransferId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DocumentDetailsId, DocumentType, DivisionMasterId, LocationTransferHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			LocationTransferDetailsId, LocationTransferId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DocumentDetailsId, DocumentType, DivisionMasterId, @historyId
		FROM LocationTransferDetails WITH(NOLOCK)
		WHERE LocationTransferId = @locationTransferId;

		SELECT @documentType = DocumentType
		FROM LocationTransferDetails
		WHERE LocationTransferId=@locationTransferId
		
		IF LEN(@documentType)>0 -- CHANGE BY NISARGI 09102023
		BEGIN
		
			SET @sqlString = '
			UPDATE TD SET 
			TD.PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
			FROM '+@documentType+'Details TD
			INNER JOIN LocationTransferDetails LTD
			ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
			WHERE LTD.LocationTransferId =' + CONVERT(VARCHAR(18), @locationTransferId)
			
			EXEC (@sqlString)

		END

		DELETE FROM LocationTransferDetails WHERE LocationTransferId=@locationTransferId
		DELETE FROM LocationTransfer WHERE LocationTransferId=@locationTransferId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 7/42: Transaction\LocationTransfer\WMS_LocationTransferDetailsInsertUpdate.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationTransferDetailsInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_LocationTransferDetailsInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_LocationTransferDetailsInsertUpdate 
* PURPOSE	: For insert the LocationTransfer records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_LocationTransferDetailsInsertUpdate]
(
	@locationTransferDetailsId NUMERIC(18,0),
	@locationTransferId NUMERIC(18,0),
	@itemMasterId NUMERIC(18,0),
	@quantity NUMERIC(18,3),
	@preQuantity NUMERIC(18,3),
	@pendingQuantity NUMERIC(18,3),
	@unit VARCHAR(10),
	@batchNo VARCHAR(10),
	@referanceBatchDetailsStockId  NUMERIC(18,0),
	@referanceType VARCHAR(100),
	@remarks  VARCHAR(250),
	@documentDetailsId  NUMERIC(18,0),
	@documentType  VARCHAR(100),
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
	
	
	IF NOT EXISTS (SELECT 1 FROM LocationTransferDetails WITH(NOLOCK) WHERE LocationTransferDetailsId = @locationTransferDetailsId)
	BEGIN
		INSERT INTO LocationTransferDetails 
		(
		LocationTransferId,
		ItemMasterId,
		Quantity,
		PendingQuantity,
		Unit,
		BatchNo,
		ReferanceBatchDetailsStockId,
		ReferanceType,
		Remarks,
		DocumentDetailsId,
		DocumentType,
		DivisionMasterId
		)
		VALUES
		(
		@locationTransferId,
		@itemMasterId,
		@quantity,
		@quantity,
		@unit,
		@batchNo,
		@referanceBatchDetailsStockId,
		@referanceType,
		@remarks,
		@documentDetailsId,
		@documentType,
		@divisionMasterId
		)
		SET @returnValue = @@IDENTITY
		

	END
	ELSE
	BEGIN
		SELECT @parentHistoryId = LT.HistoryId,
		       @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM LocationTransfer LT WITH(NOLOCK)
		WHERE LT.LocationTransferId = @locationTransferId;

		INSERT INTO LocationTransferDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			LocationTransferDetailsId, LocationTransferId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DocumentDetailsId, DocumentType, DivisionMasterId, LocationTransferHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'UPDATE', @actionReason,
			LocationTransferDetailsId, LocationTransferId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DocumentDetailsId, DocumentType, DivisionMasterId, @parentHistoryId
		FROM LocationTransferDetails WITH(NOLOCK)
		WHERE LocationTransferDetailsId = @locationTransferDetailsId;

		UPDATE LocationTransferDetails
		SET
			LocationTransferId = @locationTransferId,
			ItemMasterId = @itemMasterId,
			Quantity = @quantity,
			PendingQuantity = @quantity - (quantity - PendingQuantity),
			Unit = @unit,
			BatchNo = @batchNo,
			ReferanceBatchDetailsStockId = @referanceBatchDetailsStockId,
			ReferanceType = @referanceType,
			Remarks = @remarks,
			DocumentDetailsId = @documentDetailsId,
			DocumentType = @documentType,
			DivisionMasterId = @divisionMasterId
			WHERE LocationTransferDetailsId=@locationTransferDetailsId			

			set @returnValue = @locationTransferDetailsId
	END

	IF @returnValue > 0
		BEGIN  
			
			IF  @documentType = 'ItemConvertProdRecAtJobWorker'
			BEGIN
				UPDATE ItemConvertProdRecAtJobWorkerDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
				WHERE ItemConvertProdRecAtJobWorkerDetailsId = @documentDetailsId 
				OR ParentItemConvertProdRecAtJobWorkerDetailsId = @documentDetailsId				
				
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
					
					EXEC (@sqlString)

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
			--IF @documentType = 'StockReceipt'
			--BEGIN
			--	UPDATE StockReceiptDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
			--	WHERE StockReceiptDetailsId = @documentDetailsId
			--END
			--ELSE IF @documentType = 'LocationTransfer'
			--BEGIN
			--	UPDATE LocationTransferDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
			--	WHERE LocationTransferDetailsId = @documentDetailsId
			--END
			--ELSE IF  @documentType = 'PalletTransfer'
			--BEGIN
			--	UPDATE PalletTransferDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
			--	WHERE PalletTransferDetailsId = @documentDetailsId
			--END
			--ELSE IF  @documentType = 'ItemConvert'
			--BEGIN
			--	UPDATE ItemConvertDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
			--	WHERE ItemConvertDetailsId = @documentDetailsId OR ParentItemConvertDetailsId = @documentDetailsId
			--END
		END

	RETURN @returnValue



	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 8/42: Transaction\LocationTransfer\WMS_LocationTransferDetailsDelete.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationTransferDetailsDelete')
BEGIN
	DROP PROCEDURE WMS_LocationTransferDetailsDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_LocationTransferDetailsDelete 
* PURPOSE	: For delete the user records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_LocationTransferDetailsDelete]
(
	@locationTransferDetailsId NUMERIC(18,0),
	@returnValue BIT OUT,
	@actionByUserMasterId BIGINT = NULL,
	@actionReason VARCHAR(1000) = NULL
)
WITH ENCRYPTION
AS
BEGIN

	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @documentType VARCHAR(50);
	DECLARE @sqlString NVARCHAR(max) =''
	DECLARE @parentHistoryId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM LocationTransferDetails  WITH(NOLOCK) WHERE LocationTransferDetailsId =@locationTransferDetailsId)
	BEGIN
		SELECT @parentHistoryId = LT.HistoryId,
		       @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM LocationTransferDetails LTD WITH(NOLOCK)
		LEFT JOIN LocationTransfer LT WITH(NOLOCK) ON LT.LocationTransferId = LTD.LocationTransferId
		WHERE LTD.LocationTransferDetailsId = @locationTransferDetailsId;

		INSERT INTO LocationTransferDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			LocationTransferDetailsId, LocationTransferId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DocumentDetailsId, DocumentType, DivisionMasterId, LocationTransferHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			LocationTransferDetailsId, LocationTransferId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DocumentDetailsId, DocumentType, DivisionMasterId, @parentHistoryId
		FROM LocationTransferDetails WITH(NOLOCK)
		WHERE LocationTransferDetailsId = @locationTransferDetailsId;
		SELECT @documentType = DocumentType
		FROM LocationTransferDetails
		WHERE LocationTransferDetailsId=@locationTransferDetailsId

	
		SELECT @documentType = DocumentType
		FROM LocationTransferDetails
		WHERE LocationTransferDetailsId=@locationTransferDetailsId
		
		IF LEN(@documentType)>0 -- CHANGE BY NISARGI 09102023
		BEGIN
			SET @sqlString = '
			UPDATE TD SET 
			TD.PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
			FROM '+@documentType+'Details TD
			INNER JOIN LocationTransferDetails LTD
			ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
			WHERE LTD.LocationTransferDetailsId =' + CONVERT(VARCHAR(18), @locationTransferDetailsId)
			
			EXEC (@sqlString)
		END

		DELETE FROM LocationTransferDetails WHERE LocationTransferDetailsId=@locationTransferDetailsId

		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 9/42: Transaction\ItemConvert\WMS_ItemConvertInsertUpdate.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_ItemConvertInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertInsertUpdate 
* PURPOSE	: For insert the ItemConvert records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertInsertUpdate]
(
	@itemConvertId NUMERIC(18,0),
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
	

	IF NOT EXISTS (SELECT 1 FROM ItemConvert WITH(NOLOCK) WHERE ItemConvertId = @itemConvertId)
	BEGIN
		IF ISNULL(@documentNo, 0) <= 0
		   OR EXISTS (
		       SELECT 1
		       FROM ItemConvert WITH (NOLOCK)
		       WHERE CompanyMasterId = @companyMasterId
		         AND BranchGodownMasterId = @branchGodownMasterId
		         AND YearId = @yearId
		         AND DocumentNo = @documentNo
		   )
		BEGIN
			DECLARE @nextDocumentNo BIGINT = 0;
			EXEC [WMS_GetMaxDocumentNo] 'ItemConvert', @companyMasterId, 0, @yearId, @nextDocumentNo OUTPUT, @branchGodownMasterId;
			SET @documentNo = @nextDocumentNo;
		END
		INSERT INTO ItemConvert 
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
		INSERT INTO ItemConvertHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			ItemConvertId, CompanyMasterId, BranchGodownMasterId, FromPalletMasterId, ToPalletMasterId,
			FromLocationMasterId, ToLocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		)
		SELECT
			ISNULL(@entryUserMasterId, 0), GETDATE(), 'UPDATE', @actionReason,
			ItemConvertId, CompanyMasterId, BranchGodownMasterId, FromPalletMasterId, ToPalletMasterId,
			FromLocationMasterId, ToLocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		FROM ItemConvert WITH(NOLOCK)
		WHERE ItemConvertId = @itemConvertId;

		SET @historyId = SCOPE_IDENTITY();

		UPDATE ItemConvert 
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
			WHERE ItemConvertId=@itemConvertId

			SET @returnValue = @itemConvertId

	END

	IF @detailsJson IS NOT NULL AND ISJSON(@detailsJson) = 1
	BEGIN
		SELECT
			ROW_NUMBER() OVER (ORDER BY CASE WHEN ISNULL(IsDeleted, 0) = 1 THEN 0 ELSE 1 END, (SELECT NULL)) AS RowNo,
			ISNULL(ItemConvertDetailsId, 0) AS ItemConvertDetailsId,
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
		INTO #ICDetails
		FROM OPENJSON(@detailsJson)
		WITH (
			ItemConvertDetailsId          NUMERIC(18,0) '$.itemConvertDetailsId',
			ItemMasterId                  NUMERIC(18,0) '$.itemMasterId',
			ToItemMasterId                NUMERIC(18,0) '$.toItemMasterId',
			Quantity                      NUMERIC(18,3) '$.quantity',
			InwardQuantity                NUMERIC(18,3) '$.inwardQuantity',
			PreQuantity                   NUMERIC(18,3) '$.preQuantity',
			PendingQuantity               NUMERIC(18,3) '$.pendingQuantity',
			Unit                          VARCHAR(10)   '$.unit',
			InwardUnit                    VARCHAR(10)   '$.inwardUnit',
			BatchNo                       VARCHAR(10)   '$.batchNo',
			InwardBatchNo                 VARCHAR(10)   '$.inwardBatchNo',
			ReferanceBatchDetailsStockId  NUMERIC(18,0) '$.referanceBatchDetailsStockId',
			ReferanceType                 VARCHAR(100)  '$.referanceType',
			Remarks                       VARCHAR(250)  '$.remarks',
			DocumentDetailsId             NUMERIC(18,0) '$.documentDetailsId',
			DocumentType                  VARCHAR(100)  '$.documentType',
			DivisionMasterId              NUMERIC(18,0) '$.divisionMasterId',
			PalletMasterId                NUMERIC(18,0) '$.palletMasterId',
			LocationMasterId              NUMERIC(18,0) '$.locationMasterId',
			ToPalletMasterId              NUMERIC(18,0) '$.toPalletMasterId',
			ToLocationMasterId            NUMERIC(18,0) '$.toLocationMasterId',
			IReferanceBatchDetailsStockId NUMERIC(18,0) '$.ireferanceBatchDetailsStockId',
			IsDeleted                     BIT           '$.isDeleted'
		);

		DECLARE @i INT = 1;
		DECLARE @maxRow INT = (SELECT COUNT(1) FROM #ICDetails);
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
				@dId = ItemConvertDetailsId,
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
			FROM #ICDetails
			WHERE RowNo = @i;

			IF (@isDel = 1 OR @qty <= 0) AND @dId > 0
			BEGIN
				EXEC [WMS_ItemConvertDetailsDelete]
					@itemConvertDetailsId = @dId,
					@returnValue = @delOk OUT,
					@actionByUserMasterId = @entryUserMasterId,
					@actionReason = @actionReason;
			END
			ELSE IF @isDel = 0 AND @qty > 0
			BEGIN
				EXEC [WMS_ItemConvertDetailsInsertUpdate]
					@itemConvertDetailsId = @dId,
					@itemConvertId = @returnValue,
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

		DROP TABLE #ICDetails;
	END

	
	RETURN @returnValue
	


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 10/42: Transaction\ItemConvert\WMS_ItemConvertDelete.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertDelete')
BEGIN
	DROP PROCEDURE WMS_ItemConvertDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertDelete 1,0
* PURPOSE	: For delete the ItemConvert records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertDelete]
(
	@itemConvertId NUMERIC(18,0),
	@returnValue bit OUT,
	@actionByUserMasterId BIGINT = NULL,
	@actionReason VARCHAR(1000) = NULL
)
WITH ENCRYPTION
AS

BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @documentType VARCHAR(50);
	DECLARE @documentDetailsId NUMERIC(18,0);
	DECLARE @sqlString NVARCHAR(max) =''
	DECLARE @inStockTransferBatchDetailsStockId DECIMAL(18,0) = 0
	DECLARE @outStockTransferBatchDetailsStockId DECIMAL(18,0) = 0
	DECLARE @outReferanceType varchar(100)
	DECLARE @outQuantity DECIMAL(18,3) = 0
	DECLARE @mstockTransferId DECIMAL(18,0) = 0
	Declare @l_Start int
	Declare @l_End int
	Declare @TempReferanceBatchDetailsStockId	DECIMAL(18,0)
	Declare @tempItemConvertDetailsId DECIMAL(18,0)
	DECLARE @mstockTransferDetailsId DECIMAL(18,0) = 0
	DECLARE @mStockTransferBatchDetailsId DECIMAL(18,0) = 0
	DECLARE @historyId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM ItemConvert  WITH(NOLOCK) WHERE ItemConvertId=@itemConvertId)
	BEGIN
		SET @effActionBy = ISNULL(@actionByUserMasterId, 0);

		INSERT INTO ItemConvertHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			ItemConvertId, CompanyMasterId, BranchGodownMasterId, FromPalletMasterId, ToPalletMasterId,
			FromLocationMasterId, ToLocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			ItemConvertId, CompanyMasterId, BranchGodownMasterId, FromPalletMasterId, ToPalletMasterId,
			FromLocationMasterId, ToLocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		FROM ItemConvert WITH(NOLOCK)
		WHERE ItemConvertId = @itemConvertId;

		SET @historyId = SCOPE_IDENTITY();

		INSERT INTO ItemConvertDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			ItemConvertDetailsId, ItemConvertId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, TransactionType,
			ParentItemConvertDetailsId, Remarks, DocumentDetailsId, DocumentType, DivisionMasterId,
			FromPalletMasterId, FromLocationMasterId, ToPalletMasterId, ToLocationMasterId,
			ItemConvertHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			ItemConvertDetailsId, ItemConvertId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, TransactionType,
			ParentItemConvertDetailsId, Remarks, DocumentDetailsId, DocumentType, DivisionMasterId,
			FromPalletMasterId, FromLocationMasterId, ToPalletMasterId, ToLocationMasterId,
			@historyId
		FROM ItemConvertDetails WITH(NOLOCK)
		WHERE ItemConvertId = @itemConvertId;
	
		Create Table #RefBatchDetailsStock
			(
				AutoId int IDENTITY(1, 1),
				itemConvertDetailsId Decimal(18,0),
				ReferanceBatchDetailsStockId Decimal(18,0),
				TransactionType Varchar(10)
			)
		Insert Into #RefBatchDetailsStock
		SELECT ItemConvertDetailsId,ReferanceBatchDetailsStockId,TransactionType
		FROM ItemConvertDetails
		Where TransactionType = 'O'
		And ItemConvertId = @itemConvertId

		SELECT 
		Distinct
		STBDS.StockTransferId
		Into #TempSTId
		FROM ItemConvertDetails ICD
		Inner Join Munim003..StockTransferBatchDetailsStock STBDS on ICD.ReferanceBatchDetailsStockId=STBDS.StockTransferBatchDetailsStockId and ICD.ReferanceType='StockTransfer'
		Where ItemConvertId=@itemConvertId
		AND TransactionType = 'I'


		SET @l_Start = 1
		SET @l_End = ( SELECT COUNT(1) FROM #RefBatchDetailsStock ) 



		WHILE(@l_Start<=@l_End)     -- For Loop 
			BEGIN
				-- Reset Value after every Detail Record deleted in loop
				Set @inStockTransferBatchDetailsStockId = 0
				Set @outStockTransferBatchDetailsStockId = 0
				Set @mStockTransferBatchDetailsId = 0
				Set @mStockTransferDetailsId = 0
				Select @tempItemConvertDetailsId = ItemConvertDetailsId 
				From #RefBatchDetailsStock Where AutoId=@l_Start	
				----- Set StockTransferBatchDetailsStockId For Inward
				SELECT @inStockTransferBatchDetailsStockId = ReferanceBatchDetailsStockId
				FROM ItemConvertDetails
				Where ParentItemConvertDetailsId = @tempItemConvertDetailsId
				AND TransactionType = 'I'
				----- Set StockTransferBatchDetailsStockId For OutWard
				SELECT @outStockTransferBatchDetailsStockId = ReferanceBatchDetailsStockId 
				,@outReferanceType = ReferanceType
				,@outQuantity = Quantity
				,@documentType = DocumentType
				,@documentDetailsId = DocumentDetailsId
				FROM ItemConvertDetails 
				WHERE ItemConvertDetailsId=@tempItemConvertDetailsId AND TransactionType = 'O'
	
				SELECT 
				@mStockTransferBatchDetailsId = M2SRBDS.StockTransferBatchDetailsId
				FROM Munim003.dbo.StockTransferBatchDetailsStock AS M2SRBDS 
				WHERE M2SRBDS.StockTransferBatchDetailsStockId = @inStockTransferBatchDetailsStockId
			
				SELECT 
				@mStockTransferDetailsId = M2SRBD.StockTransferDetailsId
				FROM Munim003.dbo.StockTransferBatchDetails AS M2SRBD				
				WHERE M2SRBD.StockTransferBatchDetailsID = @mStockTransferBatchDetailsId
				------ Set Header ID one time hear.
				------ B'ze after delete Detils record can't able to find Header ID
				If @mstockTransferId = 0	-- In Loop everytime no need to Set HeaderID
					Begin
						SELECT @mstockTransferId = StockTransferId
						FROM Munim003..StockTransferDetails 
						WHERE StockTransferDetailsId = @mStockTransferDetailsId
					END

				IF @inStockTransferBatchDetailsStockId > 0 and @outStockTransferBatchDetailsStockId > 0
					BEGIN						
						-- Update availableQty in Munim  StockReceipt/StockTransfer 
							SET @sqlString = 
							'UPDATE Munim003.dbo.' + @outReferanceType + 'BatchDetailsStock
							SET AvailableQuantity = (AvailableQuantity + ' + convert(varchar(50), @outQuantity) + ' )
							WHERE ' + + @outReferanceType + 'BatchDetailsStockId = ' + Convert(varchar(50), @outStockTransferBatchDetailsStockId)

							
							Exec  (@sqlString)
					END
				
				SET @l_Start = @l_Start + 1
			END -- For Loop 
		-- Delete From Munim  StockTransfer Detail Tables

		DELETE FROM Munim003..StockTransferBatchDetailsStock WHERE StockTransferId IN (Select StockTransferId From #TempSTId)
		DELETE FROM Munim003..StockTransferBatchDetailsUDF WHERE StockTransferId IN (Select StockTransferId From #TempSTId)
		DELETE FROM Munim003..StockTransferBatchDetails WHERE StockTransferId  IN (Select StockTransferId From #TempSTId)
		DELETE FROM Munim003..StockTransferDetailsUDF WHERE StockTransferId IN (Select StockTransferId From #TempSTId)
		DELETE FROM Munim003..StockTransferDetails WHERE StockTransferId  IN (Select StockTransferId From #TempSTId)

		DELETE FROM Munim003..StockTransferUDF WHERE StockTransferId  IN (Select StockTransferId From #TempSTId)
		DELETE FROM Munim003..StockTransfer WHERE StockTransferId  IN (Select StockTransferId From #TempSTId)

		-- Update PendingQty in WMS ( From DocumentType & ID )
		IF LEN(@documentType)>0 -- CHANGE BY NISARGI 09102023
		BEGIN
			SET @sqlString = '
			UPDATE TD SET 
			TD.PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
			FROM '+@documentType+'Details TD
			INNER JOIN ItemConvertDetails LTD
			ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
			WHERE LTD.ItemConvertId =' + CONVERT(VARCHAR(18), @itemConvertId)
			
			EXEC (@sqlString)
		END
		-- Delete From WMS ItemConvert/ItemConvertDetails
		DELETE FROM ItemConvertDetails where itemConvertId=@itemConvertId
		DELETE FROM ItemConvert where itemConvertId=@itemConvertId
		SET @returnValue=1
	END
	RETURN @returnValue

	DROP TABLE #TempSTId
	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 11/42: Transaction\ItemConvert\WMS_ItemConvertDetailsInsertUpdate.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertDetailsInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_ItemConvertDetailsInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertDetailsInsertUpdate 
* PURPOSE	: For insert the ItemConvert records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertDetailsInsertUpdate]
(
	@itemConvertDetailsId NUMERIC(18,0),
	@itemConvertId NUMERIC(18,0),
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
	DECLARE @itemConvertDetailsId1  NUMERIC(18,0) = 0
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
	
	
	IF NOT EXISTS (SELECT 1 FROM ItemConvertDetails WITH(NOLOCK) WHERE ItemConvertDetailsId = @itemConvertDetailsId)
	BEGIN

		INSERT INTO ItemConvertDetails 
		(
			ItemConvertId,
			ItemMasterId,
			Quantity,
			PendingQuantity,
			Unit,
			BatchNo,
			ReferanceBatchDetailsStockId,
			ReferanceType,
			TransactionType,
			ParentItemConvertDetailsId,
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
			@itemConvertId,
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

		INSERT INTO ItemConvertDetails 
		(
			ItemConvertId,
			ItemMasterId,
			Quantity,
			PendingQuantity,
			Unit,
			BatchNo,
			ReferanceBatchDetailsStockId,
			ReferanceType,
			TransactionType,
			ParentItemConvertDetailsId,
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
			@itemConvertId,
			@toItemMasterId,
			@inwardQuantity,
			@inwardQuantity,
			@inwardUnit,
			@inwardBatchNo,
			@iReferanceBatchDetailsStockId,
			'StockTransfer',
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

		EXEC @return_value = [WMS_MunimStockTransferInsertUpdate]
		@referanceType = @referanceType,
		@referanceBatchDetailsStockId = @referanceBatchDetailsStockId,
		@itemConvertId = @itemConvertId,
		@itemConvertDetailsId = @itemConvertDetailsId,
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

		UPDATE ItemConvertDetails SET ReferanceBatchDetailsStockId = @return_value, ReferanceType ='StockTransfer'
		WHERE ItemConvertDetailsId = @InwardId

	END
	ELSE
	BEGIN
	--print 'else';
		SELECT @parentHistoryId = IC.HistoryId,
		       @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM ItemConvert IC WITH(NOLOCK)
		WHERE IC.ItemConvertId = @itemConvertId;

		INSERT INTO ItemConvertDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			ItemConvertDetailsId, ItemConvertId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, TransactionType,
			ParentItemConvertDetailsId, Remarks, DocumentDetailsId, DocumentType, DivisionMasterId,
			FromPalletMasterId, FromLocationMasterId, ToPalletMasterId, ToLocationMasterId,
			ItemConvertHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'UPDATE', @actionReason,
			ItemConvertDetailsId, ItemConvertId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, TransactionType,
			ParentItemConvertDetailsId, Remarks, DocumentDetailsId, DocumentType, DivisionMasterId,
			FromPalletMasterId, FromLocationMasterId, ToPalletMasterId, ToLocationMasterId,
			@parentHistoryId
		FROM ItemConvertDetails WITH(NOLOCK)
		WHERE ItemConvertDetailsId = @itemConvertDetailsId OR ParentItemConvertDetailsId = @itemConvertDetailsId;

		SELECT @InwardId = itemConvertDetailsId,@inwardPreviousQty = Quantity 
		FROM itemConvertDetails
		WHERE  ParentItemConvertDetailsId = @itemConvertDetailsId

		UPDATE itemConvertDetails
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
			WHERE itemConvertDetailsId=@itemConvertDetailsId  	

		UPDATE itemConvertDetails
		SET
			Quantity = @inwardQuantity,
			PendingQuantity = @inwardQuantity - (quantity - PendingQuantity),
			Unit= @inwardUnit,
			BatchNo = @inwardBatchNo,
			--ReferanceBatchDetailsStockId = @iReferanceBatchDetailsStockId,
			ReferanceType = 'StockTransfer',			-- @referanceType,
			Remarks = @remarks,
			FromPalletMasterId = @palletMasterId,
			FromLocationMasterId = @locationMasterId,
			ToPalletMasterId = @toPalletMasterId,
			ToLocationMasterId = @toLocationMasterId
			--DocumentDetailsId = @documentDetailsId,
			--DocumentType = @documentType,
			--DivisionMasterId = @divisionMasterId
			WHERE  ParentItemConvertDetailsId = @itemConvertDetailsId	
			set @returnValue = @itemConvertDetailsId

			EXEC @return_value = [WMS_MunimStockTransferInsertUpdate]
			@referanceType = @referanceType,
			@referanceBatchDetailsStockId = @referanceBatchDetailsStockId,
			@itemConvertId = @itemConvertId,
			@itemConvertDetailsId = @itemConvertDetailsId,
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
			
	END
	
		IF @returnValue > 0
		BEGIN  
			IF  @documentType = 'ItemConvert'
			BEGIN
				UPDATE ItemConvertDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
				WHERE ItemConvertDetailsId = @documentDetailsId -- OR ParentItemConvertDetailsId = @itemConvertDetailsId
				IF @itemConvertDetailsId > 0
					Begin
						UPDATE ItemConvertDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
						WHERE ParentItemConvertDetailsId = @documentDetailsId				
					End
				IF (SELECT PendingQuantity From ItemConvertDetails where ItemConvertDetailsId=@documentDetailsId)<0
				BEGIN 					
					RAISERROR('Pallet stock is used by other users please reselect it!',16,3);				
				END
			END
			ELSE  IF  @documentType = 'ItemConvertProdRecAtJobWorker'
			BEGIN
				UPDATE ItemConvertProdRecAtJobWorkerDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
				WHERE ItemConvertProdRecAtJobWorkerDetailsId = @documentDetailsId 
				OR ParentItemConvertProdRecAtJobWorkerDetailsId = @documentDetailsId				
				
				IF (SELECT PendingQuantity From ItemConvertProdRecAtJobWorkerDetails where ItemConvertProdRecAtJobWorkerDetailsId=@documentDetailsId)<0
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
					
					EXEC (@sqlString)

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

-- -----------------------------------------------------------------------------
-- SP 12/42: Transaction\ItemConvert\WMS_ItemConvertDetailsDelete.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertDetailsDelete')
BEGIN
	DROP PROCEDURE WMS_ItemConvertDetailsDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertDetailsDelete  14,0
* PURPOSE	: For delete the user records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertDetailsDelete]
(
	@itemConvertDetailsId NUMERIC(18,0),
	@returnValue bit OUT,
	@actionByUserMasterId BIGINT = NULL,
	@actionReason VARCHAR(1000) = NULL
)
WITH ENCRYPTION
AS
BEGIN

	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @documentType VARCHAR(50);
	DECLARE @documentDetailsId NUMERIC(18,0);
	DECLARE @sqlString NVARCHAR(max) =''
	DECLARE @inStockTransferBatchDetailsStockId DECIMAL(18,0) = 0
	DECLARE @outStockTransferBatchDetailsStockId DECIMAL(18,0) = 0
	DECLARE @outReferanceType varchar(100)
	DECLARE @outQuantity DECIMAL(18,3) = 0
	DECLARE @mstockTransferDetailsId DECIMAL(18,0) = 0
	DECLARE @mStockTransferBatchDetailsId DECIMAL(18,0) = 0
	DECLARE @parentHistoryId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM ItemConvertDetails  WITH(NOLOCK) WHERE ItemConvertDetailsId =@itemConvertDetailsId)
	BEGIN
		SELECT @parentHistoryId = IC.HistoryId,
		       @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM ItemConvertDetails ICD WITH(NOLOCK)
		LEFT JOIN ItemConvert IC WITH(NOLOCK) ON IC.ItemConvertId = ICD.ItemConvertId
		WHERE ICD.ItemConvertDetailsId = @itemConvertDetailsId;

		INSERT INTO ItemConvertDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			ItemConvertDetailsId, ItemConvertId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, TransactionType,
			ParentItemConvertDetailsId, Remarks, DocumentDetailsId, DocumentType, DivisionMasterId,
			FromPalletMasterId, FromLocationMasterId, ToPalletMasterId, ToLocationMasterId,
			ItemConvertHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			ItemConvertDetailsId, ItemConvertId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, TransactionType,
			ParentItemConvertDetailsId, Remarks, DocumentDetailsId, DocumentType, DivisionMasterId,
			FromPalletMasterId, FromLocationMasterId, ToPalletMasterId, ToLocationMasterId,
			@parentHistoryId
		FROM ItemConvertDetails WITH(NOLOCK)
		WHERE ItemConvertDetailsId = @itemConvertDetailsId OR ParentItemConvertDetailsId = @itemConvertDetailsId;
		/*
		SELECT @inStockTransferBatchDetailsStockId = 
		ReferanceBatchDetailsStockId FROM ItemConvertDetails 
		WHERE ItemConvertDetailsId=@itemConvertDetailsId AND TransactionType = 'I'
		*/
		SELECT @inStockTransferBatchDetailsStockId = ReferanceBatchDetailsStockId
		FROM ItemConvertDetails
		Where ParentItemConvertDetailsId = @itemConvertDetailsId
		AND TransactionType = 'I'

		SELECT @outStockTransferBatchDetailsStockId = ReferanceBatchDetailsStockId 
		,@outReferanceType = ReferanceType
		,@outQuantity = Quantity
		,@documentType = DocumentType
		,@documentDetailsId = DocumentDetailsId
		FROM ItemConvertDetails 
		WHERE ItemConvertDetailsId=@itemConvertDetailsId AND TransactionType = 'O'
				
		SELECT 
		@mStockTransferBatchDetailsId = M2SRBDS.StockTransferBatchDetailsId
		FROM Munim003.dbo.StockTransferBatchDetailsStock AS M2SRBDS 
		WHERE M2SRBDS.StockTransferBatchDetailsStockId = @inStockTransferBatchDetailsStockId
			
		SELECT 
		@mStockTransferDetailsId = M2SRBD.StockTransferDetailsId
		FROM Munim003.dbo.StockTransferBatchDetails AS M2SRBD				
		WHERE M2SRBD.StockTransferBatchDetailsID = @mStockTransferBatchDetailsId


		SELECT 
		Distinct
		ICD.StockTransferDetailsId
		Into #TempId
		FROM Munim003.dbo.StockTransferDetails ICD
		WHERE StockTransferDetailsId = @mStockTransferDetailsId OR ReferenceStockTransferDetailsId = @mStockTransferDetailsId
		--SELECT @mstockTransferDetailsId

		IF @inStockTransferBatchDetailsStockId > 0 and @outStockTransferBatchDetailsStockId > 0
		BEGIN						
			-- Update availableQty in Munim  StockReceipt/StockTransfer 
			SET @sqlString = 
			'UPDATE Munim003.dbo.' + @outReferanceType + 'BatchDetailsStock
			SET AvailableQuantity = (AvailableQuantity + ' + convert(varchar(50), @outQuantity) + ' )
			WHERE ' + + @outReferanceType + 'BatchDetailsStockId = ' + Convert(varchar(50), @outStockTransferBatchDetailsStockId)

			
			Exec  (@sqlString)
			-- Delete From Munim  StockTransfer 
			DELETE FROM Munim003..StockTransferBatchDetailsStock WHERE StockTransferDetailsId IN (SELECT StockTransferDetailsId FROM #TempId)
			DELETE FROM Munim003..StockTransferBatchDetailsUDF WHERE StockTransferDetailsId  IN (SELECT StockTransferDetailsId FROM #TempId)
			DELETE FROM Munim003..StockTransferBatchDetails WHERE StockTransferDetailsId  IN (SELECT StockTransferDetailsId FROM #TempId)
			DELETE FROM Munim003..StockTransferDetailsUDF WHERE StockTransferDetailsId  IN (SELECT StockTransferDetailsId FROM #TempId)
			DELETE FROM Munim003..StockTransferDetails WHERE StockTransferDetailsId  IN (SELECT StockTransferDetailsId FROM #TempId)
		END
		-- Update PendingQty in WMS ( From DocumentType & ID )
		IF LEN(@documentType)>0 -- CHANGE BY NISARGI 09102023
		BEGIN
			SET @sqlString = '
			UPDATE TD SET 
			TD.PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
			FROM '+@documentType+'Details TD
			INNER JOIN ItemConvertDetails LTD
			ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
			WHERE LTD.ItemConvertDetailsId =' + CONVERT(VARCHAR(18), @itemConvertDetailsId)
		
			EXEC (@sqlString)
		END
		-- Delete From WMS ItemConvertDetails
		DELETE FROM ItemConvertDetails where ItemConvertDetailsId = @itemConvertDetailsId OR ParentItemConvertDetailsId = @itemConvertDetailsId
		SET @returnValue=1
	END
	RETURN @returnValue

	DROP TABLE #TempId

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 13/42: Transaction\ItemConvertProdRecAtJobWorker\WMS_ItemConvertProdRecAtJobWorkerInsertUpdate.sql
-- -----------------------------------------------------------------------------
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

-- -----------------------------------------------------------------------------
-- SP 14/42: Transaction\ItemConvertProdRecAtJobWorker\WMS_ItemConvertProdRecAtJobWorkerDelete.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertProdRecAtJobWorkerDelete')
BEGIN
	DROP PROCEDURE WMS_ItemConvertProdRecAtJobWorkerDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertProdRecAtJobWorkerDelete 1,0
* PURPOSE	: For delete the ItemConvertProdRecAtJobWorker records 
* REMARKS	: 
* CREATED ON: 13.09.2023		-- HV/18.09.2023
* AUTHOR	: NISARGI PATEL
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertProdRecAtJobWorkerDelete]
(
	@itemConvertProdRecAtJobWorkerId NUMERIC(18,0),
	@returnValue bit OUT,
	@actionByUserMasterId BIGINT = NULL,
	@actionReason VARCHAR(1000) = NULL
)
WITH ENCRYPTION
AS

BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @documentType VARCHAR(50);
	DECLARE @documentDetailsId NUMERIC(18,0);
	DECLARE @sqlString NVARCHAR(max) =''
	DECLARE @inProdRecAtJobWorkerBatchDetailsStockId DECIMAL(18,0) = 0
	DECLARE @outProdRecAtJobWorkerBatchDetailsStockId DECIMAL(18,0) = 0
	DECLARE @outReferanceType varchar(100)
	DECLARE @outQuantity DECIMAL(18,3) = 0
	DECLARE @mProdRecAtJobWorkerId DECIMAL(18,0) = 0
	Declare @l_Start int
	Declare @l_End int
	Declare @TempReferanceBatchDetailsStockId	DECIMAL(18,0)
	Declare @tempItemConvertProdRecAtJobWorkerDetailsId DECIMAL(18,0)
	DECLARE @mProdRecAtJobWorkerDetailsId DECIMAL(18,0) = 0
	DECLARE @mProdRecAtJobWorkerBatchDetailsId DECIMAL(18,0) = 0
	DECLARE @historyId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM ItemConvertProdRecAtJobWorker  WITH(NOLOCK) WHERE ItemConvertProdRecAtJobWorkerId=@itemConvertProdRecAtJobWorkerId)
	BEGIN
		SET @effActionBy = ISNULL(@actionByUserMasterId, 0);

		INSERT INTO ItemConvertProdRecAtJobWorkerHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			ItemConvertProdRecAtJobWorkerId, CompanyMasterId, BranchGodownMasterId, FromPalletMasterId, ToPalletMasterId,
			FromLocationMasterId, ToLocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			ItemConvertProdRecAtJobWorkerId, CompanyMasterId, BranchGodownMasterId, FromPalletMasterId, ToPalletMasterId,
			FromLocationMasterId, ToLocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			HistoryId
		FROM ItemConvertProdRecAtJobWorker WITH(NOLOCK)
		WHERE ItemConvertProdRecAtJobWorkerId = @itemConvertProdRecAtJobWorkerId;

		SET @historyId = SCOPE_IDENTITY();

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
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			ItemConvertProdRecAtJobWorkerDetailsId, ItemConvertProdRecAtJobWorkerId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, TransactionType,
			ParentItemConvertProdRecAtJobWorkerDetailsId, Remarks, DocumentDetailsId, DocumentType, DivisionMasterId,
			FromPalletMasterId, FromLocationMasterId, ToPalletMasterId, ToLocationMasterId,
			@historyId
		FROM ItemConvertProdRecAtJobWorkerDetails WITH(NOLOCK)
		WHERE ItemConvertProdRecAtJobWorkerId = @itemConvertProdRecAtJobWorkerId;
	
		Create Table #RefBatchDetailsStock
			(
				AutoId int IDENTITY(1, 1),
				itemConvertProdRecAtJobWorkerDetailsId Decimal(18,0),
				ReferanceBatchDetailsStockId Decimal(18,0),
				TransactionType Varchar(10)
			)
		Insert Into #RefBatchDetailsStock
		SELECT ItemConvertProdRecAtJobWorkerDetailsId,ReferanceBatchDetailsStockId,TransactionType
		FROM ItemConvertProdRecAtJobWorkerDetails
		Where TransactionType = 'O'
		And ItemConvertProdRecAtJobWorkerId = @itemConvertProdRecAtJobWorkerId

		SELECT 
		Distinct 
		STBDS.ProdRecAtJobWorkerID
		Into #TempId
		FROM ItemConvertProdRecAtJobWorkerDetails ICD
		Inner Join Munim003..ProdRecAtJobWorkerBatchDetailsStock STBDS 
		on ICD.ReferanceBatchDetailsStockId=STBDS.ProdRecAtJobworkerBatchDetailsStockId and ICD.ReferanceType='ProdRecAtJobWorker'
		Where ItemConvertProdRecAtJobWorkerId=@itemConvertProdRecAtJobWorkerId
		AND TransactionType = 'I'
		
		SET @l_Start = 1
		SET @l_End = ( SELECT COUNT(1) FROM #RefBatchDetailsStock ) 
		WHILE(@l_Start<=@l_End)     -- For Loop 
			BEGIN
				-- Reset Value after every Detail Record deleted in loop
				Set @inProdRecAtJobWorkerBatchDetailsStockId = 0
				Set @outProdRecAtJobWorkerBatchDetailsStockId = 0
				Set @mProdRecAtJobWorkerBatchDetailsId = 0
				Set @mProdRecAtJobWorkerDetailsId = 0
				Select @tempItemConvertProdRecAtJobWorkerDetailsId = ItemConvertProdRecAtJobWorkerDetailsId 
				From #RefBatchDetailsStock Where AutoId=@l_Start	
				----- Set ProdRecAtJobWorkerBatchDetailsStockId For Inward
				SELECT @inProdRecAtJobWorkerBatchDetailsStockId = ReferanceBatchDetailsStockId
				FROM ItemConvertProdRecAtJobWorkerDetails
				Where ParentItemConvertProdRecAtJobWorkerDetailsId = @tempItemConvertProdRecAtJobWorkerDetailsId
				AND TransactionType = 'I'
				----- Set ProdRecAtJobWorkerBatchDetailsStockId For OutWard
				SELECT @outProdRecAtJobWorkerBatchDetailsStockId = ReferanceBatchDetailsStockId 
				,@outReferanceType = ReferanceType
				,@outQuantity = Quantity
				,@documentType = DocumentType
				,@documentDetailsId = DocumentDetailsId
				FROM ItemConvertProdRecAtJobWorkerDetails 
				WHERE ItemConvertProdRecAtJobWorkerDetailsId=@tempItemConvertProdRecAtJobWorkerDetailsId AND TransactionType = 'O'
	
				SELECT 
				@mProdRecAtJobWorkerBatchDetailsId = M2SRBDS.ProdRecAtJobWorkerBatchDetailsId
				FROM Munim003.dbo.ProdRecAtJobWorkerBatchDetailsStock AS M2SRBDS 
				WHERE M2SRBDS.ProdRecAtJobWorkerBatchDetailsStockId = @inProdRecAtJobWorkerBatchDetailsStockId
			
				SELECT 
				@mProdRecAtJobWorkerDetailsId = M2SRBD.ProdRecAtJobWorkerDetailsId
				FROM Munim003.dbo.ProdRecAtJobWorkerBatchDetails AS M2SRBD				
				WHERE M2SRBD.ProdRecAtJobWorkerBatchDetailsID = @mProdRecAtJobWorkerBatchDetailsId
				------ Set Header ID one time hear.
				------ B'ze after delete Detils record can't able to find Header ID
				If @mProdRecAtJobWorkerId = 0	-- In Loop everytime no need to Set HeaderID
					Begin
						SELECT @mProdRecAtJobWorkerId = ProdRecAtJobWorkerId
						FROM Munim003..ProdRecAtJobWorkerDetails 
						WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId
					END

				IF @inProdRecAtJobWorkerBatchDetailsStockId > 0 and @outProdRecAtJobWorkerBatchDetailsStockId > 0
					BEGIN						
						-- Update availableQty in Munim  ProdRecAtJobWorker 
							SET @sqlString = 
							'UPDATE Munim003.dbo.' + @outReferanceType + 'BatchDetailsStock
							SET AvailableQuantity = (AvailableQuantity + ' + convert(varchar(50), @outQuantity) + ' )
							WHERE ' + + @outReferanceType + 'BatchDetailsStockId = ' + Convert(varchar(50), @outProdRecAtJobWorkerBatchDetailsStockId)

							
							Exec  (@sqlString)
					END
				
				SET @l_Start = @l_Start + 1
			END -- For Loop 
		-- Delete From Munim  ProdRecAtJobWorker Detail Tables
		DELETE FROM Munim003..ProdRecAtJobWorkerBatchDetailsStock WHERE ProdRecAtJobWorkerId  IN (Select ProdRecAtJobWorkerID From #TempId)
		DELETE FROM Munim003..ProdRecAtJobWorkerBatchDetailsUDF WHERE ProdRecAtJobWorkerId  IN (Select ProdRecAtJobWorkerID From #TempId)
		DELETE FROM Munim003..ProdRecAtJobWorkerBatchDetails WHERE ProdRecAtJobWorkerId  IN (Select ProdRecAtJobWorkerID From #TempId)
		DELETE FROM Munim003..ProdRecAtJobWorkerDetailsUDF WHERE ProdRecAtJobWorkerId  IN (Select ProdRecAtJobWorkerID From #TempId)
		DELETE FROM Munim003..ProdRecAtJobWorkerDetails WHERE ProdRecAtJobWorkerId  IN (Select ProdRecAtJobWorkerID From #TempId)	
		DELETE FROM Munim003..ProdRecAtJobWorkerUDF WHERE ProdRecAtJobWorkerId  IN (Select ProdRecAtJobWorkerID From #TempId)
		DELETE FROM Munim003..ProdRecAtJobWorker WHERE ProdRecAtJobWorkerId  IN (Select ProdRecAtJobWorkerID From #TempId)

		-- Update PendingQty in WMS ( From DocumentType & ID )
		IF LEN(@documentType)>0 -- CHANGE BY NISARGI 09102023
		BEGIN
			SET @sqlString = '
			UPDATE TD SET 
			TD.PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
			FROM '+@documentType+'Details TD
			INNER JOIN ItemConvertProdRecAtJobWorkerDetails LTD
			ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
			WHERE LTD.ItemConvertProdRecAtJobWorkerId =' + CONVERT(VARCHAR(18), @itemConvertProdRecAtJobWorkerId)
			
			EXEC (@sqlString)
		END
		-- Delete From WMS ItemConvertProdRecAtJobWorker/ItemConvertProdRecAtJobWorkerDetails
		DELETE FROM ItemConvertProdRecAtJobWorkerDetails where itemConvertProdRecAtJobWorkerId=@itemConvertProdRecAtJobWorkerId
		DELETE FROM ItemConvertProdRecAtJobWorker where itemConvertProdRecAtJobWorkerId=@itemConvertProdRecAtJobWorkerId
		SET @returnValue=1
	END
	RETURN @returnValue

	DROP TABLE #TempId
	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 15/42: Transaction\ItemConvertProdRecAtJobWorker\WMS_ItemConvertProdRecAtJobWorkerDetailsInsertUpdate.sql
-- -----------------------------------------------------------------------------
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

-- -----------------------------------------------------------------------------
-- SP 16/42: Transaction\ItemConvertProdRecAtJobWorker\WMS_ItemConvertProdRecAtJobWorkerDetailsDelete.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertProdRecAtJobWorkerDetailsDelete')
BEGIN
	DROP PROCEDURE WMS_ItemConvertProdRecAtJobWorkerDetailsDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertProdRecAtJobWorkerDetailsDelete  14,0
* PURPOSE	: For delete the user records 
* REMARKS	: 
* CREATED ON: 13.09.2023 -- HV/18.09.2023
* AUTHOR	: NISARGI PATEL
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertProdRecAtJobWorkerDetailsDelete]
(
	@itemConvertProdRecAtJobWorkerDetailsId NUMERIC(18,0),
	@returnValue bit OUT,
	@actionByUserMasterId BIGINT = NULL,
	@actionReason VARCHAR(1000) = NULL
)
WITH ENCRYPTION
AS
BEGIN

	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @documentType VARCHAR(50);
	DECLARE @documentDetailsId NUMERIC(18,0);
	DECLARE @sqlString NVARCHAR(max) =''
	DECLARE @inProdRecAtJobWorkerBatchDetailsStockId DECIMAL(18,0) = 0
	DECLARE @outProdRecAtJobWorkerBatchDetailsStockId DECIMAL(18,0) = 0
	DECLARE @outReferanceType varchar(100)
	DECLARE @outQuantity DECIMAL(18,3) = 0
	DECLARE @mProdRecAtJobWorkerDetailsId DECIMAL(18,0) = 0
	DECLARE @mProdRecAtJobWorkerBatchDetailsId DECIMAL(18,0) = 0
	DECLARE @parentHistoryId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM ItemConvertProdRecAtJobWorkerDetails  WITH(NOLOCK) WHERE ItemConvertProdRecAtJobWorkerDetailsId =@itemConvertProdRecAtJobWorkerDetailsId)
	BEGIN
		SELECT @parentHistoryId = ICP.HistoryId,
		       @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM ItemConvertProdRecAtJobWorkerDetails ICPD WITH(NOLOCK)
		LEFT JOIN ItemConvertProdRecAtJobWorker ICP WITH(NOLOCK) ON ICP.ItemConvertProdRecAtJobWorkerId = ICPD.ItemConvertProdRecAtJobWorkerId
		WHERE ICPD.ItemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId;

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
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			ItemConvertProdRecAtJobWorkerDetailsId, ItemConvertProdRecAtJobWorkerId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, TransactionType,
			ParentItemConvertProdRecAtJobWorkerDetailsId, Remarks, DocumentDetailsId, DocumentType, DivisionMasterId,
			FromPalletMasterId, FromLocationMasterId, ToPalletMasterId, ToLocationMasterId,
			@parentHistoryId
		FROM ItemConvertProdRecAtJobWorkerDetails WITH(NOLOCK)
		WHERE ItemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId OR ParentItemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId;
		/*
		SELECT @inProdRecAtJobWorkerBatchDetailsStockId = 
		ReferanceBatchDetailsStockId FROM ItemConvertProdRecAtJobWorkerDetails 
		WHERE ItemConvertProdRecAtJobWorkerDetailsId=@itemConvertProdRecAtJobWorkerDetailsId AND TransactionType = 'I'
		*/
		SELECT @inProdRecAtJobWorkerBatchDetailsStockId = ReferanceBatchDetailsStockId
		FROM ItemConvertProdRecAtJobWorkerDetails
		Where ParentItemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId
		AND TransactionType = 'I'

		SELECT @outProdRecAtJobWorkerBatchDetailsStockId = ReferanceBatchDetailsStockId 
		,@outReferanceType = ReferanceType
		,@outQuantity = Quantity
		,@documentType = DocumentType
		,@documentDetailsId = DocumentDetailsId
		FROM ItemConvertProdRecAtJobWorkerDetails 
		WHERE ItemConvertProdRecAtJobWorkerDetailsId=@itemConvertProdRecAtJobWorkerDetailsId AND TransactionType = 'O'
		
		SELECT 
		@mProdRecAtJobWorkerBatchDetailsId = PRJWBDS.ProdRecAtJobWorkerBatchDetailsId
		FROM Munim003.dbo.ProdRecAtJobWorkerBatchDetailsStock AS PRJWBDS 
		WHERE PRJWBDS.ProdRecAtJobWorkerBatchDetailsStockId = @inProdRecAtJobWorkerBatchDetailsStockId
			
		SELECT 
		@mProdRecAtJobWorkerDetailsId = PRJWBD.ProdRecAtJobWorkerDetailsId
		FROM Munim003.dbo.ProdRecAtJobWorkerBatchDetails AS PRJWBD				
		WHERE PRJWBD.ProdRecAtJobWorkerBatchDetailsID = @mProdRecAtJobWorkerBatchDetailsId

		--SELECT @mProdRecAtJobWorkerDetailsId
		
		IF @inProdRecAtJobWorkerBatchDetailsStockId > 0 and @outProdRecAtJobWorkerBatchDetailsStockId > 0
		BEGIN						
			-- Update availableQty in Munim  ProdRecAtJobWorker 
			SET @sqlString = 
			'UPDATE Munim003.dbo.' + @outReferanceType + 'BatchDetailsStock
			SET AvailableQuantity = (AvailableQuantity + ' + convert(varchar(50), @outQuantity) + ' )
			WHERE ' + + @outReferanceType + 'BatchDetailsStockId = ' + Convert(varchar(50), @outProdRecAtJobWorkerBatchDetailsStockId)

			
			Exec  (@sqlString)
			-- Delete From Munim  ProdRecAtJobWorker 
			DELETE FROM Munim003..ProdRecAtJobWorkerBatchDetailsStock WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId
			DELETE FROM Munim003..ProdRecAtJobWorkerBatchDetailsUDF WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId
			DELETE FROM Munim003..ProdRecAtJobWorkerBatchDetails WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId
			DELETE FROM Munim003..ProdRecAtJobWorkerDetailsUDF WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId
			DELETE FROM Munim003..ProdRecAtJobWorkerDetails WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId
		END
		-- Update PendingQty in WMS ( From DocumentType & ID )
		IF LEN(@documentType)>0 -- CHANGE BY NISARGI 09102023
		BEGIN
			SET @sqlString = '
			UPDATE TD SET 
			TD.PendingQuantity = (TD.PendingQuantity + LTD.Quantity)
			FROM '+@documentType+'Details TD
			INNER JOIN ItemConvertProdRecAtJobWorkerDetails LTD
			ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
			WHERE LTD.ItemConvertProdRecAtJobWorkerDetailsId =' + CONVERT(VARCHAR(18), @itemConvertProdRecAtJobWorkerDetailsId)
			
			EXEC (@sqlString)
		END
		-- Delete From WMS ItemConvertProdRecAtJobWorkerDetails
		DELETE FROM ItemConvertProdRecAtJobWorkerDetails where ItemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId OR ParentItemConvertProdRecAtJobWorkerDetailsId = @itemConvertProdRecAtJobWorkerDetailsId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 17/42: Transaction\StockReceipt\WMS_StockReceiptInsertUpdate.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_StockReceiptInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_StockReceiptInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_StockReceiptInsertUpdate 
* PURPOSE	: For insert the StockReceipt records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_StockReceiptInsertUpdate]
(
	@stockReceiptId NUMERIC(18,0),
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
	

	IF NOT EXISTS (SELECT 1 FROM stockReceipt WITH(NOLOCK) WHERE stockReceiptId = @stockReceiptId)
	BEGIN
		IF ISNULL(@documentNo, 0) <= 0
		   OR EXISTS (
		       SELECT 1
		       FROM stockReceipt WITH (NOLOCK)
		       WHERE CompanyMasterId = @companyMasterId
		         AND BranchGodownMasterId = @branchGodownMasterId
		         AND CategoryMasterId = @categoryMasterId
		         AND YearId = @yearId
		         AND DocumentNo = @documentNo
		   )
		BEGIN
			DECLARE @nextDocumentNo BIGINT = 0;
			EXEC [WMS_GetMaxDocumentNo] 'StockReceipt', @companyMasterId, @categoryMasterId, @yearId, @nextDocumentNo OUTPUT, @branchGodownMasterId;
			SET @documentNo = @nextDocumentNo;
		END
		INSERT INTO stockReceipt 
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
		INSERT INTO StockReceiptHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			StockReceiptId, CompanyMasterId, BranchGodownMasterId, GodownMasterId, CategoryMasterId,
			DivisionMasterId, LocationMasterId, PalletMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			PartyAccountMasterId, HistoryId
		)
		SELECT
			ISNULL(@entryUserMasterId, 0), GETDATE(), 'UPDATE', @actionReason,
			StockReceiptId, CompanyMasterId, BranchGodownMasterId, GodownMasterId, CategoryMasterId,
			DivisionMasterId, LocationMasterId, PalletMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			PartyAccountMasterId, HistoryId
		FROM StockReceipt WITH(NOLOCK)
		WHERE StockReceiptId = @stockReceiptId;

		SET @historyId = SCOPE_IDENTITY();

		UPDATE stockReceipt 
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
			WHERE stockReceiptId=@stockReceiptId

			set @returnValue = @stockReceiptId

	END

	IF @detailsJson IS NOT NULL AND ISJSON(@detailsJson) = 1
	BEGIN
		SELECT
			ROW_NUMBER() OVER (ORDER BY CASE WHEN ISNULL(IsDeleted, 0) = 1 THEN 0 ELSE 1 END, (SELECT NULL)) AS RowNo,
			ISNULL(StockReceiptDetailsId, 0) AS StockReceiptDetailsId,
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
		INTO #SRDetails
		FROM OPENJSON(@detailsJson)
		WITH (
			StockReceiptDetailsId        NUMERIC(18,0) '$.stockReceiptDetailsId',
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
		DECLARE @maxRow INT = (SELECT COUNT(1) FROM #SRDetails);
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
				@dId = StockReceiptDetailsId,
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
			FROM #SRDetails
			WHERE RowNo = @i;

			IF (@isDel = 1 OR @qty <= 0) AND @dId > 0
			BEGIN
				EXEC [WMS_StockReceiptDetailsDelete]
					@stockReceiptDetailsId = @dId,
					@returnValue = @delOk OUT,
					@actionByUserMasterId = @entryUserMasterId,
					@actionReason = @actionReason;
			END
			ELSE IF @isDel = 0 AND @qty > 0
			BEGIN
				EXEC [WMS_StockReceiptDetailsInsertUpdate]
					@stockReceiptDetailsId = @dId,
					@stockReceiptId = @returnValue,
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

		DROP TABLE #SRDetails;
	END

	
	RETURN @returnValue
	


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 18/42: Transaction\StockReceipt\WMS_StockReceiptDelete.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_StockReceiptDelete')
BEGIN
	DROP PROCEDURE WMS_StockReceiptDelete 
END
GO
/*******************************************************************
* PROCEDURE	: WMS_StockReceiptDelete 55,0
* PURPOSE	: For delete the StockReceipt records 
* REMARKS	: 
* CREATED ON: 21.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_StockReceiptDelete]
(
	@stockReceiptId NUMERIC(18,0),
	@returnValue bit OUT,
	@actionByUserMasterId BIGINT = NULL,
	@actionReason VARCHAR(1000) = NULL
)
WITH ENCRYPTION
AS

BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @mstockReceiptId DECIMAL(18,0) = 0
	DECLARE @mStockReceiptDetailsId DECIMAL(18,0) = 0
	DECLARE @mStockReceiptBatchDetailsId NUMERIC(18, 0)= 0
	DECLARE @mstockReceiptBatchDetailsStockId DECIMAL(18,0) = 0
	DECLARE @WMS_StartSRIndex int           
	DECLARE @WMS_EndSRIndex  int
	
	DECLARE @WMSQty DECIMAL(18,3) = 0
	DECLARE @mQty DECIMAL(18,3) = 0
	Declare @batchNo VARCHAR(10)
	DECLARE @mTotalDetailsQuantity DECIMAL(18,3) = 0
	DECLARE @mTotalItemAmount NUMERIC(18, 2) = 0	
	DECLARE @transactionMode VARCHAR(2) = ''
	DECLARE @historyId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	Create table #tmpSRDetailsWMS
		(
		AutoId int IDENTITY(1, 1),
		--wStockReceiptDetailsId numeric(18,0),
		wReferanceBatchDetailsStockId numeric(18,0),
		wReferanceType varchar(50),
		wSRQuantity numeric(18,3), 
		wBatchNo varchar(10)
 		)

	Insert Into #tmpSRDetailsWMS
	SELECT ReferanceBatchDetailsStockId,ReferanceType,Sum(Quantity) As wSRQuantity,BatchNo
	FROM WMS..StockReceiptDetails
	Where StockReceiptId = @stockReceiptId
	Group By ReferanceBatchDetailsStockId,ReferanceType,BatchNo
	
	SET @WMS_StartSRIndex = 1          
	SET @WMS_EndSRIndex = ( SELECT COUNT(1) FROM #tmpSRDetailsWMS ) 	
	
	If(@WMS_EndSRIndex>0)
			Begin
				WHILE(@WMS_StartSRIndex<=@WMS_EndSRIndex )     -- For Loop  (For PODetailsId)
				BEGIN
				-- set munim stockreceiptbatchdetailsStock id from WMS 
					SELECT @mstockReceiptBatchDetailsStockId = wReferanceBatchDetailsStockId 
					,@WMSQty = wSRQuantity
					,@batchNo = wBatchNo
					FROM #tmpSRDetailsWMS 
					WHERE AutoId=@WMS_StartSRIndex
	
					-- set stockreceipt id -- set stockreceiptdetails id -- set stockreceiptbatchdetails id
					SELECT @mStockReceiptId = StockReceiptId
					,@mStockReceiptDetailsId = StockReceiptDetailsId
					,@mStockReceiptBatchDetailsId = StockReceiptBatchDetailsId
					FROM Munim003..StockReceiptBatchDetailsStock 
					WHERE StockReceiptBatchDetailsStockId = @mstockReceiptBatchDetailsStockId

					-- set transaction mode
					SET @transactionMode = ( SELECT TOP 1 M2SRD.TransactionMode 
													FROM Munim003.dbo.StockReceiptDetails AS M2SRD
													WHERE M2SRD.StockReceiptDetailsId = @mStockReceiptDetailsId )
	
					-- UPDATE DATA	
	
					-- update stock receipt batch details record
					UPDATE Munim003.dbo.StockReceiptBatchDetails 
					SET Quantity = ( Quantity - @WMSQty ),
						UnitQuantity = ( Quantity - @WMSQty ),
						AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * ( Quantity - @WMSQty )) ELSE ( ( Quantity - @WMSQty ) / ConversionFactor) END),
						ItemAmount = (( Quantity - @WMSQty ) * Rate),
						PassQuantity = ( Quantity - @WMSQty )
					--WHERE StockReceiptDetailsId = @mStockReceiptDetailsId
					WHERE StockReceiptBatchDetailsId = @mStockReceiptBatchDetailsId
					AND BatchNo = @batchNo

					-- update stock receipt batch details stock record
					UPDATE Munim003.dbo.StockReceiptBatchDetailsStock 
					SET PassQuantity = ( PassQuantity - @WMSQty ),
						UnitQuantity = ( PassQuantity - @WMSQty ),
						AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * ( PassQuantity - @WMSQty )) ELSE ( ( PassQuantity - @WMSQty ) / ConversionFactor) END),
						AvailableQuantity = ( PassQuantity - @WMSQty )
					WHERE StockReceiptBatchDetailsStockId = @mstockReceiptBatchDetailsStockId
					
					-- set total batch quantity to receipt details
					SET @mTotalDetailsQuantity =  (SELECT IsNull(SUM(Quantity) ,0)
														FROM Munim003.dbo.StockReceiptBatchDetails  
														WHERE StockReceiptDetailsId = @mStockReceiptDetailsId
														--AND BatchNo = @batchNo
														)

					-- update Stock Receipt Details
					UPDATE Munim003.dbo.StockReceiptDetails 
					SET Quantity = @mTotalDetailsQuantity,
						UnitQuantity = @mTotalDetailsQuantity,
						AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * @mTotalDetailsQuantity) ELSE ( @mTotalDetailsQuantity / ConversionFactor) END),
						ItemAmount = (@mTotalDetailsQuantity * Rate)
					WHERE StockReceiptDetailsId = @mStockReceiptDetailsId

					SET @mTotalItemAmount =  (SELECT IsNull(SUM(ItemAmount) ,0)
														FROM Munim003.dbo.StockReceiptDetails  
														WHERE StockReceiptDetailsId = @mStockReceiptDetailsId)
	
					-- update Stock Receipt data
					UPDATE Munim003.dbo.StockReceipt 
					SET GrossAmount = @mTotalItemAmount
					WHERE StockReceiptId = @mStockReceiptId

					-- Delete From munim StockReceipt Tables If after Updation Qty = 0
					-- If No data found in ReceiptTables then Delete From UDF tables -- Munim

					DELETE FROM Munim003..StockReceiptBatchDetailsStock WHERE StockReceiptDetailsId = @mStockReceiptDetailsId And AvailableQuantity = 0
					
					IF EXISTS (SELECT 1 FROM Munim003..StockReceiptBatchDetails  WITH(NOLOCK) where StockReceiptDetailsId =@mStockReceiptDetailsId And Quantity = 0)
					BEGIN
						DELETE FROM Munim003..StockReceiptBatchDetailsUDF WHERE StockReceiptDetailsId = @mStockReceiptDetailsId
						DELETE FROM Munim003..StockReceiptBatchDetails WHERE StockReceiptDetailsId = @mStockReceiptDetailsId And Quantity = 0					
					END

					IF EXISTS (SELECT 1 FROM Munim003..StockReceiptDetails  WITH(NOLOCK) where StockReceiptDetailsId =@mStockReceiptDetailsId And Quantity = 0)
					BEGIN
						DELETE FROM Munim003..StockReceiptDetailsUDF WHERE StockReceiptDetailsId = @mStockReceiptDetailsId		
						DELETE FROM Munim003..StockReceiptDetails WHERE StockReceiptDetailsId = @mStockReceiptDetailsId And Quantity = 0
					END
					
				SET @WMS_StartSRIndex = @WMS_StartSRIndex + 1
				END
			END
			--------- IF No details Records Found then Delete Header Row from munim
			Declare @SRDCnt int = 0
			Set @SRDCnt = (SELECT ISNULL(Count(SRD.StockReceiptDetailsId),0) FROM Munim003..StockReceipt  SR WITH(NOLOCK) 
						INNER JOIN Munim003..StockReceiptDetails  SRD WITH(NOLOCK) ON SR.StockReceiptId = SRD.StockReceiptId
						where SR.StockReceiptId = @mStockReceiptId)
			If @SRDCnt = 0
				Begin
					DELETE FROM Munim003..StockReceiptUDF WHERE StockReceiptId = @mstockReceiptId		
					DELETE FROM Munim003..StockReceipt WHERE StockReceiptId = @mstockReceiptId		
				End
			BEGIN
				DELETE FROM Munim003..StockReceiptDetailsUDF WHERE StockReceiptDetailsId = @mStockReceiptDetailsId		
				DELETE FROM Munim003..StockReceiptDetails WHERE StockReceiptDetailsId = @mStockReceiptDetailsId And Quantity = 0
			END

		SET @effActionBy = ISNULL(@actionByUserMasterId, 0);

		INSERT INTO StockReceiptHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			StockReceiptId, CompanyMasterId, BranchGodownMasterId, GodownMasterId, CategoryMasterId,
			DivisionMasterId, LocationMasterId, PalletMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			PartyAccountMasterId, HistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			StockReceiptId, CompanyMasterId, BranchGodownMasterId, GodownMasterId, CategoryMasterId,
			DivisionMasterId, LocationMasterId, PalletMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			PartyAccountMasterId, HistoryId
		FROM StockReceipt WITH(NOLOCK)
		WHERE StockReceiptId = @stockReceiptId;

		SET @historyId = SCOPE_IDENTITY();

		INSERT INTO StockReceiptDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			StockReceiptDetailsId, StockReceiptId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DivisionMasterId, PalletMasterId, LocationMasterId, BatchStatus, StockReceiptHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			StockReceiptDetailsId, StockReceiptId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DivisionMasterId, PalletMasterId, LocationMasterId, BatchStatus, @historyId
		FROM StockReceiptDetails WITH(NOLOCK)
		WHERE StockReceiptId = @stockReceiptId;

		DELETE FROM StockReceiptDetails where StockReceiptId=@stockReceiptId
		DELETE FROM StockReceipt where StockReceiptId=@stockReceiptId
		SET @returnValue=1
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 19/42: Transaction\StockReceipt\WMS_StockReceiptDetailsInsertUpdate.sql
-- -----------------------------------------------------------------------------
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

-- -----------------------------------------------------------------------------
-- SP 20/42: Transaction\StockReceipt\WMS_StockReceiptDetailsDelete.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_StockReceiptDetailsDelete')
BEGIN
	DROP PROCEDURE WMS_StockReceiptDetailsDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_StockReceiptDetailsDelete 73,0
* PURPOSE	: For delete the user records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_StockReceiptDetailsDelete]
(
	@stockReceiptDetailsId NUMERIC(18,0),
	@returnValue bit OUT,
	@actionByUserMasterId BIGINT = NULL,
	@actionReason VARCHAR(1000) = NULL
)
WITH ENCRYPTION
AS
BEGIN

	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @mStockReceiptId DECIMAL(18,0) = 0
	DECLARE @mStockReceiptDetailsId DECIMAL(18,0) = 0
	DECLARE @mStockReceiptBatchDetailsId NUMERIC(18, 0)= 0
	DECLARE @mstockReceiptBatchDetailsStockId DECIMAL(18,0) = 0
	
	DECLARE @WMSQty DECIMAL(18,3) = 0
	DECLARE @mQty DECIMAL(18,3) = 0
	Declare @batchNo VARCHAR(10)
	DECLARE @mTotalDetailsQuantity DECIMAL(18,3) = 0
	DECLARE @mTotalItemAmount NUMERIC(18, 2) = 0	
	DECLARE @transactionMode VARCHAR(2) = ''
	DECLARE @parentHistoryId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;
	
	-- set Qty & Batchno from WMS 
	SELECT @WMSQty = Quantity
	,@batchNo = BatchNo
	FROM WMS..StockReceiptDetails WHERE StockReceiptDetailsId=@stockReceiptDetailsId
	
	-- set stockreceiptbatchdetailsStock id from WMS 
	SELECT @mstockReceiptBatchDetailsStockId = 
	ReferanceBatchDetailsStockId FROM WMS..StockReceiptDetails WHERE StockReceiptDetailsId=@stockReceiptDetailsId
	
	-- set stockreceipt id -- set stockreceiptdetails id -- set stockreceiptbatchdetails id
		
	SELECT @mStockReceiptId = StockReceiptId
	,@mStockReceiptDetailsId = StockReceiptDetailsId
	,@mStockReceiptBatchDetailsId = StockReceiptBatchDetailsId
	FROM Munim003..StockReceiptBatchDetailsStock 
	WHERE StockReceiptBatchDetailsStockId = @mstockReceiptBatchDetailsStockId

	-- set transaction mode
	SET @transactionMode = ( SELECT TOP 1 M2SRD.TransactionMode 
									FROM Munim003.dbo.StockReceiptDetails AS M2SRD
									WHERE M2SRD.StockReceiptDetailsId = @mStockReceiptDetailsId )
	-- UPDATE DATA	
	
		-- update stock receipt batch details record
		UPDATE Munim003.dbo.StockReceiptBatchDetails 
		SET Quantity = ( Quantity - @WMSQty ),
			UnitQuantity = ( Quantity - @WMSQty ),
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * ( Quantity - @WMSQty )) ELSE ( ( Quantity - @WMSQty ) / ConversionFactor) END),
			ItemAmount = (( Quantity - @WMSQty ) * Rate),
			PassQuantity = ( Quantity - @WMSQty )
		--WHERE StockReceiptDetailsId = @mStockReceiptDetailsId
		WHERE StockReceiptBatchDetailsId = @mStockReceiptBatchDetailsId
		AND BatchNo = @batchNo

		-- update stock receipt batch details stock record
		UPDATE Munim003.dbo.StockReceiptBatchDetailsStock 
		SET PassQuantity = ( PassQuantity - @WMSQty ),
			UnitQuantity = ( PassQuantity - @WMSQty ),
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * ( PassQuantity - @WMSQty )) ELSE ( ( PassQuantity - @WMSQty ) / ConversionFactor) END),
			AvailableQuantity = ( PassQuantity - @WMSQty )
		--WHERE StockReceiptBatchDetailsId = @mStockReceiptBatchDetailsId
		WHERE StockReceiptBatchDetailsStockId = @mstockReceiptBatchDetailsStockId
					
		-- set total batch quantity to receipt details
		SET @mTotalDetailsQuantity =  (SELECT iSNULL(SUM(Quantity) ,0)
											FROM Munim003.dbo.StockReceiptBatchDetails  
											WHERE StockReceiptDetailsId = @mStockReceiptDetailsId
											--AND BatchNo = @batchNo
											)

		-- update Stock Receipt Details
		UPDATE Munim003.dbo.StockReceiptDetails 
		SET Quantity = @mTotalDetailsQuantity,
			UnitQuantity = @mTotalDetailsQuantity,
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * @mTotalDetailsQuantity) ELSE ( @mTotalDetailsQuantity / ConversionFactor) END),
			ItemAmount = (@mTotalDetailsQuantity * Rate)
		WHERE StockReceiptDetailsId = @mStockReceiptDetailsId

		SET @mTotalItemAmount =  (SELECT IsNull(SUM(ItemAmount) ,0)
											FROM Munim003.dbo.StockReceiptDetails  
											WHERE StockReceiptDetailsId = @mStockReceiptDetailsId)
	
		-- update Stock Receipt data
		UPDATE Munim003.dbo.StockReceipt 
		SET GrossAmount = @mTotalItemAmount
		WHERE StockReceiptId = @mStockReceiptId

		-- Delete From munim StockReceipt Tables If after Updation Qty = 0
		-- If No data found in ReceiptTables then Delete From UDF tables -- Munim

		DELETE FROM Munim003..StockReceiptBatchDetailsStock WHERE StockReceiptDetailsId = @mStockReceiptDetailsId And AvailableQuantity = 0
		
		IF EXISTS (SELECT 1 FROM Munim003..StockReceiptBatchDetails  WITH(NOLOCK) where StockReceiptDetailsId =@mStockReceiptDetailsId And Quantity = 0)
		BEGIN
			DELETE FROM Munim003..StockReceiptBatchDetailsUDF WHERE StockReceiptDetailsId = @mStockReceiptDetailsId
			DELETE FROM Munim003..StockReceiptBatchDetails WHERE StockReceiptDetailsId = @mStockReceiptDetailsId And Quantity = 0

		END
		
		IF EXISTS (SELECT 1 FROM Munim003..StockReceiptDetails  WITH(NOLOCK) where StockReceiptDetailsId =@mStockReceiptDetailsId And Quantity = 0)
		BEGIN			
			DELETE FROM Munim003..StockReceiptDetailsUDF WHERE StockReceiptDetailsId = @mStockReceiptDetailsId		
			DELETE FROM Munim003..StockReceiptDetails WHERE StockReceiptDetailsId = @mStockReceiptDetailsId And Quantity = 0
		END
		-- Delete from WMS
		SELECT @parentHistoryId = SR.HistoryId,
		       @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM StockReceiptDetails SRD WITH(NOLOCK)
		LEFT JOIN StockReceipt SR WITH(NOLOCK) ON SR.StockReceiptId = SRD.StockReceiptId
		WHERE SRD.StockReceiptDetailsId = @stockReceiptDetailsId;

		INSERT INTO StockReceiptDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			StockReceiptDetailsId, StockReceiptId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DivisionMasterId, PalletMasterId, LocationMasterId, BatchStatus, StockReceiptHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			StockReceiptDetailsId, StockReceiptId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DivisionMasterId, PalletMasterId, LocationMasterId, BatchStatus, @parentHistoryId
		FROM StockReceiptDetails WITH(NOLOCK)
		WHERE StockReceiptDetailsId = @stockReceiptDetailsId;

		DELETE FROM StockReceiptDetails where StockReceiptDetailsId=@stockReceiptDetailsId
	
		SET @returnValue=1
		RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 21/42: Transaction\ProdRecAtJobWorker\WMS_ProdRecAtJobWorkerInsertUpdate.sql
-- -----------------------------------------------------------------------------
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

-- -----------------------------------------------------------------------------
-- SP 22/42: Transaction\ProdRecAtJobWorker\WMS_ProdRecAtJobWorkerDelete.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ProdRecAtJobWorkerDelete')
BEGIN
	DROP PROCEDURE WMS_ProdRecAtJobWorkerDelete 
END
GO
/*******************************************************************
* PROCEDURE	: WMS_ProdRecAtJobWorkerDelete 55,0
* PURPOSE	: For delete the ProdRecAtJobWorker records 
* REMARKS	: 
* CREATED ON: 13.09.2023
* AUTHOR	: NISARGI PATEL
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ProdRecAtJobWorkerDelete]
(
	@prodRecAtJobWorkerId NUMERIC(18,0),
	@returnValue bit OUT,
	@actionByUserMasterId BIGINT = NULL,
	@actionReason VARCHAR(1000) = NULL
)
WITH ENCRYPTION
AS

BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @mprodRecAtJobWorkerId DECIMAL(18,0) = 0
	DECLARE @mProdRecAtJobWorkerDetailsId DECIMAL(18,0) = 0
	DECLARE @mProdRecAtJobWorkerBatchDetailsId NUMERIC(18, 0)= 0
	DECLARE @mprodRecAtJobWorkerBatchDetailsStockId DECIMAL(18,0) = 0
	DECLARE @WMS_StartSRIndex int           
	DECLARE @WMS_EndSRIndex  int
	
	DECLARE @WMSQty DECIMAL(18,3) = 0
	DECLARE @mQty DECIMAL(18,3) = 0
	Declare @batchNo VARCHAR(10)
	DECLARE @mTotalDetailsQuantity DECIMAL(18,3) = 0
	DECLARE @mTotalItemAmount NUMERIC(18, 2) = 0	
	DECLARE @transactionMode VARCHAR(2) = ''
	DECLARE @historyId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	Create table #tmpSRDetailsWMS
		(
		AutoId int IDENTITY(1, 1),
		--wProdRecAtJobWorkerDetailsId numeric(18,0),
		wReferanceBatchDetailsStockId numeric(18,0),
		wReferanceType varchar(50),
		wSRQuantity numeric(18,3), 
		wBatchNo varchar(10)
 		)

	Insert Into #tmpSRDetailsWMS
	SELECT ReferanceBatchDetailsStockId,ReferanceType,Sum(Quantity) As wSRQuantity,BatchNo
	FROM WMS..ProdRecAtJobWorkerDetails
	Where ProdRecAtJobWorkerId = @prodRecAtJobWorkerId
	Group By ReferanceBatchDetailsStockId,ReferanceType,BatchNo
	
	SET @WMS_StartSRIndex = 1          
	SET @WMS_EndSRIndex = ( SELECT COUNT(1) FROM #tmpSRDetailsWMS ) 	
	
	If(@WMS_EndSRIndex>0)
			Begin
				WHILE(@WMS_StartSRIndex<=@WMS_EndSRIndex )     -- For Loop  (For PODetailsId)
				BEGIN
				-- set munim prodRecAtJobWorkerbatchdetailsStock id from WMS 
					SELECT @mprodRecAtJobWorkerBatchDetailsStockId = wReferanceBatchDetailsStockId 
					,@WMSQty = wSRQuantity
					,@batchNo = wBatchNo
					FROM #tmpSRDetailsWMS 
					WHERE AutoId=@WMS_StartSRIndex
	
					-- set prodRecAtJobWorker id -- set prodRecAtJobWorkerdetails id -- set prodRecAtJobWorkerbatchdetails id
					SELECT @mProdRecAtJobWorkerId = ProdRecAtJobWorkerId
					,@mProdRecAtJobWorkerDetailsId = ProdRecAtJobWorkerDetailsId
					,@mProdRecAtJobWorkerBatchDetailsId = ProdRecAtJobWorkerBatchDetailsId
					FROM Munim003..ProdRecAtJobWorkerBatchDetailsStock 
					WHERE ProdRecAtJobWorkerBatchDetailsStockId = @mprodRecAtJobWorkerBatchDetailsStockId

					-- set transaction mode
					SET @transactionMode = ( SELECT TOP 1 M2SRD.TransactionMode 
													FROM Munim003.dbo.ProdRecAtJobWorkerDetails AS M2SRD
													WHERE M2SRD.ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId )
	
					-- UPDATE DATA	
	
					-- update stock receipt batch details record
					UPDATE Munim003.dbo.ProdRecAtJobWorkerBatchDetails 
					SET Quantity = ( Quantity - @WMSQty ),
						UnitQuantity = ( Quantity - @WMSQty ),
						AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * ( Quantity - @WMSQty )) ELSE ( ( Quantity - @WMSQty ) / ConversionFactor) END),
						ItemAmount = (( Quantity - @WMSQty ) * Rate),
						PassQuantity = ( Quantity - @WMSQty )
					--WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId
					WHERE ProdRecAtJobWorkerBatchDetailsId = @mProdRecAtJobWorkerBatchDetailsId
					AND BatchNo = @batchNo

					-- update stock receipt batch details stock record
					UPDATE Munim003.dbo.ProdRecAtJobWorkerBatchDetailsStock 
					SET PassQuantity = ( PassQuantity - @WMSQty ),
						UnitQuantity = ( PassQuantity - @WMSQty ),
						AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * ( PassQuantity - @WMSQty )) ELSE ( ( PassQuantity - @WMSQty ) / ConversionFactor) END),
						AvailableQuantity = ( PassQuantity - @WMSQty )
					WHERE ProdRecAtJobWorkerBatchDetailsStockId = @mprodRecAtJobWorkerBatchDetailsStockId
					
					-- set total batch quantity to receipt details
					SET @mTotalDetailsQuantity =  (SELECT IsNull(SUM(Quantity) ,0)
														FROM Munim003.dbo.ProdRecAtJobWorkerBatchDetails  
														WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId
														--AND BatchNo = @batchNo
														)

					-- update Stock Receipt Details
					UPDATE Munim003.dbo.ProdRecAtJobWorkerDetails 
					SET Quantity = @mTotalDetailsQuantity,
						UnitQuantity = @mTotalDetailsQuantity,
						AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * @mTotalDetailsQuantity) ELSE ( @mTotalDetailsQuantity / ConversionFactor) END),
						ItemAmount = (@mTotalDetailsQuantity * Rate)
					WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId

					SET @mTotalItemAmount =  (SELECT IsNull(SUM(ItemAmount) ,0)
														FROM Munim003.dbo.ProdRecAtJobWorkerDetails  
														WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId)
	
					-- update Stock Receipt data
					UPDATE Munim003.dbo.ProdRecAtJobWorker 
					SET GrossAmount = @mTotalItemAmount
					WHERE ProdRecAtJobWorkerId = @mProdRecAtJobWorkerId

					-- Delete From munim ProdRecAtJobWorker Tables If after Updation Qty = 0
					-- If No data found in ReceiptTables then Delete From UDF tables -- Munim

					DELETE FROM Munim003..ProdRecAtJobWorkerBatchDetailsStock WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId And AvailableQuantity = 0
					
					IF EXISTS (SELECT 1 FROM Munim003..ProdRecAtJobWorkerBatchDetails  WITH(NOLOCK) where ProdRecAtJobWorkerDetailsId =@mProdRecAtJobWorkerDetailsId And Quantity = 0)
					BEGIN
						DELETE FROM Munim003..ProdRecAtJobWorkerBatchDetailsUDF WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId
						DELETE FROM Munim003..ProdRecAtJobWorkerBatchDetails WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId And Quantity = 0					
					END

					IF EXISTS (SELECT 1 FROM Munim003..ProdRecAtJobWorkerDetails  WITH(NOLOCK) where ProdRecAtJobWorkerDetailsId =@mProdRecAtJobWorkerDetailsId And Quantity = 0)
					BEGIN
						DELETE FROM Munim003..ProdRecAtJobWorkerDetailsUDF WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId		
						DELETE FROM Munim003..ProdRecAtJobWorkerDetails WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId And Quantity = 0
					END
					
				SET @WMS_StartSRIndex = @WMS_StartSRIndex + 1
				END
			END
			--------- IF No details Records Found then Delete Header Row from munim
			Declare @SRDCnt int = 0
			Set @SRDCnt = (SELECT ISNULL(Count(SRD.ProdRecAtJobWorkerDetailsId),0) FROM Munim003..ProdRecAtJobWorker  SR WITH(NOLOCK) 
						INNER JOIN Munim003..ProdRecAtJobWorkerDetails  SRD WITH(NOLOCK) ON SR.ProdRecAtJobWorkerId = SRD.ProdRecAtJobWorkerId
						where SR.ProdRecAtJobWorkerId = @mProdRecAtJobWorkerId)
			If @SRDCnt = 0
				Begin
					DELETE FROM Munim003..ProdRecAtJobWorkerUDF WHERE ProdRecAtJobWorkerId = @mprodRecAtJobWorkerId		
					DELETE FROM Munim003..ProdRecAtJobWorker WHERE ProdRecAtJobWorkerId = @mprodRecAtJobWorkerId		
				End
			BEGIN
				DELETE FROM Munim003..ProdRecAtJobWorkerDetailsUDF WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId		
				DELETE FROM Munim003..ProdRecAtJobWorkerDetails WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId And Quantity = 0
			END

		SET @effActionBy = ISNULL(@actionByUserMasterId, 0);

		INSERT INTO ProdRecAtJobWorkerHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			ProdRecAtJobWorkerId, CompanyMasterId, BranchGodownMasterId, GodownMasterId, CategoryMasterId,
			DivisionMasterId, LocationMasterId, PalletMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			PartyAccountMasterId, HistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			ProdRecAtJobWorkerId, CompanyMasterId, BranchGodownMasterId, GodownMasterId, CategoryMasterId,
			DivisionMasterId, LocationMasterId, PalletMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			PartyAccountMasterId, HistoryId
		FROM ProdRecAtJobWorker WITH(NOLOCK)
		WHERE ProdRecAtJobWorkerId = @prodRecAtJobWorkerId;

		SET @historyId = SCOPE_IDENTITY();

		INSERT INTO ProdRecAtJobWorkerDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			ProdRecAtJobWorkerDetailsId, ProdRecAtJobWorkerId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DivisionMasterId, PalletMasterId, LocationMasterId, BatchStatus, ProdRecAtJobWorkerHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			ProdRecAtJobWorkerDetailsId, ProdRecAtJobWorkerId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DivisionMasterId, PalletMasterId, LocationMasterId, BatchStatus, @historyId
		FROM ProdRecAtJobWorkerDetails WITH(NOLOCK)
		WHERE ProdRecAtJobWorkerId = @prodRecAtJobWorkerId;

		DELETE FROM ProdRecAtJobWorkerDetails where ProdRecAtJobWorkerId=@prodRecAtJobWorkerId
		DELETE FROM ProdRecAtJobWorker where ProdRecAtJobWorkerId=@prodRecAtJobWorkerId
		SET @returnValue=1
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 23/42: Transaction\ProdRecAtJobWorker\WMS_ProdRecAtJobWorkerDetailsInsertUpdate.sql
-- -----------------------------------------------------------------------------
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

-- -----------------------------------------------------------------------------
-- SP 24/42: Transaction\ProdRecAtJobWorker\WMS_ProdRecAtJobWorkerDetailsDelete.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ProdRecAtJobWorkerDetailsDelete')
BEGIN
	DROP PROCEDURE WMS_ProdRecAtJobWorkerDetailsDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_ProdRecAtJobWorkerDetailsDelete 73,0
* PURPOSE	: For delete the user records 
* REMARKS	: 
* CREATED ON: 13.09.2023
* AUTHOR	: NISARGI PATEL
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ProdRecAtJobWorkerDetailsDelete]
(
	@prodRecAtJobWorkerDetailsId NUMERIC(18,0),
	@returnValue bit OUT,
	@actionByUserMasterId BIGINT = NULL,
	@actionReason VARCHAR(1000) = NULL
)
WITH ENCRYPTION
AS
BEGIN

	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @mProdRecAtJobWorkerId DECIMAL(18,0) = 0
	DECLARE @mProdRecAtJobWorkerDetailsId DECIMAL(18,0) = 0
	DECLARE @mProdRecAtJobWorkerBatchDetailsId NUMERIC(18, 0)= 0
	DECLARE @mprodRecAtJobWorkerBatchDetailsStockId DECIMAL(18,0) = 0
	
	DECLARE @WMSQty DECIMAL(18,3) = 0
	DECLARE @mQty DECIMAL(18,3) = 0
	Declare @batchNo VARCHAR(10)
	DECLARE @mTotalDetailsQuantity DECIMAL(18,3) = 0
	DECLARE @mTotalItemAmount NUMERIC(18, 2) = 0	
	DECLARE @transactionMode VARCHAR(2) = ''
	DECLARE @parentHistoryId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;
	
	-- set Qty & Batchno from WMS 
	SELECT @WMSQty = Quantity
	,@batchNo = BatchNo
	FROM WMS..ProdRecAtJobWorkerDetails WHERE ProdRecAtJobWorkerDetailsId=@prodRecAtJobWorkerDetailsId
	
	-- set prodRecAtJobWorkerbatchdetailsStock id from WMS 
	SELECT @mprodRecAtJobWorkerBatchDetailsStockId = 
	ReferanceBatchDetailsStockId FROM WMS..ProdRecAtJobWorkerDetails WHERE ProdRecAtJobWorkerDetailsId=@prodRecAtJobWorkerDetailsId
	
	-- set prodRecAtJobWorker id -- set prodRecAtJobWorkerdetails id -- set prodRecAtJobWorkerbatchdetails id
		
	SELECT @mProdRecAtJobWorkerId = ProdRecAtJobWorkerId
	,@mProdRecAtJobWorkerDetailsId = ProdRecAtJobWorkerDetailsId
	,@mProdRecAtJobWorkerBatchDetailsId = ProdRecAtJobWorkerBatchDetailsId
	FROM Munim003..ProdRecAtJobWorkerBatchDetailsStock 
	WHERE ProdRecAtJobWorkerBatchDetailsStockId = @mprodRecAtJobWorkerBatchDetailsStockId

	-- set transaction mode
	SET @transactionMode = ( SELECT TOP 1 M2SRD.TransactionMode 
									FROM Munim003.dbo.ProdRecAtJobWorkerDetails AS M2SRD
									WHERE M2SRD.ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId )
	-- UPDATE DATA	
	
		-- update stock receipt batch details record
		UPDATE Munim003.dbo.ProdRecAtJobWorkerBatchDetails 
		SET Quantity = ( Quantity - @WMSQty ),
			UnitQuantity = ( Quantity - @WMSQty ),
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * ( Quantity - @WMSQty )) ELSE ( ( Quantity - @WMSQty ) / ConversionFactor) END),
			ItemAmount = (( Quantity - @WMSQty ) * Rate),
			PassQuantity = ( Quantity - @WMSQty )
		--WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId
		WHERE ProdRecAtJobWorkerBatchDetailsId = @mProdRecAtJobWorkerBatchDetailsId
		AND BatchNo = @batchNo

		-- update stock receipt batch details stock record
		UPDATE Munim003.dbo.ProdRecAtJobWorkerBatchDetailsStock 
		SET PassQuantity = ( PassQuantity - @WMSQty ),
			UnitQuantity = ( PassQuantity - @WMSQty ),
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * ( PassQuantity - @WMSQty )) ELSE ( ( PassQuantity - @WMSQty ) / ConversionFactor) END),
			AvailableQuantity = ( PassQuantity - @WMSQty )
		--WHERE ProdRecAtJobWorkerBatchDetailsId = @mProdRecAtJobWorkerBatchDetailsId
		WHERE ProdRecAtJobWorkerBatchDetailsStockId = @mprodRecAtJobWorkerBatchDetailsStockId
					
		-- set total batch quantity to receipt details
		SET @mTotalDetailsQuantity =  (SELECT iSNULL(SUM(Quantity) ,0)
											FROM Munim003.dbo.ProdRecAtJobWorkerBatchDetails  
											WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId
											--AND BatchNo = @batchNo
											)

		-- update Stock Receipt Details
		UPDATE Munim003.dbo.ProdRecAtJobWorkerDetails 
		SET Quantity = @mTotalDetailsQuantity,
			UnitQuantity = @mTotalDetailsQuantity,
			AlternateUnitQuantity = (CASE WHEN @transactionMode = 'U' THEN ( ConversionFactor * @mTotalDetailsQuantity) ELSE ( @mTotalDetailsQuantity / ConversionFactor) END),
			ItemAmount = (@mTotalDetailsQuantity * Rate)
		WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId

		SET @mTotalItemAmount =  (SELECT IsNull(SUM(ItemAmount) ,0)
											FROM Munim003.dbo.ProdRecAtJobWorkerDetails  
											WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId)
	
		-- update Stock Receipt data
		UPDATE Munim003.dbo.ProdRecAtJobWorker 
		SET GrossAmount = @mTotalItemAmount
		WHERE ProdRecAtJobWorkerId = @mProdRecAtJobWorkerId

		-- Delete From munim ProdRecAtJobWorker Tables If after Updation Qty = 0
		-- If No data found in ReceiptTables then Delete From UDF tables -- Munim

		DELETE FROM Munim003..ProdRecAtJobWorkerBatchDetailsStock WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId And AvailableQuantity = 0
		
		IF EXISTS (SELECT 1 FROM Munim003..ProdRecAtJobWorkerBatchDetails  WITH(NOLOCK) where ProdRecAtJobWorkerDetailsId =@mProdRecAtJobWorkerDetailsId And Quantity = 0)
		BEGIN
			DELETE FROM Munim003..ProdRecAtJobWorkerBatchDetailsUDF WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId
			DELETE FROM Munim003..ProdRecAtJobWorkerBatchDetails WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId And Quantity = 0

		END
		
		IF EXISTS (SELECT 1 FROM Munim003..ProdRecAtJobWorkerDetails  WITH(NOLOCK) where ProdRecAtJobWorkerDetailsId =@mProdRecAtJobWorkerDetailsId And Quantity = 0)
		BEGIN			
			DELETE FROM Munim003..ProdRecAtJobWorkerDetailsUDF WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId		
			DELETE FROM Munim003..ProdRecAtJobWorkerDetails WHERE ProdRecAtJobWorkerDetailsId = @mProdRecAtJobWorkerDetailsId And Quantity = 0
		END
		-- Delete from WMS
		SELECT @parentHistoryId = PR.HistoryId,
		       @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM ProdRecAtJobWorkerDetails PRD WITH(NOLOCK)
		LEFT JOIN ProdRecAtJobWorker PR WITH(NOLOCK) ON PR.ProdRecAtJobWorkerId = PRD.ProdRecAtJobWorkerId
		WHERE PRD.ProdRecAtJobWorkerDetailsId = @prodRecAtJobWorkerDetailsId;

		INSERT INTO ProdRecAtJobWorkerDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			ProdRecAtJobWorkerDetailsId, ProdRecAtJobWorkerId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DivisionMasterId, PalletMasterId, LocationMasterId, BatchStatus, ProdRecAtJobWorkerHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			ProdRecAtJobWorkerDetailsId, ProdRecAtJobWorkerId, ItemMasterId, Quantity, PendingQuantity,
			Unit, BatchNo, ReferanceBatchDetailsStockId, ReferanceType, Remarks,
			DivisionMasterId, PalletMasterId, LocationMasterId, BatchStatus, @parentHistoryId
		FROM ProdRecAtJobWorkerDetails WITH(NOLOCK)
		WHERE ProdRecAtJobWorkerDetailsId = @prodRecAtJobWorkerDetailsId;

		DELETE FROM ProdRecAtJobWorkerDetails where ProdRecAtJobWorkerDetailsId=@prodRecAtJobWorkerDetailsId
	
		SET @returnValue=1
		RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 25/42: Transaction\MaterialLoading\WMS_MaterialLoadingInsertUpdate.sql
-- -----------------------------------------------------------------------------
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

-- -----------------------------------------------------------------------------
-- SP 26/42: Transaction\MaterialLoading\WMS_MaterialLoadingDelete.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MaterialLoadingDelete')
BEGIN
	DROP PROCEDURE WMS_MaterialLoadingDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_MaterialLoadingDelete 1,0
* PURPOSE	: For delete the MaterialLoading records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_MaterialLoadingDelete]
(
	@materialLoadingId NUMERIC(18,0),
	@returnValue bit OUT,
	@actionByUserMasterId BIGINT = NULL,
	@actionReason VARCHAR(1000) = NULL
)
WITH ENCRYPTION
AS

BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @sqlString NVARCHAR(max) =''
	DECLARE @documentType VARCHAR(50);
	DECLARE @count int;
	DECLARE @Counter INT 
	SET @Counter=1
	DECLARE @historyId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM MaterialLoading  WITH(NOLOCK) WHERE MaterialLoadingId=@materialLoadingId)
	BEGIN
		SET @effActionBy = ISNULL(@actionByUserMasterId, 0);

		INSERT INTO MaterialLoadingHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			MaterialLoadingId, CompanyMasterId, BranchGodownMasterId, PartyAccountMasterId,
			PalletMasterId, LocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			FromDate, ToDate, DocNo, HistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			MaterialLoadingId, CompanyMasterId, BranchGodownMasterId, PartyAccountMasterId,
			PalletMasterId, LocationMasterId, DocumentDate, DocumentNo, YearId,
			EntryDateTime, EntryUserMasterId, EntryVersion, EditDateTime, EditUserMasterId, EditVersion,
			FromDate, ToDate, DocNo, HistoryId
		FROM MaterialLoading WITH(NOLOCK)
		WHERE MaterialLoadingId = @materialLoadingId;

		SET @historyId = SCOPE_IDENTITY();

		INSERT INTO MaterialLoadingDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			MaterialLoadingDetailsId, MaterialLoadingId, ItemMasterId, LodingQty, BreakageQty,
			Unit, BatchNo, SalesAdviceDetailsCalculationId, DivisionMasterId, SalesAdviceDetailsId,
			ShortCloseQty, SalesAdviceCancellationBatchWiseDetailsId, MaterialLoadingHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			MaterialLoadingDetailsId, MaterialLoadingId, ItemMasterId, LodingQty, BreakageQty,
			Unit, BatchNo, SalesAdviceDetailsCalculationId, DivisionMasterId, SalesAdviceDetailsId,
			ShortCloseQty, SalesAdviceCancellationBatchWiseDetailsId, @historyId
		FROM MaterialLoadingDetails WITH(NOLOCK)
		WHERE MaterialLoadingId = @materialLoadingId;

		INSERT INTO MaterialLoadingDetailsPalletLinkHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			MaterialLoadingDetailsPalletLinkId, MaterialLoadingDetailsId, MaterialLoadingId,
			PalletMasterId, LocationMasterId, DocumentDetailsId, DocumentType,
			ReferanceBatchDetailsStockId, ReferanceType, Quantity, LodingQty, BreakageQty,
			MaterialLoadingDetailsHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			PL.MaterialLoadingDetailsPalletLinkId, PL.MaterialLoadingDetailsId, PL.MaterialLoadingId,
			PL.PalletMasterId, PL.LocationMasterId, PL.DocumentDetailsId, PL.DocumentType,
			PL.ReferanceBatchDetailsStockId, PL.ReferanceType, PL.Quantity, PL.LodingQty, PL.BreakageQty,
			DH.MaterialLoadingDetailsHistoryId
		FROM MaterialLoadingDetailsPalletLink PL WITH(NOLOCK)
		OUTER APPLY (
			SELECT TOP 1 MLDH.MaterialLoadingDetailsHistoryId
			FROM MaterialLoadingDetailsHistory MLDH WITH(NOLOCK)
			WHERE MLDH.MaterialLoadingDetailsId = PL.MaterialLoadingDetailsId
			  AND MLDH.MaterialLoadingHistoryId = @historyId
			ORDER BY MLDH.MaterialLoadingDetailsHistoryId DESC
		) DH
		WHERE PL.MaterialLoadingId = @materialLoadingId;

	CREATE TABLE #TMP(
	Id int IDENTITY(1,1),
	DocumentType varchar(100)
	)
	
	INSERT INTO #TMP
	SELECT DISTINCT DocumentType 
	FROM MaterialLoadingDetailsPalletLink
	WHERE materialLoadingId=@materialLoadingId

	SELECT @count = MAX(Id) FROM #TMP
		
		WHILE ( @Counter <= @count)
		BEGIN

			SELECT  @documentType = DocumentType 
			FROM #TMP WHERE Id = @Counter

			IF LEN(@documentType)>0 -- CHANGE BY NISARGI 09102023
			BEGIN

				SET @sqlString = '
				UPDATE TD SET 
				TD.PendingQuantity = (TD.PendingQuantity + LTD.QTY)
				FROM '+@documentType+'Details TD
				INNER JOIN (
				SELECT MaterialLoadingId,DocumentDetailsId,SUM(LodingQty + BreakageQty) AS QTY FROM
				MaterialLoadingDetailsPalletLink 
				GROUP BY DocumentDetailsId,MaterialLoadingId
				) AS LTD
				ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
				WHERE LTD.MaterialLoadingId =' + CONVERT(VARCHAR(18), @materialLoadingId)

				
				EXEC (@sqlString)
			END
			SET @Counter  = @Counter  + 1
		END

		DELETE FROM MaterialLoadingDetailsPalletLink where materialLoadingId=@materialLoadingId
		DELETE FROM MaterialLoadingDetails where materialLoadingId=@materialLoadingId
		DELETE FROM MaterialLoading where materialLoadingId=@materialLoadingId

		SET @returnValue=1
		DROP TABLE #TMP
	END
	RETURN @returnValue
	

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 27/42: Transaction\MaterialLoading\WMS_MaterialLoadingDetailsInsertUpdate.sql
-- -----------------------------------------------------------------------------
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

-- -----------------------------------------------------------------------------
-- SP 28/42: Transaction\MaterialLoading\WMS_MaterialLoadingDetailsDelete.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MaterialLoadingDetailsDelete')
BEGIN
	DROP PROCEDURE WMS_MaterialLoadingDetailsDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_MaterialLoadingDetailsDelete 
* PURPOSE	: For delete the user records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_MaterialLoadingDetailsDelete]
(
	@materialLoadingDetailsId NUMERIC(18,0),
	@returnValue bit OUT,
	@actionByUserMasterId BIGINT = NULL,
	@actionReason VARCHAR(1000) = NULL
)
WITH ENCRYPTION
AS
BEGIN

	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @sqlString NVARCHAR(max) =''
	DECLARE @documentType VARCHAR(50);
	DECLARE @count int;
	DECLARE @Counter INT 
	SET @Counter=1
	DECLARE @parentHistoryId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM MaterialLoadingDetails  WITH(NOLOCK) WHERE MaterialLoadingDetailsId =@materialLoadingDetailsId)
	BEGIN
		SELECT @parentHistoryId = ML.HistoryId,
		       @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM MaterialLoadingDetails MLD WITH(NOLOCK)
		LEFT JOIN MaterialLoading ML WITH(NOLOCK) ON ML.MaterialLoadingId = MLD.MaterialLoadingId
		WHERE MLD.MaterialLoadingDetailsId = @materialLoadingDetailsId;

		INSERT INTO MaterialLoadingDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			MaterialLoadingDetailsId, MaterialLoadingId, ItemMasterId, LodingQty, BreakageQty,
			Unit, BatchNo, SalesAdviceDetailsCalculationId, DivisionMasterId, SalesAdviceDetailsId,
			ShortCloseQty, SalesAdviceCancellationBatchWiseDetailsId, MaterialLoadingHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			MaterialLoadingDetailsId, MaterialLoadingId, ItemMasterId, LodingQty, BreakageQty,
			Unit, BatchNo, SalesAdviceDetailsCalculationId, DivisionMasterId, SalesAdviceDetailsId,
			ShortCloseQty, SalesAdviceCancellationBatchWiseDetailsId, @parentHistoryId
		FROM MaterialLoadingDetails WITH(NOLOCK)
		WHERE MaterialLoadingDetailsId = @materialLoadingDetailsId;

		DELETE FROM MaterialLoadingDetails where MaterialLoadingDetailsId=@materialLoadingDetailsId
		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 29/42: Transaction\MaterialLoading\WMS_MaterialLoadingDetailsPalletLinkInsertUpdate.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MaterialLoadingDetailsPalletLinkInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_MaterialLoadingDetailsPalletLinkInsertUpdate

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

CREATE PROCEDURE WMS_MaterialLoadingDetailsPalletLinkInsertUpdate
(
	@materialLoadingDetailsPalletLinkId NUMERIC(18,0),
	@materialLoadingDetailsId NUMERIC(18,0),
	@materialLoadingId NUMERIC(18,0),
	@palletMasterId NUMERIC(18,3),
	@locationMasterId NUMERIC(18,3),
	@documentDetailsId NUMERIC(18,3),
	@documentType VARCHAR(100),
	@referanceBatchDetailsStockId NUMERIC(18,0),
	@referanceType VARCHAR(100),
	@quantity NUMERIC(18,3),
	@lodingQty NUMERIC(18,3),
	@breakageQty NUMERIC(18,3),
	@preQuantity NUMERIC(18,3) = 0,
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
	DECLARE @effActionBy BIGINT = 0;
	
	--SET @quantity = (@lodingQty + @breakageQty)
	IF NOT EXISTS (SELECT 1 FROM MaterialLoadingDetailsPalletLink WITH(NOLOCK) WHERE MaterialLoadingDetailsPalletLinkId = @materialLoadingDetailsPalletLinkId)
	BEGIN
		INSERT INTO MaterialLoadingDetailsPalletLink 
		(
		MaterialLoadingDetailsId,
		MaterialLoadingId,
		PalletMasterId,
		LocationMasterId,
		DocumentDetailsId,
		DocumentType,
		ReferanceBatchDetailsStockId,
		ReferanceType,
		LodingQty,
		BreakageQty
		)
		VALUES
		(
		@materialLoadingDetailsId ,
		@materialLoadingId ,
		@palletMasterId ,
		@locationMasterId ,
		@documentDetailsId ,
		@documentType ,
		@referanceBatchDetailsStockId ,
		@referanceType ,
		@lodingQty,
		@breakageQty
		)

		SET @returnValue = @@IDENTITY
	
	END
	ELSE
	BEGIN
		DECLARE @parentDetailHistoryId BIGINT = NULL;
		SELECT @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM MaterialLoading ML WITH(NOLOCK)
		WHERE ML.MaterialLoadingId = @materialLoadingId;

		SELECT TOP 1 @parentDetailHistoryId = MLDH.MaterialLoadingDetailsHistoryId
		FROM MaterialLoadingDetailsHistory MLDH WITH(NOLOCK)
		INNER JOIN MaterialLoading ML WITH(NOLOCK)
			ON ML.MaterialLoadingId = MLDH.MaterialLoadingId
			AND ML.HistoryId = MLDH.MaterialLoadingHistoryId
		WHERE MLDH.MaterialLoadingDetailsId = @materialLoadingDetailsId
		ORDER BY MLDH.MaterialLoadingDetailsHistoryId DESC;

		INSERT INTO MaterialLoadingDetailsPalletLinkHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			MaterialLoadingDetailsPalletLinkId, MaterialLoadingDetailsId, MaterialLoadingId,
			PalletMasterId, LocationMasterId, DocumentDetailsId, DocumentType,
			ReferanceBatchDetailsStockId, ReferanceType, Quantity, LodingQty, BreakageQty,
			MaterialLoadingDetailsHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'UPDATE', @actionReason,
			MaterialLoadingDetailsPalletLinkId, MaterialLoadingDetailsId, MaterialLoadingId,
			PalletMasterId, LocationMasterId, DocumentDetailsId, DocumentType,
			ReferanceBatchDetailsStockId, ReferanceType, Quantity, LodingQty, BreakageQty,
			@parentDetailHistoryId
		FROM MaterialLoadingDetailsPalletLink WITH(NOLOCK)
		WHERE MaterialLoadingDetailsPalletLinkId = @materialLoadingDetailsPalletLinkId;

		UPDATE MaterialLoadingDetailsPalletLink
		SET
			MaterialLoadingDetailsId = @materialLoadingDetailsId,
			MaterialLoadingId = @materialLoadingId,
			PalletMasterId = @palletMasterId,
			LocationMasterId = @locationMasterId,
			DocumentDetailsId = @documentDetailsId,
			DocumentType = @documentType,
			ReferanceBatchDetailsStockId = @referanceBatchDetailsStockId,
			ReferanceType = @referanceType,
			LodingQty = @lodingQty,
			BreakageQty = @breakageQty

			WHERE MaterialLoadingDetailsPalletLinkId=@materialLoadingDetailsPalletLinkId 	 	

			set @returnValue = @materialLoadingDetailsPalletLinkId
	END
	
		IF @returnValue > 0
		BEGIN  

			IF  @documentType = 'ItemConvertProdRecAtJobWorker'
			BEGIN
				UPDATE ItemConvertProdRecAtJobWorkerDetails SET pendingQuantity = (pendingQuantity + @preQuantity) - @quantity
				WHERE ItemConvertProdRecAtJobWorkerDetailsId = @documentDetailsId 
				OR ParentItemConvertProdRecAtJobWorkerDetailsId = @documentDetailsId				
				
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
					
					EXEC (@sqlString)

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

			--IF @documentType = 'StockReceipt'
			--BEGIN
			--	UPDATE StockReceiptDetails SET  pendingQuantity = (pendingQuantity + @preQuantity) - (@quantity)
			--	WHERE StockReceiptDetailsId = @documentDetailsId

			--	If (Select PendingQuantity From StockReceiptDetails where StockReceiptDetailsId=@documentDetailsId)<0
			--	Begin 
					
			--		RAISERROR('Pallet stock is used by other users please reselect it!',16,3);
				
			--	End				
				
			--END
			--ELSE IF @documentType = 'LocationTransfer'
			--BEGIN
			--	UPDATE LocationTransferDetails SET  pendingQuantity = (pendingQuantity + @preQuantity) - (@quantity)
			--	WHERE LocationTransferDetailsId = @documentDetailsId
				
			--	If (Select PendingQuantity From LocationTransferDetails where LocationTransferDetailsId=@documentDetailsId)<0
			--	Begin 
					
			--		RAISERROR('Pallet stock is used by other users please reselect it!',16,3);
				
			--	End				
				
			--END
			--ELSE IF  @documentType = 'PalletTransfer'
			--BEGIN
			--	UPDATE PalletTransferDetails SET  pendingQuantity = (pendingQuantity + @preQuantity) - (@quantity)
			--	WHERE PalletTransferDetailsId = @documentDetailsId
				
			--	If (Select PendingQuantity From PalletTransferDetails where PalletTransferDetailsId=@documentDetailsId)<0
			--	Begin 
					
			--		RAISERROR('Pallet stock is used by other users please reselect it!',16,3);
				
			--	End
				
			--END
			--ELSE IF  @documentType = 'ItemConvert'
			--BEGIN
			--	UPDATE ItemConvertDetails SET  pendingQuantity = (pendingQuantity + @preQuantity) - (@quantity)
			--	WHERE ItemConvertDetailsId = @documentDetailsId OR ParentItemConvertDetailsId = @documentDetailsId
				
			--	If (Select PendingQuantity From ItemConvertDetails where ItemConvertDetailsId=@documentDetailsId)<0
			--	Begin 
					
			--		RAISERROR('Pallet stock is used by other users please reselect it!',16,3);
				
			--	End
				
			--END
		END

	RETURN @returnValue



	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 30/42: Transaction\MaterialLoading\WMS_MaterialLoadingAdviceDetailsDelete.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MaterialLoadingAdviceDetailsDelete')
BEGIN
	DROP PROCEDURE WMS_MaterialLoadingAdviceDetailsDelete
END
GO
/*******************************************************************
* PROCEDURE	: WMS_MaterialLoadingAdviceDetailsDelete 10035,0 
* PURPOSE	: For delete the user records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_MaterialLoadingAdviceDetailsDelete]
(
	@materialLoadingDetailsPalletLinkId NUMERIC(18,0),
	@returnValue bit OUT,
	@actionByUserMasterId BIGINT = NULL,
	@actionReason VARCHAR(1000) = NULL
)
WITH ENCRYPTION
AS
BEGIN

	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @documentType VARCHAR(50);
	DECLARE @documentDetailsId NUMERIC(18,0);
	DECLARE @preQuantity NUMERIC(18,0)
	DECLARE @sqlString NVARCHAR(max) =''
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM MaterialLoadingDetailsPalletLink  WITH(NOLOCK) WHERE MaterialLoadingDetailsPalletLinkId=@materialLoadingDetailsPalletLinkId)
	BEGIN
		DECLARE @parentDetailHistoryId BIGINT = NULL;
		SELECT @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM MaterialLoadingDetailsPalletLink PL WITH(NOLOCK)
		LEFT JOIN MaterialLoading ML WITH(NOLOCK) ON ML.MaterialLoadingId = PL.MaterialLoadingId
		WHERE PL.MaterialLoadingDetailsPalletLinkId = @materialLoadingDetailsPalletLinkId;

		SELECT TOP 1 @parentDetailHistoryId = MLDH.MaterialLoadingDetailsHistoryId
		FROM MaterialLoadingDetailsPalletLink PL WITH(NOLOCK)
		INNER JOIN MaterialLoading ML WITH(NOLOCK) ON ML.MaterialLoadingId = PL.MaterialLoadingId
		INNER JOIN MaterialLoadingDetailsHistory MLDH WITH(NOLOCK)
			ON MLDH.MaterialLoadingDetailsId = PL.MaterialLoadingDetailsId
			AND MLDH.MaterialLoadingHistoryId = ML.HistoryId
		WHERE PL.MaterialLoadingDetailsPalletLinkId = @materialLoadingDetailsPalletLinkId
		ORDER BY MLDH.MaterialLoadingDetailsHistoryId DESC;

		INSERT INTO MaterialLoadingDetailsPalletLinkHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			MaterialLoadingDetailsPalletLinkId, MaterialLoadingDetailsId, MaterialLoadingId,
			PalletMasterId, LocationMasterId, DocumentDetailsId, DocumentType,
			ReferanceBatchDetailsStockId, ReferanceType, Quantity, LodingQty, BreakageQty,
			MaterialLoadingDetailsHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			MaterialLoadingDetailsPalletLinkId, MaterialLoadingDetailsId, MaterialLoadingId,
			PalletMasterId, LocationMasterId, DocumentDetailsId, DocumentType,
			ReferanceBatchDetailsStockId, ReferanceType, Quantity, LodingQty, BreakageQty,
			@parentDetailHistoryId
		FROM MaterialLoadingDetailsPalletLink WITH(NOLOCK)
		WHERE MaterialLoadingDetailsPalletLinkId = @materialLoadingDetailsPalletLinkId;
		
		SELECT @documentType = DocumentType
		FROM MaterialLoadingDetailsPalletLink
		WHERE MaterialLoadingDetailsPalletLinkId=@materialLoadingDetailsPalletLinkId
		
		IF LEN(@documentType)>0 -- CHANGE BY NISARGI 09102023
		BEGIN
			SET @sqlString = '
			UPDATE TD SET 
			TD.PendingQuantity = (TD.PendingQuantity + LTD.LodingQty + LTD.BreakageQty)
			FROM '+@documentType+'Details TD
			INNER JOIN MaterialLoadingDetailsPalletLink LTD
			ON LTD.DocumentDetailsId = TD.'+@documentType+'DetailsId
			WHERE LTD.MaterialLoadingDetailsPalletLinkId =' + CONVERT(VARCHAR(18), @materialLoadingDetailsPalletLinkId)
			
			EXEC (@sqlString)
		END
			DELETE FROM MaterialLoadingDetailsPalletLink where MaterialLoadingDetailsPalletLinkId=@materialLoadingDetailsPalletLinkId

		SET @returnValue=1
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 31/42: Master\LocationMaster\WMS_LocationMasterInsertUpdate.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationMasterInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_LocationMasterInsertUpdate

END
GO

/*******************************************************************
* PROCEDURE	: WMS_LocationMasterInsertUpdate 
* PURPOSE	: For insert the Location records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE WMS_LocationMasterInsertUpdate
(
	@locationMasterId NUMERIC(18,0),
	@locationName VARCHAR(50),
	@locationCode VARCHAR(10),
	@godownMasterId NUMERIC(18,0),
	@entryUserMasterId NUMERIC(18,0),
	@entryVersion VARCHAR(12),
	@qrCodeURL VARCHAR(1000),
	@deActivated BIT,
	@returnValue NUMERIC(18,0) OUT,
	@actionReason VARCHAR(1000) = NULL
)

WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @historyId BIGINT = NULL;

	IF NOT EXISTS (SELECT * FROM LocationMaster WHERE LocationMasterId = @LocationMasterId)
	BEGIN
		INSERT INTO LocationMaster(
			LocationCode
			,LocationName
			,GodownMasterId
			,EntryUserMasterId
			,EntryDateTime
			,EntryVersion
			,DeActivated
			,QRCodeUrl
		) VALUES
		(
			@locationCode
			,@Locationname
			,@godownMasterId
			,@entryUserMasterId
			,GETDATE()
			,@entryVersion
			,@deActivated
			,@qrCodeURL
		)

		SET @returnValue = @@IDENTITY
	END
	ELSE
	BEGIN
		INSERT INTO LocationMasterHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			LocationMasterId, LocationCode, LocationName, GodownMasterId,
			EntryUserMasterId, EntryDateTime, EntryVersion, EntryComputer,
			EditUserMasterId, EditDateTime, EditVersion, EditComputer,
			DeActivated, QRCodeUrl, HistoryId
		)
		SELECT
			ISNULL(@entryUserMasterId, 0), GETDATE(), 'UPDATE', @actionReason,
			LocationMasterId, LocationCode, LocationName, GodownMasterId,
			EntryUserMasterId, EntryDateTime, EntryVersion, EntryComputer,
			EditUserMasterId, EditDateTime, EditVersion, EditComputer,
			DeActivated, QRCodeUrl, HistoryId
		FROM LocationMaster WITH(NOLOCK)
		WHERE LocationMasterId = @LocationMasterId;

		SET @historyId = SCOPE_IDENTITY();
		
		UPDATE LocationMaster SET
			LocationCode = @locationCode
			,LocationName = @Locationname
			,GodownMasterId = @godownMasterId
			,EditUserMasterId = @entryUserMasterId
			,EditDateTime = GETDATE()
			,EditVersion = @entryVersion
			,DeActivated = @deActivated
			,QRCodeUrl = @qrCodeURL
			,HistoryId = @historyId
		WHERE LocationMasterId = @LocationMasterId

		SET @returnValue = @LocationMasterId
	END

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 32/42: Master\LocationMaster\WMS_LocationMasterDelete.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationMasterDelete')
BEGIN
	
	DROP PROCEDURE WMS_LocationMasterDelete

END
GO
/*******************************************************************
* PROCEDURE	: WMS_LocationMasterDelete 
* PURPOSE	: For delete the Location records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_LocationMasterDelete
(
	@locationMasterId NUMERIC(18,0),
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
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM LocationMaster  WITH(NOLOCK) WHERE LocationMasterId=@locationMasterId)
	BEGIN
		SET @effActionBy = ISNULL(@actionByUserMasterId, 0);

		INSERT INTO LocationMasterHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			LocationMasterId, LocationCode, LocationName, GodownMasterId,
			EntryUserMasterId, EntryDateTime, EntryVersion, EntryComputer,
			EditUserMasterId, EditDateTime, EditVersion, EditComputer,
			DeActivated, QRCodeUrl, HistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			LocationMasterId, LocationCode, LocationName, GodownMasterId,
			EntryUserMasterId, EntryDateTime, EntryVersion, EntryComputer,
			EditUserMasterId, EditDateTime, EditVersion, EditComputer,
			DeActivated, QRCodeUrl, HistoryId
		FROM LocationMaster WITH(NOLOCK)
		WHERE LocationMasterId = @locationMasterId;

		DELETE FROM LocationMaster WHERE LocationMasterId=@locationMasterId
		SET @returnValue=1
	
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 33/42: Master\PalletMaster\WMS_PalletMasterInsertUpdate.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_PalletMasterInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_PalletMasterInsertUpdate

END
GO

/*******************************************************************
* PROCEDURE	: WMS_PalletMasterInsertUpdate 
* PURPOSE	: For insert the Pallet records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE WMS_PalletMasterInsertUpdate
(
	@palletMasterId NUMERIC(18,0),
	@palletName VARCHAR(50),
	@palletCode VARCHAR(10),
	@entryUserMasterId NUMERIC(18,0),
	@entryVersion VARCHAR(12),
	@deActivated BIT,
	@qrCodeURL VARCHAR(1000),
	@returnValue NUMERIC(18,0) OUT,
	@actionReason VARCHAR(1000) = NULL
)

WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @historyId BIGINT = NULL;

	IF NOT EXISTS (SELECT * FROM PalletMaster WHERE PalletMasterId = @palletMasterId)
	BEGIN
		INSERT INTO PalletMaster(
			PalletCode
			,PalletName
			,EntryUserMasterId
			,EntryDateTime
			,EntryVersion
			,DeActivated
			,QRCodeUrl
		) VALUES
		(
			@palletCode
			,@palletName
			,@entryUserMasterId
			,GETDATE()
			,@entryVersion
			,@deActivated
			,@qrCodeURL
		)

		SET @returnValue = @@IDENTITY
	END
	ELSE
	BEGIN
		INSERT INTO PalletMasterHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			PalletMasterId, PalletCode, PalletName,
			EntryUserMasterId, EntryDateTime, EntryVersion, EntryComputer,
			EditUserMasterId, EditDateTime, EditVersion, EditComputer,
			DeActivated, QRCodeUrl, HistoryId
		)
		SELECT
			ISNULL(@entryUserMasterId, 0), GETDATE(), 'UPDATE', @actionReason,
			PalletMasterId, PalletCode, PalletName,
			EntryUserMasterId, EntryDateTime, EntryVersion, EntryComputer,
			EditUserMasterId, EditDateTime, EditVersion, EditComputer,
			DeActivated, QRCodeUrl, HistoryId
		FROM PalletMaster WITH(NOLOCK)
		WHERE PalletMasterId = @palletMasterId;

		SET @historyId = SCOPE_IDENTITY();
		
		UPDATE PalletMaster SET
			PalletCode = @palletCode
			,PalletName = @palletName
			,EditUserMasterId = @entryUserMasterId
			,EditDateTime = GETDATE()
			,EditVersion = @entryVersion
			,DeActivated = @deActivated
			,QRCodeUrl = @qrCodeURL
			,HistoryId = @historyId
		WHERE PalletMasterId = @palletMasterId

		SET @returnValue = @palletMasterId
	END

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 34/42: Master\PalletMaster\WMS_PalletMasterDelete.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_PalletMasterDelete')
BEGIN
	
	DROP PROCEDURE WMS_PalletMasterDelete

END
GO
/*******************************************************************
* PROCEDURE	: WMS_PalletMasterDelete 
* PURPOSE	: For delete the Pallet records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_PalletMasterDelete
(
	@palletMasterId NUMERIC(18,0),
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
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM PalletMaster  WITH(NOLOCK) WHERE PalletMasterId=@palletMasterId)
	BEGIN
		SET @effActionBy = ISNULL(@actionByUserMasterId, 0);

		INSERT INTO PalletMasterHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			PalletMasterId, PalletCode, PalletName,
			EntryUserMasterId, EntryDateTime, EntryVersion, EntryComputer,
			EditUserMasterId, EditDateTime, EditVersion, EditComputer,
			DeActivated, QRCodeUrl, HistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			PalletMasterId, PalletCode, PalletName,
			EntryUserMasterId, EntryDateTime, EntryVersion, EntryComputer,
			EditUserMasterId, EditDateTime, EditVersion, EditComputer,
			DeActivated, QRCodeUrl, HistoryId
		FROM PalletMaster WITH(NOLOCK)
		WHERE PalletMasterId = @palletMasterId;

		DELETE FROM PalletMaster WHERE PalletMasterId=@palletMasterId
		SET @returnValue=1
	
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 35/42: Master\UserMaster\WMS_UserMasterInsertUpdate.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_UserMasterInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_UserMasterInsertUpdate

END
GO

/*******************************************************************
* PROCEDURE	: WMS_UserMasterInsertUpdate 
* PURPOSE	: For insert the user records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
* Modified By : Pavan Chauhan 
* Modified On : 10.10.2023
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE WMS_UserMasterInsertUpdate
(
	@userMasterId NUMERIC(18,0),
	@userRoleId NUMERIC(18,0),
	@username VARCHAR(50),
	@password VARCHAR(50),
	@accountMasterId NUMERIC(18,0),
	@companyMasterId NUMERIC(18,0),
	@branchGodownMasterId NUMERIC(18,0),
	@godownMasterId NUMERIC(18,0),
	@restrictedDivisionMasterId VARCHAR(25), -- pavan 20231010
	@entryUserMasterId NUMERIC(18,0),
	@entryVersion VARCHAR(12),
	@deActivated BIT,
	@returnValue NUMERIC(18,0) OUT,
	@actionReason VARCHAR(1000) = NULL
)

WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @historyId BIGINT = NULL;

	IF NOT EXISTS (SELECT * FROM UserMaster WHERE UserMasterId = @userMasterId)
	BEGIN

		INSERT INTO UserMaster(
			 UserRoleId
			,UserName
			,Password
			,AccountMasterId
			,CompanyMasterId
			,BranchGodownMasterId
			,GodownMasterId
			,RestrictedDivisionMasterId -- pavan 20231010
			,EntryUserMasterId
			,EntryDateTime
			,EntryVersion
			,DeActivated
		) VALUES
		(
			@userRoleId
			,@username
			,@password
			,@accountMasterId
			,@companyMasterId
			,@branchGodownMasterId
			,@godownMasterId
			,@restrictedDivisionMasterId -- pavan 20231010
			,@entryUserMasterId
			,GETDATE()
			,@entryVersion
			,@deActivated
		)

		SET @returnValue = @@IDENTITY
	END
	ELSE
	BEGIN
		INSERT INTO UserMasterHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			UserMasterId, UserRoleId, UserName, Password, AccountMasterId, CompanyMasterId,
			BranchGodownMasterId, GodownMasterId, ProfilePic, EntryUserMasterId, EntryDateTime,
			EntryVersion, EditUserMasterId, EditDateTime, EditVersion, DeActivated,
			RestrictedDivisionMasterId, HistoryId
		)
		SELECT
			ISNULL(@entryUserMasterId, 0), GETDATE(), 'UPDATE', @actionReason,
			UserMasterId, UserRoleId, UserName, Password, AccountMasterId, CompanyMasterId,
			BranchGodownMasterId, GodownMasterId, ProfilePic, EntryUserMasterId, EntryDateTime,
			EntryVersion, EditUserMasterId, EditDateTime, EditVersion, DeActivated,
			RestrictedDivisionMasterId, HistoryId
		FROM UserMaster WITH(NOLOCK)
		WHERE UserMasterId = @userMasterId;

		SET @historyId = SCOPE_IDENTITY();
		
		UPDATE UserMaster SET
			 UserRoleId = @userRoleId
			,UserName = @username
			,Password = @password
			,AccountMasterId = @accountMasterId
			,CompanyMasterId = @companyMasterId
			,BranchGodownMasterId = @branchGodownMasterId
			,GodownMasterId = @godownMasterId
			,RestrictedDivisionMasterId = @restrictedDivisionMasterId -- pavan 20231010
			,EditUserMasterId = @entryUserMasterId
			,EditDateTime = GETDATE()
			,EditVersion = @entryVersion
			,DeActivated = @deActivated
			,HistoryId = @historyId
		WHERE UserMasterId = @userMasterId

		SET @returnValue = @userMasterId
	END

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 36/42: Master\UserMaster\WMS_UserMasterDelete.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_UserMasterDelete')
BEGIN
	
	DROP PROCEDURE WMS_UserMasterDelete

END
GO
/*******************************************************************
* PROCEDURE	: WMS_UserMasterDelete 
* PURPOSE	: For delete the user records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_UserMasterDelete
(
	@userMasterId NUMERIC(18,0),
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
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM UserMaster  WITH(NOLOCK) WHERE UserMasterId=@userMasterId)
	BEGIN
		SET @effActionBy = ISNULL(@actionByUserMasterId, 0);

		INSERT INTO UserMasterHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			UserMasterId, UserRoleId, UserName, Password, AccountMasterId, CompanyMasterId,
			BranchGodownMasterId, GodownMasterId, ProfilePic, EntryUserMasterId, EntryDateTime,
			EntryVersion, EditUserMasterId, EditDateTime, EditVersion, DeActivated,
			RestrictedDivisionMasterId, HistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			UserMasterId, UserRoleId, UserName, Password, AccountMasterId, CompanyMasterId,
			BranchGodownMasterId, GodownMasterId, ProfilePic, EntryUserMasterId, EntryDateTime,
			EntryVersion, EditUserMasterId, EditDateTime, EditVersion, DeActivated,
			RestrictedDivisionMasterId, HistoryId
		FROM UserMaster WITH(NOLOCK)
		WHERE UserMasterId = @userMasterId;

		DELETE FROM UserMaster WHERE UserMasterId=@userMasterId
		SET @returnValue=1
	
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 37/42: Master\UserMaster\WMS_UserChangePassword.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_UserChangePassword')
BEGIN
	
	DROP PROCEDURE WMS_UserChangePassword

END
GO
/*******************************************************************
* PROCEDURE	: WMS_UserChangePassword 
* PURPOSE	: For update the user  change pass 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_UserChangePassword
(
	@userMasterId NUMERIC(18,0),
	@newPassword VARCHAR(100),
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
	DECLARE @historyId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (SELECT 1 FROM UserMaster  WITH(NOLOCK) WHERE UserMasterId=@userMasterId)
	BEGIN
		SET @effActionBy = ISNULL(@actionByUserMasterId, 0);

		INSERT INTO UserMasterHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			UserMasterId, UserRoleId, UserName, Password, AccountMasterId, CompanyMasterId,
			BranchGodownMasterId, GodownMasterId, ProfilePic, EntryUserMasterId, EntryDateTime,
			EntryVersion, EditUserMasterId, EditDateTime, EditVersion, DeActivated,
			RestrictedDivisionMasterId, HistoryId
		)
		SELECT
			@effActionBy, GETDATE(), 'UPDATE', ISNULL(@actionReason, 'ChangePassword'),
			UserMasterId, UserRoleId, UserName, Password, AccountMasterId, CompanyMasterId,
			BranchGodownMasterId, GodownMasterId, ProfilePic, EntryUserMasterId, EntryDateTime,
			EntryVersion, EditUserMasterId, EditDateTime, EditVersion, DeActivated,
			RestrictedDivisionMasterId, HistoryId
		FROM UserMaster WITH(NOLOCK)
		WHERE UserMasterId = @userMasterId;

		SET @historyId = SCOPE_IDENTITY();

		UPDATE UserMaster SET Password = @newPassword, HistoryId = @historyId WHERE UserMasterId=@userMasterId
		SET @returnValue=1	
	END

	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 38/42: Master\UserMaster\WMS_UserChangeProfile.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_UserChangeProfile')
BEGIN
	
	DROP PROCEDURE WMS_UserChangeProfile

END
GO
/*******************************************************************
* PROCEDURE	: WMS_UserChangeProfile 
* PURPOSE	: For change profile pic
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_UserChangeProfile
(
	@userMasterId NUMERIC(18,0),
	@profilePic VARCHAR(200),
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
	DECLARE @historyId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (select 1 from UserMaster  WITH(NOLOCK) where UserMasterId=@userMasterId)
	BEGIN
		SET @effActionBy = ISNULL(@actionByUserMasterId, 0);

		INSERT INTO UserMasterHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			UserMasterId, UserRoleId, UserName, Password, AccountMasterId, CompanyMasterId,
			BranchGodownMasterId, GodownMasterId, ProfilePic, EntryUserMasterId, EntryDateTime,
			EntryVersion, EditUserMasterId, EditDateTime, EditVersion, DeActivated,
			RestrictedDivisionMasterId, HistoryId
		)
		SELECT
			@effActionBy, GETDATE(), 'UPDATE', @actionReason,
			UserMasterId, UserRoleId, UserName, Password, AccountMasterId, CompanyMasterId,
			BranchGodownMasterId, GodownMasterId, ProfilePic, EntryUserMasterId, EntryDateTime,
			EntryVersion, EditUserMasterId, EditDateTime, EditVersion, DeActivated,
			RestrictedDivisionMasterId, HistoryId
		FROM UserMaster WITH(NOLOCK)
		WHERE UserMasterId = @userMasterId;

		SET @historyId = SCOPE_IDENTITY();

		UPDATE UserMaster SET ProfilePic = @profilePic, HistoryId = @historyId where UserMasterId=@userMasterId
		SET @returnValue=1
	
	END
	RETURN @returnValue

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 39/42: Master\UserRole\WMS_UserRoleInsertUpdate.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_UserRoleInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_UserRoleInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_UserRoleInsertUpdate 
* PURPOSE	: For insert update  the user role records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_UserRoleInsertUpdate(
	@userRoleId NUMERIC(18,0),
	@userRoleName VARCHAR(100),
	@entryUserMasterId NUMERIC(18,0),
	@entryVersion VARCHAR(12),
	@deActivated BIT,
	@returnValue NUMERIC(18,0) out,
	@actionReason VARCHAR(1000) = NULL

)

WITH ENCRYPTION
AS
BEGIN

	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @historyId BIGINT = NULL;

	IF NOT EXISTS (SELECT 1 FROM UserRole WITH(NOLOCK) WHERE UserRoleId = @userRoleId)
	BEGIN

	INSERT INTO UserRole (
	UserRoleName,
	EntryUserMasterId,
	EntryDateTime,
	EntryVersion,
	DeActivated
	)
	VALUES (
	@userRoleName,
	@entryUserMasterId,
	GETDATE(),
	@entryVersion,
	@deActivated
	)
	SET @returnValue = @@IDENTITY
	
	END
	ELSE
	BEGIN
	INSERT INTO UserRoleHistory
	(
		ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
		UserRoleId, UserRoleName, EntryUserMasterId, EntryDateTime, EntryVersion,
		EditUserMasterId, EditDateTime, EditVersion, DeActivated, HistoryId
	)
	SELECT
		ISNULL(@entryUserMasterId, 0), GETDATE(), 'UPDATE', @actionReason,
		UserRoleId, UserRoleName, EntryUserMasterId, EntryDateTime, EntryVersion,
		EditUserMasterId, EditDateTime, EditVersion, DeActivated, HistoryId
	FROM UserRole WITH(NOLOCK)
	WHERE UserRoleId = @userRoleId;

	SET @historyId = SCOPE_IDENTITY();

	UPDATE UserRole SET 
	UserRoleName = @userRoleName,
	EditDateTime=GETDATE(),
	EditUserMasterId=@entryUserMasterId,
	EditVersion=@entryVersion,
	DeActivated=@deActivated,
	HistoryId=@historyId
	WHERE UserRoleId = @userRoleId

	SET @returnValue = @userRoleId

	END

	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 40/42: Master\UserRole\WMS_UserRoleDelete.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_UserRoleDelete')
BEGIN
	
	DROP PROCEDURE WMS_UserRoleDelete

END
GO
/*******************************************************************
* PROCEDURE	: WMS_UserRoleDelete 
* PURPOSE	: For delete the user role records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_UserRoleDelete
(
		@userRoleId numeric(18,0),
		@returnValue bit out,
		@actionByUserMasterId BIGINT = NULL,
		@actionReason VARCHAR(1000) = NULL
)
WITH ENCRYPTION
AS

BEGIN
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @historyId BIGINT = NULL;
	DECLARE @effActionBy BIGINT = 0;

	IF EXISTS (select 1 from UserRole  WITH(NOLOCK) where UserRoleId=@userRoleId)
	BEGIN
		SET @effActionBy = ISNULL(@actionByUserMasterId, 0);

		INSERT INTO UserRoleHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			UserRoleId, UserRoleName, EntryUserMasterId, EntryDateTime, EntryVersion,
			EditUserMasterId, EditDateTime, EditVersion, DeActivated, HistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			UserRoleId, UserRoleName, EntryUserMasterId, EntryDateTime, EntryVersion,
			EditUserMasterId, EditDateTime, EditVersion, DeActivated, HistoryId
		FROM UserRole WITH(NOLOCK)
		WHERE UserRoleId = @userRoleId;

		SET @historyId = SCOPE_IDENTITY();

		INSERT INTO UserRoleDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			UserRoleDetailsId, UserRoleId, FormId, MenuType,
			AllowRights, AllowAdd, AllowView, AllowEdit, AllowDelete, UserRoleHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			UserRoleDetailsId, UserRoleId, FormId, MenuType,
			AllowRights, AllowAdd, AllowView, AllowEdit, AllowDelete, @historyId
		FROM UserRoleDetails WITH(NOLOCK)
		WHERE UserRoleId = @userRoleId;

		DELETE FROM UserRoleDetails where UserRoleId=@userRoleId
		DELETE FROM UserRole where UserRoleId=@userRoleId
		
		SET @returnValue=1
	
	END
	RETURN @returnValue

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 41/42: Master\UserRoleDetails\WMS_UserRoleDetailsInsertUpdate.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_UserRoleDetailsInsertUpdate')
BEGIN
	
	DROP PROCEDURE WMS_UserRoleDetailsInsertUpdate

END
GO
/*******************************************************************
* PROCEDURE	: WMS_UserRoleDetailsInsertUpdate 
* PURPOSE	: For insert the user role records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_UserRoleDetailsInsertUpdate(
	@userRoleDetailsId NUMERIC(18,0),
	@userRoleId NUMERIC(18,0),
	@formId NUMERIC(18,0),
	@allowRights BIT,
	@allowAdd BIT,
	@allowView BIT,
	@allowEdit BIT,
	@allowDelete BIT,
	@menuType CHAR(1),
	@returnValue NUMERIC(18,0) out,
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


	IF NOT EXISTS (SELECT 1 FROM UserRoleDetails WITH(NOLOCK) WHERE FormId = (SELECT ParentID FROM MenuMaster WHERE FormId = @formId AND UserRoleId = @userRoleId))
	BEGIN

		DECLARE @parentID NUMERIC(18,0) = 0
		
		SELECT @parentID = ParentID FROM MenuMaster WHERE FormId = @formId


		INSERT INTO UserRoleDetails (
		UserRoleId,
		FormId,
		AllowRights,
		AllowAdd,
		AllowView,
		AllowEdit,
		AllowDelete,
		MenuType
		)
		SELECT 
		@userRoleId as UserRoleId,
		FormId,
		1 AllowRights,
		1 AllowAdd,
		1 AllowView,
		1 AllowEdit,
		1 AllowDelete,
		Case when  MenuText ='Report' THEN 'R' ELSE @menuType END MenuType
		FROM MenuMaster WHERE FormId = @parentID
	 
	

	END


	IF NOT EXISTS (SELECT 1 FROM UserRoleDetails WITH(NOLOCK) WHERE UserRoleDetailsId = @userRoleDetailsId)
	BEGIN
	 
	 INSERT INTO UserRoleDetails (
	 UserRoleId,
	 FormId,
	 AllowRights,
	 AllowAdd,
	 AllowView,
	 AllowEdit,
	 AllowDelete,
	 MenuType
	 )values
	 (@userRoleId,
	 @formId,
	 @allowRights,
	 @allowAdd,
	 @allowView,
	 @allowEdit,
	 @allowDelete,
	 @menuType
	 )
	
	SET @returnValue = @@IDENTITY
	
	END
	ELSE
	BEGIN
	SELECT @parentHistoryId = UR.HistoryId,
	       @effActionBy = ISNULL(@actionByUserMasterId, 0)
	FROM UserRole UR WITH(NOLOCK)
	WHERE UR.UserRoleId = @userRoleId;

	INSERT INTO UserRoleDetailsHistory
	(
		ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
		UserRoleDetailsId, UserRoleId, FormId, MenuType,
		AllowRights, AllowAdd, AllowView, AllowEdit, AllowDelete, UserRoleHistoryId
	)
	SELECT
		ISNULL(@effActionBy, 0), GETDATE(), 'UPDATE', @actionReason,
		UserRoleDetailsId, UserRoleId, FormId, MenuType,
		AllowRights, AllowAdd, AllowView, AllowEdit, AllowDelete, @parentHistoryId
	FROM UserRoleDetails WITH(NOLOCK)
	WHERE UserRoleDetailsId = @userRoleDetailsId;

	UPDATE UserRoleDetails 
	SET
	UserRoleId=@userRoleId,
	AllowAdd=@allowAdd,
	AllowDelete=@allowDelete,
	AllowEdit=@allowEdit,
	AllowRights=@allowRights,
	AllowView=@allowView,
	MenuType = @menuType
	WHERE
	UserRoleDetailsId=@userRoleDetailsId

	SET @returnValue = @userRoleDetailsId
	END

	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- -----------------------------------------------------------------------------
-- SP 42/42: Master\UserRoleDetails\WMS_UserRoleDetailsDelete.sql
-- -----------------------------------------------------------------------------
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_UserRoleDetailsDelete')
BEGIN
	
	DROP PROCEDURE WMS_UserRoleDetailsDelete

END
GO
/*******************************************************************
* PROCEDURE	: WMS_UserRoleDetailsDelete 
* PURPOSE	: For delete the user records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE WMS_UserRoleDetailsDelete(
		@userRoleId NUMERIC(18,0),
		@returnValue BIT out,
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

	IF EXISTS (SELECT 1 FROM UserRoleDetails  WITH(NOLOCK) WHERE UserRoleId=@userRoleId)
	BEGIN
		SELECT @parentHistoryId = UR.HistoryId,
		       @effActionBy = ISNULL(@actionByUserMasterId, 0)
		FROM UserRole UR WITH(NOLOCK)
		WHERE UR.UserRoleId = @userRoleId;

		INSERT INTO UserRoleDetailsHistory
		(
			ActionByUserMasterId, ActionDateTime, ActionType, ActionReason,
			UserRoleDetailsId, UserRoleId, FormId, MenuType,
			AllowRights, AllowAdd, AllowView, AllowEdit, AllowDelete, UserRoleHistoryId
		)
		SELECT
			ISNULL(@effActionBy, 0), GETDATE(), 'DELETE', @actionReason,
			UserRoleDetailsId, UserRoleId, FormId, MenuType,
			AllowRights, AllowAdd, AllowView, AllowEdit, AllowDelete, @parentHistoryId
		FROM UserRoleDetails WITH(NOLOCK)
		WHERE UserRoleId = @userRoleId;

		DELETE FROM UserRoleDetails WHERE UserRoleId=@userRoleId		
		SET @returnValue=1	
	END
	RETURN @returnValue


	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END


-- =============================================================================
-- SECTION 6: UserDefineValidation & UserDefineEvent SPs (2 SPs)
-- =============================================================================

-- WMS UserDefineValidation & UserDefineEvent SPs (26-12-2026)
-- Supports @Actions: 'Add', 'Edit', 'BEFORE DELETE', 'AFTER DELETE' (plus 'Get' via API)

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'WMS_UserDefineValidation')
BEGIN
	DROP PROCEDURE WMS_UserDefineValidation
END
GO

CREATE PROCEDURE [dbo].[WMS_UserDefineValidation]
(
	@ReferenceFormId BIGINT,
	@ReferenceId BIGINT,
	@Actions VARCHAR(20),
	@UserMasterId BIGINT,
	@EntryVersion VARCHAR(20) = '',
	@CreatedDeviceId VARCHAR(50) = '',
	@ReturnValue INT OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	-- Supported @Actions values:
	-- 'ADD', 'EDIT', 'BEFORE DELETE', 'AFTER DELETE', 'GET'
	-- Example:
	-- IF @ReferenceFormId = 10 AND UPPER(@Actions) = 'BEFORE DELETE'
	-- BEGIN
	--     RAISERROR('User-defined validation message.', 16, 1);
	-- END

	SET @ReturnValue = 1;
	RETURN;
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'WMS_UserDefineEvent')
BEGIN
	DROP PROCEDURE WMS_UserDefineEvent
END
GO

CREATE PROCEDURE [dbo].[WMS_UserDefineEvent]
(
	@ReferenceFormId BIGINT,
	@ReferenceId BIGINT,
	@Actions VARCHAR(20) = 'EDIT',
	@UserMasterId BIGINT,
	@EntryVersion VARCHAR(20) = '',
	@CreatedDeviceId VARCHAR(50) = '',
	@ReturnValue INT OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	-- Supported @Actions values:
	-- 'ADD', 'EDIT', 'BEFORE DELETE', 'AFTER DELETE'
	-- Example:
	-- IF @ReferenceFormId = 10
	-- BEGIN
	--     IF UPPER(@Actions) IN ('ADD', 'EDIT', 'AMEND', 'INSERT', 'UPDATE')
	--     BEGIN
	--         -- Post save event
	--     END
	--     ELSE IF UPPER(@Actions) = 'BEFORE DELETE'
	--     BEGIN
	--         -- Pre delete event
	--     END
	--     ELSE IF UPPER(@Actions) = 'AFTER DELETE'
	--     BEGIN
	--         -- Post delete event
	--     END
	-- END

	SET @ReturnValue = 1;
	RETURN;
END
GO

-- =============================================================================
-- SECTION 7: Ignore *History tables in Delete Usage Validation (2 SPs)
-- =============================================================================

SET ANSI_NULLS, QUOTED_IDENTIFIER ON
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'WMS_CheckMasterDeleteValidation')
BEGIN
	DROP PROCEDURE WMS_CheckMasterDeleteValidation
END
GO

CREATE  PROCEDURE WMS_CheckMasterDeleteValidation
(
	@tableName VARCHAR(MAX),
	@ignoreTablelist VARCHAR(max),
	@referenceId NUMERIC(18,0),
	@returnValue NUMERIC(18,0) out
)
WITH ENCRYPTION
AS
BEGIN
	
		
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	
	
	CREATE TABLE #temp(  
		ID INT IDENTITY(1, 1),   
		TableName VARCHAR(MAX),
		ColumName VARCHAR(MAX),
	)  

	INSERT INTO #temp
	SELECT ST.name as TableName ,SC.name as ColumnName  FROM sys.tables AS ST 
	INNER JOIN sys.columns AS SC 
	ON SC.object_id = ST.object_id
	WHERE (SC.name like '%'+@tableName+'Id')
	AND ST.type_desc = 'USER_TABLE'
	AND ST.name NOT LIKE '%History'
	AND ST.Name not in (
	SELECT * FROM WMSF_Split(@ignoreTablelist,','))

	DECLARE @NumberofRow INT= (SELECT COUNT(*) FROM #temp) 
	DECLARE @inirow INT=1;  


	WHILE @inirow<= @NumberofRow  
	BEGIN

		DECLARE @table VARCHAR(MAX)=(SELECT TableName FROM #temp WHERE ID=@inirow)  
		DECLARE @columName VARCHAR(MAX)=(SELECT ColumName FROM #temp WHERE ID=@inirow)  
		DECLARE @sql NVARCHAR(MAX) = '';
		SET @sql = @sql + 
		'SELECT @Status = CASE WHEN Count(1) > 0 THEN '+ CONVERT(VARCHAR(18), 1)+' ELSE '+ CONVERT(VARCHAR(18), 0)+' END FROM '+@table+' WHERE '+ @columName + ' = ''' + CONVERT(VARCHAR(18), @referenceId)+''''
		--PRINT @sql
		exec sp_executesql @sql,N'@Status int out', @returnValue out
	
		IF(@returnValue=1)
		BEGIN
			Break;
		END

		SET @inirow = @inirow + 1; 
	END;

	
	IF OBJECT_ID('tempdb..#temp') IS NOT NULL
    DROP TABLE #temp

	RETURN @returnValue

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='ERP_CheckMasterDeleteValidation')
BEGIN
	
	DROP PROCEDURE ERP_CheckMasterDeleteValidation

END
GO
/*******************************************************************
* PROCEDURE	: WMS_CheckMasterDeleteValidation 
* PURPOSE	: For gets the user records 
* REMARKS	: 
* CREATED ON: 26.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE  PROCEDURE ERP_CheckMasterDeleteValidation
(
	@tableName varchar(MAX),
	@ignoreTablelist varchar(max),
	@referenceId numeric(18,0),
	@returnValue numeric(18,0) out
)
WITH ENCRYPTION
AS
BEGIN
	
		
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	
	
	CREATE TABLE #temp(  
		ID INT IDENTITY(1, 1),   
		TableName VARCHAR(MAX),
		ColumName VARCHAR(MAX),
	)  

	INSERT INTO #temp
	SELECT ST.name as TableName ,SC.name as ColumnName  FROM sys.tables AS ST 
	INNER JOIN sys.columns AS SC 
	ON SC.object_id = ST.object_id
	WHERE (SC.name like '%'+@tableName+'Id')
	AND ST.type_desc = 'USER_TABLE'
	AND ST.name NOT LIKE '%History'
	AND ST.Name not in (
	SELECT * FROM WMSF_Split(@ignoreTablelist,','))

	DECLARE @NumberofRow INT= (select COUNT(*) from #temp) 
	DECLARE @inirow INT=1;  


	WHILE @inirow<= @NumberofRow  
	BEGIN

		DECLARE @table VARCHAR(MAX)=(select TableName from #temp where ID=@inirow)  
		DECLARE @columName VARCHAR(MAX)=(select ColumName from #temp where ID=@inirow)  
		DECLARE @sql NVARCHAR(MAX) = '';
		SET @sql = @sql + 
		'SELECT @Status = CASE WHEN Count(1) > 0 THEN '+ convert(varchar(18), 1)+' ELSE '+ convert(varchar(18), 0)+' END FROM '+@table+' WHERE '+ @columName + ' = ''' + convert(varchar(18), @referenceId)+''''
		--PRINT @sql
		exec sp_executesql @sql,N'@Status int out', @returnValue out
	
		IF(@returnValue=1)
		BEGIN
			Break;
		END

		SET @inirow = @inirow + 1; 
	END;

	
	IF OBJECT_ID('tempdb..#temp') IS NOT NULL
    DROP TABLE #temp
    
	RETURN @returnValue

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO

-- =============================================================================
-- SECTION 8: LoginSession Table & 3 Session SPs (EthicsConnect pattern)
-- =============================================================================

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID('dbo.LoginSession', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[LoginSession](
	[LoginSessionId] [bigint] IDENTITY(1,1) NOT NULL,
	[UserMasterId] [numeric](18, 0) NOT NULL,
	[TokenJti] [varchar](100) NOT NULL,
	[ExpiresAt] [datetime] NOT NULL,
	[IsRevoked] [bit] NOT NULL,
	[RevokedReason] [varchar](200) NULL,
	[RevokedDateTime] [datetime] NULL,
	[CreatedDateTime] [datetime] NOT NULL,
 CONSTRAINT [PK_LoginSession] PRIMARY KEY CLUSTERED 
(
	[LoginSessionId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[LoginSession] ADD CONSTRAINT [DF_LoginSession_IsRevoked] DEFAULT ((0)) FOR [IsRevoked]
ALTER TABLE [dbo].[LoginSession] ADD CONSTRAINT [DF_LoginSession_CreatedDateTime] DEFAULT (getdate()) FOR [CreatedDateTime]
CREATE NONCLUSTERED INDEX [IX_LoginSession_TokenJti] ON [dbo].[LoginSession] ([TokenJti] ASC)
CREATE NONCLUSTERED INDEX [IX_LoginSession_UserMasterId] ON [dbo].[LoginSession] ([UserMasterId] ASC, [IsRevoked] ASC)
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'WMS_LoginSessionInsert')
BEGIN
	DROP PROCEDURE WMS_LoginSessionInsert
END
GO

CREATE PROCEDURE [dbo].[WMS_LoginSessionInsert]
(
	@UserMasterId NUMERIC(18, 0),
	@TokenJti VARCHAR(100),
	@ExpiresAt DATETIME
)
AS
BEGIN
	SET NOCOUNT ON;

	-- Revoke any previous active session for concurrent login control (EthicsConnect pattern)
	UPDATE dbo.LoginSession
	SET IsRevoked = 1,
	    RevokedReason = 'New login - session replaced',
	    RevokedDateTime = GETDATE()
	WHERE UserMasterId = @UserMasterId
	  AND IsRevoked = 0;

	INSERT INTO dbo.LoginSession (UserMasterId, TokenJti, ExpiresAt, IsRevoked, CreatedDateTime)
	VALUES (@UserMasterId, @TokenJti, @ExpiresAt, 0, GETDATE());
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'WMS_LoginSessionGetStatus')
BEGIN
	DROP PROCEDURE WMS_LoginSessionGetStatus
END
GO

CREATE PROCEDURE [dbo].[WMS_LoginSessionGetStatus]
(
	@TokenJti VARCHAR(100)
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT TOP 1
		LoginSessionId,
		UserMasterId,
		TokenJti,
		ExpiresAt,
		IsRevoked,
		RevokedReason
	FROM dbo.LoginSession WITH (NOLOCK)
	WHERE TokenJti = @TokenJti;
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'WMS_LoginSessionRevoke')
BEGIN
	DROP PROCEDURE WMS_LoginSessionRevoke
END
GO

CREATE PROCEDURE [dbo].[WMS_LoginSessionRevoke]
(
	@TokenJti VARCHAR(100),
	@RevokedReason VARCHAR(200) = 'User logged out'
)
AS
BEGIN
	SET NOCOUNT ON;

	UPDATE dbo.LoginSession
	SET IsRevoked = 1,
	    RevokedReason = @RevokedReason,
	    RevokedDateTime = GETDATE()
	WHERE TokenJti = @TokenJti
	  AND IsRevoked = 0;
END
GO

-- ==========================================================================
-- Added 30/12/2026: WMS_GetAuditHistory & WMS_DataLockGet
-- ==========================================================================

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID('dbo.WMS_GetAuditHistory', 'P') IS NOT NULL
    DROP PROCEDURE dbo.WMS_GetAuditHistory;
GO

/* ============================================================================
   WMS Dynamic Audit History SP (Adapted from EthicsConnect ECSP_AuditHistoryGet)
   - Resolves Base Table, History Table, Detail History Table & PK/FK dynamically
     from dbo.MenuMaster using @referenceFormId (or @tableName).
   - Computes ALL Header & Detail diffs inside SQL using LAG() + OUTER APPLY.
   - Resolves ALL lookup Master IDs to human-readable Names (never shows raw IDs).
   - Always includes CREATED (Record Registered) + UPDATE / DELETE entries.
   - Returns ONLY 2 result sets:
       1. TotalCount
       2. Timeline rows (ActionType, Subject, EventDateTime, PerformedByUserName,
          ActionReason, ChangesJson) — ordered newest first.
   ============================================================================ */
CREATE PROCEDURE [dbo].[WMS_GetAuditHistory]
(
    @referenceFormId INT = 0,
    @referenceId     BIGINT = 0,
    @tableName       VARCHAR(100) = '',
    @pageIndex       INT = 1,
    @pageSize        INT = 50,
    @debugSql        BIT = 0
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF ISNULL(@referenceId, 0) <= 0 OR (ISNULL(@referenceFormId, 0) <= 0 AND RTRIM(LTRIM(ISNULL(@tableName, ''))) = '')
    BEGIN
        RAISERROR('referenceId and (referenceFormId or tableName) are required.', 16, 1);
        RETURN;
    END

    IF @pageIndex < 1 SET @pageIndex = 1;
    IF @pageSize <= 0 SET @pageSize = 50;
    DECLARE @offset INT = (@pageIndex - 1) * @pageSize;

    ---------------------------------------------------------------------------
    -- 1. Resolve Base Table, History Table & PK / FK columns from MenuMaster
    ---------------------------------------------------------------------------
    DECLARE @baseTableName VARCHAR(100) = RTRIM(LTRIM(ISNULL(@tableName, '')));

    IF @baseTableName = '' AND ISNULL(@referenceFormId, 0) > 0
    BEGIN
        DECLARE @controller VARCHAR(100) = '';
        SELECT TOP 1 @controller = LTRIM(RTRIM(ISNULL(Controller, '')))
        FROM [dbo].[MenuMaster] WITH (NOLOCK)
        WHERE FormId = @referenceFormId;

        IF @controller <> ''
        BEGIN
            IF OBJECT_ID(N'[dbo].' + QUOTENAME(@controller), 'U') IS NOT NULL
                SET @baseTableName = @controller;
            ELSE IF OBJECT_ID(N'[dbo].' + QUOTENAME(@controller + 'Master'), 'U') IS NOT NULL
                SET @baseTableName = @controller + 'Master';
        END
    END

    IF RIGHT(@baseTableName, 7) = 'History'
        SET @baseTableName = LEFT(@baseTableName, LEN(@baseTableName) - 7);

    DECLARE @historyTableName VARCHAR(100) = @baseTableName + 'History';

    IF @baseTableName = '' OR OBJECT_ID(N'[dbo].' + QUOTENAME(@historyTableName), 'U') IS NULL
    BEGIN
        RAISERROR('Audit history table does not exist for the specified FormId or TableName.', 16, 1);
        RETURN;
    END

    DECLARE @fkIdColumn      SYSNAME = NULL;
    DECLARE @historyPkColumn SYSNAME = NULL;

    SELECT TOP 1 @fkIdColumn = c.name
    FROM sys.indexes i
    INNER JOIN sys.index_columns ic ON i.object_id = ic.object_id AND i.index_id = ic.index_id
    INNER JOIN sys.columns c ON ic.object_id = c.object_id AND ic.column_id = c.column_id
    WHERE i.object_id = OBJECT_ID(N'[dbo].' + QUOTENAME(@baseTableName)) AND i.is_primary_key = 1
    ORDER BY ic.key_ordinal ASC;

    SELECT TOP 1 @historyPkColumn = c.name
    FROM sys.indexes i
    INNER JOIN sys.index_columns ic ON i.object_id = ic.object_id AND i.index_id = ic.index_id
    INNER JOIN sys.columns c ON ic.object_id = c.object_id AND ic.column_id = c.column_id
    WHERE i.object_id = OBJECT_ID(N'[dbo].' + QUOTENAME(@historyTableName)) AND i.is_primary_key = 1
    ORDER BY ic.key_ordinal ASC;

    ---------------------------------------------------------------------------
    -- 2. Lookup definitions (Maps raw IDs -> Human-readable Names)
    ---------------------------------------------------------------------------
    DECLARE @HasMunim BIT = CASE WHEN DB_ID(N'Munim003') IS NOT NULL THEN 1 ELSE 0 END;

    DECLARE @Lookups TABLE (
        IdCol       SYSNAME,
        Alias       VARCHAR(20),
        PrevAlias   VARCHAR(20),
        RefTable    NVARCHAR(200),
        RefIdCol    SYSNAME,
        RefNameCol  SYSNAME,
        FieldLabel  NVARCHAR(100),
        NeedMunim   BIT,
        SkipTable   SYSNAME NULL
    );

    INSERT INTO @Lookups (IdCol, Alias, PrevAlias, RefTable, RefIdCol, RefNameCol, FieldLabel, NeedMunim, SkipTable)
    VALUES
        ('CompanyMasterId',      '__cm',  '__pcm',  N'Munim003..CompanyMaster',  'CompanyMasterId',  'CompanyName',  N'Company',       1, NULL),
        ('BranchGodownMasterId', '__bgm', '__pbgm', N'Munim003..GodownMaster',   'GodownMasterId',   'GodownName',   N'Branch',        1, NULL),
        ('GodownMasterId',       '__gm',  '__pgm',  N'Munim003..GodownMaster',   'GodownMasterId',   'GodownName',   N'Godown',        1, NULL),
        ('CategoryMasterId',     '__cat', '__pcat', N'Munim003..CategoryMaster', 'CategoryMasterId', 'CategoryName', N'Category',      1, NULL),
        ('DivisionMasterId',     '__dm',  '__pdm',  N'Munim003..DivisionMaster', 'DivisionMasterId', 'DivisionName', N'Division',      1, NULL),
        ('LocationMasterId',     '__lm',  '__plm',  N'[dbo].[LocationMaster]',   'LocationMasterId', 'LocationName', N'Location',      0, NULL),
        ('PalletMasterId',       '__pm',  '__ppm',  N'[dbo].[PalletMaster]',     'PalletMasterId',   'PalletName',   N'Pallet',        0, NULL),
        ('PartyAccountMasterId', '__pam', '__ppam', N'Munim003..AccountMaster',  'AccountMasterId',  'AccountName',  N'Party Account', 1, NULL),
        ('AccountMasterId',      '__am',  '__pam2', N'Munim003..AccountMaster',  'AccountMasterId',  'AccountName',  N'Account',       1, 'UserMaster'),
        ('ItemMasterId',         '__im',  '__pim',  N'Munim003..ItemMaster',     'ItemMasterId',     'ItemName',     N'Item',          1, NULL),
        ('FromLocationMasterId', '__flm', '__pflm', N'[dbo].[LocationMaster]',   'LocationMasterId', 'LocationName', N'From Location', 0, NULL),
        ('ToLocationMasterId',   '__tlm', '__ptlm', N'[dbo].[LocationMaster]',   'LocationMasterId', 'LocationName', N'To Location',   0, NULL),
        ('FromPalletMasterId',   '__fpm', '__pfpm', N'[dbo].[PalletMaster]',     'PalletMasterId',   'PalletName',   N'From Pallet',   0, NULL),
        ('ToPalletMasterId',     '__tpm', '__ptpm', N'[dbo].[PalletMaster]',     'PalletMasterId',   'PalletName',   N'To Pallet',     0, NULL),
        ('UserRoleId',           '__ur',  '__pur',  N'[dbo].[UserRole]',         'UserRoleId',       'UserRoleName', N'User Role',     0, NULL);

    ---------------------------------------------------------------------------
    -- 3. Build dynamic Header LAG() & ChangesJson expressions
    ---------------------------------------------------------------------------
    DECLARE @histObjId INT = OBJECT_ID(N'[dbo].' + QUOTENAME(@historyTableName));
    DECLARE @lagColsSql NVARCHAR(MAX) = N'';
    DECLARE @changesJsonSql NVARCHAR(MAX) = N'';
    DECLARE @headerJoinsSql NVARCHAR(MAX) = N'';

    SELECT
        @lagColsSql += N', LAG(SRH.' + QUOTENAME(c.name) + N', 1) OVER (ORDER BY SRH.' + QUOTENAME(@historyPkColumn) + N' ASC) AS ' + QUOTENAME('Prev_' + c.name),
        @changesJsonSql +=
            CASE
                -- Lookup ID columns -> resolve Name
                WHEN l.IdCol IS NOT NULL THEN
                    N'+ ISNULL(CASE WHEN ISNULL(H.' + QUOTENAME(c.name) + N', 0) <> ISNULL(H.' + QUOTENAME('Prev_' + c.name) + N', 0) ' +
                    N'AND (H.' + QUOTENAME(c.name) + N' IS NOT NULL OR H.' + QUOTENAME('Prev_' + c.name) + N' IS NOT NULL) ' +
                    N'THEN N'',{"field":"' + l.FieldLabel + N'","oldValue":"'' + REPLACE(REPLACE(ISNULL(' + l.PrevAlias + N'.' + QUOTENAME(l.RefNameCol) + N', N''—''), ''\'', ''\\''), ''"'', ''\"'') + ' +
                    N'N''","newValue":"'' + REPLACE(REPLACE(ISNULL(' + l.Alias + N'.' + QUOTENAME(l.RefNameCol) + N', N''—''), ''\'', ''\\''), ''"'', ''\"'') + N''"}'' END, N'''') '
                -- Boolean columns
                WHEN ty.name = 'bit' THEN
                    N'+ ISNULL(CASE WHEN ISNULL(CAST(H.' + QUOTENAME(c.name) + N' AS INT), -1) <> ISNULL(CAST(H.' + QUOTENAME('Prev_' + c.name) + N' AS INT), -1) ' +
                    N'THEN N'',{"field":"' + c.name + N'","oldValue":"'' + CASE WHEN H.' + QUOTENAME('Prev_' + c.name) + N' = 1 THEN N''Yes'' ELSE N''No'' END + ' +
                    N'N''","newValue":"'' + CASE WHEN H.' + QUOTENAME(c.name) + N' = 1 THEN N''Yes'' ELSE N''No'' END + N''"}'' END, N'''') '
                -- Date columns
                WHEN ty.name IN ('date', 'datetime', 'datetime2', 'smalldatetime') THEN
                    N'+ ISNULL(CASE WHEN ISNULL(CONVERT(VARCHAR(30), H.' + QUOTENAME(c.name) + N', 120), '''') <> ISNULL(CONVERT(VARCHAR(30), H.' + QUOTENAME('Prev_' + c.name) + N', 120), '''') ' +
                    N'THEN N'',{"field":"' + c.name + N'","oldValue":"'' + ISNULL(CONVERT(VARCHAR(20), H.' + QUOTENAME('Prev_' + c.name) + N', 105), ''—'') + ' +
                    N'N''","newValue":"'' + ISNULL(CONVERT(VARCHAR(20), H.' + QUOTENAME(c.name) + N', 105), ''—'') + N''"}'' END, N'''') '
                -- Regular non-ID business columns
                ELSE
                    N'+ ISNULL(CASE WHEN ISNULL(LTRIM(RTRIM(CAST(H.' + QUOTENAME(c.name) + N' AS NVARCHAR(MAX)))), N'''') <> ISNULL(LTRIM(RTRIM(CAST(H.' + QUOTENAME('Prev_' + c.name) + N' AS NVARCHAR(MAX)))), N'''') ' +
                    N'AND (H.' + QUOTENAME(c.name) + N' IS NOT NULL OR H.' + QUOTENAME('Prev_' + c.name) + N' IS NOT NULL) ' +
                    N'THEN N'',{"field":"' + c.name + N'","oldValue":"'' + REPLACE(REPLACE(ISNULL(NULLIF(LTRIM(RTRIM(CAST(H.' + QUOTENAME('Prev_' + c.name) + N' AS NVARCHAR(500)))), N''''), N''—''), ''\'', ''\\''), ''"'', ''\"'') + ' +
                    N'N''","newValue":"'' + REPLACE(REPLACE(ISNULL(NULLIF(LTRIM(RTRIM(CAST(H.' + QUOTENAME(c.name) + N' AS NVARCHAR(500)))), N''''), N''—''), ''\'', ''\\''), ''"'', ''\"'') + N''"}'' END, N'''') '
            END
    FROM sys.columns c
    INNER JOIN sys.types ty ON c.user_type_id = ty.user_type_id
    LEFT JOIN @Lookups l
        ON l.IdCol COLLATE DATABASE_DEFAULT = c.name COLLATE DATABASE_DEFAULT
       AND (l.NeedMunim = 0 OR @HasMunim = 1)
       AND (l.SkipTable IS NULL OR l.SkipTable <> @baseTableName)
    WHERE c.object_id = @histObjId
      AND c.name COLLATE DATABASE_DEFAULT NOT IN (
          @historyPkColumn COLLATE DATABASE_DEFAULT, @fkIdColumn COLLATE DATABASE_DEFAULT,
          'ActionByUserMasterId', 'ActionDateTime', 'ActionType', 'ActionReason',
          'EntryUserMasterId', 'EntryDateTime', 'EntryVersion', 'EntryComputer',
          'EditUserMasterId', 'EditDateTime', 'EditVersion', 'EditComputer',
          'HistoryId', 'YearId', 'Password', 'QRCodeUrl'
      )
      -- Exclude any raw *Id column that has NO lookup mapping
      AND (c.name NOT LIKE '%Id' OR l.IdCol IS NOT NULL)
    ORDER BY c.column_id ASC;

    SELECT @headerJoinsSql +=
        N' LEFT JOIN ' + l.RefTable + N' ' + l.Alias + N' WITH (NOLOCK) ON ' + l.Alias + N'.' + QUOTENAME(l.RefIdCol) + N' = H.' + QUOTENAME(l.IdCol) +
        N' LEFT JOIN ' + l.RefTable + N' ' + l.PrevAlias + N' WITH (NOLOCK) ON ' + l.PrevAlias + N'.' + QUOTENAME(l.RefIdCol) + N' = H.' + QUOTENAME('Prev_' + l.IdCol)
    FROM @Lookups l
    WHERE (l.NeedMunim = 0 OR @HasMunim = 1)
      AND (l.SkipTable IS NULL OR l.SkipTable <> @baseTableName)
      AND l.IdCol COLLATE DATABASE_DEFAULT NOT IN (@fkIdColumn COLLATE DATABASE_DEFAULT, @historyPkColumn COLLATE DATABASE_DEFAULT)
      AND COL_LENGTH(N'[dbo].' + QUOTENAME(@historyTableName), l.IdCol) IS NOT NULL;

    -- Header metadata flags
    DECLARE @hasEntryDate BIT = CASE WHEN COL_LENGTH(N'[dbo].' + QUOTENAME(@baseTableName), 'EntryDateTime') IS NOT NULL THEN 1 ELSE 0 END;
    DECLARE @hasEntryUser BIT = CASE WHEN COL_LENGTH(N'[dbo].' + QUOTENAME(@baseTableName), 'EntryUserMasterId') IS NOT NULL THEN 1 ELSE 0 END;
    DECLARE @hasEditDate  BIT = CASE WHEN COL_LENGTH(N'[dbo].' + QUOTENAME(@baseTableName), 'EditDateTime') IS NOT NULL THEN 1 ELSE 0 END;
    DECLARE @hasEditUser  BIT = CASE WHEN COL_LENGTH(N'[dbo].' + QUOTENAME(@baseTableName), 'EditUserMasterId') IS NOT NULL THEN 1 ELSE 0 END;
    DECLARE @hasActionReason BIT = CASE WHEN COL_LENGTH(N'[dbo].' + QUOTENAME(@historyTableName), 'ActionReason') IS NOT NULL THEN 1 ELSE 0 END;

    DECLARE @childBaseTableName VARCHAR(100) = @baseTableName + 'Details';
    DECLARE @hasChildBaseTable  BIT = CASE WHEN OBJECT_ID(N'[dbo].' + QUOTENAME(@childBaseTableName), 'U') IS NOT NULL THEN 1 ELSE 0 END;

    ---------------------------------------------------------------------------
    -- 4. Detect optional Detail History Table (<BaseTable>DetailsHistory)
    ---------------------------------------------------------------------------
    DECLARE @childTableName     VARCHAR(100) = @baseTableName + 'DetailsHistory';
    DECLARE @childParentFkCol   SYSNAME = @historyPkColumn;
    DECLARE @childEntityIdCol   SYSNAME = @baseTableName + 'DetailsId';
    DECLARE @childPkCol         SYSNAME = NULL;
    DECLARE @hasChildHistory    BIT = 0;
    DECLARE @hasChildItem       BIT = 0;
    DECLARE @hasChildMenu       BIT = 0;

    IF OBJECT_ID(N'[dbo].' + QUOTENAME(@childTableName), 'U') IS NOT NULL
       AND COL_LENGTH(N'[dbo].' + QUOTENAME(@childTableName), @childParentFkCol) IS NOT NULL
       AND COL_LENGTH(N'[dbo].' + QUOTENAME(@childTableName), @childEntityIdCol) IS NOT NULL
    BEGIN
        SET @hasChildHistory = 1;

        SELECT TOP 1 @childPkCol = c.name
        FROM sys.indexes i
        INNER JOIN sys.index_columns ic ON i.object_id = ic.object_id AND i.index_id = ic.index_id
        INNER JOIN sys.columns c ON ic.object_id = c.object_id AND ic.column_id = c.column_id
        WHERE i.object_id = OBJECT_ID(N'[dbo].' + QUOTENAME(@childTableName)) AND i.is_primary_key = 1
        ORDER BY ic.key_ordinal ASC;

        -- UserRoleDetails rows are deleted & re-inserted on save with new UserRoleDetailsId;
        -- match by FormId and display MenuMaster.MenuText instead of raw Row #ID.
        IF @childEntityIdCol = 'UserRoleDetailsId'
           AND COL_LENGTH(N'[dbo].' + QUOTENAME(@childTableName), 'FormId') IS NOT NULL
        BEGIN
            SET @childEntityIdCol = 'FormId';
            SET @hasChildMenu = 1;
        END

        IF @HasMunim = 1 AND COL_LENGTH(N'[dbo].' + QUOTENAME(@childTableName), 'ItemMasterId') IS NOT NULL
            SET @hasChildItem = 1;
    END

    DECLARE @childAnyChangeSql  NVARCHAR(MAX) = N'';
    DECLARE @childJsonRowsSql   NVARCHAR(MAX) = N'';
    DECLARE @childJoinsSql      NVARCHAR(MAX) = N'';

    IF @hasChildHistory = 1
    BEGIN
        SELECT
            @childAnyChangeSql +=
                N' OR ISNULL(LTRIM(RTRIM(CAST(C.' + QUOTENAME(c.name) + N' AS NVARCHAR(MAX)))), N''~NULL~'') <> ISNULL(LTRIM(RTRIM(CAST(P.' + QUOTENAME(c.name) + N' AS NVARCHAR(MAX)))), N''~NULL~'') ',
            @childJsonRowsSql +=
                CASE
                    WHEN l.IdCol IS NOT NULL THEN
                        N'+ ISNULL(CASE WHEN ISNULL(C.' + QUOTENAME(c.name) + N', 0) <> ISNULL(P.' + QUOTENAME(c.name) + N', 0) ' +
                        N'THEN N'',{"field":"' + l.FieldLabel + N' ('' + REPLACE(REPLACE(' +
                            CASE
                                WHEN @hasChildItem = 1 THEN N'ISNULL(CIM.ItemName, N''Row #'' + CAST(C.' + QUOTENAME(@childEntityIdCol) + N' AS NVARCHAR(20)))'
                                WHEN @hasChildMenu = 1 THEN N'ISNULL(CMM.MenuText, N''Form #'' + CAST(C.' + QUOTENAME(@childEntityIdCol) + N' AS NVARCHAR(20)))'
                                ELSE N'N''Row #'' + CAST(C.' + QUOTENAME(@childEntityIdCol) + N' AS NVARCHAR(20))'
                            END +
                        N', ''\'', ''\\''), ''"'', ''\"'') + N'')","oldValue":"'' + REPLACE(REPLACE(ISNULL(' + l.PrevAlias + N'.' + QUOTENAME(l.RefNameCol) + N', N''—''), ''\'', ''\\''), ''"'', ''\"'') + ' +
                        N'N''","newValue":"'' + REPLACE(REPLACE(ISNULL(' + l.Alias + N'.' + QUOTENAME(l.RefNameCol) + N', N''—''), ''\'', ''\\''), ''"'', ''\"'') + N''"}'' END, N'''') '
                    WHEN ty.name = 'bit' THEN
                        N'+ ISNULL(CASE WHEN ISNULL(CAST(C.' + QUOTENAME(c.name) + N' AS INT), -1) <> ISNULL(CAST(P.' + QUOTENAME(c.name) + N' AS INT), -1) ' +
                        N'THEN N'',{"field":"' + c.name +
                            CASE
                                WHEN @hasChildItem = 1 THEN N' ('' + REPLACE(REPLACE(ISNULL(CIM.ItemName, N''Row #'' + CAST(C.' + QUOTENAME(@childEntityIdCol) + N' AS NVARCHAR(20))), ''\'', ''\\''), ''"'', ''\"'') + N'')'
                                WHEN @hasChildMenu = 1 THEN N' ('' + REPLACE(REPLACE(ISNULL(CMM.MenuText, N''Form #'' + CAST(C.' + QUOTENAME(@childEntityIdCol) + N' AS NVARCHAR(20))), ''\'', ''\\''), ''"'', ''\"'') + N'')'
                                ELSE N' (Row #'' + CAST(C.' + QUOTENAME(@childEntityIdCol) + N' AS NVARCHAR(20)) + N'')'
                            END +
                        N'","oldValue":"'' + CASE WHEN P.' + QUOTENAME(c.name) + N' = 1 THEN N''Yes'' ELSE N''No'' END + ' +
                        N'N''","newValue":"'' + CASE WHEN C.' + QUOTENAME(c.name) + N' = 1 THEN N''Yes'' ELSE N''No'' END + N''"}'' END, N'''') '
                    ELSE
                        N'+ ISNULL(CASE WHEN ISNULL(LTRIM(RTRIM(CAST(C.' + QUOTENAME(c.name) + N' AS NVARCHAR(MAX)))), N''~NULL~'') <> ISNULL(LTRIM(RTRIM(CAST(P.' + QUOTENAME(c.name) + N' AS NVARCHAR(MAX)))), N''~NULL~'') ' +
                        N'THEN N'',{"field":"' +
                            CASE c.name
                                WHEN 'Quantity'        THEN 'Qty'
                                WHEN 'PendingQuantity' THEN 'Pending Qty'
                                WHEN 'LodingQty'       THEN 'Loading Qty'
                                WHEN 'BreakageQty'     THEN 'Breakage Qty'
                                WHEN 'ShortCloseQty'   THEN 'Short Close Qty'
                                WHEN 'BatchNo'         THEN 'Batch No'
                                WHEN 'BatchStatus'     THEN 'Batch Status'
                                ELSE c.name
                            END +
                            CASE
                                WHEN @hasChildItem = 1 THEN N' ('' + REPLACE(REPLACE(ISNULL(CIM.ItemName, N''Row #'' + CAST(C.' + QUOTENAME(@childEntityIdCol) + N' AS NVARCHAR(20))), ''\'', ''\\''), ''"'', ''\"'') + N'')'
                                WHEN @hasChildMenu = 1 THEN N' ('' + REPLACE(REPLACE(ISNULL(CMM.MenuText, N''Form #'' + CAST(C.' + QUOTENAME(@childEntityIdCol) + N' AS NVARCHAR(20))), ''\'', ''\\''), ''"'', ''\"'') + N'')'
                                ELSE N' (Row #'' + CAST(C.' + QUOTENAME(@childEntityIdCol) + N' AS NVARCHAR(20)) + N'')'
                            END +
                        N'","oldValue":"'' + REPLACE(REPLACE(ISNULL(NULLIF(LTRIM(RTRIM(CAST(P.' + QUOTENAME(c.name) + N' AS NVARCHAR(300)))), N''''), N''—''), ''\'', ''\\''), ''"'', ''\"'') + ' +
                        N'N''","newValue":"'' + REPLACE(REPLACE(ISNULL(NULLIF(LTRIM(RTRIM(CAST(C.' + QUOTENAME(c.name) + N' AS NVARCHAR(300)))), N''''), N''—''), ''\'', ''\\''), ''"'', ''\"'') + N''"}'' END, N'''') '
                END
        FROM sys.columns c
        INNER JOIN sys.types ty ON c.user_type_id = ty.user_type_id
        LEFT JOIN @Lookups l
            ON l.IdCol COLLATE DATABASE_DEFAULT = c.name COLLATE DATABASE_DEFAULT
           AND (l.NeedMunim = 0 OR @HasMunim = 1)
        WHERE c.object_id = OBJECT_ID(N'[dbo].' + QUOTENAME(@childTableName))
          AND c.name COLLATE DATABASE_DEFAULT NOT IN (
              @childPkCol COLLATE DATABASE_DEFAULT, @childParentFkCol COLLATE DATABASE_DEFAULT, @childEntityIdCol COLLATE DATABASE_DEFAULT, @fkIdColumn COLLATE DATABASE_DEFAULT,
              @baseTableName + 'DetailsId',
              'ItemMasterId',
              'ActionByUserMasterId', 'ActionDateTime', 'ActionType', 'ActionReason',
              'EntryUserMasterId', 'EntryDateTime', 'EntryVersion', 'EntryComputer',
              'EditUserMasterId', 'EditDateTime', 'EditVersion', 'EditComputer',
              'ReferanceBatchDetailsStockId'
          )
          AND (c.name NOT LIKE '%Id' OR l.IdCol IS NOT NULL)
          AND (@hasChildBaseTable = 0 OR COL_LENGTH(N'[dbo].' + QUOTENAME(@childBaseTableName), c.name) IS NOT NULL)
        ORDER BY c.column_id ASC;

        SELECT @childJoinsSql +=
            N' LEFT JOIN ' + l.RefTable + N' ' + l.Alias + N' WITH (NOLOCK) ON ' + l.Alias + N'.' + QUOTENAME(l.RefIdCol) + N' = C.' + QUOTENAME(l.IdCol) +
            N' LEFT JOIN ' + l.RefTable + N' ' + l.PrevAlias + N' WITH (NOLOCK) ON ' + l.PrevAlias + N'.' + QUOTENAME(l.RefIdCol) + N' = P.' + QUOTENAME(l.IdCol)
        FROM @Lookups l
        WHERE l.IdCol <> 'ItemMasterId'
          AND (l.NeedMunim = 0 OR @HasMunim = 1)
          AND COL_LENGTH(N'[dbo].' + QUOTENAME(@childTableName), l.IdCol) IS NOT NULL;
    END

    ---------------------------------------------------------------------------
    -- 5. Build Dynamic Timeline Query (Exact EthicsConnect Format)
    ---------------------------------------------------------------------------
    DECLARE @sql NVARCHAR(MAX) = N'
    IF OBJECT_ID(''tempdb..#AuditTimeline'') IS NOT NULL DROP TABLE #AuditTimeline;

    CREATE TABLE #AuditTimeline
    (
        SortSeq             BIGINT,
        ActionType          NVARCHAR(30)  COLLATE DATABASE_DEFAULT,
        SourceId            BIGINT,
        EventDateTime       DATETIME,
        Subject             NVARCHAR(100) COLLATE DATABASE_DEFAULT,
        ActionReason        NVARCHAR(500) COLLATE DATABASE_DEFAULT,
        PerformedByUserName NVARCHAR(150) COLLATE DATABASE_DEFAULT,
        ChangesJson         NVARCHAR(MAX) COLLATE DATABASE_DEFAULT
    );

    -- A. History snapshots (UPDATE / DELETE) + first snapshot as CREATED fallback
    INSERT INTO #AuditTimeline
    SELECT
        H.SeqNo AS SortSeq,
        CASE WHEN H.SeqNo = 1 AND ISNULL(H.ActionType, '''') <> ''DELETE'' THEN ''CREATED'' ELSE ISNULL(H.ActionType, ''UPDATE'') END,
        H.' + QUOTENAME(@historyPkColumn) + N',
        CASE
            WHEN H.SeqNo = 1 AND ISNULL(H.ActionType, '''') <> ''DELETE'' AND ' + CASE WHEN @hasEntryDate = 1 THEN N'B.EntryDateTime IS NOT NULL' ELSE N'1=0' END + N' THEN ' + CASE WHEN @hasEntryDate = 1 THEN N'B.EntryDateTime' ELSE N'H.ActionDateTime' END + N'
            WHEN ISNULL(H.ActionType, '''') <> ''DELETE'' AND H.Prev_ActionDateTime IS NOT NULL THEN H.Prev_ActionDateTime
            ELSE H.ActionDateTime
        END,
        CASE
            WHEN H.ActionType = ''DELETE'' THEN ''Record Deleted''
            WHEN H.SeqNo = 1 THEN ''Record Registered''
            ELSE ''Record Updated''
        END,
        ' + CASE WHEN @hasActionReason = 1 THEN N'NULLIF(LTRIM(RTRIM(H.ActionReason)), '''')' ELSE N'NULL' END + N',
        CASE
            WHEN H.SeqNo = 1 AND ISNULL(H.ActionType, '''') <> ''DELETE'' AND ' + CASE WHEN @hasEntryUser = 1 THEN N'EU.UserName IS NOT NULL' ELSE N'1=0' END + N' THEN ' + CASE WHEN @hasEntryUser = 1 THEN N'EU.UserName' ELSE N'UM.UserName' END + N'
            WHEN ISNULL(H.ActionType, '''') <> ''DELETE'' AND PUM.UserName IS NOT NULL THEN PUM.UserName
            ELSE ISNULL(UM.UserName, ''System'')
        END,
        CASE
            WHEN H.SeqNo = 1 THEN N''[]''
            ELSE N''['' + ISNULL(NULLIF(STUFF(N'''' ' + ISNULL(@changesJsonSql, N'') + N', 1, 1, N''''), N''''), N'''') + N'']''
        END
    FROM (
        SELECT SRH.*,
               ROW_NUMBER() OVER (ORDER BY SRH.' + QUOTENAME(@historyPkColumn) + N' ASC) AS SeqNo,
               LAG(SRH.ActionDateTime, 1) OVER (ORDER BY SRH.' + QUOTENAME(@historyPkColumn) + N' ASC) AS Prev_ActionDateTime,
               LAG(SRH.ActionByUserMasterId, 1) OVER (ORDER BY SRH.' + QUOTENAME(@historyPkColumn) + N' ASC) AS Prev_ActionByUserMasterId'
               + ISNULL(@lagColsSql, N'') + N'
        FROM [dbo].' + QUOTENAME(@historyTableName) + N' SRH WITH (NOLOCK)
        WHERE SRH.' + QUOTENAME(@fkIdColumn) + N' = @referenceId
    ) H
    LEFT JOIN [dbo].' + QUOTENAME(@baseTableName) + N' B WITH (NOLOCK) ON B.' + QUOTENAME(@fkIdColumn) + N' = @referenceId
    LEFT JOIN [dbo].[UserMaster] UM WITH (NOLOCK) ON UM.UserMasterId = H.ActionByUserMasterId
    LEFT JOIN [dbo].[UserMaster] PUM WITH (NOLOCK) ON PUM.UserMasterId = H.Prev_ActionByUserMasterId
    ' + CASE WHEN @hasEntryUser = 1 THEN N'LEFT JOIN [dbo].[UserMaster] EU WITH (NOLOCK) ON EU.UserMasterId = B.EntryUserMasterId' ELSE N'' END + N'
    ' + ISNULL(@headerJoinsSql, N'') + N';

    -- B. If no history exists yet, still show CREATED (Record Registered) from MainTable
    IF NOT EXISTS (SELECT 1 FROM #AuditTimeline)
    BEGIN
        INSERT INTO #AuditTimeline
        SELECT
            1,
            ''CREATED'',
            B.' + QUOTENAME(@fkIdColumn) + N',
            ' + CASE WHEN @hasEntryDate = 1 THEN N'B.EntryDateTime' ELSE N'GETDATE()' END + N',
            ''Record Registered'',
            NULL,
            ' + CASE WHEN @hasEntryUser = 1 THEN N'ISNULL(EU.UserName, ''System'')' ELSE N'''System''' END + N',
            N''[]''
        FROM [dbo].' + QUOTENAME(@baseTableName) + N' B WITH (NOLOCK)
        ' + CASE WHEN @hasEntryUser = 1 THEN N'LEFT JOIN [dbo].[UserMaster] EU WITH (NOLOCK) ON EU.UserMasterId = B.EntryUserMasterId' ELSE N'' END + N'
        WHERE B.' + QUOTENAME(@fkIdColumn) + N' = @referenceId;
    END;
    ';

    -- C. Detail/Item-level diff (Added / Removed / Modified)
    IF @hasChildHistory = 1
    BEGIN
        SET @sql += N'
    ;WITH HistorySeq AS
    (
        SELECT SRH.' + QUOTENAME(@historyPkColumn) + N' AS HistoryId,
               ROW_NUMBER() OVER (ORDER BY SRH.' + QUOTENAME(@historyPkColumn) + N' ASC) AS SeqNo,
               LAG(SRH.' + QUOTENAME(@historyPkColumn) + N', 1) OVER (ORDER BY SRH.' + QUOTENAME(@historyPkColumn) + N' ASC) AS PrevHistoryId
        FROM [dbo].' + QUOTENAME(@historyTableName) + N' SRH WITH (NOLOCK)
        WHERE SRH.' + QUOTENAME(@fkIdColumn) + N' = @referenceId
    ),
    ItemIds AS
    (
        SELECT DISTINCT HS.HistoryId, HS.SeqNo, HS.PrevHistoryId, PC.' + QUOTENAME(@childEntityIdCol) + N' AS DetailId
        FROM HistorySeq HS
        JOIN [dbo].' + QUOTENAME(@childTableName) + N' PC WITH (NOLOCK) ON PC.' + QUOTENAME(@childParentFkCol) + N' = HS.HistoryId
        UNION
        SELECT DISTINCT HS.HistoryId, HS.SeqNo, HS.PrevHistoryId, PP.' + QUOTENAME(@childEntityIdCol) + N' AS DetailId
        FROM HistorySeq HS
        JOIN [dbo].' + QUOTENAME(@childTableName) + N' PP WITH (NOLOCK) ON PP.' + QUOTENAME(@childParentFkCol) + N' = HS.PrevHistoryId
    ),
    ItemCompare AS
    (
        SELECT
            II.HistoryId,
            II.SeqNo,
            C.' + QUOTENAME(@childPkCol) + N' AS C_Pk,
            P.' + QUOTENAME(@childPkCol) + N' AS P_Pk,
            ' + CASE
                WHEN @hasChildItem = 1 THEN
                    N'ISNULL(CIM.ItemName, N''Item #'' + CAST(II.DetailId AS NVARCHAR(20))) AS C_ItemName,
                      ISNULL(PIM.ItemName, N''Item #'' + CAST(II.DetailId AS NVARCHAR(20))) AS P_ItemName'
                WHEN @hasChildMenu = 1 THEN
                    N'ISNULL(CMM.MenuText, N''Form #'' + CAST(II.DetailId AS NVARCHAR(20))) AS C_ItemName,
                      ISNULL(PMM.MenuText, N''Form #'' + CAST(II.DetailId AS NVARCHAR(20))) AS P_ItemName'
                ELSE
                    N'N''Row #'' + CAST(II.DetailId AS NVARCHAR(20)) AS C_ItemName,
                      N''Row #'' + CAST(II.DetailId AS NVARCHAR(20)) AS P_ItemName'
            END + N',
            CASE WHEN (1 = 0 ' + ISNULL(@childAnyChangeSql, N'') + N') THEN 1 ELSE 0 END AS AnyChanged,
            N'''' ' + ISNULL(@childJsonRowsSql, N'') + N' AS RowFragments
        FROM ItemIds II
        OUTER APPLY (SELECT TOP 1 * FROM [dbo].' + QUOTENAME(@childTableName) + N' WITH (NOLOCK) WHERE ' + QUOTENAME(@childParentFkCol) + N' = II.HistoryId AND ' + QUOTENAME(@childEntityIdCol) + N' = II.DetailId ORDER BY ' + QUOTENAME(@childPkCol) + N' DESC) C
        OUTER APPLY (SELECT TOP 1 * FROM [dbo].' + QUOTENAME(@childTableName) + N' WITH (NOLOCK) WHERE ' + QUOTENAME(@childParentFkCol) + N' = II.PrevHistoryId AND ' + QUOTENAME(@childEntityIdCol) + N' = II.DetailId ORDER BY ' + QUOTENAME(@childPkCol) + N' DESC) P
        ' + CASE
                WHEN @hasChildItem = 1 THEN N'LEFT JOIN Munim003..ItemMaster CIM WITH (NOLOCK) ON CIM.ItemMasterId = C.ItemMasterId LEFT JOIN Munim003..ItemMaster PIM WITH (NOLOCK) ON PIM.ItemMasterId = P.ItemMasterId'
                WHEN @hasChildMenu = 1 THEN N'LEFT JOIN [dbo].[MenuMaster] CMM WITH (NOLOCK) ON CMM.FormId = C.FormId LEFT JOIN [dbo].[MenuMaster] PMM WITH (NOLOCK) ON PMM.FormId = P.FormId'
                ELSE N''
            END + N'
        ' + ISNULL(@childJoinsSql, N'') + N'
    ),
    ItemChanges AS
    (
        SELECT
            HistoryId,
            CASE
                WHEN P_Pk IS NULL AND C_Pk IS NOT NULL
                    THEN N'',{"field":"Item Added","oldValue":"—","newValue":"'' + REPLACE(REPLACE(C_ItemName, ''\'', ''\\''), ''"'', ''\"'') + N''"}''
                WHEN C_Pk IS NULL AND P_Pk IS NOT NULL
                    THEN N'',{"field":"Item Removed","oldValue":"'' + REPLACE(REPLACE(P_ItemName, ''\'', ''\\''), ''"'', ''\"'') + N''","newValue":"—"}''
                WHEN C_Pk IS NOT NULL AND P_Pk IS NOT NULL AND AnyChanged = 1 AND SeqNo > 1
                    THEN RowFragments
                ELSE N''''
            END AS Fragment
        FROM ItemCompare
    ),
    ItemAgg AS
    (
        SELECT HistoryId, STRING_AGG(Fragment, N'''') AS AllFragments
        FROM ItemChanges
        WHERE Fragment <> N''''
        GROUP BY HistoryId
    )
    UPDATE AT
    SET AT.ChangesJson =
        CASE
            WHEN AT.ChangesJson = N''[]'' THEN N''['' + STUFF(IA.AllFragments, 1, 1, N'''') + N'']''
            ELSE STUFF(AT.ChangesJson, LEN(AT.ChangesJson), 0, IA.AllFragments)
        END
    FROM #AuditTimeline AT
    INNER JOIN ItemAgg IA ON IA.HistoryId = AT.SourceId;
    ';
    END

    -- D. Latest LIVE change (WMS stores BEFORE-update snapshots in History,
    --    so compare Main/Detail live rows against the latest History snapshot!)
    DECLARE @liveHeaderColsSql NVARCHAR(MAX) = N'';
    SELECT @liveHeaderColsSql += N', P.' + QUOTENAME(c.name) + N' AS ' + QUOTENAME('Prev_' + c.name)
    FROM sys.columns c
    WHERE c.object_id = @histObjId
      AND c.name COLLATE DATABASE_DEFAULT NOT IN (
          @historyPkColumn COLLATE DATABASE_DEFAULT, @fkIdColumn COLLATE DATABASE_DEFAULT,
          'ActionByUserMasterId', 'ActionDateTime', 'ActionType', 'ActionReason',
          'EntryUserMasterId', 'EntryDateTime', 'EntryVersion', 'EntryComputer',
          'EditUserMasterId', 'EditDateTime', 'EditVersion', 'EditComputer',
          'HistoryId', 'YearId', 'Password', 'QRCodeUrl'
      )
      AND c.name COLLATE DATABASE_DEFAULT IN (
          SELECT mc.name COLLATE DATABASE_DEFAULT
          FROM sys.columns mc
          WHERE mc.object_id = OBJECT_ID(N'[dbo].' + QUOTENAME(@baseTableName))
      );

    DECLARE @liveCurrentColsSql NVARCHAR(MAX) = N'';
    SELECT @liveCurrentColsSql += N', B.' + QUOTENAME(c.name)
    FROM sys.columns c
    WHERE c.object_id = @histObjId
      AND c.name COLLATE DATABASE_DEFAULT NOT IN (
          @historyPkColumn COLLATE DATABASE_DEFAULT, @fkIdColumn COLLATE DATABASE_DEFAULT,
          'ActionByUserMasterId', 'ActionDateTime', 'ActionType', 'ActionReason',
          'EntryUserMasterId', 'EntryDateTime', 'EntryVersion', 'EntryComputer',
          'EditUserMasterId', 'EditDateTime', 'EditVersion', 'EditComputer',
          'HistoryId', 'YearId', 'Password', 'QRCodeUrl'
      )
      AND c.name COLLATE DATABASE_DEFAULT IN (
          SELECT mc.name COLLATE DATABASE_DEFAULT
          FROM sys.columns mc
          WHERE mc.object_id = OBJECT_ID(N'[dbo].' + QUOTENAME(@baseTableName))
      );

    DECLARE @latestHeaderJsonSql NVARCHAR(MAX) = N'';
    SELECT @latestHeaderJsonSql +=
        CASE
            WHEN l.IdCol IS NOT NULL THEN
                N'+ ISNULL(CASE WHEN ISNULL(H.' + QUOTENAME(c.name) + N', 0) <> ISNULL(H.' + QUOTENAME('Prev_' + c.name) + N', 0) ' +
                N'AND (H.' + QUOTENAME(c.name) + N' IS NOT NULL OR H.' + QUOTENAME('Prev_' + c.name) + N' IS NOT NULL) ' +
                N'THEN N'',{"field":"' + l.FieldLabel + N'","oldValue":"'' + REPLACE(REPLACE(ISNULL(' + l.PrevAlias + N'.' + QUOTENAME(l.RefNameCol) + N', N''—''), ''\'', ''\\''), ''"'', ''\"'') + ' +
                N'N''","newValue":"'' + REPLACE(REPLACE(ISNULL(' + l.Alias + N'.' + QUOTENAME(l.RefNameCol) + N', N''—''), ''\'', ''\\''), ''"'', ''\"'') + N''"}'' END, N'''') '
            WHEN ty.name = 'bit' THEN
                N'+ ISNULL(CASE WHEN ISNULL(CAST(H.' + QUOTENAME(c.name) + N' AS INT), -1) <> ISNULL(CAST(H.' + QUOTENAME('Prev_' + c.name) + N' AS INT), -1) ' +
                N'THEN N'',{"field":"' + c.name + N'","oldValue":"'' + CASE WHEN H.' + QUOTENAME('Prev_' + c.name) + N' = 1 THEN N''Yes'' ELSE N''No'' END + ' +
                N'N''","newValue":"'' + CASE WHEN H.' + QUOTENAME(c.name) + N' = 1 THEN N''Yes'' ELSE N''No'' END + N''"}'' END, N'''') '
            WHEN ty.name IN ('date', 'datetime', 'datetime2', 'smalldatetime') THEN
                N'+ ISNULL(CASE WHEN ISNULL(CONVERT(VARCHAR(30), H.' + QUOTENAME(c.name) + N', 120), '''') <> ISNULL(CONVERT(VARCHAR(30), H.' + QUOTENAME('Prev_' + c.name) + N', 120), '''') ' +
                N'THEN N'',{"field":"' + c.name + N'","oldValue":"'' + ISNULL(CONVERT(VARCHAR(20), H.' + QUOTENAME('Prev_' + c.name) + N', 105), ''—'') + ' +
                N'N''","newValue":"'' + ISNULL(CONVERT(VARCHAR(20), H.' + QUOTENAME(c.name) + N', 105), ''—'') + N''"}'' END, N'''') '
            ELSE
                N'+ ISNULL(CASE WHEN ISNULL(LTRIM(RTRIM(CAST(H.' + QUOTENAME(c.name) + N' AS NVARCHAR(MAX)))), N'''') <> ISNULL(LTRIM(RTRIM(CAST(H.' + QUOTENAME('Prev_' + c.name) + N' AS NVARCHAR(MAX)))), N'''') ' +
                N'AND (H.' + QUOTENAME(c.name) + N' IS NOT NULL OR H.' + QUOTENAME('Prev_' + c.name) + N' IS NOT NULL) ' +
                N'THEN N'',{"field":"' + c.name + N'","oldValue":"'' + REPLACE(REPLACE(ISNULL(NULLIF(LTRIM(RTRIM(CAST(H.' + QUOTENAME('Prev_' + c.name) + N' AS NVARCHAR(500)))), N''''), N''—''), ''\'', ''\\''), ''"'', ''\"'') + ' +
                N'N''","newValue":"'' + REPLACE(REPLACE(ISNULL(NULLIF(LTRIM(RTRIM(CAST(H.' + QUOTENAME(c.name) + N' AS NVARCHAR(500)))), N''''), N''—''), ''\'', ''\\''), ''"'', ''\"'') + N''"}'' END, N'''') '
        END
    FROM sys.columns c
    INNER JOIN sys.types ty ON c.user_type_id = ty.user_type_id
    LEFT JOIN @Lookups l
        ON l.IdCol COLLATE DATABASE_DEFAULT = c.name COLLATE DATABASE_DEFAULT
       AND (l.NeedMunim = 0 OR @HasMunim = 1)
       AND (l.SkipTable IS NULL OR l.SkipTable <> @baseTableName)
    WHERE c.object_id = @histObjId
      AND c.name COLLATE DATABASE_DEFAULT NOT IN (
          @historyPkColumn COLLATE DATABASE_DEFAULT, @fkIdColumn COLLATE DATABASE_DEFAULT,
          'ActionByUserMasterId', 'ActionDateTime', 'ActionType', 'ActionReason',
          'EntryUserMasterId', 'EntryDateTime', 'EntryVersion', 'EntryComputer',
          'EditUserMasterId', 'EditDateTime', 'EditVersion', 'EditComputer',
          'HistoryId', 'YearId', 'Password', 'QRCodeUrl'
      )
      AND (c.name NOT LIKE '%Id' OR l.IdCol IS NOT NULL)
      AND c.name COLLATE DATABASE_DEFAULT IN (
          SELECT mc.name COLLATE DATABASE_DEFAULT
          FROM sys.columns mc
          WHERE mc.object_id = OBJECT_ID(N'[dbo].' + QUOTENAME(@baseTableName))
      );

    SET @sql += N'
    DECLARE @latestHistId BIGINT = NULL;
    SELECT TOP 1 @latestHistId = ' + QUOTENAME(@historyPkColumn) + N'
    FROM [dbo].' + QUOTENAME(@historyTableName) + N' WITH (NOLOCK)
    WHERE ' + QUOTENAME(@fkIdColumn) + N' = @referenceId
    ORDER BY ' + QUOTENAME(@historyPkColumn) + N' DESC;

    IF @latestHistId IS NOT NULL AND EXISTS (SELECT 1 FROM [dbo].' + QUOTENAME(@baseTableName) + N' WITH (NOLOCK) WHERE ' + QUOTENAME(@fkIdColumn) + N' = @referenceId)
    BEGIN
        INSERT INTO #AuditTimeline
        SELECT
            999999999,
            ''UPDATE'',
            -1,
            ' + CASE WHEN @hasEditDate = 1 AND @hasEntryDate = 1 THEN N'ISNULL(H.__EditDt, H.__EntryDt)' WHEN @hasEditDate = 1 THEN N'H.__EditDt' ELSE N'GETDATE()' END + N',
            ''Record Updated'',
            NULL,
            ' + CASE WHEN @hasEditUser = 1 AND @hasEntryUser = 1 THEN N'ISNULL(EDU.UserName, ISNULL(EU.UserName, ''System''))' WHEN @hasEditUser = 1 THEN N'ISNULL(EDU.UserName, ''System'')' ELSE N'''System''' END + N',
            N''['' + ISNULL(NULLIF(STUFF(N'''' ' + ISNULL(@latestHeaderJsonSql, N'') + N', 1, 1, N''''), N''''), N'''') + N'']''
        FROM (
            SELECT
                B.' + QUOTENAME(@fkIdColumn) + N' AS __RefId'
                + CASE WHEN @hasEditDate = 1 THEN N', B.EditDateTime AS __EditDt' ELSE N'' END
                + CASE WHEN @hasEntryDate = 1 THEN N', B.EntryDateTime AS __EntryDt' ELSE N'' END
                + CASE WHEN @hasEditUser = 1 THEN N', B.EditUserMasterId AS __EditUid' ELSE N'' END
                + CASE WHEN @hasEntryUser = 1 THEN N', B.EntryUserMasterId AS __EntryUid' ELSE N'' END
                + @liveCurrentColsSql
                + @liveHeaderColsSql + N'
            FROM [dbo].' + QUOTENAME(@baseTableName) + N' B WITH (NOLOCK)
            INNER JOIN [dbo].' + QUOTENAME(@historyTableName) + N' P WITH (NOLOCK) ON P.' + QUOTENAME(@historyPkColumn) + N' = @latestHistId
            WHERE B.' + QUOTENAME(@fkIdColumn) + N' = @referenceId
        ) H
        ' + CASE WHEN @hasEditUser = 1 THEN N'LEFT JOIN [dbo].[UserMaster] EDU WITH (NOLOCK) ON EDU.UserMasterId = H.__EditUid' ELSE N'' END + N'
        ' + CASE WHEN @hasEntryUser = 1 THEN N'LEFT JOIN [dbo].[UserMaster] EU WITH (NOLOCK) ON EU.UserMasterId = H.__EntryUid' ELSE N'' END + N'
        ' + ISNULL(@headerJoinsSql, N'') + N';
    ';

    IF @hasChildHistory = 1 AND @hasChildBaseTable = 1
    BEGIN
        SET @sql += N'
        ;WITH LiveItemIds AS
        (
            SELECT DISTINCT DC.' + QUOTENAME(@childEntityIdCol) + N' AS DetailId
            FROM [dbo].' + QUOTENAME(@childBaseTableName) + N' DC WITH (NOLOCK)
            WHERE DC.' + QUOTENAME(@fkIdColumn) + N' = @referenceId
            UNION
            SELECT DISTINCT DP.' + QUOTENAME(@childEntityIdCol) + N' AS DetailId
            FROM [dbo].' + QUOTENAME(@childTableName) + N' DP WITH (NOLOCK)
            WHERE DP.' + QUOTENAME(@childParentFkCol) + N' = @latestHistId
        ),
        LiveItemCompare AS
        (
            SELECT
                LI.DetailId,
                C.' + QUOTENAME(@childEntityIdCol) + N' AS C_Pk,
                P.' + QUOTENAME(@childPkCol) + N' AS P_Pk,
                ' + CASE
                    WHEN @hasChildItem = 1 THEN
                        N'ISNULL(CIM.ItemName, N''Item #'' + CAST(LI.DetailId AS NVARCHAR(20))) AS C_ItemName,
                          ISNULL(PIM.ItemName, N''Item #'' + CAST(LI.DetailId AS NVARCHAR(20))) AS P_ItemName'
                    WHEN @hasChildMenu = 1 THEN
                        N'ISNULL(CMM.MenuText, N''Form #'' + CAST(LI.DetailId AS NVARCHAR(20))) AS C_ItemName,
                          ISNULL(PMM.MenuText, N''Form #'' + CAST(LI.DetailId AS NVARCHAR(20))) AS P_ItemName'
                    ELSE
                        N'N''Row #'' + CAST(LI.DetailId AS NVARCHAR(20)) AS C_ItemName,
                          N''Row #'' + CAST(LI.DetailId AS NVARCHAR(20)) AS P_ItemName'
                END + N',
                CASE WHEN (1 = 0 ' + ISNULL(@childAnyChangeSql, N'') + N') THEN 1 ELSE 0 END AS AnyChanged,
                N'''' ' + ISNULL(@childJsonRowsSql, N'') + N' AS RowFragments
            FROM LiveItemIds LI
            OUTER APPLY (SELECT TOP 1 * FROM [dbo].' + QUOTENAME(@childBaseTableName) + N' WITH (NOLOCK) WHERE ' + QUOTENAME(@fkIdColumn) + N' = @referenceId AND ' + QUOTENAME(@childEntityIdCol) + N' = LI.DetailId) C
            OUTER APPLY (SELECT TOP 1 * FROM [dbo].' + QUOTENAME(@childTableName) + N' WITH (NOLOCK) WHERE ' + QUOTENAME(@childParentFkCol) + N' = @latestHistId AND ' + QUOTENAME(@childEntityIdCol) + N' = LI.DetailId ORDER BY ' + QUOTENAME(@childPkCol) + N' DESC) P
            ' + CASE
                    WHEN @hasChildItem = 1 THEN N'LEFT JOIN Munim003..ItemMaster CIM WITH (NOLOCK) ON CIM.ItemMasterId = C.ItemMasterId LEFT JOIN Munim003..ItemMaster PIM WITH (NOLOCK) ON PIM.ItemMasterId = P.ItemMasterId'
                    WHEN @hasChildMenu = 1 THEN N'LEFT JOIN [dbo].[MenuMaster] CMM WITH (NOLOCK) ON CMM.FormId = C.FormId LEFT JOIN [dbo].[MenuMaster] PMM WITH (NOLOCK) ON PMM.FormId = P.FormId'
                    ELSE N''
                END + N'
            ' + ISNULL(@childJoinsSql, N'') + N'
        ),
        LiveItemChanges AS
        (
            SELECT
                CASE
                    WHEN P_Pk IS NULL AND C_Pk IS NOT NULL
                        THEN N'',{"field":"Item Added","oldValue":"—","newValue":"'' + REPLACE(REPLACE(C_ItemName, ''\'', ''\\''), ''"'', ''\"'') + N''"}''
                    WHEN C_Pk IS NULL AND P_Pk IS NOT NULL
                        THEN N'',{"field":"Item Removed","oldValue":"'' + REPLACE(REPLACE(P_ItemName, ''\'', ''\\''), ''"'', ''\"'') + N''","newValue":"—"}''
                    WHEN C_Pk IS NOT NULL AND P_Pk IS NOT NULL AND AnyChanged = 1
                        THEN RowFragments
                    ELSE N''''
                END AS Fragment
            FROM LiveItemCompare
        )
        UPDATE AT
        SET AT.ChangesJson =
            CASE
                WHEN AT.ChangesJson = N''[]'' THEN N''['' + STUFF(LA.AllFragments, 1, 1, N'''') + N'']''
                ELSE STUFF(AT.ChangesJson, LEN(AT.ChangesJson), 0, LA.AllFragments)
            END
        FROM #AuditTimeline AT
        CROSS JOIN (SELECT STRING_AGG(Fragment, N'''') AS AllFragments FROM LiveItemChanges WHERE Fragment <> N'''') LA
        WHERE AT.SourceId = -1 AND LA.AllFragments IS NOT NULL AND LA.AllFragments <> N'''';
        ';
    END

    SET @sql += N'
    END;
    ';

    -- E. Optional MaterialLoadingDetailsPalletLinkHistory diff (Pallet-level changes)
    IF @baseTableName = 'MaterialLoading'
       AND OBJECT_ID(N'[dbo].[MaterialLoadingDetailsPalletLinkHistory]', 'U') IS NOT NULL
       AND OBJECT_ID(N'[dbo].[MaterialLoadingDetailsPalletLink]', 'U') IS NOT NULL
    BEGIN
        SET @sql += N'
    IF OBJECT_ID(''tempdb..#PLHistSeq'') IS NOT NULL DROP TABLE #PLHistSeq;
    IF OBJECT_ID(''tempdb..#PLSnap'') IS NOT NULL DROP TABLE #PLSnap;

    SELECT
        MLH.MaterialLoadingHistoryId AS HistoryId,
        ROW_NUMBER() OVER (ORDER BY MLH.MaterialLoadingHistoryId ASC) AS SeqNo,
        LAG(MLH.MaterialLoadingHistoryId, 1) OVER (ORDER BY MLH.MaterialLoadingHistoryId ASC) AS PrevHistoryId
    INTO #PLHistSeq
    FROM [dbo].[MaterialLoadingHistory] MLH WITH (NOLOCK)
    WHERE MLH.MaterialLoadingId = @referenceId;

    SELECT
        COALESCE(MDH.MaterialLoadingHistoryId, NearH.MaterialLoadingHistoryId) AS HistoryId,
        PLH.MaterialLoadingDetailsPalletLinkId AS PalletLinkId,
        PLH.MaterialLoadingDetailsId AS DetailsId,
        PLH.PalletMasterId,
        PLH.LocationMasterId,
        ISNULL(PLH.LodingQty, 0) AS LodingQty,
        ISNULL(PLH.BreakageQty, 0) AS BreakageQty,
        PLH.MaterialLoadingDetailsPalletLinkHistoryId AS PkId
    INTO #PLSnap
    FROM [dbo].[MaterialLoadingDetailsPalletLinkHistory] PLH WITH (NOLOCK)
    LEFT JOIN [dbo].[MaterialLoadingDetailsHistory] MDH WITH (NOLOCK)
        ON MDH.MaterialLoadingDetailsHistoryId = PLH.MaterialLoadingDetailsHistoryId
    OUTER APPLY (
        SELECT TOP 1 H2.MaterialLoadingHistoryId
        FROM [dbo].[MaterialLoadingHistory] H2 WITH (NOLOCK)
        WHERE PLH.MaterialLoadingDetailsHistoryId IS NULL
          AND H2.MaterialLoadingId = @referenceId
        ORDER BY ABS(DATEDIFF(MILLISECOND, H2.ActionDateTime, PLH.ActionDateTime)) ASC,
                 H2.MaterialLoadingHistoryId ASC
    ) NearH
    WHERE PLH.MaterialLoadingId = @referenceId
      AND COALESCE(MDH.MaterialLoadingHistoryId, NearH.MaterialLoadingHistoryId) IS NOT NULL;

    ;WITH PLPair AS (
        SELECT DISTINCT HS.HistoryId, HS.SeqNo, HS.PrevHistoryId, S.PalletLinkId
        FROM #PLHistSeq HS
        INNER JOIN #PLSnap S ON S.HistoryId = HS.HistoryId
        WHERE HS.SeqNo > 1
        UNION
        SELECT DISTINCT HS.HistoryId, HS.SeqNo, HS.PrevHistoryId, S.PalletLinkId
        FROM #PLHistSeq HS
        INNER JOIN #PLSnap S ON S.HistoryId = HS.PrevHistoryId
        WHERE HS.SeqNo > 1
    ),
    PLCompare AS (
        SELECT
            PR.HistoryId,
            PR.PalletLinkId,
            C.PalletLinkId AS C_Pk,
            P.PalletLinkId AS P_Pk,
            C.PalletMasterId AS C_PalId, P.PalletMasterId AS P_PalId,
            C.LocationMasterId AS C_LocId, P.LocationMasterId AS P_LocId,
            C.LodingQty AS C_Load, P.LodingQty AS P_Load,
            C.BreakageQty AS C_Brk, P.BreakageQty AS P_Brk,
            REPLACE(REPLACE(ISNULL(IM.ItemName, N''Detail #'' + CAST(COALESCE(C.DetailsId, P.DetailsId) AS NVARCHAR(20))), ''\'', ''\\''), ''"'', ''\"'') AS ItemNameEsc,
            REPLACE(REPLACE(ISNULL(CPM.PalletName, N''Pallet #'' + CAST(ISNULL(C.PalletMasterId, 0) AS NVARCHAR(20))), ''\'', ''\\''), ''"'', ''\"'') AS C_PalName,
            REPLACE(REPLACE(ISNULL(PPM.PalletName, N''Pallet #'' + CAST(ISNULL(P.PalletMasterId, 0) AS NVARCHAR(20))), ''\'', ''\\''), ''"'', ''\"'') AS P_PalName,
            REPLACE(REPLACE(ISNULL(CLM.LocationName, N''—''), ''\'', ''\\''), ''"'', ''\"'') AS C_LocName,
            REPLACE(REPLACE(ISNULL(PLM.LocationName, N''—''), ''\'', ''\\''), ''"'', ''\"'') AS P_LocName
        FROM PLPair PR
        OUTER APPLY (SELECT TOP 1 * FROM #PLSnap WHERE HistoryId = PR.HistoryId AND PalletLinkId = PR.PalletLinkId ORDER BY PkId DESC) C
        OUTER APPLY (SELECT TOP 1 * FROM #PLSnap WHERE HistoryId = PR.PrevHistoryId AND PalletLinkId = PR.PalletLinkId ORDER BY PkId DESC) P
        OUTER APPLY (SELECT TOP 1 ItemMasterId FROM [dbo].[MaterialLoadingDetails] MLD WITH (NOLOCK) WHERE MLD.MaterialLoadingDetailsId = COALESCE(C.DetailsId, P.DetailsId)) LD
        OUTER APPLY (SELECT TOP 1 ItemMasterId FROM [dbo].[MaterialLoadingDetailsHistory] MLDH WITH (NOLOCK) WHERE LD.ItemMasterId IS NULL AND MLDH.MaterialLoadingDetailsId = COALESCE(C.DetailsId, P.DetailsId) ORDER BY MLDH.MaterialLoadingDetailsHistoryId DESC) LDH
        LEFT JOIN Munim003..ItemMaster IM WITH (NOLOCK) ON IM.ItemMasterId = COALESCE(LD.ItemMasterId, LDH.ItemMasterId)
        LEFT JOIN [dbo].[PalletMaster] CPM WITH (NOLOCK) ON CPM.PalletMasterId = C.PalletMasterId
        LEFT JOIN [dbo].[PalletMaster] PPM WITH (NOLOCK) ON PPM.PalletMasterId = P.PalletMasterId
        LEFT JOIN [dbo].[LocationMaster] CLM WITH (NOLOCK) ON CLM.LocationMasterId = C.LocationMasterId
        LEFT JOIN [dbo].[LocationMaster] PLM WITH (NOLOCK) ON PLM.LocationMasterId = P.LocationMasterId
    ),
    PLFrags AS (
        SELECT
            HistoryId,
            CASE
                WHEN P_Pk IS NULL AND C_Pk IS NOT NULL THEN
                    N'',{"field":"Pallet Added ('' + ItemNameEsc + N'')","oldValue":"—","newValue":"'' + C_PalName + N'' | '' + C_LocName + N'' | Qty: '' + CONVERT(NVARCHAR(30), C_Load) + CASE WHEN C_Brk > 0 THEN N'' | Brk: '' + CONVERT(NVARCHAR(30), C_Brk) ELSE N'''' END + N''"}''
                WHEN C_Pk IS NULL AND P_Pk IS NOT NULL THEN
                    N'',{"field":"Pallet Removed ('' + ItemNameEsc + N'')","oldValue":"'' + P_PalName + N'' | '' + P_LocName + N'' | Qty: '' + CONVERT(NVARCHAR(30), P_Load) + CASE WHEN P_Brk > 0 THEN N'' | Brk: '' + CONVERT(NVARCHAR(30), P_Brk) ELSE N'''' END + N''","newValue":"—"}''
                WHEN C_Pk IS NOT NULL AND P_Pk IS NOT NULL THEN
                    ISNULL(CASE WHEN ISNULL(C_PalId, 0) <> ISNULL(P_PalId, 0) THEN N'',{"field":"Pallet ('' + ItemNameEsc + N'')","oldValue":"'' + P_PalName + N''","newValue":"'' + C_PalName + N''"}'' END, N'''')
                    + ISNULL(CASE WHEN ISNULL(C_LocId, 0) <> ISNULL(P_LocId, 0) THEN N'',{"field":"Pallet Location ['' + C_PalName + N''] ('' + ItemNameEsc + N'')","oldValue":"'' + P_LocName + N''","newValue":"'' + C_LocName + N''"}'' END, N'''')
                    + ISNULL(CASE WHEN ISNULL(C_Load, 0) <> ISNULL(P_Load, 0) THEN N'',{"field":"Pallet Qty ['' + C_PalName + N''] ('' + ItemNameEsc + N'')","oldValue":"'' + CONVERT(NVARCHAR(30), P_Load) + N''","newValue":"'' + CONVERT(NVARCHAR(30), C_Load) + N''"}'' END, N'''')
                    + ISNULL(CASE WHEN ISNULL(C_Brk, 0) <> ISNULL(P_Brk, 0) THEN N'',{"field":"Pallet Brk Qty ['' + C_PalName + N''] ('' + ItemNameEsc + N'')","oldValue":"'' + CONVERT(NVARCHAR(30), P_Brk) + N''","newValue":"'' + CONVERT(NVARCHAR(30), C_Brk) + N''"}'' END, N'''')
                ELSE N''''
            END AS Fragment
        FROM PLCompare
    ),
    PLAgg AS (
        SELECT HistoryId, STRING_AGG(Fragment, N'''') AS AllFragments
        FROM PLFrags
        WHERE Fragment <> N''''
        GROUP BY HistoryId
    )
    UPDATE AT
    SET AT.ChangesJson =
        CASE
            WHEN AT.ChangesJson = N''[]'' THEN N''['' + STUFF(PA.AllFragments, 1, 1, N'''') + N'']''
            ELSE STUFF(AT.ChangesJson, LEN(AT.ChangesJson), 0, PA.AllFragments)
        END
    FROM #AuditTimeline AT
    INNER JOIN PLAgg PA ON PA.HistoryId = AT.SourceId;

    IF @latestHistId IS NOT NULL
    BEGIN
        ;WITH LivePLIds AS (
            SELECT DISTINCT MaterialLoadingDetailsPalletLinkId AS PalletLinkId
            FROM [dbo].[MaterialLoadingDetailsPalletLink] WITH (NOLOCK)
            WHERE MaterialLoadingId = @referenceId
            UNION
            SELECT DISTINCT PalletLinkId
            FROM #PLSnap
            WHERE HistoryId = @latestHistId
        ),
        LivePLCompare AS (
            SELECT
                L.PalletLinkId,
                C.MaterialLoadingDetailsPalletLinkId AS C_Pk,
                P.PalletLinkId AS P_Pk,
                C.PalletMasterId AS C_PalId, P.PalletMasterId AS P_PalId,
                C.LocationMasterId AS C_LocId, P.LocationMasterId AS P_LocId,
                ISNULL(C.LodingQty, 0) AS C_Load, ISNULL(P.LodingQty, 0) AS P_Load,
                ISNULL(C.BreakageQty, 0) AS C_Brk, ISNULL(P.BreakageQty, 0) AS P_Brk,
                REPLACE(REPLACE(ISNULL(IM.ItemName, N''Detail #'' + CAST(COALESCE(C.MaterialLoadingDetailsId, P.DetailsId) AS NVARCHAR(20))), ''\'', ''\\''), ''"'', ''\"'') AS ItemNameEsc,
                REPLACE(REPLACE(ISNULL(CPM.PalletName, N''Pallet #'' + CAST(ISNULL(C.PalletMasterId, 0) AS NVARCHAR(20))), ''\'', ''\\''), ''"'', ''\"'') AS C_PalName,
                REPLACE(REPLACE(ISNULL(PPM.PalletName, N''Pallet #'' + CAST(ISNULL(P.PalletMasterId, 0) AS NVARCHAR(20))), ''\'', ''\\''), ''"'', ''\"'') AS P_PalName,
                REPLACE(REPLACE(ISNULL(CLM.LocationName, N''—''), ''\'', ''\\''), ''"'', ''\"'') AS C_LocName,
                REPLACE(REPLACE(ISNULL(PLM.LocationName, N''—''), ''\'', ''\\''), ''"'', ''\"'') AS P_LocName
            FROM LivePLIds L
            LEFT JOIN [dbo].[MaterialLoadingDetailsPalletLink] C WITH (NOLOCK) ON C.MaterialLoadingDetailsPalletLinkId = L.PalletLinkId
            OUTER APPLY (SELECT TOP 1 * FROM #PLSnap WHERE HistoryId = @latestHistId AND PalletLinkId = L.PalletLinkId ORDER BY PkId DESC) P
            OUTER APPLY (SELECT TOP 1 ItemMasterId FROM [dbo].[MaterialLoadingDetails] MLD WITH (NOLOCK) WHERE MLD.MaterialLoadingDetailsId = COALESCE(C.MaterialLoadingDetailsId, P.DetailsId)) LD
            OUTER APPLY (SELECT TOP 1 ItemMasterId FROM [dbo].[MaterialLoadingDetailsHistory] MLDH WITH (NOLOCK) WHERE LD.ItemMasterId IS NULL AND MLDH.MaterialLoadingDetailsId = COALESCE(C.MaterialLoadingDetailsId, P.DetailsId) ORDER BY MLDH.MaterialLoadingDetailsHistoryId DESC) LDH
            LEFT JOIN Munim003..ItemMaster IM WITH (NOLOCK) ON IM.ItemMasterId = COALESCE(LD.ItemMasterId, LDH.ItemMasterId)
            LEFT JOIN [dbo].[PalletMaster] CPM WITH (NOLOCK) ON CPM.PalletMasterId = C.PalletMasterId
            LEFT JOIN [dbo].[PalletMaster] PPM WITH (NOLOCK) ON PPM.PalletMasterId = P.PalletMasterId
            LEFT JOIN [dbo].[LocationMaster] CLM WITH (NOLOCK) ON CLM.LocationMasterId = C.LocationMasterId
            LEFT JOIN [dbo].[LocationMaster] PLM WITH (NOLOCK) ON PLM.LocationMasterId = P.LocationMasterId
        ),
        LivePLFrags AS (
            SELECT
                CASE
                    WHEN P_Pk IS NULL AND C_Pk IS NOT NULL THEN
                        N'',{"field":"Pallet Added ('' + ItemNameEsc + N'')","oldValue":"—","newValue":"'' + C_PalName + N'' | '' + C_LocName + N'' | Qty: '' + CONVERT(NVARCHAR(30), C_Load) + CASE WHEN C_Brk > 0 THEN N'' | Brk: '' + CONVERT(NVARCHAR(30), C_Brk) ELSE N'''' END + N''"}''
                    WHEN C_Pk IS NULL AND P_Pk IS NOT NULL THEN
                        N'',{"field":"Pallet Removed ('' + ItemNameEsc + N'')","oldValue":"'' + P_PalName + N'' | '' + P_LocName + N'' | Qty: '' + CONVERT(NVARCHAR(30), P_Load) + CASE WHEN P_Brk > 0 THEN N'' | Brk: '' + CONVERT(NVARCHAR(30), P_Brk) ELSE N'''' END + N''","newValue":"—"}''
                    WHEN C_Pk IS NOT NULL AND P_Pk IS NOT NULL THEN
                        ISNULL(CASE WHEN ISNULL(C_PalId, 0) <> ISNULL(P_PalId, 0) THEN N'',{"field":"Pallet ('' + ItemNameEsc + N'')","oldValue":"'' + P_PalName + N''","newValue":"'' + C_PalName + N''"}'' END, N'''')
                        + ISNULL(CASE WHEN ISNULL(C_LocId, 0) <> ISNULL(P_LocId, 0) THEN N'',{"field":"Pallet Location ['' + C_PalName + N''] ('' + ItemNameEsc + N'')","oldValue":"'' + P_LocName + N''","newValue":"'' + C_LocName + N''"}'' END, N'''')
                        + ISNULL(CASE WHEN ISNULL(C_Load, 0) <> ISNULL(P_Load, 0) THEN N'',{"field":"Pallet Qty ['' + C_PalName + N''] ('' + ItemNameEsc + N'')","oldValue":"'' + CONVERT(NVARCHAR(30), P_Load) + N''","newValue":"'' + CONVERT(NVARCHAR(30), C_Load) + N''"}'' END, N'''')
                        + ISNULL(CASE WHEN ISNULL(C_Brk, 0) <> ISNULL(P_Brk, 0) THEN N'',{"field":"Pallet Brk Qty ['' + C_PalName + N''] ('' + ItemNameEsc + N'')","oldValue":"'' + CONVERT(NVARCHAR(30), P_Brk) + N''","newValue":"'' + CONVERT(NVARCHAR(30), C_Brk) + N''"}'' END, N'''')
                    ELSE N''''
                END AS Fragment
            FROM LivePLCompare
        )
        UPDATE AT
        SET AT.ChangesJson =
            CASE
                WHEN AT.ChangesJson = N''[]'' THEN N''['' + STUFF(LA.AllFragments, 1, 1, N'''') + N'']''
                ELSE STUFF(AT.ChangesJson, LEN(AT.ChangesJson), 0, LA.AllFragments)
            END
        FROM #AuditTimeline AT
        CROSS JOIN (SELECT STRING_AGG(Fragment, N'''') AS AllFragments FROM LivePLFrags WHERE Fragment <> N'''') LA
        WHERE AT.SourceId = -1 AND LA.AllFragments IS NOT NULL AND LA.AllFragments <> N'''';
    END;

    DROP TABLE IF EXISTS #PLHistSeq;
    DROP TABLE IF EXISTS #PLSnap;
    ';
    END

    -- Return ONLY entries with actual changes (keep CREATED always)
    SET @sql += N'
    DELETE FROM #AuditTimeline
    WHERE ActionType <> ''CREATED''
      AND ActionType <> ''DELETE''
      AND (ChangesJson IS NULL OR ChangesJson = N''[]'');

    SELECT COUNT(1) AS TotalCount FROM #AuditTimeline;

    SELECT
        ActionType,
        Subject,
        EventDateTime,
        PerformedByUserName,
        ActionReason,
        ChangesJson
    FROM #AuditTimeline
    ORDER BY SortSeq DESC, EventDateTime DESC
    OFFSET @offset ROWS FETCH NEXT @pageSize ROWS ONLY;

    DROP TABLE IF EXISTS #AuditTimeline;
    ';

    IF @debugSql = 1
    BEGIN
        SELECT @sql AS GeneratedSql;
        RETURN;
    END

    EXEC sp_executesql
        @sql,
        N'@referenceId BIGINT, @offset INT, @pageSize INT',
        @referenceId = @referenceId,
        @offset = @offset,
        @pageSize = @pageSize;

    SET NOCOUNT OFF;
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'WMS_DataLockGet')
BEGIN
	DROP PROCEDURE WMS_DataLockGet
END
GO

CREATE PROCEDURE [dbo].[WMS_DataLockGet]
(
	@FormId DECIMAL(18, 0) = 0,
	@CompanyMasterId DECIMAL(18, 0) = 0
)
AS
BEGIN
	SET NOCOUNT ON;

	-- Static test data for UI/API testing (replace with Munim003..CategoryWiseDataLock query when ready)
	SELECT
		CAST(0 AS DECIMAL(18, 0)) AS CategoryMasterId,
		'2026-12-20' AS DataLockTillDate
	UNION ALL
	SELECT
		CAST(1 AS DECIMAL(18, 0)) AS CategoryMasterId,
		'2026-12-25' AS DataLockTillDate;
END
GO

-- ===========================================================================
-- Global\WMS_GetMaxDocumentNo.sql (Company + Branch + Category + Year)
-- ===========================================================================
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_GetMaxDocumentNo')
BEGIN
	
	DROP PROCEDURE WMS_GetMaxDocumentNo

END
GO
/*******************************************************************
* PROCEDURE	: WMS_GetMaxDocumentNo 
* PURPOSE	: For gets the user records 
* REMARKS	: 
* CREATED ON: 17.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [WMS_GetMaxDocumentNo]
(
	@tableName VARCHAR(50),
	@companyMasterId NUMERIC(18,0),
	@categoryMasterId NUMERIC(18,0),
	@yearId NUMERIC(18,0),
	@maxNo bigINT OUTPUT,
	@branchGodownMasterId NUMERIC(18,0) = 0
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;  
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED



		DECLARE @sqlString NVARCHAR(max) =''
		DECLARE @params NVARCHAR(MAX) 
	
		IF @categoryMasterId = 0
		BEGIN
			SET @params = '@companyMasterId NUMERIC(18,0),@branchGodownMasterId NUMERIC(18,0),@yearId NUMERIC(18,0),@maxDoc bigINT =0 OUTPUT'

		SET @sqlString = '
		SELECT
		@maxDoc = ISNULL(MAX(DocumentNo), 0) + 1
		FROM '+ @tableName +' WITH (NOLOCK)
		 WHERE  
		CompanyMasterId = @companyMasterId
		AND (@branchGodownMasterId = 0 OR BranchGodownMasterId = @branchGodownMasterId)
		AND YearId = @yearId '

		

		EXECUTE sp_executesql @sqlString, @params , @companyMasterId=@companyMasterId,@branchGodownMasterId=@branchGodownMasterId,@yearId=@yearId, @maxDoc = @maxNo out
		
		END
		ELSE
		BEGIN

		SET @params  = '@companyMasterId NUMERIC(18,0),@branchGodownMasterId NUMERIC(18,0), @categoryMasterId NUMERIC(18,0),@yearId NUMERIC(18,0),@maxDoc bigINT =0 OUTPUT'

		SET @sqlString = '
		SELECT
		@maxDoc = ISNULL(MAX(DocumentNo), 0) + 1
		FROM '+ @tableName +' WITH (NOLOCK)
		 WHERE CategoryMasterId = @categoryMasterId  AND 
		CompanyMasterId = @companyMasterId
		AND (@branchGodownMasterId = 0 OR BranchGodownMasterId = @branchGodownMasterId)
		AND YearId = @yearId '

		

		EXECUTE sp_executesql @sqlString, @params , @companyMasterId=@companyMasterId,@branchGodownMasterId=@branchGodownMasterId,@categoryMasterId=@categoryMasterId,@yearId=@yearId, @maxDoc = @maxNo out
		
	--RETURN @maxNo
		END

	SET NOCOUNT OFF

END
GO

-- =====================================================================
-- Added 01/01/2027: Transaction DetailsGet SPs
-- (Added CompanyName & BranchGodownName LEFT JOINs)
-- =====================================================================

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationTransferDetailsGet')
BEGIN
	DROP PROCEDURE WMS_LocationTransferDetailsGet
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [WMS_LocationTransferDetailsGet]
(
	@locationTransferId NUMERIC(18,0)
)
WITH ENCRYPTION
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	SELECT LT.*,ISNULL(GM.GodownName,'') GodownName,
	ISNULL(CM.CompanyName,'') CompanyName,
	ISNULL(GM1.GodownName,'') BranchGodownName,
	ISNULL(LM1.LocationName,'') ToLocationName,
	ISNULL(LM.LocationName,'') CurrentLocationName,
	ISNULL(PM.PalletName,'') PalletName,LT1.UsedQuantity
	FROM LocationTransfer LT
	LEFT JOIN  Munim003..GodownMaster GM ON LT.GodownMasterId=GM.GodownMasterId
	LEFT JOIN Munim003..CompanyMaster CM ON CM.CompanyMasterId = LT.CompanyMasterId
	LEFT JOIN Munim003..GodownMaster GM1 ON GM1.GodownMasterId = LT.BranchGodownMasterId
	LEFT JOIN LocationMaster LM ON LT.CurrentLocationMasterId = LM.LocationMasterId
	LEFT JOIN LocationMaster LM1 ON LT.ToLocationMasterId = LM1.LocationMasterId
	LEFT JOIN PalletMaster PM ON LT.PalletMasterId = PM.PalletMasterId
	LEFT JOIN  (
		SELECT
		ISNULL(SUM(Quantity),0) - ISNULL(SUM(PendingQuantity),0) AS UsedQuantity
		,LocationTransferId
		FROM LocationTransferDetails
		GROUP BY LocationTransferId
		)LT1
		ON LT1.LocationTransferId = LT.LocationTransferId
	WHERE LT.LocationTransferId = @locationTransferId

	SELECT DISTINCT (PreTable.PendingQuantity + LTD.Quantity) AS PendingQuantity,LTD.*,IM.ItemName ,
	LTD.Quantity - LTD.PendingQuantity AS UsedQuantity,
	LTD.Quantity AS PreQuantity,DM.DivisionName
	FROM LocationTransferDetails LTD
	INNER JOIN Munim003..DivisionMaster DM
	ON LTD.DivisionMasterId = DM.DivisionMasterId
	INNER JOIN	Munim003..ItemMaster IM
	ON LTD.ItemMasterId=IM.ItemMasterId
	LEFT JOIN
	(
		SELECT StockReceiptDetailsId AS DocumentDetailsId,PendingQuantity,'StockReceipt' AS DocumentType
		FROM StockReceiptDetails
		UNION
		SELECT LocationTransferDetailsId AS DocumentDetailsId,PendingQuantity ,'LocationTransfer' AS DocumentType
		FROM LocationTransferDetails
		UNION
		SELECT PalletTransferDetailsId AS DocumentDetailsId,PendingQuantity,'PalletTransfer' AS DocumentType
		FROM PalletTransferDetails
		UNION
		SELECT ItemConvertDetailsId AS DocumentDetailsId,PendingQuantity,'ItemConvert' AS DocumentType
		FROM ItemConvertDetails
	) AS PreTable
	ON PreTable.DocumentDetailsId = LTD.DocumentDetailsId AND PreTable.DocumentType = LTD.DocumentType
	WHERE LocationTransferId = @locationTransferId

	SET NOCOUNT OFF
END
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_PalletTransferDetailsGet')
BEGIN
	DROP PROCEDURE WMS_PalletTransferDetailsGet
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [WMS_PalletTransferDetailsGet]
(
	@palletTransferId NUMERIC(18,0)
)
WITH ENCRYPTION
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	SELECT PT.*,
	ISNULL(CM.CompanyName,'') CompanyName,
	ISNULL(GM1.GodownName,'') BranchGodownName,
	ISNULL(LM.LocationName,'') FromLocationName,ISNULL(LM1.LocationName,'') ToLocationName,
	ISNULL(PM.PalletName,'') FROMPalletName,
	ISNULL(PM1.PalletName,'') ToPalletName,PT1.UsedQuantity
	FROM PalletTransfer PT
	LEFT JOIN Munim003..CompanyMaster CM ON CM.CompanyMasterId = PT.CompanyMasterId
	LEFT JOIN Munim003..GodownMaster GM1 ON GM1.GodownMasterId = PT.BranchGodownMasterId
	LEFT JOIN LocationMaster LM ON PT.FromLocationMasterId = LM.LocationMasterId
	LEFT JOIN LocationMaster LM1 ON PT.ToLocationMasterId = LM1.LocationMasterId
	LEFT JOIN PalletMaster PM ON PT.FROMPalletMasterId = PM.PalletMasterId
	LEFT JOIN PalletMaster PM1 ON PT.ToPalletMasterId = PM1.PalletMasterId
	LEFT JOIN  (
		SELECT
		ISNULL(SUM(Quantity),0) - ISNULL(SUM(PendingQuantity),0) AS UsedQuantity
		,PalletTransferId
		FROM PalletTransferDetails
		GROUP BY PalletTransferId
	)PT1
	ON PT1.PalletTransferId = PT.PalletTransferId
	WHERE PT.PalletTransferId = @palletTransferId

	SELECT
	DISTINCT
	DM.DivisionName,ISNULL((PreTable.PendingQuantity + PTD.Quantity),0) AS PendingQuantity
	,PTD.*
	,IM.ItemName
	,PTD.Quantity - PTD.PendingQuantity AS UsedQuantity
	,PTD.Quantity AS PreQuantity,PreTable.PendingQuantity AS PreDocumentPendingQuantity
	FROM PalletTransferDetails PTD
	INNER JOIN	Munim003..ItemMaster IM
	ON PTD.ItemMasterId=IM.ItemMasterId
	INNER JOIN Munim003..DivisionMaster DM
	ON PTD.DivisionMasterId = DM.DivisionMasterId
	LEFT JOIN
	(
		SELECT StockReceiptDetailsId AS DocumentDetailsId,PendingQuantity,'StockReceipt' AS DocumentType
		FROM StockReceiptDetails
		UNION
		SELECT LocationTransferDetailsId AS DocumentDetailsId,PendingQuantity ,'LocationTransfer' AS DocumentType
		FROM LocationTransferDetails
		UNION
		SELECT PalletTransferDetailsId AS DocumentDetailsId,PendingQuantity,'PalletTransfer' AS DocumentType
		FROM PalletTransferDetails
		UNION
		SELECT ItemConvertDetailsId AS DocumentDetailsId,PendingQuantity,'ItemConvert' AS DocumentType
		FROM ItemConvertDetails
	) AS PreTable
	ON PreTable.DocumentDetailsId = PTD.DocumentDetailsId AND PreTable.DocumentType = PTD.DocumentType
	WHERE PalletTransferId = @palletTransferId

	SET NOCOUNT OFF
END
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertDetailsGet')
BEGIN
	DROP PROCEDURE WMS_ItemConvertDetailsGet
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [WMS_ItemConvertDetailsGet]
(
	@itemConvertId NUMERIC(18,0)
)
WITH ENCRYPTION
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	SELECT IC.*,
	ISNULL(CM.CompanyName,'') CompanyName,
	ISNULL(GM1.GodownName,'') BranchGodownName,
	ISNULL(LM.LocationName,'') FromLocationName,ISNULL(LM1.LocationName,'') ToLocationName,
	ISNULL(PM.PalletName,'') FromPalletName,
	ISNULL(PM1.PalletName,'') ToPalletName,IC1.UsedQuantity
	FROM ItemConvert IC
	LEFT JOIN Munim003..CompanyMaster CM ON CM.CompanyMasterId = IC.CompanyMasterId
	LEFT JOIN Munim003..GodownMaster GM1 ON GM1.GodownMasterId = IC.BranchGodownMasterId
	LEFT JOIN LocationMaster LM ON IC.FromLocationMasterId = LM.LocationMasterId
	LEFT JOIN LocationMaster LM1 ON IC.ToLocationMasterId = LM1.LocationMasterId
	LEFT JOIN PalletMaster PM ON IC.FROMPalletMasterId = PM.PalletMasterId
	LEFT JOIN PalletMaster PM1 ON IC.ToPalletMasterId = PM1.PalletMasterId
	LEFT JOIN
	(
		SELECT
		ISNULL(SUM(Quantity),0) - ISNULL(SUM(PendingQuantity),0) AS UsedQuantity
		,ItemConvertId
		FROM ItemConvertDetails WHERE TransactionType = 'I'
		GROUP BY ItemConvertId
	)IC1
	ON IC1.ItemConvertId = IC.ItemConvertId
	WHERE IC.ItemConvertId = @itemConvertId

	SELECT DISTINCT
	IM.ItemMasterId,
	IM.ItemName,
	ICD.ItemConvertId,
	ICD.PendingQuantity AS ActualPendingQuantity,
	ICD.Unit,ICD.BatchNo,ICD.Quantity,
	ICD.ItemConvertDetailsId,
	ICD.ReferanceBatchDetailsStockId,
	ICD.ReferanceType,
	ICD.DocumentDetailsId,
	ICD.DocumentType,
	ICD.DivisionMasterId,
	DM.DivisionName,
	ICD.Remarks,
	(PreTable.PendingQuantity + ICD.Quantity) AS PendingQuantity,
	PreTable.PendingQuantity AS PreDocumentPendingQuantity,
	IM1.ItemMasterId AS ToItemMasterId,
	IM1.ItemName AS ToItemName,
	ICD2.Quantity - ICD2.PendingQuantity AS UsedQuantity,
	ICD.Quantity AS PreQuantity,
	ICD2.BatchNo AS InwardBatchNo,
	ICD2.Quantity AS InwardQuantity,
	ICD2.Unit AS InwardUnit,
	ISNULL(LM.LocationName,'') LocationName,
	ISNULL(LM1.LocationName,'') ToLocationName,
	ISNULL(PM.PalletName,'') PalletName,
	ISNULL(PM1.PalletName,'') ToPalletName,
	ICD.FromLocationMasterId AS LocationMasterId,
	ICD.ToLocationMasterId,
	ICD.FromPalletMasterId AS PalletMasterId,
	ICD.ToPalletMasterId
	FROM ItemConvert SR With (Nolock)
	INNER JOIN  ItemConvertDetails ICD
	ON SR.ItemConvertId=ICD.ItemConvertId AND ICD.Transactiontype='O'
	INNER JOIN Munim003..DivisionMaster DM
	ON ICD.DivisionMasterId = DM.DivisionMasterId
	LEFT JOIN LocationMaster LM ON ICD.FromLocationMasterId = LM.LocationMasterId
	LEFT JOIN LocationMaster LM1 ON ICD.ToLocationMasterId = LM1.LocationMasterId
	LEFT JOIN PalletMaster PM ON ICD.FromPalletMasterId = PM.PalletMasterId
	LEFT JOIN PalletMaster PM1 ON ICD.ToPalletMasterId = PM1.PalletMasterId
	LEFT JOIN Munim003..ItemMaster IM
	ON ICD.ItemMasterId = IM.ItemMasterId
	LEFT JOIN  ItemConvertDetails ICD2
	ON SR.ItemConvertId=ICD2.ItemConvertId AND ICD2.Transactiontype='I' AND ICD2.ParentItemConvertDetailsId = ICD.ItemConvertDetailsId
	LEFT JOIN Munim003..ItemMaster IM1
	ON ICD2.ItemMasterId = IM1.ItemMasterId
	LEFT JOIN
	(
		SELECT StockReceiptDetailsId AS DocumentDetailsId,PendingQuantity,'StockReceipt' AS DocumentType
		FROM StockReceiptDetails
		UNION
		SELECT LocationTransferDetailsId AS DocumentDetailsId,PendingQuantity ,'LocationTransfer' AS DocumentType
		FROM LocationTransferDetails
		UNION
		SELECT PalletTransferDetailsId AS DocumentDetailsId,PendingQuantity,'PalletTransfer' AS DocumentType
		FROM PalletTransferDetails
		UNION
		SELECT ItemConvertDetailsId AS DocumentDetailsId,PendingQuantity,'ItemConvert' AS DocumentType
		FROM ItemConvertDetails
	) AS PreTable
	ON PreTable.DocumentDetailsId = ICD.DocumentDetailsId AND PreTable.DocumentType = ICD.DocumentType
	WHERE SR.ItemConvertId = @itemConvertId

	SET NOCOUNT OFF
END
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertProdRecAtJobWorkerDetailsGet')
BEGIN
	DROP PROCEDURE WMS_ItemConvertProdRecAtJobWorkerDetailsGet
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [WMS_ItemConvertProdRecAtJobWorkerDetailsGet]
(
	@itemConvertProdRecAtJobWorkerId NUMERIC(18,0)
)
WITH ENCRYPTION
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	SELECT IC.*,
	ISNULL(CM.CompanyName,'') CompanyName,
	ISNULL(GM1.GodownName,'') BranchGodownName,
	ISNULL(LM.LocationName,'') FromLocationName,ISNULL(LM1.LocationName,'') ToLocationName,
	ISNULL(PM.PalletName,'') FromPalletName,
	ISNULL(PM1.PalletName,'') ToPalletName,IC1.UsedQuantity
	FROM ItemConvertProdRecAtJobWorker IC
	LEFT JOIN Munim003..CompanyMaster CM ON CM.CompanyMasterId = IC.CompanyMasterId
	LEFT JOIN Munim003..GodownMaster GM1 ON GM1.GodownMasterId = IC.BranchGodownMasterId
	LEFT JOIN LocationMaster LM ON IC.FromLocationMasterId = LM.LocationMasterId
	LEFT JOIN LocationMaster LM1 ON IC.ToLocationMasterId = LM1.LocationMasterId
	LEFT JOIN PalletMaster PM ON IC.FROMPalletMasterId = PM.PalletMasterId
	LEFT JOIN PalletMaster PM1 ON IC.ToPalletMasterId = PM1.PalletMasterId
	LEFT JOIN
	(
		SELECT
		ISNULL(SUM(Quantity),0) - ISNULL(SUM(PendingQuantity),0) AS UsedQuantity
		,ItemConvertProdRecAtJobWorkerId
		FROM ItemConvertProdRecAtJobWorkerDetails WHERE TransactionType = 'I'
		GROUP BY ItemConvertProdRecAtJobWorkerId
	)IC1
	ON IC1.ItemConvertProdRecAtJobWorkerId = IC.ItemConvertProdRecAtJobWorkerId
	WHERE IC.ItemConvertProdRecAtJobWorkerId = @itemConvertProdRecAtJobWorkerId

	SELECT DISTINCT
	IM.ItemMasterId,
	IM.ItemName,
	ICD.ItemConvertProdRecAtJobWorkerId,
	ICD.PendingQuantity AS ActualPendingQuantity,
	ICD.Unit,ICD.BatchNo,ICD.Quantity,
	ICD.ItemConvertProdRecAtJobWorkerDetailsId,
	ICD.ReferanceBatchDetailsStockId,
	ICD.ReferanceType,
	ICD.DocumentDetailsId,
	ICD.DocumentType,
	ICD.DivisionMasterId,
	DM.DivisionName,
	ICD.Remarks,
	(ISNULL(PreTable.PendingQuantity,0) + ISNULL(ICD.Quantity,0)) AS PendingQuantity,
	ISNULL(PreTable.PendingQuantity,0) AS PreDocumentPendingQuantity,
	IM1.ItemMasterId AS ToItemMasterId,
	IM1.ItemName AS ToItemName,
	ICD2.Quantity - ICD2.PendingQuantity AS UsedQuantity,
	ICD.Quantity AS PreQuantity,
	ICD2.BatchNo AS InwardBatchNo,
	ICD2.Quantity AS InwardQuantity,
	ICD2.Unit AS InwardUnit,
	ISNULL(LM.LocationName,'') LocationName,
	ISNULL(LM1.LocationName,'') ToLocationName,
	ISNULL(PM.PalletName,'') PalletName,
	ISNULL(PM1.PalletName,'') ToPalletName,
	ICD.FromLocationMasterId AS LocationMasterId,
	ICD.ToLocationMasterId,
	ICD.FromPalletMasterId AS PalletMasterId,
	ICD.ToPalletMasterId
	FROM ItemConvertProdRecAtJobWorker SR With (Nolock)
	INNER JOIN  ItemConvertProdRecAtJobWorkerDetails ICD
	ON SR.ItemConvertProdRecAtJobWorkerId=ICD.ItemConvertProdRecAtJobWorkerId AND ICD.Transactiontype='O'
	INNER JOIN Munim003..DivisionMaster DM
	ON ICD.DivisionMasterId = DM.DivisionMasterId
	LEFT JOIN LocationMaster LM ON ICD.FromLocationMasterId = LM.LocationMasterId
	LEFT JOIN LocationMaster LM1 ON ICD.ToLocationMasterId = LM1.LocationMasterId
	LEFT JOIN PalletMaster PM ON ICD.FromPalletMasterId = PM.PalletMasterId
	LEFT JOIN PalletMaster PM1 ON ICD.ToPalletMasterId = PM1.PalletMasterId
	LEFT JOIN Munim003..ItemMaster IM
	ON ICD.ItemMasterId = IM.ItemMasterId
	LEFT JOIN  ItemConvertProdRecAtJobWorkerDetails ICD2
	ON SR.ItemConvertProdRecAtJobWorkerId=ICD2.ItemConvertProdRecAtJobWorkerId AND ICD2.Transactiontype='I' AND ICD2.ParentItemConvertProdRecAtJobWorkerDetailsId = ICD.ItemConvertProdRecAtJobWorkerDetailsId
	LEFT JOIN Munim003..ItemMaster IM1
	ON ICD2.ItemMasterId = IM1.ItemMasterId
	LEFT JOIN
	(
		SELECT StockReceiptDetailsId AS DocumentDetailsId,PendingQuantity,'StockReceipt' AS DocumentType
		FROM StockReceiptDetails
		UNION
		SELECT LocationTransferDetailsId AS DocumentDetailsId,PendingQuantity ,'LocationTransfer' AS DocumentType
		FROM LocationTransferDetails
		UNION
		SELECT PalletTransferDetailsId AS DocumentDetailsId,PendingQuantity,'PalletTransfer' AS DocumentType
		FROM PalletTransferDetails
		UNION
		SELECT ItemConvertProdRecAtJobWorkerDetailsId AS DocumentDetailsId,PendingQuantity,'ItemConvertProdRecAtJobWorker' AS DocumentType
		FROM ItemConvertProdRecAtJobWorkerDetails
	) AS PreTable
	ON PreTable.DocumentDetailsId = ICD.DocumentDetailsId AND PreTable.DocumentType = ICD.DocumentType
	WHERE SR.ItemConvertProdRecAtJobWorkerId = @itemConvertProdRecAtJobWorkerId

	SET NOCOUNT OFF
END
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MaterialLoadingDetailsGet')
BEGIN
	DROP PROCEDURE WMS_MaterialLoadingDetailsGet
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [WMS_MaterialLoadingDetailsGet]
(
	@materialLoadingId NUMERIC(18,0)
)
WITH ENCRYPTION
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @fromDate date,
	@toDate date,
	@docNo VARCHAR(100)

	SELECT DISTINCT ISNULL(SalesAdviceId,0) AS SalesAdviceId,SDC.AdviceNo as DocNo,ML.*,
	ISNULL(CM.CompanyName,'') CompanyName,
	ISNULL(GM1.GodownName,'') BranchGodownName,
	ISNULL(LM.LocationName,'') LocationName,
	ISNULL(SDC.PartyAccountName,'') PartyAccountName
	,SDC.CategoryMasterId
	,ISNULL(SDC.CategoryName,'') AS CategoryName
	FROM MaterialLoading ML
	LEFT JOIN Munim003..CompanyMaster CM ON CM.CompanyMasterId = ML.CompanyMasterId
	LEFT JOIN Munim003..GodownMaster GM1 ON GM1.GodownMasterId = ML.BranchGodownMasterId
	LEFT JOIN LocationMaster LM ON ML.LocationMasterId = LM.LocationMasterId
	LEFT JOIN MaterialLoadingDetails MLD ON ML.MaterialLoadingId = MLD.MaterialLoadingId
	LEFT JOIN
	(
		SELECT DISTINCT S.SalesAdviceId,
		DocumentNo,DocumentDate,S.DivisionMasterId,SalesAdviceDetailsCalculationId,ReferenceId,PendingQuantity
		,AM.AccountName AS PartyAccountName,S.CategoryMasterId,ISNULL(C.CategoryName,'') AS CategoryName,CONVERT(VARCHAR(18),DocumentNo) AS AdviceNo
		FROM  Munim003..SalesAdvice S
		INNER JOIN Munim003..SalesAdviceDetailsCalculation SDC
		ON S.SalesAdviceId = SDC.SalesAdviceId  AND SDC.ReferenceId > 0
		LEFT JOIN Munim003..CategoryMaster C
		ON S.CategoryMasterId = C.CategoryMasterId
		LEFT JOIN Munim003..AccountMaster AM
			ON S.PartyAccountMasterId = AM.AccountMasterId
	)SDC
	ON MLD.SalesAdviceDetailsCalculationId= SDC.SalesAdviceDetailsCalculationId
	WHERE ML.MaterialLoadingId = @materialLoadingId

	SELECT @fromDate = FromDate,@toDate = ToDate,@docNo = DocNo
	FROM MaterialLoading
	WHERE MaterialLoadingId = @materialLoadingId

	SELECT S.SalesAdviceId,SD.SalesAdviceDetailsId,MaterialLoadingId,MaterialLoadingDetailsId,SD.ItemMasterId,LodingQty,BreakageQty,
		SD.Unit,SDC.BatchNo,SDC.SalesAdviceDetailsCalculationId,D.DivisionName,S.DivisionMasterId,ItemName
		,((SDC.Quantity-SDC.CancelledQuantity+ ISNULL(LodingQty,0)) - ISNULL(SavedQty,0))   AS AdviceQty,
		 CategoryName + ' / ' + CONVERT(VARCHAR(18),DocumentNo) AS DocNo,AM.AccountName AS PartyAccountName
		 ,CONVERT(VARCHAR(18),S.DocumentNo) AS AdviceNo,S.CategoryMasterId,SDC.ReferenceId AS ReferanceBatchDetailsStockId,
		REPLACE(SDC.TableName,'BatchDetails','') AS ReferanceType,ShortCloseQty,CASE WHEN ShortCloseQty > 0 THEN 1 ELSE 0 END AS ShortClose
		FROM  Munim003..SalesAdvice S
		INNER JOIN Munim003..SalesAdviceDetails SD
		ON S.SalesAdviceId = SD.SalesAdviceId
		INNER JOIN Munim003..SalesAdviceDetailsCalculation SDC
		ON SD.SalesAdviceDetailsId = SDC.SalesAdviceDetailsId  AND SDC.ReferenceId > 0
		AND DocumentDate<= @toDate AND DocumentDate > = @fromDate AND DocumentNo = @docNo
		LEFT JOIN
		(
			SELECT MaterialLoadingId,MaterialLoadingDetailsId,SalesAdviceDetailsCalculationId,SUM(LodingQty) AS LodingQty , SUM(BreakageQty) AS BreakageQty,ISNULL(ShortCloseQty,0) AS ShortCloseQty
			FROM MaterialLoadingdetails
			WHERE MaterialLoadingId = @materialLoadingId
			GROUP BY MaterialLoadingId,MaterialLoadingDetailsId,SalesAdviceDetailsCalculationId,ShortCloseQty
		) AS ML
		ON SDC.SalesAdviceDetailsCalculationId = ML.SalesAdviceDetailsCalculationId
		LEFT JOIN Munim003..ItemMaster I
		ON SD.ItemMasterId = I.ItemMasterId
		LEFT JOIN Munim003..CategoryMaster C
		ON S.CategoryMasterId = C.CategoryMasterId
		LEFT JOIN Munim003..AccountMaster AM
		ON S.PartyAccountMasterId = AM.AccountMasterId
		LEFT JOIN Munim003..DivisionMaster D
		ON S.DivisionMasterId = D.DivisionMasterId
		LEFT JOIN (
		SELECT SalesAdviceDetailsCalculationId,SUM(LodingQty) AS SavedQty
		FROM MaterialLoadingdetails
		GROUP BY SalesAdviceDetailsCalculationId
		) AS TEMQTY
		ON TEMQTY.SalesAdviceDetailsCalculationId = SDC.SalesAdviceDetailsCalculationId
		WHERE ((SDC.Quantity-SDC.CancelledQuantity+ ISNULL(LodingQty,0)) - ISNULL(SavedQty,0)) > 0

	SELECT MLDPL.*,PalletName,LocationName
	FROM MaterialLoadingDetailsPalletLink MLDPL
	INNER JOIN PalletMaster P
	ON MLDPL.PalletMasterId = P.PalletMasterId
	INNER JOIN LocationMaster L
	ON MLDPL.LocationMasterId = L.LocationMasterId
	WHERE MLDPL.MaterialLoadingId = @materialLoadingId

	SET NOCOUNT OFF
END
GO
GO

/* ================================================================================
   Material Loading SP Updates (01/01/2027)
   - WMS_MunimSalesAdviceCancellationFromMaterialLoading
   - WMS_MaterialLoadingAdviceDetailsDataGet
   - WMS_MaterialLoadingGet
   ================================================================================ */

-- >>>> BEGIN: WMS_MaterialLoadingAdviceDetailsDataGet.sql >>>>
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MaterialLoadingAdviceDetailsDataGet')
BEGIN
	
	DROP PROCEDURE WMS_MaterialLoadingAdviceDetailsDataGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_MaterialLoadingAdviceDetailsDataGet  8058,' ','2023-01-01','2023-07-30',37,'',7290,0,'',10053
* PURPOSE	: For get the MaterialLoading records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_MaterialLoadingAdviceDetailsDataGet]
(
	@accountMasterId NUMERIC(18,0),
	@docNo VARCHAR(100),
	@fromDate DATE='2023-04-01',
	@toDate DATE='2023-04-30',
	@palletMasterId NUMERIC(18,0),
	@batchno VARCHAR(30),
	@itemMasterId NUMERIC(18,0),
	@referanceBatchDetailsStockId NUMERIC(18,0),
	@referanceType VARCHAR(100),
	@materialLoadingId NUMERIC(18,0),
	@materialLoadingDetailsId NUMERIC(18,0),
	@categoryMasterId NUMERIC(18,0)
)
WITH ENCRYPTION
AS

BEGIN
	
	
	SET NOCOUNT ON;
	SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @sqlString NVARCHAR(max) =''
	Declare @PalletName varchar (100)
		
	IF @materialLoadingDetailsId > 0
	BEGIN
		SELECT TOP 1 @fromDate = SA.DocumentDate,@toDate = SA.DocumentDate,@materialLoadingId = MaterialLoadingId  
		FROM Munim003..SalesAdvice sa
		inner join Munim003..salesAdviceDetailsCalculation sdc
		on sa.salesadviceid = sdc.SalesAdviceId
		INNER JOIN MaterialLoadingDetails MLD
		ON SDC.SalesAdviceDetailsCalculationId = MLD.SalesAdviceDetailsCalculationId
		WHERE MLD.MaterialLoadingDetailsId = @materialLoadingDetailsId
	END
	
	Select @PalletName=PalletName From PalletMaster Where PalletMasterId=@palletMasterId
	
	
	IF @batchno = ''
	BEGIN
		SET @batchno = '%'
	END
		
		CREATE TABLE #tmp
		(
			Id INT NOT NULL IDENTITY(1,1),
			ItemMasterId NUMERIC(18,0),
			BatchNo VARCHAR(30),
			PendingQuantity NUMERIC(18,0),
			ReferanceBatchDetailsStockId NUMERIC(18,0),
			ReferanceType VARCHAR(100),
			PalletMasterId NUMERIC(18,0),
			LocationMasterId NUMERIC(18,0),
			PalletName VARCHAR(100),
			LocationName VARCHAR(100),
			DocumentDetailsId NUMERIC(18,0),
			DocumentType VARCHAR(100),
			DivisionMasterId NUMERIC(18,0)
		)

		INSERT INTO #tmp  
		SELECT SRD.ItemMasterId,SRD.BatchNo ,SRD.PendingQuantity 
		AS Quantity
		,SRD.ReferanceBatchDetailsStockId,SRD.ReferanceType,SRD.PalletMasterId,SRD.LocationMasterId,'',''
		,StockReceiptDetailsId,'StockReceipt',SR.DivisionMasterId
		FROM StockReceipt SR
		INNER JOIN StockReceiptDetails SRD
		ON SRD.StockReceiptId = SR.StockReceiptId 
		AND (SRD.PalletMasterId = @palletMasterId or 1=(Case when @palletMasterId=0 then 1 Else 0 End)) AND SRD.PendingQuantity > 0 AND BatchNo LIKE @batchno
		AND ItemMasterId = @itemMasterId --AND ReferanceBatchDetailsStockId = @referanceBatchDetailsStockId AND ReferanceType = @referanceType
		
		INSERT INTO #tmp  
		SELECT LTD.ItemMasterId,
		LTD.BatchNo ,LTD.PendingQuantity 
		AS Quantity
		,LTD.ReferanceBatchDetailsStockId,LTD.ReferanceType,LT.PalletMasterId,LT.ToLocationMasterId,'',''
		,LocationTransferDetailsId,'LocationTransfer',LTD.DivisionMasterId
		FROM LocationTransfer LT
		INNER JOIN LocationTransferDetails LTD
		ON LT.LocationTransferId = LTD.LocationTransferId 		
		AND (LT.PalletMasterId = @palletMasterId or 1=(Case when @palletMasterId=0 then 1 Else 0 End))  AND LTD.PendingQuantity > 0 AND BatchNo LIKE @batchno
		AND ItemMasterId = @itemMasterId --AND ReferanceBatchDetailsStockId = @referanceBatchDetailsStockId AND ReferanceType = @referanceType

		INSERT INTO #tmp  
		SELECT PTD.ItemMasterId,
		PTD.BatchNo,PTD.PendingQuantity 
		AS Quantity
		,PTD.ReferanceBatchDetailsStockId,PTD.ReferanceType,PT.ToPalletMasterId,PT.ToLocationMasterId,'',''
		,PalletTransferDetailsId,'PalletTransfer',PTD.DivisionMasterId
		FROM PalletTransfer PT
		INNER JOIN PalletTransferDetails PTD
		ON PTD.PalletTransferId = PT.PalletTransferId 		
		AND (PT.ToPalletMasterId = @palletMasterId or 1=(Case when @palletMasterId=0 then 1 Else 0 End))  AND PTD.PendingQuantity > 0 AND BatchNo LIKE @batchno
		AND ItemMasterId = @itemMasterId --AND ReferanceBatchDetailsStockId = @referanceBatchDetailsStockId AND ReferanceType = @referanceType

		INSERT INTO #tmp  
		SELECT  ICD.ItemMasterId,ICD.BatchNo,ICD.PendingQuantity  
		AS Quantity,
		ICD.ReferanceBatchDetailsStockId,ICD.ReferanceType,ICD.ToPalletMasterId,ICD.ToLocationMasterId,'',''
		,ItemConvertDetailsId,'ItemConvert',ICD.DivisionMasterId
		FROM ItemConvert IC
		INNER JOIN ItemConvertDetails  ICD 
		ON IC.ItemConvertId = ICD.ItemConvertId
		AND ItemMasterId = @itemMasterId AND PendingQuantity > 0  AND BatchNo LIKE @batchno
		AND (ICD.ToPalletMasterId = @palletMasterId or 1=(Case when @palletMasterId=0 then 1 Else 0 End)) 
		AND ICD.Transactiontype='I'	
		AND ICD.PendingQuantity > 0   
		
		INSERT INTO #tmp
		SELECT SRD.ItemMasterId,SRD.BatchNo ,SRD.PendingQuantity AS Quantity
		,SRD.ReferanceBatchDetailsStockId,SRD.ReferanceType,SRD.PalletMasterId,SRD.LocationMasterId,'',''
		,ProdRecAtJobWorkerDetailsId,'ProdRecAtJobWorker',SR.DivisionMasterId
		FROM ProdRecAtJobWorker SR
		INNER JOIN ProdRecAtJobWorkerDetails SRD
		ON SRD.ProdRecAtJobWorkerId = SR.ProdRecAtJobWorkerId
		AND (SRD.PalletMasterId = @palletMasterId or 1=(Case when @palletMasterId=0 then 1 Else 0 End)) AND SRD.PendingQuantity > 0 AND BatchNo LIKE @batchno
		AND ItemMasterId = @itemMasterId --AND ReferanceBatchDetailsStockId = @referanceBatchDetailsStockId AND ReferanceType = @referanceType
		
		INSERT INTO #tmp
		SELECT ICD.ItemMasterId,ICD.BatchNo,ICD.PendingQuantity AS Quantity,
		ICD.ReferanceBatchDetailsStockId,ICD.ReferanceType,ICD.ToPalletMasterId,ICD.ToLocationMasterId,'',''
		,ItemConvertProdRecAtJobWorkerDetailsId,'ItemConvertProdRecAtJobWorker',ICD.DivisionMasterId
		FROM ItemConvertProdRecAtJobWorker IC
		INNER JOIN ItemConvertProdRecAtJobWorkerDetails ICD on IC.ItemConvertProdRecAtJobWorkerId=ICD.ItemConvertProdRecAtJobWorkerId 
		AND ItemMasterId = @itemMasterId AND PendingQuantity > 0  AND BatchNo LIKE @batchno
		AND (ICD.ToPalletMasterId = @palletMasterId or 1=(Case when @palletMasterId=0 then 1 Else 0 End)) 
		AND ICD.Transactiontype='I'	
		AND ICD.PendingQuantity > 0 


		--SELECT * FROM #tmp
		INSERT INTO #tmp(ItemMasterId,BatchNo,PendingQuantity,ReferanceBatchDetailsStockId,ReferanceType
		,PalletMasterId,LocationMasterId,DocumentDetailsId,DocumentType,DivisionMasterId)  
		SELECT PD.ItemMasterId,PD.BatchNo ,0 AS Quantity
		,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId
		FROM 
		MaterialLoadingDetailsPalletLink P
		INNER JOIN StockReceiptDetails PD
		ON P.DocumentDetailsId = PD.StockReceiptDetailsId 
		AND P.DocumentType = 'StockReceipt'
		AND P.MaterialLoadingId  = @materialLoadingId AND PD.PendingQuantity = 0
		AND PD.ItemMasterId = @itemMasterId
		AND (P.PalletMasterId = @palletMasterId OR @palletMasterId = 0)
		AND PD.BatchNo LIKE @batchno
		GROUP BY PD.ItemMasterId,PD.BatchNo,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId

		--SELECT * FROM #tmp

		INSERT INTO #tmp(ItemMasterId,BatchNo,PendingQuantity,ReferanceBatchDetailsStockId,ReferanceType
		,PalletMasterId,LocationMasterId,DocumentDetailsId,DocumentType,DivisionMasterId)  
		SELECT PD.ItemMasterId,PD.BatchNo ,0 AS Quantity
		,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId
		FROM 
		MaterialLoadingDetailsPalletLink P
		INNER JOIN LocationTransferDetails PD
		ON P.DocumentDetailsId = PD.LocationTransferDetailsId 
		AND P.DocumentType = 'LocationTransfer'
		AND P.MaterialLoadingId  = @materialLoadingId AND PD.PendingQuantity = 0
		AND PD.ItemMasterId = @itemMasterId
		AND (P.PalletMasterId = @palletMasterId OR @palletMasterId = 0)
		AND PD.BatchNo LIKE @batchno
		GROUP BY PD.ItemMasterId,PD.BatchNo,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId

		INSERT INTO #tmp(ItemMasterId,BatchNo,PendingQuantity,ReferanceBatchDetailsStockId,ReferanceType
		,PalletMasterId,LocationMasterId,DocumentDetailsId,DocumentType,DivisionMasterId)    
		SELECT PD.ItemMasterId,PD.BatchNo,0 AS Quantity
		,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId
		FROM 
		MaterialLoadingDetailsPalletLink P
		INNER JOIN PalletTransferDetails PD
		ON P.DocumentDetailsId = PD.PalletTransferDetailsId 
		AND P.DocumentType = 'PalletTransfer'
		AND P.MaterialLoadingId  = @materialLoadingId AND PD.PendingQuantity = 0
		AND PD.ItemMasterId = @itemMasterId
		AND (P.PalletMasterId = @palletMasterId OR @palletMasterId = 0)
		AND PD.BatchNo LIKE @batchno
		GROUP BY PD.ItemMasterId,PD.BatchNo,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId

		INSERT INTO #tmp(ItemMasterId,BatchNo,PendingQuantity,ReferanceBatchDetailsStockId,ReferanceType
		,PalletMasterId,LocationMasterId,DocumentDetailsId,DocumentType,DivisionMasterId)  
		SELECT PD.ItemMasterId,PD.BatchNo,0 AS Quantity
		,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId
		FROM 
		MaterialLoadingDetailsPalletLink P
		INNER JOIN ItemConvertDetails PD
		ON P.DocumentDetailsId = PD.ItemConvertDetailsId 
		AND P.DocumentType = 'ItemConvert'  AND PD.Transactiontype = 'I'
		AND P.MaterialLoadingId  = @materialLoadingId AND PD.PendingQuantity = 0
		AND PD.ItemMasterId = @itemMasterId
		AND (P.PalletMasterId = @palletMasterId OR @palletMasterId = 0)
		AND PD.BatchNo LIKE @batchno
		GROUP BY PD.ItemMasterId,PD.BatchNo,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId

		INSERT INTO #tmp(ItemMasterId,BatchNo,PendingQuantity,ReferanceBatchDetailsStockId,ReferanceType
		,PalletMasterId,LocationMasterId,DocumentDetailsId,DocumentType,DivisionMasterId)  
		SELECT PD.ItemMasterId,PD.BatchNo ,0 AS Quantity
		,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId
		FROM 
		MaterialLoadingDetailsPalletLink P
		INNER JOIN ProdRecAtJobWorkerDetails PD
		ON P.DocumentDetailsId = PD.ProdRecAtJobWorkerDetailsId 
		AND P.DocumentType = 'ProdRecAtJobWorker'
		AND P.MaterialLoadingId  = @materialLoadingId AND PD.PendingQuantity = 0
		AND PD.ItemMasterId = @itemMasterId
		AND (P.PalletMasterId = @palletMasterId OR @palletMasterId = 0)
		AND PD.BatchNo LIKE @batchno
		GROUP BY PD.ItemMasterId,PD.BatchNo,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId


		INSERT INTO #tmp(ItemMasterId,BatchNo,PendingQuantity,ReferanceBatchDetailsStockId,ReferanceType
		,PalletMasterId,LocationMasterId,DocumentDetailsId,DocumentType,DivisionMasterId)  
		SELECT PD.ItemMasterId,PD.BatchNo,0 AS Quantity
		,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId
		FROM 
		MaterialLoadingDetailsPalletLink P
		INNER JOIN ItemConvertProdRecAtJobWorkerDetails PD
		ON P.DocumentDetailsId = PD.ItemConvertProdRecAtJobWorkerDetailsId 
		AND P.DocumentType = 'ItemConvertProdRecAtJobWorker'  AND PD.Transactiontype = 'I'
		AND P.MaterialLoadingId  = @materialLoadingId AND PD.PendingQuantity = 0
		AND PD.ItemMasterId = @itemMasterId
		AND (P.PalletMasterId = @palletMasterId OR @palletMasterId = 0)
		AND PD.BatchNo LIKE @batchno
		GROUP BY PD.ItemMasterId,PD.BatchNo,P.ReferanceBatchDetailsStockId,P.ReferanceType,P.PalletMasterId,P.LocationMasterId
		,P.DocumentDetailsId,P.DocumentType,PD.DivisionMasterId

		--SELECT * FROM #tmp

		UPDATE #tmp SET 
		PalletName = T2.PalletName,
		LocationName =	T2.LocationName
		FROM #tmp T1
		INNER JOIN(
		SELECT P.PalletName,L.LocationName,Id FROM #tmp T 
		LEFT JOIN PalletMaster P
		ON T.PalletMasterId = P.PalletMasterId
		LEFT JOIN LocationMaster L
		ON T.LocationMasterId = L.LocationMasterId
		) AS T2
		ON T1.Id = t2.Id
	
		SET @sqlString = 		
		'SELECT
		S.SalesAdviceId,
		SD.SalesAdviceDetailsId,
		SDC.SalesAdviceDetailsCalculationId,		
		CategoryName + '' / '' + CONVERT(VARCHAR(18),S.DocumentNo) AS AdviceNo,
		CONVERT(VARCHAR,S.DocumentDate, 105) AS AdviceDate,
		I.ItemCode + '' - '' + I.ItemName AS ItemName,
		SD.ItemMasterId,
		SDC.BatchNo,
		CURDOC.TotalDocQty - (ISNULL(MLDPL.LodingQty,0) + ISNULL(MLDPL.BreakageQty,0)) AS AllotedQty,
		T.PendingQuantity + CURDOC.TotalDocQty AS PendingQty, -----wms pending	
		CASE WHEN '+ CONVERT(VARCHAR(18),@materialLoadingDetailsId) +' > 0 
			THEN ((SDC.Quantity-SDC.CancelledQuantity)- ISNULL(TEMQTY.SavedLoadingQty,0) + ISNULL(TEMQTY.CurrDocSavedLoadingQty,0)) 
			WHEN '+ CONVERT(VARCHAR(18),@materialLoadingId) +' > 0 
			THEN ((SDC.Quantity-SDC.CancelledQuantity)- ISNULL(TEMQTY.SavedLoadingQty,0) + ISNULL(TEMQTY.CurrDocSavedQty,0)) 		
			ELSE (SDC.Quantity-SDC.CancelledQuantity)- ISNULL(TEMQTY.SavedLoadingQty,0) 
		END AS AdviceQty, -----munim pending
		CASE WHEN SDC.SalesAdviceDetailsCalculationId = ISNULL(MLDPL.SalesAdviceDetailsCalculationId,0) AND '+ CONVERT(VARCHAR(18),@materialLoadingId) +' > 0
			THEN ISNULL(MLDPL.LodingQty,0)
			ELSE 0 END AS LodingQty,
		CASE WHEN SDC.SalesAdviceDetailsCalculationId = ISNULL(MLDPL.SalesAdviceDetailsCalculationId,0) AND '+ CONVERT(VARCHAR(18),@materialLoadingId) +' > 0
			THEN ISNULL(MLDPL.BreakageQty,0) 
			ELSE 0 END AS BreakageQty,
		CASE WHEN T.PendingQuantity < SDC.PendingQuantity THEN T.PendingQuantity ELSE ((SDC.Quantity-SDC.CancelledQuantity) - ISNULL(TEMQTY.SavedLoadingQty,0)) END AS ValidQty,-- NOT USED
		T.PalletName,
		T.LocationName,
		T.PalletMasterId,
		T.LocationMasterId,
		T.DocumentDetailsId,
		T.DocumentType,
		T.DivisionMasterId, 
		REPLACE(SDC.TableName,''BatchDetails'','''') AS ReferanceType,
		SDC.ReferenceId AS ReferanceBatchDetailsStockId,
		ISNULL(MLDPL.MaterialLoadingDetailsPalletLinkId,0) AS MaterialLoadingDetailsPalletLinkId,
		ISNULL(MLDPL.MaterialLoadingDetailsId,0) AS MaterialLoadingDetailsId,
		ISNULL(MLDPL.MaterialLoadingId,0) AS MaterialLoadingId,
		(ISNULL(MLDPL.LodingQty,0) + ISNULL(MLDPL.BreakageQty,0) ) AS PreQuantity
		FROM Munim003..SalesAdvice S
		INNER JOIN  Munim003..SalesAdviceDetails SD
		ON S.SalesAdviceId = SD.SalesAdviceId'
		IF @accountMasterId > 0
		BEGIN
			SET @sqlString =  @sqlString + ' AND PartyAccountMasterId = ' + CONVERT(VARCHAR(18),@accountMasterId) + ''
		END
		IF LEN(@docNo) > 0
		BEGIN
			SET @sqlString =  @sqlString + ' AND DocumentNo = ''' + @docNo + ''''
		END
		IF @categoryMasterId > 0
		BEGIN
			SET @sqlString =  @sqlString + ' AND S.CategoryMasterId = ' + CONVERT(VARCHAR(18),@categoryMasterId) + ''
		END
		SET @sqlString =  @sqlString + '
		AND S.DocumentDate >=''' + CONVERT(VARCHAR(18),@Fromdate) + ''' 
		AND S.DocumentDate <=''' + CONVERT(VARCHAR(18),@todate) + '''
		AND ItemMasterId = '+ CONVERT(VARCHAR(18),@itemMasterId) +'		
		INNER JOIN Munim003..SalesAdviceDetailsCalculation SDC
		ON SD.SalesAdviceDetailsId = SDC.SalesAdviceDetailsId 
		LEFT JOIN (
					SELECT 
					 SalesAdviceDetailsCalculationId
					,SUM(LodingQty + BreakageQty) AS SavedQty
					,SUM(LodingQty) as SavedLoadingQty
					,SUM(CASE WHEN MaterialLoadingId='+ CONVERT(VARCHAR(18),@materialLoadingId) +' THEN (LodingQty) ELSE 0 END) AS CurrDocSavedQty
					,SUM(CASE WHEN MaterialLoadingdetailsId='+ CONVERT(VARCHAR(18),@materialLoadingDetailsId) +' THEN LodingQty ELSE 0 END) AS CurrDocSavedLoadingQty
					FROM MaterialLoadingdetails					 
					GROUP BY SalesAdviceDetailsCalculationId
				  ) AS TEMQTY ON TEMQTY.SalesAdviceDetailsCalculationId = SDC.SalesAdviceDetailsCalculationId 
		AND SDC.ReferenceId > 0 --AND SDC.PendingQuantity > 0
		INNER JOIN #tmp T ON SDC.ReferenceId = T.ReferanceBatchDetailsStockId 
		AND REPLACE(SDC.TableName,''BatchDetails'','''') COLLATE DATABASE_DEFAULT = T.ReferanceType COLLATE DATABASE_DEFAULT
		--ON SD.ItemMasterId = T.ItemMasterId AND T.BatchNo = SDC.BatchNo
		OUTER APPLY (
			SELECT ISNULL(SUM(ISNULL(LodingQty,0) + ISNULL(BreakageQty,0)), 0) AS TotalDocQty
			FROM MaterialLoadingDetailsPalletLink
			WHERE DocumentDetailsId = T.DocumentDetailsId
			AND DocumentType COLLATE DATABASE_DEFAULT = T.DocumentType COLLATE DATABASE_DEFAULT
			AND MaterialLoadingId = '+ CONVERT(VARCHAR(18),@materialLoadingId) +'
		) AS CURDOC
		LEFT JOIN(
			SELECT 
				MAX(MLDPL.MaterialLoadingDetailsPalletLinkId) AS MaterialLoadingDetailsPalletLinkId,
				MAX(MLDPL.MaterialLoadingDetailsId) AS MaterialLoadingDetailsId,
				MAX(MLDPL.MaterialLoadingId) AS MaterialLoadingId,
				MLD.SalesAdviceDetailsCalculationId,
				MLDPL.DocumentDetailsId,
				MLDPL.DocumentType,
				SUM(ISNULL(MLDPL.LodingQty,0)) AS LodingQty,
				SUM(ISNULL(MLDPL.BreakageQty,0)) AS BreakageQty
				FROM MaterialLoadingDetails MLD
				INNER JOIN MaterialLoadingDetailsPalletLink MLDPL
				ON MLD.MaterialLoadingDetailsId = MLDPL.MaterialLoadingDetailsId
				WHERE MLD.MaterialLoadingId='+ CONVERT(VARCHAR(18),@materialLoadingId) +'
				GROUP BY MLD.SalesAdviceDetailsCalculationId, MLDPL.DocumentDetailsId, MLDPL.DocumentType
		) AS MLDPL
		ON MLDPL.SalesAdviceDetailsCalculationId = SDC.SalesAdviceDetailsCalculationId 
		AND MLDPL.DocumentDetailsId = T.DocumentDetailsId 
		AND MLDPL.DocumentType COLLATE DATABASE_DEFAULT = T.DocumentType COLLATE DATABASE_DEFAULT				
		LEFT JOIN Munim003..CategoryMaster C
		ON S.CategoryMasterId = C.CategoryMasterId
		LEFT JOIN Munim003..DivisionMaster D
		ON S.DivisionMasterId = D.DivisionMasterId
		LEFT JOIN Munim003..ItemMaster I
		ON SD.ItemMasterId = I.ItemMasterId
		WHERE '
		IF @materialLoadingDetailsId > 0
		BEGIN
			SET @sqlString =  @sqlString + ' ((SDC.Quantity-SDC.CancelledQuantity)- ISNULL(TEMQTY.SavedLoadingQty,0) + ISNULL(TEMQTY.CurrDocSavedLoadingQty,0))  > 0 ' 
		END
		ELSE IF  @materialLoadingId > 0
		BEGIN
			SET @sqlString =  @sqlString + ' ((SDC.Quantity-SDC.CancelledQuantity)- ISNULL(TEMQTY.SavedLoadingQty,0) + ISNULL(TEMQTY.CurrDocSavedQty,0))  > 0 ' 
		END
		ELSE 
		BEGIN
			SET @sqlString =  @sqlString + ' ((SDC.Quantity-SDC.CancelledQuantity)- ISNULL(TEMQTY.SavedLoadingQty,0)) > 0 ' 
		END
		SET @sqlString =  @sqlString + ' ORDER BY SDC.SalesAdviceDetailsCalculationId'
		



	
		--PRINT (substring (@sqlString,1,4000))
		--PRINT (substring (@sqlString,4001,8000))
		EXEC (@sqlString)
	

	SET NOCOUNT OFF
	SET XACT_ABORT OFF

END
GO
-- <<<< END: WMS_MaterialLoadingAdviceDetailsDataGet.sql <<<<

-- >>>> BEGIN: WMS_MaterialLoadingGet.sql >>>>
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MaterialLoadingGet')
BEGIN
	
	DROP PROCEDURE WMS_MaterialLoadingGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_MaterialLoadingGet
* PURPOSE	: For get the MaterialLoading records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_MaterialLoadingGet]
(
	@Fromdate date='2021-04-01',
	@todate date='2023-12-30',
	@palletMasterId NUMERIC(18,0)=0,
	@locationMasterId NUMERIC(18,0)=0,
	@partyAccountMasterId NUMERIC(18,0)=0,
	@companyMasterId NUMERIC(18,0)=0,
	@branchGodownMasterId NUMERIC(18,0)=0,
	@PageNumber INT = NULL,
	@PageSize INT = NULL,
	@SearchText NVARCHAR(100) = NULL,
	@SortColumn VARCHAR(50) = 'DocumentDate',
	@SortDirection VARCHAR(4) = 'DESC',
	@TotalRecords INT = 0 OUTPUT
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF @PageNumber IS NOT NULL AND @PageSize IS NOT NULL
	BEGIN
		IF @PageNumber < 1 SET @PageNumber = 1;
		IF @PageSize < 1 SET @PageSize = 25;
		IF @PageSize > 200 SET @PageSize = 200;

		DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
		DECLARE @SearchPattern NVARCHAR(102) = CASE WHEN NULLIF(LTRIM(RTRIM(@SearchText)), '') IS NOT NULL
													THEN '%' + LTRIM(RTRIM(@SearchText)) + '%'
													ELSE NULL END;

		CREATE TABLE #PageHeaders
		(
			MaterialLoadingId    NUMERIC(18,0) PRIMARY KEY,
			DocumentNo           INT,
			DocumentDate         DATE,
			BranchGodownMasterId NUMERIC(18,0),
			PartyAccountMasterId NUMERIC(18,0),
			TotalCount           INT
		);

		SELECT
			SR.MaterialLoadingId,
			SR.DocumentNo,
			SR.DocumentDate,
			SR.BranchGodownMasterId,
			SR.PartyAccountMasterId,
			ISNULL(GM.GodownName, '') AS BranchName,
			ISNULL(AM.AccountName, '') AS AccountName
		INTO #Filtered
		FROM dbo.MaterialLoading SR WITH (NOLOCK)
		LEFT JOIN Munim003..GodownMaster GM  WITH (NOLOCK) ON SR.BranchGodownMasterId = GM.GodownMasterId
		LEFT JOIN Munim003..AccountMaster AM WITH (NOLOCK) ON SR.PartyAccountMasterId = AM.AccountMasterId
		WHERE SR.CompanyMasterId      = @companyMasterId
		  AND SR.BranchGodownMasterId = @branchGodownMasterId
		  AND (@Fromdate IS NULL OR SR.DocumentDate >= @Fromdate)
		  AND (@todate   IS NULL OR SR.DocumentDate <= @todate)
		  AND (@partyAccountMasterId = 0 OR SR.PartyAccountMasterId = @partyAccountMasterId)
		  AND (@SearchPattern IS NULL OR (
				CAST(SR.DocumentNo AS NVARCHAR(20)) LIKE @SearchPattern
			 OR GM.GodownName  LIKE @SearchPattern
			 OR AM.AccountName LIKE @SearchPattern
			 OR EXISTS (
					SELECT 1
					FROM dbo.MaterialLoadingDetails MLD WITH (NOLOCK)
					INNER JOIN Munim003..SalesAdviceDetailsCalculation SDC WITH (NOLOCK) ON SDC.SalesAdviceDetailsCalculationId = MLD.SalesAdviceDetailsCalculationId
					INNER JOIN Munim003..SalesAdviceDetails SD WITH (NOLOCK) ON SD.SalesAdviceDetailsId = SDC.SalesAdviceDetailsId
					INNER JOIN Munim003..SalesAdvice S WITH (NOLOCK) ON S.SalesAdviceId = SD.SalesAdviceId
					LEFT JOIN Munim003..CategoryMaster C WITH (NOLOCK) ON C.CategoryMasterId = S.CategoryMasterId
					LEFT JOIN Munim003..AccountMaster AM2 WITH (NOLOCK) ON AM2.AccountMasterId = S.PartyAccountMasterId
					WHERE MLD.MaterialLoadingId = SR.MaterialLoadingId
					  AND (
							(ISNULL(C.CategoryName, '') + ' / ' + CONVERT(VARCHAR(18), S.DocumentNo)) LIKE @SearchPattern
						 OR AM2.AccountName LIKE @SearchPattern
					  )
			 )
		  ))
		OPTION (RECOMPILE);

		SELECT @TotalRecords = COUNT(1) FROM #Filtered;

		IF @SortColumn IN ('TotalAdviceQty', 'TotalLodingQty', 'TotalBreakageQty', 'AdviceNo', 'AdviceDate', 'DivisionName')
		BEGIN
			INSERT INTO #PageHeaders
			SELECT
				F.MaterialLoadingId, F.DocumentNo, F.DocumentDate,
				F.BranchGodownMasterId, F.PartyAccountMasterId, @TotalRecords
			FROM #Filtered F
			LEFT JOIN (
				SELECT
					MLD.MaterialLoadingId,
					ISNULL(SUM(MLD.LodingQty), 0)   AS TotalLodingQty,
					ISNULL(SUM(MLD.BreakageQty), 0) AS TotalBreakageQty,
					MAX(C.CategoryName + ' / ' + CONVERT(VARCHAR(18), S.DocumentNo)) AS AdviceNo,
					MAX(S.DocumentDate)             AS AdviceDate,
					MAX(DM.DivisionName)            AS DivisionName
				FROM dbo.MaterialLoadingDetails MLD WITH (NOLOCK)
				INNER JOIN #Filtered F2 ON F2.MaterialLoadingId = MLD.MaterialLoadingId
				LEFT JOIN Munim003..DivisionMaster DM WITH (NOLOCK) ON DM.DivisionMasterId = MLD.DivisionMasterId
				LEFT JOIN Munim003..SalesAdviceDetailsCalculation SDC WITH (NOLOCK) ON SDC.SalesAdviceDetailsCalculationId = MLD.SalesAdviceDetailsCalculationId
				LEFT JOIN Munim003..SalesAdviceDetails SD WITH (NOLOCK) ON SD.SalesAdviceDetailsId = SDC.SalesAdviceDetailsId
				LEFT JOIN Munim003..SalesAdvice S WITH (NOLOCK) ON S.SalesAdviceId = SD.SalesAdviceId
				LEFT JOIN Munim003..CategoryMaster C WITH (NOLOCK) ON C.CategoryMasterId = S.CategoryMasterId
				GROUP BY MLD.MaterialLoadingId
			) Q ON Q.MaterialLoadingId = F.MaterialLoadingId
			ORDER BY
				CASE WHEN @SortColumn IN ('TotalAdviceQty', 'TotalLodingQty') AND @SortDirection = 'ASC'  THEN ISNULL(Q.TotalLodingQty, 0)   END ASC,
				CASE WHEN @SortColumn IN ('TotalAdviceQty', 'TotalLodingQty') AND @SortDirection = 'DESC' THEN ISNULL(Q.TotalLodingQty, 0)   END DESC,
				CASE WHEN @SortColumn = 'TotalBreakageQty'                    AND @SortDirection = 'ASC'  THEN ISNULL(Q.TotalBreakageQty, 0) END ASC,
				CASE WHEN @SortColumn = 'TotalBreakageQty'                    AND @SortDirection = 'DESC' THEN ISNULL(Q.TotalBreakageQty, 0) END DESC,
				CASE WHEN @SortColumn = 'AdviceNo'                            AND @SortDirection = 'ASC'  THEN ISNULL(Q.AdviceNo, '')        END ASC,
				CASE WHEN @SortColumn = 'AdviceNo'                            AND @SortDirection = 'DESC' THEN ISNULL(Q.AdviceNo, '')        END DESC,
				CASE WHEN @SortColumn = 'AdviceDate'                          AND @SortDirection = 'ASC'  THEN Q.AdviceDate                  END ASC,
				CASE WHEN @SortColumn = 'AdviceDate'                          AND @SortDirection = 'DESC' THEN Q.AdviceDate                  END DESC,
				CASE WHEN @SortColumn = 'DivisionName'                        AND @SortDirection = 'ASC'  THEN ISNULL(Q.DivisionName, '')    END ASC,
				CASE WHEN @SortColumn = 'DivisionName'                        AND @SortDirection = 'DESC' THEN ISNULL(Q.DivisionName, '')    END DESC,
				F.MaterialLoadingId DESC
			OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE);
		END
		ELSE
		BEGIN
			INSERT INTO #PageHeaders
			SELECT
				MaterialLoadingId, DocumentNo, DocumentDate,
				BranchGodownMasterId, PartyAccountMasterId, @TotalRecords
			FROM #Filtered
			ORDER BY
				CASE WHEN @SortColumn = 'DocumentNo'   AND @SortDirection = 'ASC'  THEN DocumentNo END ASC,
				CASE WHEN @SortColumn = 'DocumentNo'   AND @SortDirection = 'DESC' THEN DocumentNo END DESC,
				CASE WHEN @SortColumn = 'DocumentDate' AND @SortDirection = 'ASC'  THEN DocumentDate END ASC,
				CASE WHEN @SortColumn = 'DocumentDate' AND @SortDirection = 'DESC' THEN DocumentDate END DESC,
				CASE WHEN @SortColumn = 'BranchName'   AND @SortDirection = 'ASC'  THEN BranchName END ASC,
				CASE WHEN @SortColumn = 'BranchName'   AND @SortDirection = 'DESC' THEN BranchName END DESC,
				CASE WHEN @SortColumn = 'AccountName'  AND @SortDirection = 'ASC'  THEN AccountName END ASC,
				CASE WHEN @SortColumn = 'AccountName'  AND @SortDirection = 'DESC' THEN AccountName END DESC,
				MaterialLoadingId DESC
			OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE);
		END

		SELECT
			PH.MaterialLoadingId,
			SR1.CustomerName AS Accountname,
			PH.DocumentNo,
			CONVERT(VARCHAR(10), PH.DocumentDate, 105) AS DocumentDate,
			SR1.AdviceNo,
			SR1.AdviceDate,
			ISNULL(SR1.UsedQuantity, 0)     AS UsedQuantity,
			ISNULL(SR1.TotalLodingQty, 0)   AS TotalAdviceQty,
			ISNULL(SR1.TotalLodingQty, 0)   AS TotalLodingQty,
			ISNULL(SR1.TotalBreakageQty, 0) AS TotalBreakageQty,
			GM.GodownName AS BranchName,
			DM.DivisionName
		FROM #PageHeaders PH
		LEFT JOIN Munim003..GodownMaster GM WITH (NOLOCK) ON PH.BranchGodownMasterId = GM.GodownMasterId
		LEFT JOIN
		(
			SELECT
				MLD.MaterialLoadingId,
				ISNULL(SUM(MLD.LodingQty), 0)   AS TotalLodingQty,
				ISNULL(SUM(MLD.BreakageQty), 0) AS TotalBreakageQty,
				ISNULL(SUM(Tmp.AdviceQty), 0)   AS TotalAdviceQty,
				MAX(Tmp.AdviceNo)               AS AdviceNo,
				MAX(Tmp.AdviceDate)             AS AdviceDate,
				MAX(Tmp.RawAdviceDate)          AS RawAdviceDate,
				MAX(MLD.DivisionMasterId)       AS DivisionMasterId,
				SUM(CASE WHEN Tmp.ReferenceId = mld1.ReferanceBatchDetailsStockId AND Tmp.PendingQuantity > 0 THEN 0 ELSE MLD.LodingQty END) AS UsedQuantity,
				MAX(Tmp.CustomerName)           AS CustomerName
			FROM dbo.MaterialLoadingDetails MLD WITH (NOLOCK)
			INNER JOIN #PageHeaders P ON P.MaterialLoadingId = MLD.MaterialLoadingId
			LEFT JOIN (
				SELECT DISTINCT ReferanceBatchDetailsStockId, MaterialLoadingDetailsId
				FROM dbo.MaterialLoadingDetailsPalletLink WITH (NOLOCK)
			) mld1 ON MLD.MaterialLoadingDetailsId = mld1.MaterialLoadingDetailsId
			LEFT JOIN
			(
				SELECT
					C.CategoryName + ' / ' + CONVERT(VARCHAR(18), S.DocumentNo) AS AdviceNo,
					CONVERT(VARCHAR(10), S.DocumentDate, 105) AS AdviceDate,
					S.DocumentDate AS RawAdviceDate,
					SDC.SalesAdviceDetailsCalculationId,
					SDC.ReferenceId,
					am.AccountName AS CustomerName,
					(SDC.Quantity + SDC.CancelledQuantity) AS AdviceQty,
					SDC.PendingQuantity
				FROM Munim003..SalesAdvice S WITH (NOLOCK)
				INNER JOIN Munim003..SalesAdviceDetails SD WITH (NOLOCK) ON S.SalesAdviceId = SD.SalesAdviceId
				INNER JOIN Munim003..SalesAdviceDetailsCalculation SDC WITH (NOLOCK) ON SD.SalesAdviceDetailsId = SDC.SalesAdviceDetailsId
				LEFT JOIN Munim003..CategoryMaster C WITH (NOLOCK) ON S.CategoryMasterId = C.CategoryMasterId
				LEFT JOIN Munim003..AccountMaster am WITH (NOLOCK) ON S.PartyAccountMasterId = am.AccountMasterId
			) AS Tmp ON Tmp.SalesAdviceDetailsCalculationId = MLD.SalesAdviceDetailsCalculationId
			GROUP BY MLD.MaterialLoadingId
		) SR1 ON SR1.MaterialLoadingId = PH.MaterialLoadingId
		LEFT JOIN Munim003..DivisionMaster DM WITH (NOLOCK) ON SR1.DivisionMasterId = DM.DivisionMasterId
		ORDER BY
			CASE WHEN @SortColumn = 'DocumentNo'                          AND @SortDirection = 'ASC'  THEN PH.DocumentNo END ASC,
			CASE WHEN @SortColumn = 'DocumentNo'                          AND @SortDirection = 'DESC' THEN PH.DocumentNo END DESC,
			CASE WHEN @SortColumn = 'DocumentDate'                        AND @SortDirection = 'ASC'  THEN PH.DocumentDate END ASC,
			CASE WHEN @SortColumn = 'DocumentDate'                        AND @SortDirection = 'DESC' THEN PH.DocumentDate END DESC,
			CASE WHEN @SortColumn = 'AdviceNo'                            AND @SortDirection = 'ASC'  THEN SR1.AdviceNo END ASC,
			CASE WHEN @SortColumn = 'AdviceNo'                            AND @SortDirection = 'DESC' THEN SR1.AdviceNo END DESC,
			CASE WHEN @SortColumn = 'AdviceDate'                          AND @SortDirection = 'ASC'  THEN SR1.RawAdviceDate END ASC,
			CASE WHEN @SortColumn = 'AdviceDate'                          AND @SortDirection = 'DESC' THEN SR1.RawAdviceDate END DESC,
			CASE WHEN @SortColumn = 'BranchName'                          AND @SortDirection = 'ASC'  THEN GM.GodownName END ASC,
			CASE WHEN @SortColumn = 'BranchName'                          AND @SortDirection = 'DESC' THEN GM.GodownName END DESC,
			CASE WHEN @SortColumn = 'DivisionName'                        AND @SortDirection = 'ASC'  THEN DM.DivisionName END ASC,
			CASE WHEN @SortColumn = 'DivisionName'                        AND @SortDirection = 'DESC' THEN DM.DivisionName END DESC,
			CASE WHEN @SortColumn = 'AccountName'                         AND @SortDirection = 'ASC'  THEN SR1.CustomerName END ASC,
			CASE WHEN @SortColumn = 'AccountName'                         AND @SortDirection = 'DESC' THEN SR1.CustomerName END DESC,
			CASE WHEN @SortColumn IN ('TotalAdviceQty', 'TotalLodingQty') AND @SortDirection = 'ASC'  THEN ISNULL(SR1.TotalLodingQty, 0) END ASC,
			CASE WHEN @SortColumn IN ('TotalAdviceQty', 'TotalLodingQty') AND @SortDirection = 'DESC' THEN ISNULL(SR1.TotalLodingQty, 0) END DESC,
			CASE WHEN @SortColumn = 'TotalBreakageQty'                    AND @SortDirection = 'ASC'  THEN ISNULL(SR1.TotalBreakageQty, 0) END ASC,
			CASE WHEN @SortColumn = 'TotalBreakageQty'                    AND @SortDirection = 'DESC' THEN ISNULL(SR1.TotalBreakageQty, 0) END DESC,
			PH.MaterialLoadingId DESC;

		SELECT
			ISNULL(SUM(MLD.LodingQty), 0)   AS totalAdviceQty,
			ISNULL(SUM(MLD.LodingQty), 0)   AS totalLodingQty,
			ISNULL(SUM(MLD.BreakageQty), 0) AS totalBreakageQty
		FROM dbo.MaterialLoadingDetails MLD WITH (NOLOCK)
		INNER JOIN #Filtered F ON F.MaterialLoadingId = MLD.MaterialLoadingId;

		DROP TABLE #Filtered;
		DROP TABLE #PageHeaders;
		SET NOCOUNT OFF;
		RETURN;
	END

	DECLARE @sqlString NVARCHAR(max) =''

	SET @sqlString = '
		SELECT 
		SR.MaterialLoadingId
		--,AM.AccountName
		,sr1.customername as Accountname
		,SR.DocumentNo
		,CONVERT(VARCHAR,SR.DocumentDate, 105) AS DocumentDate
		,AdviceNo
		,AdviceDate
		,Usedquantity AS UsedQuantity
		,TotalLodingQty AS TotalAdviceQty
		,TotalLodingQty
		,TotalBreakageQty
		,GM.GodownName AS BranchName
		,DM.DivisionName
		FROM MaterialLoading SR With (Nolock)
		LEFT JOIN Munim003..GodownMaster GM
		ON  SR.BranchGodownMasterId = GM.GodownMasterId
		LEFT JOIN  ( 
		SELECT  
		ISNULL(SUM(LodingQty),0) AS TotalLodingQty, ISNULL(SUM(BreakageQty),0) AS TotalBreakageQty
		, ISNULL(SUM(AdviceQty),0) AS TotalAdviceQty
		,MaterialLoadingId,MAX(TMP.AdviceNo) AS AdviceNo,MAX(TMP.AdviceDate) AS AdviceDate,MAX(DivisionMasterId) AS DivisionMasterId
		, sum(case when tmp.ReferenceId=mld1.ReferanceBatchDetailsStockId and pendingQuantity>0  then 0 else LodingQty end) as UsedQuantity
		,max(tmp.CustomerName) as CustomerName
		FROM MaterialLoadingDetails MLD
		left join (select distinct ReferanceBatchDetailsStockId,MaterialLoadingDetailsId from MaterialLoadingDetailsPalletLink )mld1 on mld.MaterialLoadingDetailsId=mld1.MaterialLoadingDetailsId
		LEFT JOIN
		(
			SELECT CategoryName + '' / '' + CONVERT(VARCHAR(18),DocumentNo) AS AdviceNo,
			CONVERT(VARCHAR,DocumentDate, 105) AS AdviceDate,SalesAdviceDetailsCalculationId,sdc.ReferenceId
			,am.accountname as CustomerName
			,(SDC.Quantity+SDC.CancelledQuantity) AS AdviceQty
			,(sdc.pendingQuantity)pendingQuantity
			FROM Munim003..SalesAdvice S
			INNER JOIN  Munim003..SalesAdviceDetails SD
			ON S.SalesAdviceId = SD.SalesAdviceId
			INNER JOIN Munim003..SalesAdviceDetailsCalculation SDC
			ON SD.SalesAdviceDetailsId = SDC.SalesAdviceDetailsId 
			LEFT JOIN Munim003..CategoryMaster C
			ON S.CategoryMasterId = C.CategoryMasterId
			LEFT JOIN Munim003..AccountMaster am
			ON S.PartyAccountMasterId = am.accountMasterId
		) AS Tmp ON 
		Tmp.SalesAdviceDetailsCalculationId = MLD.SalesAdviceDetailsCalculationId 
			GROUP BY MaterialLoadingId
		)SR1
		ON SR1.MaterialLoadingId = SR.MaterialLoadingId		
		LEFT JOIN Munim003..DivisionMaster DM
		ON SR1.DivisionMasterId = DM.DivisionMasterId
		LEFT JOIN Munim003..AccountMaster AM
		ON SR.PartyAccountMasterId = AM.AccountMasterId
		WHERE  
		SR.CompanyMasterId = ' +  CONVERT(VARCHAR(18),@companyMasterId) +' AND
		SR.BranchGodownMasterId = ' +  CONVERT(VARCHAR(18),@branchGodownMasterId) +' AND
		SR.DocumentDate >=''' + CONVERT(VARCHAR(18),@Fromdate) + ''' AND
		SR.DocumentDate <=''' + CONVERT(VARCHAR(18),@todate) +''''

		IF @partyAccountMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.PartyAccountMasterId = ' +  CONVERT(VARCHAR(18),@partyAccountMasterId) 
		END
		
		
		EXEC (@sqlString)

	SET NOCOUNT OFF

END
GO
-- <<<< END: WMS_MaterialLoadingGet.sql <<<<

-- >>>> BEGIN: WMS_MunimSalesAdviceCancellationFromMaterialLoading.sql >>>>
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_MunimSalesAdviceCancellationFromMaterialLoading')
BEGIN
	DROP PROCEDURE WMS_MunimSalesAdviceCancellationFromMaterialLoading
END
GO
SET ANSI_NULLS, QUOTED_IDENTIFIER ON
GO
Create Proc [dbo].[WMS_MunimSalesAdviceCancellationFromMaterialLoading]
(
 @MaterialLoadingId numeric (18,0)
,@MaterialLoadingDetailsId numeric (18,0)
)
As
Begin
	
	SET NOCOUNT ON;
    SET XACT_ABORT ON    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--Begin Tran 
	--rollback
	--Declare @MaterialLoadingId numeric (18,0)=1357
	--Declare @MaterialLoadingDetailsId numeric (18,0)=8954
	Declare @SalesAdviceDetailsCalculationId numeric (18,0)
	Declare @SalesAdviceDetailsId numeric (18,0)
	Declare @SalesOrderDetailsId numeric (18,0)
	Declare @ShortCloseQuantity numeric (18,3)
	Declare @InwardTableName varchar (100)
	Declare @InwardBatchDetailsStockId numeric (18,0)
	Declare @CompanyMasterId numeric (18,0)
	Declare @BranchGodownMasterId numeric (18,0)
	Declare @DivisionMasterId numeric (18,0)
	Declare @CategoryMasterId numeric (18,0)
	Declare @PartyAccountMasterId numeric (18,0)
	Declare @EntryDateTime datetime
	Declare @EntryComputer varchar (25)
	Declare @EntryUserMasterId numeric (18,0)
	Declare @EntryDepartmentMasterId numeric (18,0)
	Declare @EntryVersion varchar (25)
	Declare @SalesAdviceCancellationId numeric (18,0)
	Declare @SalesAdviceCancellationDetailsId numeric (18,0)
	Declare @SalesAdviceCancellationBatchWiseDetailsId numeric (18,0)
	Declare @Inward_UpdateQuery varchar (max)
	Declare @SADC_UpdateQuery varchar (max)
	Declare @SAD_UpdateQuery varchar (max)
	Declare @SOD_UpdateQuery varchar (max)


	Declare @DocumentDate date
	Declare @YearId int
	Declare @DocumentNo int 
	Declare @l_Condition varchar (Max)



	CREATE TABLE #TempMaxDocumentNo
	(
		DocumentNo int
	)


	Select 
		 @SalesAdviceDetailsCalculationId=MLD.SalesAdviceDetailsCalculationId
		,@SalesAdviceCancellationBatchWiseDetailsId=ISNULL(SACBWD.SalesAdviceCancellationBatchWiseDetailsId,0)
		,@ShortCloseQuantity=MLD.ShortCloseQty
		,@CompanyMasterId=ML.CompanyMasterId
		,@BranchGodownMasterId=ML.BranchGodownMasterId
		,@DivisionMasterId=MLD.DivisionMasterId
		,@DocumentDate=ML.DocumentDate 
		,@EntryComputer='WMS'
		,@EntryDateTime=ML.EntryDateTime
		,@EntryUserMasterId=ML.EntryUserMasterId
	From WMS..MaterialLoadingDetails MLD
	Inner Join WMS..MaterialLoading ML on MLD.MaterialLoadingId=ML.MaterialLoadingId
	Left Join Munim003..SalesAdviceCancellationBatchWiseDetails SACBWD on MLD.SalesAdviceCancellationBatchWiseDetailsId=SACBWD.SalesAdviceCancellationBatchWiseDetailsId
	Where 
	MaterialLoadingDetailsId=@MaterialLoadingDetailsId

	Select 
		 @InwardTableName=SADC.TableName
		,@InwardBatchDetailsStockId=SADC.ReferenceId 
		,@SalesAdviceDetailsId=SAD.SalesAdviceDetailsId
		,@SalesOrderDetailsId=SAD.SalesOrderDetailsId
		,@EntryDepartmentMasterId=SA.EntryDepartmentMasterId
		,@EntryVersion=SA.EntryVersion
		,@PartyAccountMasterId=SA.PartyAccountMasterId
	From Munim003..SalesAdviceDetailsCalculation SADC
	Inner Join Munim003..SalesAdviceDetails SAD on SADC.SalesAdviceDetailsId=SAD.SalesAdviceDetailsId
	Inner Join Munim003..SalesAdvice SA on SADC.SalesAdviceId=SA.SalesAdviceId
	Where 
	SalesAdviceDetailsCalculationId=@SalesAdviceDetailsCalculationId

	Select 
		 @SalesAdviceCancellationId=SACBWD.SalesAdviceCancellationId
		,@SalesAdviceCancellationDetailsId=Max(Case when SACD.SalesAdviceDetailsId=@SalesAdviceDetailsId Then SACBWD.SalesAdviceCancellationDetailsId Else 0 End)
	From MaterialLoadingDetails MLD
	Inner Join Munim003..SalesAdviceCancellationBatchWiseDetails SACBWD on MLD.SalesAdviceCancellationBatchWiseDetailsId=SACBWD.SalesAdviceCancellationBatchWiseDetailsId
	Inner Join Munim003..SalesAdviceCancellationDetails SACD on SACBWD.SalesAdviceCancellationDetailsId=SACD.SalesAdviceCancellationDetailsId
	Where 
	MLD.MaterialLoadingId=@MaterialLoadingId
	Group by
	SACBWD.SalesAdviceCancellationId

	Set @CategoryMasterId=(Select CategoryMasterId From Munim003..CategoryMaster Where ApplicableFormId=369 and CategoryName ='Auto Delink')		

	Set @YearId=(Select MAX(YearId) From Munim003..CompanyGroupChild Where CompanyMasterId=@CompanyMasterId and OpeningDate<=@DocumentDate and ClosingDate>=@DocumentDate)

	SET @l_Condition = ('CompanyMasterId = '+ convert (varchar(20),@CompanyMasterId) + ' AND BranchGodownMasterId = ' + convert (varchar(20),@BranchGodownMasterId ) + ' AND CategoryMasterId = '+convert (varchar(20),@CategoryMasterId )+' AND YearID ='+convert (varchar(20),@YearId )+'')

				
	--Print (@CompanyMasterId)
	--Print (@BranchGodownMasterId)
	--Print (@DocumentDate)
	--Print (@CategoryMasterId)
	--Print (@YearId)
	--Print (@l_Condition)

	TrunCate Table #TempMaxDocumentNo

	INSERT INTO #TempMaxDocumentNo		
	EXEC Munim003..CMSP_GetorSetDocumentNo 1,'SalesAdviceCancellation',@l_Condition,0,0,1

	Set @DocumentNo=(Select DocumentNo From #TempMaxDocumentNo)

DECLARE @tranStarted BIT = 0;
IF @@TRANCOUNT = 0
BEGIN
	Begin Tran
	SET @tranStarted = 1;
END
Begin Try
	
	If @SalesAdviceCancellationBatchWiseDetailsId=0 and @ShortCloseQuantity>0
	Begin
	
		
		If ISNULL(@SalesAdviceCancellationId,0)=0 
		Begin 
			
			--Print('Header Insert')
			
			Insert into Munim003..SalesAdviceCancellation
			(
				 CompanyMasterId
				,DivisionMasterId
				,BranchGodownMasterId
				,CategoryMasterId
				,PartyAccountMasterId
				,LoginDetailsTransactionId
				,SourceFormId
				,DocumentDate
				,DocumentNo
				,ReferenceDate
				,ReferenceNo
				,AuthorizationRequired
				,SpecialNote
				,YearId
				,AmendNo
				,AmendDate
				,AmendReason
				,EntryDateTime
				,EntryComputer
				,EntryUserMasterId
				,EntryDepartmentMasterId
				,EntryVersion
				,EditDateTime
				,EditComputer
				,EditUserMasterId
				,EditDepartmentMasterId
				,EditVersion
				,CommonSerialId
				,isDigitalSignatureRequired
			)
			Select 
				 @CompanyMasterId
				,@DivisionMasterId
				,@BranchGodownMasterId
				,@CategoryMasterId as CategoryMasterId
				,@PartyAccountMasterId
				,0 as LoginDetailsTransactionId
				,369 as SourceFormId
				,Convert(Date,GetDate()) as DocumentDate
				,@DocumentNo as DocumentNo
				,Convert(Date,GetDate()) as ReferenceDate
				,'' as ReferenceNo
				,0 as AuthorizationRequired
				,'' as SpecialNote
				,@YearId as YearId
				,0 as AmendNo
				,null as AmendDate
				,'' as AmendReason
				,@EntryDateTime as EntryDateTime
				,@EntryComputer as EntryComputer
				,@EntryUserMasterId as EntryUserMasterId
				,@EntryDepartmentMasterId as EntryDepartmentMasterId
				,@EntryVersion as EntryVersion
				,null as EditDateTime
				,'' as EditComputer
				,0 as EditUserMasterId
				,0 as EditDepartmentMasterId
				,'' as EditVersion
				,0 as CommonSerialId 
				,0 as isDigitalSignatureRequired

			SET @SalesAdviceCancellationId = ( SELECT SCOPE_IDENTITY() AS [SCOPE_IDENTITY()] )
			
			Insert into Munim003..SalesAdviceCancellationTerms values (@SalesAdviceCancellationId,'','')
		
		End 

		
		If Isnull(@SalesAdviceCancellationDetailsId,0)=0
		Begin
		
			--Print('Details Insert')
			--Print(@SalesAdviceCancellationDetailsId)
			
			Insert Into Munim003..SalesAdviceCancellationDetails 
			(
				 SalesAdviceCancellationId
				,SalesAdviceDetailsId
				,SalesOrderDetailsId
				,SerialNo
				,AdviceCancelledQuantity
				,CancelledFreeQuantity
				,CancelledAdditionalFreeQuantity
				,CancelledClaimQuantity
				,CancellationReason
				,Remarks
				,AmendNo
				,TransactionMode
				,Unit
				,ExcessCancelQuantity
			)
			
			Select 
				 @SalesAdviceCancellationId as SalesAdviceCancellationId
				,@SalesAdviceDetailsId
				,@SalesOrderDetailsId
				,0 as SerialNo
				,@ShortCloseQuantity as AdviceCancelledQuantity
				,0 as CancelledFreeQuantity
				,0 as CancelledAdditionalFreeQuantity
				,0 as CancelledClaimQuantity
				,'Auto Delink and Cancelled From WMS' as CancellationReason
				,'' as Remarks
				,SA.AmendNo
				,SADC.TransactionMode
				,SADC.Unit
				,0 as ExcessCancelQuantity 
			From Munim003..SalesAdviceDetailsCalculation SADC
			Inner Join Munim003..SalesAdvice SA on SADC.SalesAdviceId=SA.SalesAdviceId
			Where SalesAdviceDetailsCalculationId=@SalesAdviceDetailsCalculationId
			

			SET @SalesAdviceCancellationDetailsId = ( SELECT SCOPE_IDENTITY() AS [SCOPE_IDENTITY()] ) 
			
			----Print ('06_SalesAdviceCancellationDetails Insert End')
			
		End
		Else
		Begin
		
			--Print('Details Update')
			--Print(@SalesAdviceCancellationDetailsId)
			Update SADC Set SADC.AdviceCancelledQuantity=SADC.AdviceCancelledQuantity+@ShortCloseQuantity From  Munim003..SalesAdviceCancellationDetails  SADC  Where SalesAdviceCancellationDetailsId=@SalesAdviceCancellationDetailsId
		

		End
		
		
		----Batch Details Insert
		Insert into Munim003..SalesAdviceCancellationBatchWiseDetails	
		(
			 SalesAdviceCancellationDetailsId
			,SalesAdviceCancellationId
			,SalesAdviceDetailsCalculationId
			,SerialNo
			,AdviceCancelledQuantity
			,CancelledFreeQuantity
			,CancelledAdditionalFreeQuantity
			,CancelledClaimQuantity
			,TransactionMode
			,Unit
			,Remarks
		)		
		Select 
			 @SalesAdviceCancellationDetailsId
			,@SalesAdviceCancellationId
			,SADC.SalesAdviceDetailsCalculationId
			,0 as SerialNo
			,@ShortCloseQuantity as AdviceCancelledQuantity
			,0 as CancelledFreeQuantity
			,0 as CancelledAdditionalFreeQuantity
			,0 as CancelledClaimQuantity
			,SADC.TransactionMode
			,SADC.Unit
			,'MaterialLoadingDetailsId='+CONVERT(varchar(20),@MaterialLoadingDetailsId) as Remarks 
		From Munim003..SalesAdviceDetailsCalculation SADC
		Inner Join Munim003..SalesAdvice SA on SADC.SalesAdviceId=SA.SalesAdviceId
		Where SalesAdviceDetailsCalculationId=@SalesAdviceDetailsCalculationId

		SET @SalesAdviceCancellationBatchWiseDetailsId = ( SELECT SCOPE_IDENTITY() AS [SCOPE_IDENTITY()] ) 

		Set @Inward_UpdateQuery='Update BDS Set BDS.AllotedAvailableQuantity=AllotedAvailableQuantity-'+CONVERT(varchar(20),@ShortCloseQuantity)+' From Munim003..'+@InwardTableName+'Stock as BDS Where BDS.'+@InwardTableName+'StockId='+CONVERT(varchar(20),@InwardBatchDetailsStockId)+''

		Set @SADC_UpdateQuery='Update SADC Set SADC.PendingQuantity=SADC.PendingQuantity-'+CONVERT(varchar(20),@ShortCloseQuantity)+',SADC.CancelledQuantity=SADC.CancelledQuantity+'+CONVERT(varchar(20),@ShortCloseQuantity)+' From Munim003..SalesAdviceDetailsCalculation SADC Where SADC.SalesAdviceDetailsCalculationId='+CONVERT(varchar(20),@SalesAdviceDetailsCalculationId)+''

		Set @SAD_UpdateQuery='Update SAD Set SAD.PendingQuantity=SAD.PendingQuantity-'+CONVERT(varchar(20),@ShortCloseQuantity)+',SAD.CancelledQuantity=SAD.CancelledQuantity+'+CONVERT(varchar(20),@ShortCloseQuantity)+' From Munim003..SalesAdviceDetails SAD Where SAD.SalesAdviceDetailsId='+CONVERT(varchar(20),@SalesAdviceDetailsId)+''

		Set @SOD_UpdateQuery='Update SOD Set SOD.PendingQuantity=SOD.PendingQuantity+'+CONVERT(varchar(20),@ShortCloseQuantity)+' From Munim003..SalesOrderDetails SOD Where SOD.SalesOrderDetailsId='+CONVERT(varchar(20),@SalesOrderDetailsId)+''
		
		Update WMS..MaterialLoadingDetails Set SalesAdviceCancellationBatchWiseDetailsId=@SalesAdviceCancellationBatchWiseDetailsId Where MaterialLoadingDetailsId=@MaterialLoadingDetailsId
		
		--Print (@Inward_UpdateQuery)
		--Print (@SADC_UpdateQuery)
		--Print (@SAD_UpdateQuery)
		--Print (@SOD_UpdateQuery)

		Exec (@Inward_UpdateQuery)
		Exec (@SADC_UpdateQuery)
		Exec (@SAD_UpdateQuery)
		Exec (@SOD_UpdateQuery)

	End

	IF @tranStarted = 1
		Commit

	--Print ('Commit')
	
End Try

Begin Catch

	IF @tranStarted = 1 AND @@TRANCOUNT > 0
		rollback

	--Print ('rollback')
	;THROW

End Catch	

IF OBJECT_ID('tempdb..#TempMaxDocumentNo') IS NOT NULL
	Drop Table #TempMaxDocumentNo

    SET NOCOUNT OFF
    SET XACT_ABORT OFF


End
GO
-- <<<< END: WMS_MunimSalesAdviceCancellationFromMaterialLoading.sql <<<<

-- =============================================================================
-- Transaction List Get SPs - Full Column Sorting (01-01-2027)
-- Updated: WMS_StockReceiptGet, WMS_StockReceiptGetPaged, WMS_LocationTransferGet,
--          WMS_PalletTransferGet, WMS_ItemConvertGet, WMS_ItemConvertGetPaged,
--          WMS_ProdRecAtJobWorkerGet, WMS_ItemConvertProdRecAtJobWorkerGet
--          (WMS_MaterialLoadingGet updated in-place above)
-- =============================================================================

-- >>>> BEGIN: WMS_StockReceiptGet.sql >>>>
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_StockReceiptGet')
BEGIN
	
	DROP PROCEDURE WMS_StockReceiptGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_StockReceiptGet 
* PURPOSE	: For get the StockReceipt records 
* REMARKS	: 
* CREATED ON: 21.04.2023
* AUTHOR	:Nisargi Patel
exec WMS_StockReceiptGet @fromdate=N'2023-10-01',@todate=N'2023-12-07',@categorymasterId=N'0',@locationMasterId=N'0',@palletMasterId=N'0',@itemMasterId=default,@companyMasterId=N'1',@branchGodownMasterId=N'9',@divisionMasterId=N'13',@partyAccountMasterId=N'0'
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_StockReceiptGet]
(
	@Fromdate date='2023-05-01',
	@todate date='2023-05-30',
	@categorymasterId NUMERIC(18,0)=0,
	--@locationMasterId NUMERIC(18,0)=0,
	--@palletMasterId NUMERIC(18,0)=0,
	--@itemMasterId NUMERIC(18,0)=0,
	@companyMasterId NUMERIC(18,0)=0,
	@branchGodownMasterId NUMERIC(18,0)=0,
	@divisionMasterId NUMERIC(18,0)=0,
	@partyAccountMasterId NUMERIC(18,0)=0,
	@PageNumber INT = NULL,
	@PageSize INT = NULL,
	@SearchText NVARCHAR(100) = NULL,
	@SortColumn VARCHAR(50) = 'DocumentDate',
	@SortDirection VARCHAR(4) = 'DESC',
	@TotalRecords INT = 0 OUTPUT
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF @PageNumber IS NOT NULL AND @PageSize IS NOT NULL
	BEGIN
		IF @PageNumber < 1 SET @PageNumber = 1;
		IF @PageSize < 1 SET @PageSize = 25;
		IF @PageSize > 200 SET @PageSize = 200;

		DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
		DECLARE @SearchPattern NVARCHAR(102) = CASE WHEN NULLIF(LTRIM(RTRIM(@SearchText)), '') IS NOT NULL
													THEN '%' + LTRIM(RTRIM(@SearchText)) + '%'
													ELSE NULL END;

		CREATE TABLE #PageHeaders
		(
			StockReceiptId       NUMERIC(18,0) PRIMARY KEY,
			DivisionMasterId     NUMERIC(18,0),
			CategoryMasterId     NUMERIC(18,0),
			LocationMasterId     NUMERIC(18,0),
			PalletMasterId       NUMERIC(18,0),
			GodownMasterId       NUMERIC(18,0),
			BranchGodownMasterId NUMERIC(18,0),
			CompanyMasterId      NUMERIC(18,0),
			PartyAccountMasterId NUMERIC(18,0),
			DocumentNo           INT,
			DocumentDate         DATE,
			TotalCount           INT
		);

		SELECT
			SR.StockReceiptId,
			SR.DivisionMasterId,
			SR.CategoryMasterId,
			SR.LocationMasterId,
			SR.PalletMasterId,
			SR.GodownMasterId,
			SR.BranchGodownMasterId,
			SR.CompanyMasterId,
			SR.PartyAccountMasterId,
			SR.DocumentNo,
			SR.DocumentDate,
			ISNULL(GM.GodownName, '')  AS BranchName,
			ISNULL(DM.DivisionName, '') AS DivisionName,
			ISNULL(AM.AccountName, '')  AS PartyAccountName
		INTO #Filtered
		FROM dbo.StockReceipt SR WITH (NOLOCK)
		LEFT JOIN dbo.LocationMaster LM       WITH (NOLOCK) ON SR.LocationMasterId     = LM.LocationMasterId
		LEFT JOIN dbo.PalletMaster PM         WITH (NOLOCK) ON SR.PalletMasterId       = PM.PalletMasterId
		LEFT JOIN Munim003..CategoryMaster CM WITH (NOLOCK) ON SR.CategoryMasterId     = CM.CategoryMasterId
		LEFT JOIN Munim003..DivisionMaster DM WITH (NOLOCK) ON SR.DivisionMasterId     = DM.DivisionMasterId
		LEFT JOIN Munim003..GodownMaster GM   WITH (NOLOCK) ON SR.BranchGodownMasterId = GM.GodownMasterId
		LEFT JOIN Munim003..AccountMaster AM  WITH (NOLOCK) ON SR.PartyAccountMasterId = AM.AccountMasterId
		WHERE SR.CompanyMasterId      = @companyMasterId
		  AND SR.BranchGodownMasterId = @branchGodownMasterId
		  AND (@Fromdate IS NULL OR SR.DocumentDate >= @Fromdate)
		  AND (@todate   IS NULL OR SR.DocumentDate <= @todate)
		  AND (@categorymasterId     = 0 OR SR.CategoryMasterId     = @categorymasterId)
		  AND (@divisionMasterId     = 0 OR SR.DivisionMasterId     = @divisionMasterId)
		  AND (@partyAccountMasterId = 0 OR SR.PartyAccountMasterId = @partyAccountMasterId)
		  AND (@SearchPattern IS NULL OR (
				CAST(SR.DocumentNo AS NVARCHAR(20)) LIKE @SearchPattern
			 OR CM.CategoryName LIKE @SearchPattern
			 OR DM.DivisionName LIKE @SearchPattern
			 OR LM.LocationName LIKE @SearchPattern
			 OR PM.PalletName   LIKE @SearchPattern
			 OR AM.AccountName  LIKE @SearchPattern
		  ))
		OPTION (RECOMPILE);

		SELECT @TotalRecords = COUNT(1) FROM #Filtered;

		IF @SortColumn = 'TotalQuantity'
		BEGIN
			INSERT INTO #PageHeaders
			SELECT
				F.StockReceiptId, F.DivisionMasterId, F.CategoryMasterId,
				F.LocationMasterId, F.PalletMasterId, F.GodownMasterId,
				F.BranchGodownMasterId, F.CompanyMasterId, F.PartyAccountMasterId,
				F.DocumentNo, F.DocumentDate, @TotalRecords
			FROM #Filtered F
			LEFT JOIN
			(
				SELECT SRD.StockReceiptId, ISNULL(SUM(SRD.Quantity), 0) AS TotalQuantity
				FROM dbo.StockReceiptDetails SRD WITH (NOLOCK)
				INNER JOIN #Filtered F2 ON F2.StockReceiptId = SRD.StockReceiptId
				GROUP BY SRD.StockReceiptId
			) Q ON Q.StockReceiptId = F.StockReceiptId
			ORDER BY
				CASE WHEN @SortDirection = 'ASC'  THEN ISNULL(Q.TotalQuantity, 0) END ASC,
				CASE WHEN @SortDirection = 'DESC' THEN ISNULL(Q.TotalQuantity, 0) END DESC,
				F.StockReceiptId DESC
			OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE);
		END
		ELSE
		BEGIN
			INSERT INTO #PageHeaders
			SELECT
				StockReceiptId, DivisionMasterId, CategoryMasterId,
				LocationMasterId, PalletMasterId, GodownMasterId,
				BranchGodownMasterId, CompanyMasterId, PartyAccountMasterId,
				DocumentNo, DocumentDate, @TotalRecords
			FROM #Filtered
			ORDER BY
				CASE WHEN @SortColumn = 'DocumentNo'       AND @SortDirection = 'ASC'  THEN DocumentNo END ASC,
				CASE WHEN @SortColumn = 'DocumentNo'       AND @SortDirection = 'DESC' THEN DocumentNo END DESC,
				CASE WHEN @SortColumn = 'DocumentDate'     AND @SortDirection = 'ASC'  THEN DocumentDate END ASC,
				CASE WHEN @SortColumn = 'DocumentDate'     AND @SortDirection = 'DESC' THEN DocumentDate END DESC,
				CASE WHEN @SortColumn = 'BranchName'       AND @SortDirection = 'ASC'  THEN BranchName END ASC,
				CASE WHEN @SortColumn = 'BranchName'       AND @SortDirection = 'DESC' THEN BranchName END DESC,
				CASE WHEN @SortColumn = 'DivisionName'     AND @SortDirection = 'ASC'  THEN DivisionName END ASC,
				CASE WHEN @SortColumn = 'DivisionName'     AND @SortDirection = 'DESC' THEN DivisionName END DESC,
				CASE WHEN @SortColumn = 'PartyAccountName' AND @SortDirection = 'ASC'  THEN PartyAccountName END ASC,
				CASE WHEN @SortColumn = 'PartyAccountName' AND @SortDirection = 'DESC' THEN PartyAccountName END DESC,
				StockReceiptId DESC
			OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE);
		END

		SELECT
			PH.DivisionMasterId,
			PH.DocumentNo AS DocNo,
			PH.StockReceiptId,
			ISNULL(CM.CategoryName, '') + ' / ' + CONVERT(VARCHAR(18), PH.DocumentNo) AS DocumentNo,
			CONVERT(VARCHAR(10), PH.DocumentDate, 105) AS DocumentDate,
			DM.DivisionName,
			LM.LocationName,
			PM.PalletName,
			CASE
				WHEN PH.DocumentDate > dt.DataLockTillDate THEN ISNULL(Agg.UsedQuantity, 0)
				ELSE ISNULL(Agg.TotalQuantity, 0)
			END AS UsedQuantity,
			GM.GodownName  AS BranchName,
			GM1.GodownName AS GodownName,
			AM.AccountName AS PartyAccountName,
			ISNULL(Agg.TotalQuantity, 0) AS TotalQuantity
		FROM #PageHeaders PH
		LEFT JOIN
		(
			SELECT
				SRD.StockReceiptId,
				ISNULL(SUM(SRD.Quantity), 0) AS TotalQuantity,
				CASE
					WHEN ISNULL(SUM(TMP.MUsedQuantity), 0) > 0 THEN ISNULL(SUM(TMP.MUsedQuantity), 0)
					ELSE ISNULL(SUM(SRD.Quantity), 0) - ISNULL(SUM(SRD.PendingQuantity), 0)
				END AS UsedQuantity
			FROM dbo.StockReceiptDetails SRD WITH (NOLOCK)
			INNER JOIN #PageHeaders P ON P.StockReceiptId = SRD.StockReceiptId
			LEFT JOIN
			(
				SELECT
					SRBDS.StockReceiptBatchDetailsStockId,
					ISNULL(SUM(SRBD.Quantity), 0) - ISNULL(SUM(SRBDS.AvailableQuantity), 0) AS MUsedQuantity
				FROM Munim003..StockReceiptBatchDetails SRBD WITH (NOLOCK)
				INNER JOIN Munim003..StockReceiptBatchDetailsStock SRBDS WITH (NOLOCK)
					ON SRBD.StockReceiptDetailsId = SRBDS.StockReceiptDetailsId
				GROUP BY SRBDS.StockReceiptBatchDetailsStockId
			) TMP ON TMP.StockReceiptBatchDetailsStockId = SRD.ReferanceBatchDetailsStockId
			GROUP BY SRD.StockReceiptId
		) Agg ON Agg.StockReceiptId = PH.StockReceiptId
		LEFT JOIN dbo.LocationMaster LM       WITH (NOLOCK) ON PH.LocationMasterId     = LM.LocationMasterId
		LEFT JOIN dbo.PalletMaster PM         WITH (NOLOCK) ON PH.PalletMasterId       = PM.PalletMasterId
		LEFT JOIN Munim003..CategoryMaster CM WITH (NOLOCK) ON PH.CategoryMasterId     = CM.CategoryMasterId
		LEFT JOIN Munim003..DivisionMaster DM WITH (NOLOCK) ON PH.DivisionMasterId     = DM.DivisionMasterId
		LEFT JOIN Munim003..GodownMaster GM   WITH (NOLOCK) ON PH.BranchGodownMasterId = GM.GodownMasterId
		LEFT JOIN Munim003..GodownMaster GM1  WITH (NOLOCK) ON PH.GodownMasterId       = GM1.GodownMasterId
		LEFT JOIN Munim003..AccountMaster AM  WITH (NOLOCK) ON PH.PartyAccountMasterId = AM.AccountMasterId
		LEFT JOIN
		(
			SELECT MIN(DataLockTillDate) AS DataLockTillDate, CategoryMasterId, BranchGodownMasterId, CompanyMasterId, DivisionMasterId
			FROM Munim003..CategoryWiseDataLock WITH (NOLOCK)
			GROUP BY CategoryMasterId, BranchGodownMasterId, CompanyMasterId, DivisionMasterId
		) dt ON dt.BranchGodownMasterId = PH.BranchGodownMasterId
			AND dt.CompanyMasterId      = PH.CompanyMasterId
			AND dt.DivisionMasterId     = PH.DivisionMasterId
			AND dt.CategoryMasterId     = PH.CategoryMasterId
		ORDER BY
			CASE WHEN @SortColumn = 'DocumentNo'       AND @SortDirection = 'ASC'  THEN PH.DocumentNo END ASC,
			CASE WHEN @SortColumn = 'DocumentNo'       AND @SortDirection = 'DESC' THEN PH.DocumentNo END DESC,
			CASE WHEN @SortColumn = 'DocumentDate'     AND @SortDirection = 'ASC'  THEN PH.DocumentDate END ASC,
			CASE WHEN @SortColumn = 'DocumentDate'     AND @SortDirection = 'DESC' THEN PH.DocumentDate END DESC,
			CASE WHEN @SortColumn = 'BranchName'       AND @SortDirection = 'ASC'  THEN GM.GodownName END ASC,
			CASE WHEN @SortColumn = 'BranchName'       AND @SortDirection = 'DESC' THEN GM.GodownName END DESC,
			CASE WHEN @SortColumn = 'DivisionName'     AND @SortDirection = 'ASC'  THEN DM.DivisionName END ASC,
			CASE WHEN @SortColumn = 'DivisionName'     AND @SortDirection = 'DESC' THEN DM.DivisionName END DESC,
			CASE WHEN @SortColumn = 'PartyAccountName' AND @SortDirection = 'ASC'  THEN AM.AccountName END ASC,
			CASE WHEN @SortColumn = 'PartyAccountName' AND @SortDirection = 'DESC' THEN AM.AccountName END DESC,
			CASE WHEN @SortColumn = 'TotalQuantity'    AND @SortDirection = 'ASC'  THEN ISNULL(Agg.TotalQuantity, 0) END ASC,
			CASE WHEN @SortColumn = 'TotalQuantity'    AND @SortDirection = 'DESC' THEN ISNULL(Agg.TotalQuantity, 0) END DESC,
			PH.StockReceiptId DESC;

		SELECT ISNULL(SUM(SRD.Quantity), 0) AS totalQuantity
		FROM dbo.StockReceiptDetails SRD WITH (NOLOCK)
		INNER JOIN #Filtered F ON F.StockReceiptId = SRD.StockReceiptId;

		DROP TABLE #Filtered;
		DROP TABLE #PageHeaders;
		SET NOCOUNT OFF;
		RETURN;
	END

	DECLARE @sqlString NVARCHAR(max) =''

	SET @sqlString = '
		SELECT 
		SR.DivisionMasterId,
		SR.DocumentNo AS DocNo,
		SR.StockReceiptId,
		CM.CategoryName +'' / '' +CONVERT(VARCHAR(18),SR.DocumentNo) AS DocumentNo,
		CONVERT(VARCHAR,SR.DocumentDate, 105) AS DocumentDate,
		DM.DivisionName,
		LM.LocationName,PM.PalletName--IM.ItemName,
		---ISNULL(SR1.UsedQuantity,0) AS UsedQuantity
		,case when sr.DocumentDate> dt.DataLockTillDate then ISNULL(SR1.UsedQuantity,0) else (SELECT SUM(Quantity) FROM StockReceiptDetails WHERE StockReceiptId = SR.StockReceiptId) end AS UsedQuantity
		,GM.GodownName AS BranchName
		,GM1.GodownName
		,AM.AccountName AS PartyAccountName
		,(SELECT SUM(Quantity) FROM StockReceiptDetails WHERE StockReceiptId = SR.StockReceiptId) AS TotalQuantity
		FROM 
		StockReceipt SR With (Nolock)
		LEFT JOIN  ( 
			SELECT  
			case when ISNULL(SUM(MUsedQuantity),0) > 0 then  ISNULL(SUM(MUsedQuantity),0) else
			ISNULL(SUM(SRD.Quantity),0) - ISNULL(SUM(SRD.PendingQuantity),0) end 
			AS UsedQuantity
			,SRD.StockReceiptId		
			FROM StockReceiptDetails SRD
				LEFT JOIN (
				SELECT ISNULL(SUM(Quantity),0) - ISNULL(SUM(AvailableQuantity),0) AS MUsedQuantity,SRBDS.StockReceiptBatchDetailsStockId
				FROM Munim003..StockReceiptBatchDetails SRBD
				INNER JOIN Munim003..StockReceiptBatchDetailsStock SRBDS
				ON SRBD.StockReceiptDetailsId = SRBDS.StockReceiptDetailsId
				GROUP BY SRBDS.StockReceiptBatchDetailsStockId
				)TMP
			ON TMP.StockReceiptBatchDetailsStockId = SRD.ReferanceBatchDetailsStockId 
			GROUP BY StockReceiptId
		)SR1
		ON SR1.StockReceiptId = SR.StockReceiptId
		LEFT JOIN LocationMaster LM
		ON SR.LocationMasterId = LM.LocationMasterId
		LEFT JOIN PalletMaster PM
		ON SR.PalletMasterId = PM.PalletMasterId
		LEFT JOIN Munim003..CategoryMaster CM
		ON SR.CategoryMasterId = CM.CategoryMasterId
		LEFT JOIN Munim003..DivisionMaster DM
		ON SR.DivisionMasterId = DM.DivisionMasterId
		LEFT JOIN Munim003..GodownMaster GM
		ON  SR.BranchGodownMasterId = GM.GodownMasterId
		LEFT JOIN Munim003..GodownMaster GM1
		ON  SR.GodownMasterId = GM1.GodownMasterId
		LEFT JOIN Munim003..AccountMaster AM 
		ON  SR.PartyAccountMasterId = AM.AccountMasterId
		left join (select min(DataLockTillDate)DataLockTillDate,CategoryMasterId,BranchGodownMasterId,CompanyMasterId,DivisionMasterId from Munim003..CategoryWiseDataLock
		group by CategoryMasterId,BranchGodownMasterId,CompanyMasterId,DivisionMasterId)dt on dt.BranchGodownMasterId=sr.BranchGodownMasterId
		and dt.CompanyMasterId=sr.CompanyMasterId and dt.DivisionMasterId=sr.DivisionMasterId and dt.CategoryMasterId=sr.CategoryMasterId
		WHERE 
		SR.CompanyMasterId = ' +  CONVERT(VARCHAR(18),@companyMasterId) +' AND
		SR.BranchGodownMasterId = ' +  CONVERT(VARCHAR(18),@branchGodownMasterId) +' AND
		SR.DocumentDate >=''' + CONVERT(VARCHAR(18),@Fromdate) + ''' AND
		SR.DocumentDate <=''' + CONVERT(VARCHAR(18),@todate) +''''

		IF @categorymasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.CategoryMasterId = ' +  CONVERT(VARCHAR(18),@categorymasterId)
		END
		--IF @locationMasterId > 0
		--BEGIN
		--SET @sqlString = @sqlString + '
		--AND SR.LocationMasterId = ' +  CONVERT(VARCHAR(18),@locationMasterId) 
		--END
		--IF @palletMasterId > 0
		--BEGIN
		--SET @sqlString = @sqlString + '
		--AND SR.PalletMasterId = ' +  CONVERT(VARCHAR(18),@palletMasterId) 
		--END
		IF @divisionMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.DivisionMasterId = ' +  CONVERT(VARCHAR(18),@divisionMasterId) 
		END
		IF @partyAccountMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.PartyAccountMasterId = ' +  CONVERT(VARCHAR(18),@partyAccountMasterId) 
		END
		--IF @itemMasterId > 0
		--BEGIN
		--SET @sqlString = @sqlString + '
		--AND SRD.ItemMasterId = ' +  CONVERT(VARCHAR(18),@itemMasterId) 
		--END
		
		
		EXEC (@sqlString)


	SET NOCOUNT OFF

END
GO
-- <<<< END: WMS_StockReceiptGet.sql <<<<

-- >>>> BEGIN: WMS_StockReceiptGetPaged.sql >>>>
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'WMS_StockReceiptGetPaged')
BEGIN
    DROP PROCEDURE dbo.WMS_StockReceiptGetPaged
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/*
================================================================================
PROCEDURE : dbo.WMS_StockReceiptGetPaged
PURPOSE   : High-performance server-side paged, searchable, sortable StockReceipt
            list. Filters & pages headers first, then aggregates details only
            for the returned page.
================================================================================
*/
CREATE PROCEDURE dbo.WMS_StockReceiptGetPaged
(
    @Fromdate             DATE = NULL,
    @Todate               DATE = NULL,
    @CategoryMasterId     NUMERIC(18,0) = 0,
    @CompanyMasterId      NUMERIC(18,0) = 0,
    @BranchGodownMasterId NUMERIC(18,0) = 0,
    @DivisionMasterId     NUMERIC(18,0) = 0,
    @PartyAccountMasterId NUMERIC(18,0) = 0,
    @PageNumber           INT = 1,
    @PageSize             INT = 25,
    @SearchText           NVARCHAR(100) = NULL,
    @SortColumn           VARCHAR(50) = 'DocumentDate',
    @SortDirection        VARCHAR(4) = 'DESC',
    @TotalRecords         INT = 0 OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

    IF @PageNumber < 1 SET @PageNumber = 1;
    IF @PageSize < 1 SET @PageSize = 25;
    IF @PageSize > 200 SET @PageSize = 200;

    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    DECLARE @SearchPattern NVARCHAR(102) = CASE WHEN NULLIF(LTRIM(RTRIM(@SearchText)), '') IS NOT NULL
                                                THEN '%' + LTRIM(RTRIM(@SearchText)) + '%'
                                                ELSE NULL END;

    CREATE TABLE #PageHeaders
    (
        StockReceiptId       NUMERIC(18,0) PRIMARY KEY,
        DivisionMasterId     NUMERIC(18,0),
        CategoryMasterId     NUMERIC(18,0),
        LocationMasterId     NUMERIC(18,0),
        PalletMasterId       NUMERIC(18,0),
        GodownMasterId       NUMERIC(18,0),
        BranchGodownMasterId NUMERIC(18,0),
        CompanyMasterId      NUMERIC(18,0),
        DocumentNo           INT,
        DocumentDate         DATE,
        TotalCount           INT
    );

    ;WITH Filtered AS
    (
        SELECT
            SR.StockReceiptId,
            SR.DivisionMasterId,
            SR.CategoryMasterId,
            SR.LocationMasterId,
            SR.PalletMasterId,
            SR.GodownMasterId,
            SR.BranchGodownMasterId,
            SR.CompanyMasterId,
            SR.DocumentNo,
            SR.DocumentDate,
            ISNULL(GM.GodownName, '')   AS BranchName,
            ISNULL(DM.DivisionName, '') AS DivisionName
        FROM dbo.StockReceipt SR
        LEFT JOIN dbo.LocationMaster LM ON SR.LocationMasterId = LM.LocationMasterId
        LEFT JOIN dbo.PalletMaster PM   ON SR.PalletMasterId   = PM.PalletMasterId
        LEFT JOIN Munim003..CategoryMaster CM ON SR.CategoryMasterId     = CM.CategoryMasterId
        LEFT JOIN Munim003..DivisionMaster DM ON SR.DivisionMasterId     = DM.DivisionMasterId
        LEFT JOIN Munim003..GodownMaster GM   ON SR.BranchGodownMasterId = GM.GodownMasterId
        WHERE SR.CompanyMasterId      = @CompanyMasterId
          AND SR.BranchGodownMasterId = @BranchGodownMasterId
          AND (@Fromdate IS NULL OR SR.DocumentDate >= @Fromdate)
          AND (@Todate   IS NULL OR SR.DocumentDate <= @Todate)
          AND (@CategoryMasterId = 0 OR SR.CategoryMasterId = @CategoryMasterId)
          AND (@DivisionMasterId = 0 OR SR.DivisionMasterId = @DivisionMasterId)
          AND (@SearchPattern IS NULL OR (
                CAST(SR.DocumentNo AS NVARCHAR(20)) LIKE @SearchPattern
             OR CM.CategoryName LIKE @SearchPattern
             OR DM.DivisionName LIKE @SearchPattern
             OR LM.LocationName LIKE @SearchPattern
             OR PM.PalletName   LIKE @SearchPattern
          ))
    ),
    Counted AS
    (
        SELECT *, COUNT(1) OVER() AS TotalCount
        FROM Filtered
    )
    INSERT INTO #PageHeaders
    SELECT
        StockReceiptId, DivisionMasterId, CategoryMasterId,
        LocationMasterId, PalletMasterId, GodownMasterId,
        BranchGodownMasterId, CompanyMasterId, DocumentNo,
        DocumentDate, TotalCount
    FROM Counted
    ORDER BY
        CASE WHEN @SortColumn = 'DocumentNo'   AND @SortDirection = 'ASC'  THEN DocumentNo END ASC,
        CASE WHEN @SortColumn = 'DocumentNo'   AND @SortDirection = 'DESC' THEN DocumentNo END DESC,
        CASE WHEN @SortColumn = 'DocumentDate' AND @SortDirection = 'ASC'  THEN DocumentDate END ASC,
        CASE WHEN @SortColumn = 'DocumentDate' AND @SortDirection = 'DESC' THEN DocumentDate END DESC,
        CASE WHEN @SortColumn = 'BranchName'   AND @SortDirection = 'ASC'  THEN BranchName END ASC,
        CASE WHEN @SortColumn = 'BranchName'   AND @SortDirection = 'DESC' THEN BranchName END DESC,
        CASE WHEN @SortColumn = 'DivisionName' AND @SortDirection = 'ASC'  THEN DivisionName END ASC,
        CASE WHEN @SortColumn = 'DivisionName' AND @SortDirection = 'DESC' THEN DivisionName END DESC,
        StockReceiptId DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
    OPTION (RECOMPILE);

    SELECT TOP 1 @TotalRecords = TotalCount FROM #PageHeaders;
    SET @TotalRecords = ISNULL(@TotalRecords, 0);

    SELECT
        PH.DivisionMasterId,
        PH.DocumentNo AS DocNo,
        PH.StockReceiptId,
        ISNULL(CM.CategoryName, '') + ' / ' + CONVERT(VARCHAR(18), PH.DocumentNo) AS DocumentNo,
        CONVERT(VARCHAR(10), PH.DocumentDate, 105) AS DocumentDate,
        DM.DivisionName,
        LM.LocationName,
        PM.PalletName,
        CASE
            WHEN PH.DocumentDate > dt.DataLockTillDate THEN ISNULL(Agg.UsedQuantity, 0)
            ELSE ISNULL(Agg.TotalQuantity, 0)
        END AS UsedQuantity,
        GM.GodownName  AS BranchName,
        GM1.GodownName AS GodownName,
        ISNULL(Agg.TotalQuantity, 0) AS TotalQuantity
    FROM #PageHeaders PH
    LEFT JOIN
    (
        SELECT
            SRD.StockReceiptId,
            SUM(ISNULL(SRD.Quantity, 0)) AS TotalQuantity,
            CASE
                WHEN ISNULL(SUM(TMP.MUsedQuantity), 0) > 0 THEN ISNULL(SUM(TMP.MUsedQuantity), 0)
                ELSE SUM(ISNULL(SRD.Quantity, 0)) - SUM(ISNULL(SRD.PendingQuantity, 0))
            END AS UsedQuantity
        FROM dbo.StockReceiptDetails SRD
        INNER JOIN #PageHeaders P ON P.StockReceiptId = SRD.StockReceiptId
        LEFT JOIN
        (
            SELECT
                SRBDS.StockReceiptBatchDetailsStockId,
                SUM(ISNULL(SRBD.Quantity, 0)) - SUM(ISNULL(SRBD.AvailableQuantity, 0)) AS MUsedQuantity
            FROM Munim003..StockReceiptBatchDetails SRBD
            INNER JOIN Munim003..StockReceiptBatchDetailsStock SRBDS
                ON SRBD.StockReceiptDetailsId = SRBDS.StockReceiptDetailsId
            GROUP BY SRBDS.StockReceiptBatchDetailsStockId
        ) TMP ON TMP.StockReceiptBatchDetailsStockId = SRD.ReferanceBatchDetailsStockId
        GROUP BY SRD.StockReceiptId
    ) Agg ON Agg.StockReceiptId = PH.StockReceiptId
    LEFT JOIN dbo.LocationMaster LM ON PH.LocationMasterId = LM.LocationMasterId
    LEFT JOIN dbo.PalletMaster PM   ON PH.PalletMasterId   = PM.PalletMasterId
    LEFT JOIN Munim003..CategoryMaster CM ON PH.CategoryMasterId = CM.CategoryMasterId
    LEFT JOIN Munim003..DivisionMaster DM ON PH.DivisionMasterId = DM.DivisionMasterId
    LEFT JOIN Munim003..GodownMaster GM   ON PH.BranchGodownMasterId = GM.GodownMasterId
    LEFT JOIN Munim003..GodownMaster GM1  ON PH.GodownMasterId       = GM1.GodownMasterId
    LEFT JOIN
    (
        SELECT MIN(DataLockTillDate) AS DataLockTillDate, BranchGodownMasterId, CompanyMasterId
        FROM Munim003..CategoryWiseDataLock
        WHERE CategoryMasterId = 459
        GROUP BY BranchGodownMasterId, CompanyMasterId
    ) dt ON dt.BranchGodownMasterId = PH.BranchGodownMasterId
        AND dt.CompanyMasterId      = PH.CompanyMasterId
    ORDER BY
        CASE WHEN @SortColumn = 'DocumentNo'    AND @SortDirection = 'ASC'  THEN PH.DocumentNo END ASC,
        CASE WHEN @SortColumn = 'DocumentNo'    AND @SortDirection = 'DESC' THEN PH.DocumentNo END DESC,
        CASE WHEN @SortColumn = 'DocumentDate'  AND @SortDirection = 'ASC'  THEN PH.DocumentDate END ASC,
        CASE WHEN @SortColumn = 'DocumentDate'  AND @SortDirection = 'DESC' THEN PH.DocumentDate END DESC,
        CASE WHEN @SortColumn = 'BranchName'    AND @SortDirection = 'ASC'  THEN GM.GodownName END ASC,
        CASE WHEN @SortColumn = 'BranchName'    AND @SortDirection = 'DESC' THEN GM.GodownName END DESC,
        CASE WHEN @SortColumn = 'DivisionName'  AND @SortDirection = 'ASC'  THEN DM.DivisionName END ASC,
        CASE WHEN @SortColumn = 'DivisionName'  AND @SortDirection = 'DESC' THEN DM.DivisionName END DESC,
        CASE WHEN @SortColumn = 'TotalQuantity' AND @SortDirection = 'ASC'  THEN ISNULL(Agg.TotalQuantity, 0) END ASC,
        CASE WHEN @SortColumn = 'TotalQuantity' AND @SortDirection = 'DESC' THEN ISNULL(Agg.TotalQuantity, 0) END DESC,
        PH.StockReceiptId DESC;
END
GO
-- <<<< END: WMS_StockReceiptGetPaged.sql <<<<

-- >>>> BEGIN: WMS_LocationTransferGet.sql >>>>
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_LocationTransferGet')
BEGIN
	
	DROP PROCEDURE WMS_LocationTransferGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_LocationTransferGet 
* PURPOSE	: For get the LocationTransfer records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_LocationTransferGet]
(
	@Fromdate DATE='2023-05-01',
	@todate DATE='2023-05-30',
	@currentLocationMasterId NUMERIC(18,0)=0,
	@tolocationMasterId NUMERIC(18,0)=0,
	@palletMasterId NUMERIC(18,0)=0,
	@itemMasterId NUMERIC(18,0)=0,
	@companyMasterId NUMERIC(18,0)=0,
	@branchGodownMasterId NUMERIC(18,0)=0,
	@PageNumber INT = NULL,
	@PageSize INT = NULL,
	@SearchText NVARCHAR(100) = NULL,
	@SortColumn VARCHAR(50) = 'DocumentDate',
	@SortDirection VARCHAR(4) = 'DESC',
	@TotalRecords INT = 0 OUTPUT
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;  
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF @PageNumber IS NOT NULL AND @PageSize IS NOT NULL
	BEGIN
		IF @PageNumber < 1 SET @PageNumber = 1;
		IF @PageSize < 1 SET @PageSize = 25;
		IF @PageSize > 200 SET @PageSize = 200;

		DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
		DECLARE @SearchPattern NVARCHAR(102) = CASE WHEN NULLIF(LTRIM(RTRIM(@SearchText)), '') IS NOT NULL
													THEN '%' + LTRIM(RTRIM(@SearchText)) + '%'
													ELSE NULL END;

		CREATE TABLE #PageHeaders
		(
			LocationTransferId      NUMERIC(18,0) PRIMARY KEY,
			DocumentNo              INT,
			DocumentDate            DATE,
			CurrentLocationMasterId NUMERIC(18,0),
			ToLocationMasterId      NUMERIC(18,0),
			PalletMasterId          NUMERIC(18,0),
			TotalCount              INT
		);

		SELECT
			SR.LocationTransferId,
			SR.DocumentNo,
			SR.DocumentDate,
			SR.CurrentLocationMasterId,
			SR.ToLocationMasterId,
			SR.PalletMasterId,
			ISNULL(LM.LocationName, '')  AS FromLocationName,
			ISNULL(LM1.LocationName, '') AS ToLocationName,
			ISNULL(PM.PalletName, '')    AS PalletName
		INTO #Filtered
		FROM dbo.LocationTransfer SR WITH (NOLOCK)
		LEFT JOIN dbo.LocationMaster LM  WITH (NOLOCK) ON SR.CurrentLocationMasterId = LM.LocationMasterId
		LEFT JOIN dbo.LocationMaster LM1 WITH (NOLOCK) ON SR.ToLocationMasterId      = LM1.LocationMasterId
		LEFT JOIN dbo.PalletMaster PM    WITH (NOLOCK) ON SR.PalletMasterId          = PM.PalletMasterId
		WHERE SR.CompanyMasterId      = @companyMasterId
		  AND SR.BranchGodownMasterId = @branchGodownMasterId
		  AND (@Fromdate IS NULL OR SR.DocumentDate >= @Fromdate)
		  AND (@todate   IS NULL OR SR.DocumentDate <= @todate)
		  AND (@currentLocationMasterId = 0 OR SR.CurrentLocationMasterId = @currentLocationMasterId)
		  AND (@tolocationMasterId      = 0 OR SR.ToLocationMasterId      = @tolocationMasterId)
		  AND (@palletMasterId          = 0 OR SR.PalletMasterId          = @palletMasterId)
		  AND (@itemMasterId            = 0 OR EXISTS (
				SELECT 1 FROM dbo.LocationTransferDetails d WITH (NOLOCK)
				WHERE d.LocationTransferId = SR.LocationTransferId AND d.ItemMasterId = @itemMasterId
		  ))
		  AND (@SearchPattern IS NULL OR (
				CAST(SR.DocumentNo AS NVARCHAR(20)) LIKE @SearchPattern
			 OR LM.LocationName  LIKE @SearchPattern
			 OR LM1.LocationName LIKE @SearchPattern
			 OR PM.PalletName    LIKE @SearchPattern
		  ))
		OPTION (RECOMPILE);

		SELECT @TotalRecords = COUNT(1) FROM #Filtered;

		IF @SortColumn = 'TotalQuantity'
		BEGIN
			INSERT INTO #PageHeaders
			SELECT
				F.LocationTransferId, F.DocumentNo, F.DocumentDate,
				F.CurrentLocationMasterId, F.ToLocationMasterId,
				F.PalletMasterId, @TotalRecords
			FROM #Filtered F
			LEFT JOIN
			(
				SELECT LTD.LocationTransferId, ISNULL(SUM(LTD.Quantity), 0) AS TotalQuantity
				FROM dbo.LocationTransferDetails LTD WITH (NOLOCK)
				INNER JOIN #Filtered F2 ON F2.LocationTransferId = LTD.LocationTransferId
				GROUP BY LTD.LocationTransferId
			) Q ON Q.LocationTransferId = F.LocationTransferId
			ORDER BY
				CASE WHEN @SortDirection = 'ASC'  THEN ISNULL(Q.TotalQuantity, 0) END ASC,
				CASE WHEN @SortDirection = 'DESC' THEN ISNULL(Q.TotalQuantity, 0) END DESC,
				F.LocationTransferId DESC
			OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE);
		END
		ELSE
		BEGIN
			INSERT INTO #PageHeaders
			SELECT
				LocationTransferId, DocumentNo, DocumentDate,
				CurrentLocationMasterId, ToLocationMasterId,
				PalletMasterId, @TotalRecords
			FROM #Filtered
			ORDER BY
				CASE WHEN @SortColumn = 'DocumentNo'       AND @SortDirection = 'ASC'  THEN DocumentNo END ASC,
				CASE WHEN @SortColumn = 'DocumentNo'       AND @SortDirection = 'DESC' THEN DocumentNo END DESC,
				CASE WHEN @SortColumn = 'DocumentDate'     AND @SortDirection = 'ASC'  THEN DocumentDate END ASC,
				CASE WHEN @SortColumn = 'DocumentDate'     AND @SortDirection = 'DESC' THEN DocumentDate END DESC,
				CASE WHEN @SortColumn = 'FromLocationName' AND @SortDirection = 'ASC'  THEN FromLocationName END ASC,
				CASE WHEN @SortColumn = 'FromLocationName' AND @SortDirection = 'DESC' THEN FromLocationName END DESC,
				CASE WHEN @SortColumn = 'ToLocationName'   AND @SortDirection = 'ASC'  THEN ToLocationName END ASC,
				CASE WHEN @SortColumn = 'ToLocationName'   AND @SortDirection = 'DESC' THEN ToLocationName END DESC,
				CASE WHEN @SortColumn = 'PalletName'       AND @SortDirection = 'ASC'  THEN PalletName END ASC,
				CASE WHEN @SortColumn = 'PalletName'       AND @SortDirection = 'DESC' THEN PalletName END DESC,
				LocationTransferId DESC
			OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE);
		END

		SELECT
			PH.LocationTransferId,
			PH.DocumentNo,
			CONVERT(VARCHAR(10), PH.DocumentDate, 105) AS DocumentDate,
			LM.LocationName  AS FROMLocationName,
			LM1.LocationName AS ToLocationName,
			PM.PalletName,
			ISNULL(Agg.UsedQuantity, 0)  AS UsedQuantity,
			ISNULL(Agg.TotalQuantity, 0) AS TotalQuantity
		FROM #PageHeaders PH
		LEFT JOIN
		(
			SELECT
				LTD.LocationTransferId,
				ISNULL(SUM(LTD.Quantity), 0) - ISNULL(SUM(LTD.PendingQuantity), 0) AS UsedQuantity,
				ISNULL(SUM(LTD.Quantity), 0) AS TotalQuantity
			FROM dbo.LocationTransferDetails LTD WITH (NOLOCK)
			INNER JOIN #PageHeaders P ON P.LocationTransferId = LTD.LocationTransferId
			GROUP BY LTD.LocationTransferId
		) Agg ON Agg.LocationTransferId = PH.LocationTransferId
		LEFT JOIN dbo.LocationMaster LM  WITH (NOLOCK) ON PH.CurrentLocationMasterId = LM.LocationMasterId
		LEFT JOIN dbo.LocationMaster LM1 WITH (NOLOCK) ON PH.ToLocationMasterId      = LM1.LocationMasterId
		LEFT JOIN dbo.PalletMaster PM    WITH (NOLOCK) ON PH.PalletMasterId          = PM.PalletMasterId
		ORDER BY
			CASE WHEN @SortColumn = 'DocumentNo'       AND @SortDirection = 'ASC'  THEN PH.DocumentNo END ASC,
			CASE WHEN @SortColumn = 'DocumentNo'       AND @SortDirection = 'DESC' THEN PH.DocumentNo END DESC,
			CASE WHEN @SortColumn = 'DocumentDate'     AND @SortDirection = 'ASC'  THEN PH.DocumentDate END ASC,
			CASE WHEN @SortColumn = 'DocumentDate'     AND @SortDirection = 'DESC' THEN PH.DocumentDate END DESC,
			CASE WHEN @SortColumn = 'FromLocationName' AND @SortDirection = 'ASC'  THEN LM.LocationName END ASC,
			CASE WHEN @SortColumn = 'FromLocationName' AND @SortDirection = 'DESC' THEN LM.LocationName END DESC,
			CASE WHEN @SortColumn = 'ToLocationName'   AND @SortDirection = 'ASC'  THEN LM1.LocationName END ASC,
			CASE WHEN @SortColumn = 'ToLocationName'   AND @SortDirection = 'DESC' THEN LM1.LocationName END DESC,
			CASE WHEN @SortColumn = 'PalletName'       AND @SortDirection = 'ASC'  THEN PM.PalletName END ASC,
			CASE WHEN @SortColumn = 'PalletName'       AND @SortDirection = 'DESC' THEN PM.PalletName END DESC,
			CASE WHEN @SortColumn = 'TotalQuantity'    AND @SortDirection = 'ASC'  THEN ISNULL(Agg.TotalQuantity, 0) END ASC,
			CASE WHEN @SortColumn = 'TotalQuantity'    AND @SortDirection = 'DESC' THEN ISNULL(Agg.TotalQuantity, 0) END DESC,
			PH.LocationTransferId DESC;

		SELECT ISNULL(SUM(LTD.Quantity), 0) AS totalQuantity
		FROM dbo.LocationTransferDetails LTD WITH (NOLOCK)
		INNER JOIN #Filtered F ON F.LocationTransferId = LTD.LocationTransferId;

		DROP TABLE #Filtered;
		DROP TABLE #PageHeaders;
		SET NOCOUNT OFF;
		RETURN;
	END

	DECLARE @sqlString NVARCHAR(max) =''

	SET @sqlString = '
		SELECT 
		SR.LocationTransferId,
		SR.DocumentNo,CONVERT(VARCHAR,SR.DocumentDate, 105) AS DocumentDate,
		LM.LocationName AS FROMLocationName,LM1.LocationName AS ToLocationName,PM.PalletName,--IM.ItemName,
		SR1.UsedQuantity
		,(SELECT SUM(Quantity) FROM LocationTransferDetails WHERE LocationTransferId = SR.LocationTransferId) AS TotalQuantity
		FROM LocationTransfer SR With (Nolock)
		--LEFT JOIN LocationTransferDetails SRD
		--ON SR.LocationTransferId = SRD.LocationTransferId
		LEFT JOIN  ( 
		SELECT  
		ISNULL(SUM(Quantity),0) - ISNULL(SUM(PendingQuantity),0) AS UsedQuantity
		,LocationTransferId
		FROM LocationTransferDetails
		GROUP BY LocationTransferId
		)SR1
		ON SR1.LocationTransferId = SR.LocationTransferId
		LEFT JOIN LocationMaster LM
		ON SR.CurrentLocationMasterId = LM.LocationMasterId
		LEFT JOIN LocationMaster LM1
		ON SR.ToLocationMasterId = LM1.LocationMasterId
		LEFT JOIN PalletMaster PM
		ON SR.PalletMasterId = PM.PalletMasterId
		--LEFT JOIN Munim003..ItemMaster IM
		--ON SRD.ItemMasterId = IM.ItemMasterId
		WHERE 
		SR.CompanyMasterId = ' +  CONVERT(VARCHAR(18),@companyMasterId) +' AND
		SR.BranchGodownMasterId = ' +  CONVERT(VARCHAR(18),@branchGodownMasterId) +' AND
		SR.DocumentDate >=''' + CONVERT(VARCHAR(18),@Fromdate) + ''' AND
		SR.DocumentDate <=''' + CONVERT(VARCHAR(18),@todate) +''''

		IF @currentLocationMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.CurrentLocationMasterId = ' +  CONVERT(VARCHAR(18),@currentLocationMasterId)
		END
		IF @tolocationMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.ToLocationMasterId = ' +  CONVERT(VARCHAR(18),@tolocationMasterId) 
		END
		IF @palletMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.PalletMasterId = ' +  CONVERT(VARCHAR(18),@palletMasterId) 
		END
		IF @itemMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SRD.ItemMasterId = ' +  CONVERT(VARCHAR(18),@itemMasterId) 
		END
		
		
		EXEC (@sqlString)


	SET NOCOUNT OFF

END

				   
		
GO
-- <<<< END: WMS_LocationTransferGet.sql <<<<

-- >>>> BEGIN: WMS_PalletTransferGet.sql >>>>
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_PalletTransferGet')
BEGIN
	
	DROP PROCEDURE WMS_PalletTransferGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_PalletTransferGet 
* PURPOSE	: For get the PalletTransfer records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_PalletTransferGet]
(
	@Fromdate date='2023-05-01',
	@todate date='2023-05-30',
	@FromPalletMasterId NUMERIC(18,0)=0,
	@toPalletMasterId NUMERIC(18,0)=0,
	@FromlocationMasterId NUMERIC(18,0)=0,
	@tolocationMasterId NUMERIC(18,0)=0,
	@itemMasterId NUMERIC(18,0)=0,
	@companyMasterId NUMERIC(18,0)=0,
	@branchGodownMasterId NUMERIC(18,0)=0,
	@PageNumber INT = NULL,
	@PageSize INT = NULL,
	@SearchText NVARCHAR(100) = NULL,
	@SortColumn VARCHAR(50) = 'DocumentDate',
	@SortDirection VARCHAR(4) = 'DESC',
	@TotalRecords INT = 0 OUTPUT
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;    
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF @PageNumber IS NOT NULL AND @PageSize IS NOT NULL
	BEGIN
		IF @PageNumber < 1 SET @PageNumber = 1;
		IF @PageSize < 1 SET @PageSize = 25;
		IF @PageSize > 200 SET @PageSize = 200;

		DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
		DECLARE @SearchPattern NVARCHAR(102) = CASE WHEN NULLIF(LTRIM(RTRIM(@SearchText)), '') IS NOT NULL
													THEN '%' + LTRIM(RTRIM(@SearchText)) + '%'
													ELSE NULL END;

		CREATE TABLE #PageHeaders
		(
			PalletTransferId     NUMERIC(18,0) PRIMARY KEY,
			DocumentNo           INT,
			DocumentDate         DATE,
			FromLocationMasterId NUMERIC(18,0),
			ToLocationMasterId   NUMERIC(18,0),
			FromPalletMasterId   NUMERIC(18,0),
			ToPalletMasterId     NUMERIC(18,0),
			TotalCount           INT
		);

		SELECT
			SR.PalletTransferId,
			SR.DocumentNo,
			SR.DocumentDate,
			SR.FromLocationMasterId,
			SR.ToLocationMasterId,
			SR.FromPalletMasterId,
			SR.ToPalletMasterId,
			ISNULL(LM.LocationName, '')  AS FromLocationName,
			ISNULL(LM1.LocationName, '') AS ToLocationName,
			ISNULL(PM.PalletName, '')    AS FromPalletName,
			ISNULL(PM1.PalletName, '')   AS ToPalletName
		INTO #Filtered
		FROM dbo.PalletTransfer SR WITH (NOLOCK)
		LEFT JOIN dbo.LocationMaster LM  WITH (NOLOCK) ON SR.FromLocationMasterId = LM.LocationMasterId
		LEFT JOIN dbo.LocationMaster LM1 WITH (NOLOCK) ON SR.ToLocationMasterId   = LM1.LocationMasterId
		LEFT JOIN dbo.PalletMaster PM    WITH (NOLOCK) ON SR.FromPalletMasterId   = PM.PalletMasterId
		LEFT JOIN dbo.PalletMaster PM1   WITH (NOLOCK) ON SR.ToPalletMasterId     = PM1.PalletMasterId
		WHERE SR.CompanyMasterId      = @companyMasterId
		  AND SR.BranchGodownMasterId = @branchGodownMasterId
		  AND (@Fromdate IS NULL OR SR.DocumentDate >= @Fromdate)
		  AND (@todate   IS NULL OR SR.DocumentDate <= @todate)
		  AND (@FromPalletMasterId   = 0 OR SR.FromPalletMasterId   = @FromPalletMasterId)
		  AND (@toPalletMasterId     = 0 OR SR.ToPalletMasterId     = @toPalletMasterId)
		  AND (@FromlocationMasterId = 0 OR SR.FromLocationMasterId = @FromlocationMasterId)
		  AND (@tolocationMasterId   = 0 OR SR.ToLocationMasterId   = @tolocationMasterId)
		  AND (@itemMasterId         = 0 OR EXISTS (
				SELECT 1 FROM dbo.PalletTransferDetails d WITH (NOLOCK)
				WHERE d.PalletTransferId = SR.PalletTransferId AND d.ItemMasterId = @itemMasterId
		  ))
		  AND (@SearchPattern IS NULL OR (
				CAST(SR.DocumentNo AS NVARCHAR(20)) LIKE @SearchPattern
			 OR LM.LocationName  LIKE @SearchPattern
			 OR LM1.LocationName LIKE @SearchPattern
			 OR PM.PalletName    LIKE @SearchPattern
			 OR PM1.PalletName   LIKE @SearchPattern
		  ))
		OPTION (RECOMPILE);

		SELECT @TotalRecords = COUNT(1) FROM #Filtered;

		IF @SortColumn = 'TotalQuantity'
		BEGIN
			INSERT INTO #PageHeaders
			SELECT
				F.PalletTransferId, F.DocumentNo, F.DocumentDate,
				F.FromLocationMasterId, F.ToLocationMasterId,
				F.FromPalletMasterId, F.ToPalletMasterId,
				@TotalRecords
			FROM #Filtered F
			LEFT JOIN
			(
				SELECT PTD.PalletTransferId, ISNULL(SUM(PTD.Quantity), 0) AS TotalQuantity
				FROM dbo.PalletTransferDetails PTD WITH (NOLOCK)
				INNER JOIN #Filtered F2 ON F2.PalletTransferId = PTD.PalletTransferId
				GROUP BY PTD.PalletTransferId
			) Q ON Q.PalletTransferId = F.PalletTransferId
			ORDER BY
				CASE WHEN @SortDirection = 'ASC'  THEN ISNULL(Q.TotalQuantity, 0) END ASC,
				CASE WHEN @SortDirection = 'DESC' THEN ISNULL(Q.TotalQuantity, 0) END DESC,
				F.PalletTransferId DESC
			OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE);
		END
		ELSE
		BEGIN
			INSERT INTO #PageHeaders
			SELECT
				PalletTransferId, DocumentNo, DocumentDate,
				FromLocationMasterId, ToLocationMasterId,
				FromPalletMasterId, ToPalletMasterId,
				@TotalRecords
			FROM #Filtered
			ORDER BY
				CASE WHEN @SortColumn = 'DocumentNo'       AND @SortDirection = 'ASC'  THEN DocumentNo END ASC,
				CASE WHEN @SortColumn = 'DocumentNo'       AND @SortDirection = 'DESC' THEN DocumentNo END DESC,
				CASE WHEN @SortColumn = 'DocumentDate'     AND @SortDirection = 'ASC'  THEN DocumentDate END ASC,
				CASE WHEN @SortColumn = 'DocumentDate'     AND @SortDirection = 'DESC' THEN DocumentDate END DESC,
				CASE WHEN @SortColumn = 'FromPalletName'   AND @SortDirection = 'ASC'  THEN FromPalletName END ASC,
				CASE WHEN @SortColumn = 'FromPalletName'   AND @SortDirection = 'DESC' THEN FromPalletName END DESC,
				CASE WHEN @SortColumn = 'ToPalletName'     AND @SortDirection = 'ASC'  THEN ToPalletName END ASC,
				CASE WHEN @SortColumn = 'ToPalletName'     AND @SortDirection = 'DESC' THEN ToPalletName END DESC,
				CASE WHEN @SortColumn = 'FromLocationName' AND @SortDirection = 'ASC'  THEN FromLocationName END ASC,
				CASE WHEN @SortColumn = 'FromLocationName' AND @SortDirection = 'DESC' THEN FromLocationName END DESC,
				CASE WHEN @SortColumn = 'ToLocationName'   AND @SortDirection = 'ASC'  THEN ToLocationName END ASC,
				CASE WHEN @SortColumn = 'ToLocationName'   AND @SortDirection = 'DESC' THEN ToLocationName END DESC,
				PalletTransferId DESC
			OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE);
		END

		SELECT
			PH.PalletTransferId,
			PH.DocumentNo,
			CONVERT(VARCHAR(10), PH.DocumentDate, 105) AS DocumentDate,
			LM.LocationName  AS FromLocationName,
			LM1.LocationName AS ToLocationName,
			PM.PalletName    AS FromPalletName,
			PM1.PalletName   AS ToPalletName,
			ISNULL(Agg.UsedQuantity, 0)  AS UsedQuantity,
			ISNULL(Agg.TotalQuantity, 0) AS TotalQuantity
		FROM #PageHeaders PH
		LEFT JOIN
		(
			SELECT
				PTD.PalletTransferId,
				ISNULL(SUM(PTD.Quantity), 0) - ISNULL(SUM(PTD.PendingQuantity), 0) AS UsedQuantity,
				ISNULL(SUM(PTD.Quantity), 0) AS TotalQuantity
			FROM dbo.PalletTransferDetails PTD WITH (NOLOCK)
			INNER JOIN #PageHeaders P ON P.PalletTransferId = PTD.PalletTransferId
			GROUP BY PTD.PalletTransferId
		) Agg ON Agg.PalletTransferId = PH.PalletTransferId
		LEFT JOIN dbo.LocationMaster LM  WITH (NOLOCK) ON PH.FromLocationMasterId = LM.LocationMasterId
		LEFT JOIN dbo.LocationMaster LM1 WITH (NOLOCK) ON PH.ToLocationMasterId   = LM1.LocationMasterId
		LEFT JOIN dbo.PalletMaster PM    WITH (NOLOCK) ON PH.FromPalletMasterId   = PM.PalletMasterId
		LEFT JOIN dbo.PalletMaster PM1   WITH (NOLOCK) ON PH.ToPalletMasterId     = PM1.PalletMasterId
		ORDER BY
			CASE WHEN @SortColumn = 'DocumentNo'       AND @SortDirection = 'ASC'  THEN PH.DocumentNo END ASC,
			CASE WHEN @SortColumn = 'DocumentNo'       AND @SortDirection = 'DESC' THEN PH.DocumentNo END DESC,
			CASE WHEN @SortColumn = 'DocumentDate'     AND @SortDirection = 'ASC'  THEN PH.DocumentDate END ASC,
			CASE WHEN @SortColumn = 'DocumentDate'     AND @SortDirection = 'DESC' THEN PH.DocumentDate END DESC,
			CASE WHEN @SortColumn = 'FromPalletName'   AND @SortDirection = 'ASC'  THEN PM.PalletName END ASC,
			CASE WHEN @SortColumn = 'FromPalletName'   AND @SortDirection = 'DESC' THEN PM.PalletName END DESC,
			CASE WHEN @SortColumn = 'ToPalletName'     AND @SortDirection = 'ASC'  THEN PM1.PalletName END ASC,
			CASE WHEN @SortColumn = 'ToPalletName'     AND @SortDirection = 'DESC' THEN PM1.PalletName END DESC,
			CASE WHEN @SortColumn = 'FromLocationName' AND @SortDirection = 'ASC'  THEN LM.LocationName END ASC,
			CASE WHEN @SortColumn = 'FromLocationName' AND @SortDirection = 'DESC' THEN LM.LocationName END DESC,
			CASE WHEN @SortColumn = 'ToLocationName'   AND @SortDirection = 'ASC'  THEN LM1.LocationName END ASC,
			CASE WHEN @SortColumn = 'ToLocationName'   AND @SortDirection = 'DESC' THEN LM1.LocationName END DESC,
			CASE WHEN @SortColumn = 'TotalQuantity'    AND @SortDirection = 'ASC'  THEN ISNULL(Agg.TotalQuantity, 0) END ASC,
			CASE WHEN @SortColumn = 'TotalQuantity'    AND @SortDirection = 'DESC' THEN ISNULL(Agg.TotalQuantity, 0) END DESC,
			PH.PalletTransferId DESC;

		SELECT ISNULL(SUM(PTD.Quantity), 0) AS totalQuantity
		FROM dbo.PalletTransferDetails PTD WITH (NOLOCK)
		INNER JOIN #Filtered F ON F.PalletTransferId = PTD.PalletTransferId;

		DROP TABLE #Filtered;
		DROP TABLE #PageHeaders;
		SET NOCOUNT OFF;
		RETURN;
	END

	DECLARE @sqlString NVARCHAR(max) =''

	SET @sqlString = '
		SELECT 
		SR.PalletTransferId,
		SR.DocumentNo,CONVERT(VARCHAR,SR.DocumentDate, 105) AS DocumentDate,
		LM.LocationName AS FromLocationName,LM1.LocationName AS ToLocationName
		,PM.PalletName AS FromPalletName,PM1.PalletName AS ToPalletName,--IM.ItemName,
		SR1.UsedQuantity
		,(SELECT SUM(Quantity) FROM PalletTransferDetails WHERE PalletTransferId = SR.PalletTransferId) AS TotalQuantity	
		FROM PalletTransfer SR With (Nolock)
		--LEFT JOIN PalletTransferDetails SRD
		--ON SR.PalletTransferId = SRD.PalletTransferId
		LEFT JOIN  ( 
		SELECT  
		ISNULL(SUM(Quantity),0) - ISNULL(SUM(PendingQuantity),0) AS UsedQuantity
		,PalletTransferId
		FROM PalletTransferDetails 
		GROUP BY PalletTransferId
		)SR1
		ON SR1.PalletTransferId = SR.PalletTransferId
		LEFT JOIN LocationMaster LM
		ON SR.FromLocationMasterId = LM.LocationMasterId
		LEFT JOIN LocationMaster LM1
		ON SR.ToLocationMasterId = LM1.LocationMasterId
		LEFT JOIN PalletMaster PM
		ON SR.FromPalletMasterId = PM.PalletMasterId
		LEFT JOIN PalletMaster PM1
		ON SR.ToPalletMasterId = PM1.PalletMasterId
		--LEFT JOIN Munim003..ItemMaster IM
		--ON SRD.ItemMasterId = IM.ItemMasterId
		WHERE 
		SR.CompanyMasterId = ' +  CONVERT(VARCHAR(18),@companyMasterId) +' AND
		SR.BranchGodownMasterId = ' +  CONVERT(VARCHAR(18),@branchGodownMasterId) +' AND
		SR.DocumentDate >=''' + CONVERT(VARCHAR(18),@Fromdate) + ''' AND
		SR.DocumentDate <=''' + CONVERT(VARCHAR(18),@todate) +''''

		IF @FromPalletMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.FromPalletMasterId = ' +  CONVERT(VARCHAR(18),@FromPalletMasterId)
		END
		IF @toPalletMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.ToPalletMasterId= ' +  CONVERT(VARCHAR(18),@toPalletMasterId) 
		END
		IF @FromlocationMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.FromLocationMasterId = ' +  CONVERT(VARCHAR(18),@FromlocationMasterId) 
		END
		IF @tolocationMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.ToLocationMasterId = ' +  CONVERT(VARCHAR(18),@tolocationMasterId) 
		END
		IF @itemMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SRD.ItemMasterId = ' +  CONVERT(VARCHAR(18),@itemMasterId) 
		END
	

		
		EXEC (@sqlString)


	SET NOCOUNT OFF

END
GO
-- <<<< END: WMS_PalletTransferGet.sql <<<<

-- >>>> BEGIN: WMS_ItemConvertGet.sql >>>>
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertGet')
BEGIN
	
	DROP PROCEDURE WMS_ItemConvertGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertGet 
* PURPOSE	: For get the ItemConvert records 
* REMARKS	: 
* CREATED ON: 24.04.2023
* AUTHOR	:Nisargi Patel
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertGet]
(
	@Fromdate date='2023-04-01',
	@todate date='2023-04-30',
	@FromPalletMasterId NUMERIC(18,0)=0,
	@toPalletMasterId NUMERIC(18,0)=0,
	@FromItemMasterId NUMERIC(18,0)=0,
	@toItemMasterId NUMERIC(18,0)=0,
	@companyMasterId NUMERIC(18,0)=0,
	@branchGodownMasterId NUMERIC(18,0)=0,
	@PageNumber INT = NULL,
	@PageSize INT = NULL,
	@SearchText NVARCHAR(100) = NULL,
	@SortColumn VARCHAR(50) = 'DocumentDate',
	@SortDirection VARCHAR(4) = 'DESC',
	@TotalRecords INT = 0 OUTPUT
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;  
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF @PageNumber IS NOT NULL AND @PageSize IS NOT NULL
	BEGIN
		IF @PageNumber < 1 SET @PageNumber = 1;
		IF @PageSize < 1 SET @PageSize = 25;
		IF @PageSize > 200 SET @PageSize = 200;

		DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
		DECLARE @SearchPattern NVARCHAR(102) = CASE WHEN NULLIF(LTRIM(RTRIM(@SearchText)), '') IS NOT NULL
													THEN '%' + LTRIM(RTRIM(@SearchText)) + '%'
													ELSE NULL END;

		CREATE TABLE #PageHeaders
		(
			ItemConvertId        NUMERIC(18,0) PRIMARY KEY,
			DocumentNo           INT,
			DocumentDate         DATE,
			FromLocationMasterId NUMERIC(18,0),
			ToLocationMasterId   NUMERIC(18,0),
			FromPalletMasterId   NUMERIC(18,0),
			ToPalletMasterId     NUMERIC(18,0),
			BranchGodownMasterId NUMERIC(18,0),
			CompanyMasterId      NUMERIC(18,0),
			TotalCount           INT
		);

		SELECT
			SR.ItemConvertId,
			SR.DocumentNo,
			SR.DocumentDate,
			SR.FromLocationMasterId,
			SR.ToLocationMasterId,
			SR.FromPalletMasterId,
			SR.ToPalletMasterId,
			SR.BranchGodownMasterId,
			SR.CompanyMasterId,
			ISNULL(GM.GodownName, '') AS BranchName
		INTO #Filtered
		FROM dbo.ItemConvert SR WITH (NOLOCK)
		LEFT JOIN dbo.LocationMaster LM     WITH (NOLOCK) ON SR.FromLocationMasterId = LM.LocationMasterId
		LEFT JOIN dbo.LocationMaster LM1    WITH (NOLOCK) ON SR.ToLocationMasterId   = LM1.LocationMasterId
		LEFT JOIN dbo.PalletMaster PM       WITH (NOLOCK) ON SR.FromPalletMasterId   = PM.PalletMasterId
		LEFT JOIN dbo.PalletMaster PM1      WITH (NOLOCK) ON SR.ToPalletMasterId     = PM1.PalletMasterId
		LEFT JOIN Munim003..GodownMaster GM WITH (NOLOCK) ON SR.BranchGodownMasterId = GM.GodownMasterId
		WHERE SR.CompanyMasterId      = @companyMasterId
		  AND SR.BranchGodownMasterId = @branchGodownMasterId
		  AND (@Fromdate IS NULL OR SR.DocumentDate >= @Fromdate)
		  AND (@todate   IS NULL OR SR.DocumentDate <= @todate)
		  AND (@FromPalletMasterId = 0 OR SR.FromPalletMasterId = @FromPalletMasterId)
		  AND (@toPalletMasterId   = 0 OR SR.ToPalletMasterId   = @toPalletMasterId)
		  AND (@FromItemMasterId   = 0 OR EXISTS (
				SELECT 1 FROM dbo.ItemConvertDetails d WITH (NOLOCK)
				WHERE d.ItemConvertId = SR.ItemConvertId AND d.ItemMasterId = @FromItemMasterId
		  ))
		  AND (@toItemMasterId     = 0 OR EXISTS (
				SELECT 1 FROM dbo.ItemConvertDetails d WITH (NOLOCK)
				WHERE d.ItemConvertId = SR.ItemConvertId AND d.ItemMasterId = @toItemMasterId
		  ))
		  AND (@SearchPattern IS NULL OR (
				CAST(SR.DocumentNo AS NVARCHAR(20)) LIKE @SearchPattern
			 OR LM.LocationName  LIKE @SearchPattern
			 OR LM1.LocationName LIKE @SearchPattern
			 OR PM.PalletName    LIKE @SearchPattern
			 OR PM1.PalletName   LIKE @SearchPattern
		  ))
		OPTION (RECOMPILE);

		SELECT @TotalRecords = COUNT(1) FROM #Filtered;

		IF @SortColumn IN ('TotalOWQuantity', 'TotalIWQuantity')
		BEGIN
			INSERT INTO #PageHeaders
			SELECT
				F.ItemConvertId, F.DocumentNo, F.DocumentDate,
				F.FromLocationMasterId, F.ToLocationMasterId,
				F.FromPalletMasterId, F.ToPalletMasterId,
				F.BranchGodownMasterId, F.CompanyMasterId,
				@TotalRecords
			FROM #Filtered F
			LEFT JOIN
			(
				SELECT
					ICD.ItemConvertId,
					SUM(CASE WHEN ICD.TransactionType = 'O' THEN ISNULL(ICD.Quantity, 0) ELSE 0 END) AS TotalOWQuantity,
					SUM(CASE WHEN ICD.TransactionType = 'I' THEN ISNULL(ICD.Quantity, 0) ELSE 0 END) AS TotalIWQuantity
				FROM dbo.ItemConvertDetails ICD WITH (NOLOCK)
				INNER JOIN #Filtered F2 ON F2.ItemConvertId = ICD.ItemConvertId
				GROUP BY ICD.ItemConvertId
			) Q ON Q.ItemConvertId = F.ItemConvertId
			ORDER BY
				CASE WHEN @SortColumn = 'TotalOWQuantity' AND @SortDirection = 'ASC'  THEN ISNULL(Q.TotalOWQuantity, 0) END ASC,
				CASE WHEN @SortColumn = 'TotalOWQuantity' AND @SortDirection = 'DESC' THEN ISNULL(Q.TotalOWQuantity, 0) END DESC,
				CASE WHEN @SortColumn = 'TotalIWQuantity' AND @SortDirection = 'ASC'  THEN ISNULL(Q.TotalIWQuantity, 0) END ASC,
				CASE WHEN @SortColumn = 'TotalIWQuantity' AND @SortDirection = 'DESC' THEN ISNULL(Q.TotalIWQuantity, 0) END DESC,
				F.ItemConvertId DESC
			OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE);
		END
		ELSE
		BEGIN
			INSERT INTO #PageHeaders
			SELECT
				ItemConvertId, DocumentNo, DocumentDate,
				FromLocationMasterId, ToLocationMasterId,
				FromPalletMasterId, ToPalletMasterId,
				BranchGodownMasterId, CompanyMasterId,
				@TotalRecords
			FROM #Filtered
			ORDER BY
				CASE WHEN @SortColumn = 'DocumentNo'   AND @SortDirection = 'ASC'  THEN DocumentNo END ASC,
				CASE WHEN @SortColumn = 'DocumentNo'   AND @SortDirection = 'DESC' THEN DocumentNo END DESC,
				CASE WHEN @SortColumn = 'DocumentDate' AND @SortDirection = 'ASC'  THEN DocumentDate END ASC,
				CASE WHEN @SortColumn = 'DocumentDate' AND @SortDirection = 'DESC' THEN DocumentDate END DESC,
				CASE WHEN @SortColumn = 'BranchName'   AND @SortDirection = 'ASC'  THEN BranchName END ASC,
				CASE WHEN @SortColumn = 'BranchName'   AND @SortDirection = 'DESC' THEN BranchName END DESC,
				ItemConvertId DESC
			OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE);
		END

		SELECT
			PH.ItemConvertId,
			PH.DocumentNo,
			CONVERT(VARCHAR(10), PH.DocumentDate, 105) AS DocumentDate,
			LM.LocationName  AS FromLocationName,
			LM1.LocationName AS ToLocationName,
			PM.PalletName    AS FromPalletName,
			PM1.PalletName   AS ToPalletName,
			CASE
				WHEN PH.DocumentDate > dt.DataLockTillDate THEN ISNULL(Agg.UsedQuantity, 0)
				ELSE ISNULL(Agg.TotalOWQuantity, 0)
			END AS UsedQuantity,
			ISNULL(Agg.TotalOWQuantity, 0) AS TotalOWQuantity,
			ISNULL(Agg.TotalIWQuantity, 0) AS TotalIWQuantity,
			GM.GodownName AS BranchName
		FROM #PageHeaders PH
		LEFT JOIN
		(
			SELECT
				ICD.ItemConvertId,
				ISNULL(SUM(ICD.Quantity), 0) - ISNULL(SUM(ICD.PendingQuantity), 0) AS UsedQuantity,
				SUM(CASE WHEN ICD.TransactionType = 'O' THEN ISNULL(ICD.Quantity, 0) ELSE 0 END) AS TotalOWQuantity,
				SUM(CASE WHEN ICD.TransactionType = 'I' THEN ISNULL(ICD.Quantity, 0) ELSE 0 END) AS TotalIWQuantity
			FROM dbo.ItemConvertDetails ICD WITH (NOLOCK)
			INNER JOIN #PageHeaders P ON P.ItemConvertId = ICD.ItemConvertId
			GROUP BY ICD.ItemConvertId
		) Agg ON Agg.ItemConvertId = PH.ItemConvertId
		LEFT JOIN dbo.LocationMaster LM     WITH (NOLOCK) ON PH.FromLocationMasterId = LM.LocationMasterId
		LEFT JOIN dbo.LocationMaster LM1    WITH (NOLOCK) ON PH.ToLocationMasterId   = LM1.LocationMasterId
		LEFT JOIN dbo.PalletMaster PM       WITH (NOLOCK) ON PH.FromPalletMasterId   = PM.PalletMasterId
		LEFT JOIN dbo.PalletMaster PM1      WITH (NOLOCK) ON PH.ToPalletMasterId     = PM1.PalletMasterId
		LEFT JOIN Munim003..GodownMaster GM WITH (NOLOCK) ON PH.BranchGodownMasterId = GM.GodownMasterId
		LEFT JOIN
		(
			SELECT MIN(DataLockTillDate) AS DataLockTillDate, BranchGodownMasterId, CompanyMasterId
			FROM Munim003..CategoryWiseDataLock WITH (NOLOCK)
			WHERE CategoryMasterId = 459
			GROUP BY BranchGodownMasterId, CompanyMasterId
		) dt ON dt.BranchGodownMasterId = PH.BranchGodownMasterId
			AND dt.CompanyMasterId      = PH.CompanyMasterId
		ORDER BY
			CASE WHEN @SortColumn = 'DocumentNo'      AND @SortDirection = 'ASC'  THEN PH.DocumentNo END ASC,
			CASE WHEN @SortColumn = 'DocumentNo'      AND @SortDirection = 'DESC' THEN PH.DocumentNo END DESC,
			CASE WHEN @SortColumn = 'DocumentDate'    AND @SortDirection = 'ASC'  THEN PH.DocumentDate END ASC,
			CASE WHEN @SortColumn = 'DocumentDate'    AND @SortDirection = 'DESC' THEN PH.DocumentDate END DESC,
			CASE WHEN @SortColumn = 'BranchName'      AND @SortDirection = 'ASC'  THEN GM.GodownName END ASC,
			CASE WHEN @SortColumn = 'BranchName'      AND @SortDirection = 'DESC' THEN GM.GodownName END DESC,
			CASE WHEN @SortColumn = 'TotalOWQuantity' AND @SortDirection = 'ASC'  THEN ISNULL(Agg.TotalOWQuantity, 0) END ASC,
			CASE WHEN @SortColumn = 'TotalOWQuantity' AND @SortDirection = 'DESC' THEN ISNULL(Agg.TotalOWQuantity, 0) END DESC,
			CASE WHEN @SortColumn = 'TotalIWQuantity' AND @SortDirection = 'ASC'  THEN ISNULL(Agg.TotalIWQuantity, 0) END ASC,
			CASE WHEN @SortColumn = 'TotalIWQuantity' AND @SortDirection = 'DESC' THEN ISNULL(Agg.TotalIWQuantity, 0) END DESC,
			PH.ItemConvertId DESC;

		SELECT
			ISNULL(SUM(CASE WHEN ICD.TransactionType = 'O' THEN ISNULL(ICD.Quantity, 0) ELSE 0 END), 0) AS totalOWQuantity,
			ISNULL(SUM(CASE WHEN ICD.TransactionType = 'I' THEN ISNULL(ICD.Quantity, 0) ELSE 0 END), 0) AS totalIWQuantity
		FROM dbo.ItemConvertDetails ICD WITH (NOLOCK)
		INNER JOIN #Filtered F ON F.ItemConvertId = ICD.ItemConvertId;

		DROP TABLE #Filtered;
		DROP TABLE #PageHeaders;
		SET NOCOUNT OFF;
		RETURN;
	END

	DECLARE @sqlString NVARCHAR(max) =''

	SET @sqlString = '
		SELECT 
		SR.ItemConvertId,
		SR.DocumentNo,CONVERT(VARCHAR,SR.DocumentDate, 105) AS DocumentDate,
		LM.LocationName AS FromLocationName,LM1.LocationName AS ToLocationName
		,PM.PalletName AS FromPalletName,PM1.PalletName AS ToPalletName
		--ICD2.ItemName AS FromItemName,ICD3.ItemName AS ToItemName,
		--SR1.UsedQuantity
		,case when sr.DocumentDate> dt.DataLockTillDate then ISNULL(SR1.UsedQuantity,0) else (SELECT SUM(Quantity) FROM ItemConvertDetails where TransactionType = ''O'' AND ItemConvertId = SR.ItemConvertId) end AS UsedQuantity
		,(SELECT SUM(Quantity) FROM ItemConvertDetails WHERE TransactionType = ''O'' AND ItemConvertId = SR.ItemConvertId) AS TotalOWQuantity
		,(SELECT SUM(Quantity) FROM ItemConvertDetails WHERE TransactionType = ''I'' AND ItemConvertId = SR.ItemConvertId) AS TotalIWQuantity
		,GM.GodownName AS BranchName
		FROM ItemConvert SR With (Nolock)
		LEFT JOIN  ( 
		SELECT  
		ISNULL(SUM(Quantity),0) - ISNULL(SUM(PendingQuantity),0) AS UsedQuantity
		,ItemConvertId
		FROM ItemConvertDetails 
		GROUP BY ItemConvertId
		)SR1
		ON SR1.ItemConvertId = SR.ItemConvertId
		LEFT JOIN LocationMaster LM
		ON SR.FromLocationMasterId = LM.LocationMasterId
		LEFT JOIN LocationMaster LM1
		ON SR.ToLocationMasterId = LM1.LocationMasterId
		LEFT JOIN PalletMaster PM
		ON SR.FromPalletMasterId = PM.PalletMasterId
		LEFT JOIN PalletMaster PM1
		ON SR.ToPalletMasterId = PM1.PalletMasterId
		LEFT JOIN Munim003..GodownMaster GM
		ON  SR.BranchGodownMasterId = GM.GodownMasterId
		--LEFT JOIN Munim003..ItemMaster IM
		--ON SRD.FromItemMasterId = IM.ItemMasterId
		--LEFT JOIN Munim003..ItemMaster IM1
		--ON SRD.ToItemMasterId = IM1.ItemMasterId
		left join (select min(DataLockTillDate)DataLockTillDate,BranchGodownMasterId,CompanyMasterId from Munim003..CategoryWiseDataLock
		where CategoryMasterId=459 group by BranchGodownMasterId,CompanyMasterId)dt on dt.BranchGodownMasterId=sr.BranchGodownMasterId
		and dt.CompanyMasterId=sr.CompanyMasterId 
		WHERE 
		SR.CompanyMasterId = ' +  CONVERT(VARCHAR(18),@companyMasterId) +' AND
		SR.BranchGodownMasterId = ' +  CONVERT(VARCHAR(18),@branchGodownMasterId) +' AND
		SR.DocumentDate >=''' + CONVERT(VARCHAR(18),@Fromdate) + ''' AND
		SR.DocumentDate <=''' + CONVERT(VARCHAR(18),@todate) +''''

		IF @FromPalletMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.FromPalletMasterId = ' +  CONVERT(VARCHAR(18),@FromPalletMasterId)
		END
		IF @toPalletMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.ToPalletMasterId= ' +  CONVERT(VARCHAR(18),@toPalletMasterId) 
		END
		IF @FromItemMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.FromItemMasterId = ' +  CONVERT(VARCHAR(18),@FromItemMasterId) 
		END
		IF @toItemMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.ToItemMasterId = ' +  CONVERT(VARCHAR(18),@toItemMasterId) 
		END
		
	

		
		EXEC (@sqlString)


	SET NOCOUNT OFF

END

				   
		
GO
-- <<<< END: WMS_ItemConvertGet.sql <<<<

-- >>>> BEGIN: WMS_ItemConvertGetPaged.sql >>>>
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'WMS_ItemConvertGetPaged')
BEGIN
    DROP PROCEDURE dbo.WMS_ItemConvertGetPaged
END
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/*
================================================================================
PROCEDURE : dbo.WMS_ItemConvertGetPaged
PURPOSE   : High-performance server-side paged, searchable, sortable ItemConvert
            list. Filters & pages headers first, then aggregates details only
            for the returned page.
================================================================================
*/
CREATE PROCEDURE dbo.WMS_ItemConvertGetPaged
(
    @Fromdate             DATE = NULL,
    @Todate               DATE = NULL,
    @FromPalletMasterId   NUMERIC(18,0) = 0,
    @ToPalletMasterId     NUMERIC(18,0) = 0,
    @FromItemMasterId     NUMERIC(18,0) = 0,
    @ToItemMasterId       NUMERIC(18,0) = 0,
    @CompanyMasterId      NUMERIC(18,0) = 0,
    @BranchGodownMasterId NUMERIC(18,0) = 0,
    @PageNumber           INT = 1,
    @PageSize             INT = 25,
    @SearchText           NVARCHAR(100) = NULL,
    @SortColumn           VARCHAR(50) = 'DocumentDate',
    @SortDirection        VARCHAR(4) = 'DESC',
    @TotalRecords         INT = 0 OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

    IF @PageNumber < 1 SET @PageNumber = 1;
    IF @PageSize < 1 SET @PageSize = 25;
    IF @PageSize > 200 SET @PageSize = 200;

    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    DECLARE @SearchPattern NVARCHAR(102) = CASE WHEN NULLIF(LTRIM(RTRIM(@SearchText)), '') IS NOT NULL
                                                THEN '%' + LTRIM(RTRIM(@SearchText)) + '%'
                                                ELSE NULL END;

    CREATE TABLE #PageHeaders
    (
        ItemConvertId        NUMERIC(18,0) PRIMARY KEY,
        DocumentNo           INT,
        DocumentDate         DATE,
        FromLocationMasterId NUMERIC(18,0),
        ToLocationMasterId   NUMERIC(18,0),
        FromPalletMasterId   NUMERIC(18,0),
        ToPalletMasterId     NUMERIC(18,0),
        BranchGodownMasterId NUMERIC(18,0),
        CompanyMasterId      NUMERIC(18,0),
        TotalCount           INT
    );

    ;WITH Filtered AS
    (
        SELECT
            SR.ItemConvertId,
            SR.DocumentNo,
            SR.DocumentDate,
            SR.FromLocationMasterId,
            SR.ToLocationMasterId,
            SR.FromPalletMasterId,
            SR.ToPalletMasterId,
            SR.BranchGodownMasterId,
            SR.CompanyMasterId,
            ISNULL(GM.GodownName, '') AS BranchName
        FROM dbo.ItemConvert SR
        LEFT JOIN dbo.LocationMaster LM     ON SR.FromLocationMasterId = LM.LocationMasterId
        LEFT JOIN dbo.LocationMaster LM1    ON SR.ToLocationMasterId   = LM1.LocationMasterId
        LEFT JOIN dbo.PalletMaster PM       ON SR.FromPalletMasterId   = PM.PalletMasterId
        LEFT JOIN dbo.PalletMaster PM1      ON SR.ToPalletMasterId     = PM1.PalletMasterId
        LEFT JOIN Munim003..GodownMaster GM ON SR.BranchGodownMasterId = GM.GodownMasterId
        WHERE SR.CompanyMasterId = @CompanyMasterId
          AND SR.BranchGodownMasterId = @BranchGodownMasterId
          AND (@Fromdate IS NULL OR SR.DocumentDate >= @Fromdate)
          AND (@Todate   IS NULL OR SR.DocumentDate <= @Todate)
          AND (@FromPalletMasterId = 0 OR SR.FromPalletMasterId = @FromPalletMasterId)
          AND (@ToPalletMasterId   = 0 OR SR.ToPalletMasterId   = @ToPalletMasterId)
          AND (@FromItemMasterId   = 0 OR EXISTS (
                SELECT 1 FROM dbo.ItemConvertDetails d
                WHERE d.ItemConvertId = SR.ItemConvertId AND d.ItemMasterId = @FromItemMasterId
          ))
          AND (@ToItemMasterId     = 0 OR EXISTS (
                SELECT 1 FROM dbo.ItemConvertDetails d
                WHERE d.ItemConvertId = SR.ItemConvertId AND d.ItemMasterId = @ToItemMasterId
          ))
          AND (@SearchPattern IS NULL OR (
                CAST(SR.DocumentNo AS NVARCHAR(20)) LIKE @SearchPattern
             OR LM.LocationName  LIKE @SearchPattern
             OR LM1.LocationName LIKE @SearchPattern
             OR PM.PalletName    LIKE @SearchPattern
             OR PM1.PalletName   LIKE @SearchPattern
          ))
    ),
    Counted AS
    (
        SELECT *, COUNT(1) OVER() AS TotalCount
        FROM Filtered
    )
    INSERT INTO #PageHeaders
    SELECT
        ItemConvertId, DocumentNo, DocumentDate,
        FromLocationMasterId, ToLocationMasterId,
        FromPalletMasterId, ToPalletMasterId,
        BranchGodownMasterId, CompanyMasterId,
        TotalCount
    FROM Counted
    ORDER BY
        CASE WHEN @SortColumn = 'DocumentNo'   AND @SortDirection = 'ASC'  THEN DocumentNo END ASC,
        CASE WHEN @SortColumn = 'DocumentNo'   AND @SortDirection = 'DESC' THEN DocumentNo END DESC,
        CASE WHEN @SortColumn = 'DocumentDate' AND @SortDirection = 'ASC'  THEN DocumentDate END ASC,
        CASE WHEN @SortColumn = 'DocumentDate' AND @SortDirection = 'DESC' THEN DocumentDate END DESC,
        CASE WHEN @SortColumn = 'BranchName'   AND @SortDirection = 'ASC'  THEN BranchName END ASC,
        CASE WHEN @SortColumn = 'BranchName'   AND @SortDirection = 'DESC' THEN BranchName END DESC,
        ItemConvertId DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
    OPTION (RECOMPILE);

    SELECT TOP 1 @TotalRecords = TotalCount FROM #PageHeaders;
    SET @TotalRecords = ISNULL(@TotalRecords, 0);

    SELECT
        PH.ItemConvertId,
        PH.DocumentNo,
        CONVERT(VARCHAR(10), PH.DocumentDate, 105) AS DocumentDate,
        LM.LocationName  AS FromLocationName,
        LM1.LocationName AS ToLocationName,
        PM.PalletName    AS FromPalletName,
        PM1.PalletName   AS ToPalletName,
        CASE
            WHEN PH.DocumentDate > dt.DataLockTillDate THEN ISNULL(Agg.UsedQuantity, 0)
            ELSE ISNULL(Agg.TotalOWQuantity, 0)
        END AS UsedQuantity,
        ISNULL(Agg.TotalOWQuantity, 0) AS TotalOWQuantity,
        ISNULL(Agg.TotalIWQuantity, 0) AS TotalIWQuantity,
        GM.GodownName AS BranchName
    FROM #PageHeaders PH
    LEFT JOIN
    (
        SELECT
            ICD.ItemConvertId,
            SUM(ISNULL(ICD.Quantity, 0)) - SUM(ISNULL(ICD.PendingQuantity, 0)) AS UsedQuantity,
            SUM(CASE WHEN ICD.TransactionType = 'O' THEN ISNULL(ICD.Quantity, 0) ELSE 0 END) AS TotalOWQuantity,
            SUM(CASE WHEN ICD.TransactionType = 'I' THEN ISNULL(ICD.Quantity, 0) ELSE 0 END) AS TotalIWQuantity
        FROM dbo.ItemConvertDetails ICD
        INNER JOIN #PageHeaders P ON P.ItemConvertId = ICD.ItemConvertId
        GROUP BY ICD.ItemConvertId
    ) Agg ON Agg.ItemConvertId = PH.ItemConvertId
    LEFT JOIN dbo.LocationMaster LM  ON PH.FromLocationMasterId = LM.LocationMasterId
    LEFT JOIN dbo.LocationMaster LM1 ON PH.ToLocationMasterId   = LM1.LocationMasterId
    LEFT JOIN dbo.PalletMaster PM    ON PH.FromPalletMasterId   = PM.PalletMasterId
    LEFT JOIN dbo.PalletMaster PM1   ON PH.ToPalletMasterId     = PM1.PalletMasterId
    LEFT JOIN Munim003..GodownMaster GM ON PH.BranchGodownMasterId = GM.GodownMasterId
    LEFT JOIN
    (
        SELECT MIN(DataLockTillDate) AS DataLockTillDate, BranchGodownMasterId, CompanyMasterId
        FROM Munim003..CategoryWiseDataLock
        WHERE CategoryMasterId = 459
        GROUP BY BranchGodownMasterId, CompanyMasterId
    ) dt ON dt.BranchGodownMasterId = PH.BranchGodownMasterId
        AND dt.CompanyMasterId      = PH.CompanyMasterId
    ORDER BY
        CASE WHEN @SortColumn = 'DocumentNo'      AND @SortDirection = 'ASC'  THEN PH.DocumentNo END ASC,
        CASE WHEN @SortColumn = 'DocumentNo'      AND @SortDirection = 'DESC' THEN PH.DocumentNo END DESC,
        CASE WHEN @SortColumn = 'DocumentDate'    AND @SortDirection = 'ASC'  THEN PH.DocumentDate END ASC,
        CASE WHEN @SortColumn = 'DocumentDate'    AND @SortDirection = 'DESC' THEN PH.DocumentDate END DESC,
        CASE WHEN @SortColumn = 'BranchName'      AND @SortDirection = 'ASC'  THEN GM.GodownName END ASC,
        CASE WHEN @SortColumn = 'BranchName'      AND @SortDirection = 'DESC' THEN GM.GodownName END DESC,
        CASE WHEN @SortColumn = 'TotalOWQuantity' AND @SortDirection = 'ASC'  THEN ISNULL(Agg.TotalOWQuantity, 0) END ASC,
        CASE WHEN @SortColumn = 'TotalOWQuantity' AND @SortDirection = 'DESC' THEN ISNULL(Agg.TotalOWQuantity, 0) END DESC,
        CASE WHEN @SortColumn = 'TotalIWQuantity' AND @SortDirection = 'ASC'  THEN ISNULL(Agg.TotalIWQuantity, 0) END ASC,
        CASE WHEN @SortColumn = 'TotalIWQuantity' AND @SortDirection = 'DESC' THEN ISNULL(Agg.TotalIWQuantity, 0) END DESC,
        PH.ItemConvertId DESC;
END
GO
-- <<<< END: WMS_ItemConvertGetPaged.sql <<<<

-- >>>> BEGIN: WMS_ProdRecAtJobWorkerGet.sql >>>>
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ProdRecAtJobWorkerGet')
BEGIN
	
	DROP PROCEDURE WMS_ProdRecAtJobWorkerGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_ProdRecAtJobWorkerGet 
* PURPOSE	: For get the ProdRecAtJobWorker records 
* REMARKS	: 
* CREATED ON: 13.09.2023
* AUTHOR	: NISARGI PATEL
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ProdRecAtJobWorkerGet]
(
	@Fromdate date='2023-05-01',
	@todate date='2023-05-30',
	@categorymasterId NUMERIC(18,0)=0,
	--@locationMasterId NUMERIC(18,0)=0,
	--@palletMasterId NUMERIC(18,0)=0,
	--@itemMasterId NUMERIC(18,0)=0,
	@companyMasterId NUMERIC(18,0)=0,
	@branchGodownMasterId NUMERIC(18,0)=0,
	@divisionMasterId NUMERIC(18,0)=0,
	@partyAccountMasterId NUMERIC(18,0)=0,
	@PageNumber INT = NULL,
	@PageSize INT = NULL,
	@SearchText NVARCHAR(100) = NULL,
	@SortColumn VARCHAR(50) = 'DocumentDate',
	@SortDirection VARCHAR(4) = 'DESC',
	@TotalRecords INT = 0 OUTPUT
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;   
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF @PageNumber IS NOT NULL AND @PageSize IS NOT NULL
	BEGIN
		IF @PageNumber < 1 SET @PageNumber = 1;
		IF @PageSize < 1 SET @PageSize = 25;
		IF @PageSize > 200 SET @PageSize = 200;

		DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
		DECLARE @SearchPattern NVARCHAR(102) = CASE WHEN NULLIF(LTRIM(RTRIM(@SearchText)), '') IS NOT NULL
													THEN '%' + LTRIM(RTRIM(@SearchText)) + '%'
													ELSE NULL END;

		CREATE TABLE #PageHeaders
		(
			ProdRecAtJobWorkerId NUMERIC(18,0) PRIMARY KEY,
			DocumentNo           INT,
			DocumentDate         DATE,
			CategoryMasterId     NUMERIC(18,0),
			DivisionMasterId     NUMERIC(18,0),
			LocationMasterId     NUMERIC(18,0),
			PalletMasterId       NUMERIC(18,0),
			BranchGodownMasterId NUMERIC(18,0),
			GodownMasterId       NUMERIC(18,0),
			PartyAccountMasterId NUMERIC(18,0),
			TotalCount           INT
		);

		SELECT
			SR.ProdRecAtJobWorkerId,
			SR.DocumentNo,
			SR.DocumentDate,
			SR.CategoryMasterId,
			SR.DivisionMasterId,
			SR.LocationMasterId,
			SR.PalletMasterId,
			SR.BranchGodownMasterId,
			SR.GodownMasterId,
			SR.PartyAccountMasterId,
			ISNULL(GM.GodownName, '')   AS BranchName,
			ISNULL(DM.DivisionName, '') AS DivisionName,
			ISNULL(AM.AccountName, '')  AS PartyAccountName
		INTO #Filtered
		FROM dbo.ProdRecAtJobWorker SR WITH (NOLOCK)
		LEFT JOIN dbo.LocationMaster LM       WITH (NOLOCK) ON SR.LocationMasterId     = LM.LocationMasterId
		LEFT JOIN dbo.PalletMaster PM         WITH (NOLOCK) ON SR.PalletMasterId       = PM.PalletMasterId
		LEFT JOIN Munim003..CategoryMaster CM WITH (NOLOCK) ON SR.CategoryMasterId     = CM.CategoryMasterId
		LEFT JOIN Munim003..DivisionMaster DM WITH (NOLOCK) ON SR.DivisionMasterId     = DM.DivisionMasterId
		LEFT JOIN Munim003..GodownMaster GM   WITH (NOLOCK) ON SR.BranchGodownMasterId = GM.GodownMasterId
		LEFT JOIN Munim003..AccountMaster AM  WITH (NOLOCK) ON SR.PartyAccountMasterId = AM.AccountMasterId
		WHERE SR.CompanyMasterId      = @companyMasterId
		  AND SR.BranchGodownMasterId = @branchGodownMasterId
		  AND (@Fromdate IS NULL OR SR.DocumentDate >= @Fromdate)
		  AND (@todate   IS NULL OR SR.DocumentDate <= @todate)
		  AND (@categorymasterId     = 0 OR SR.CategoryMasterId     = @categorymasterId)
		  AND (@divisionMasterId     = 0 OR SR.DivisionMasterId     = @divisionMasterId)
		  AND (@partyAccountMasterId = 0 OR SR.PartyAccountMasterId = @partyAccountMasterId)
		  AND (@SearchPattern IS NULL OR (
				CAST(SR.DocumentNo AS NVARCHAR(20)) LIKE @SearchPattern
			 OR CM.CategoryName LIKE @SearchPattern
			 OR DM.DivisionName LIKE @SearchPattern
			 OR LM.LocationName LIKE @SearchPattern
			 OR PM.PalletName   LIKE @SearchPattern
			 OR AM.AccountName  LIKE @SearchPattern
		  ))
		OPTION (RECOMPILE);

		SELECT @TotalRecords = COUNT(1) FROM #Filtered;

		IF @SortColumn = 'TotalQuantity'
		BEGIN
			INSERT INTO #PageHeaders
			SELECT
				F.ProdRecAtJobWorkerId, F.DocumentNo, F.DocumentDate,
				F.CategoryMasterId, F.DivisionMasterId, F.LocationMasterId,
				F.PalletMasterId, F.BranchGodownMasterId, F.GodownMasterId,
				F.PartyAccountMasterId, @TotalRecords
			FROM #Filtered F
			LEFT JOIN
			(
				SELECT SRD.ProdRecAtJobWorkerId, ISNULL(SUM(SRD.Quantity), 0) AS TotalQuantity
				FROM dbo.ProdRecAtJobWorkerDetails SRD WITH (NOLOCK)
				INNER JOIN #Filtered F2 ON F2.ProdRecAtJobWorkerId = SRD.ProdRecAtJobWorkerId
				GROUP BY SRD.ProdRecAtJobWorkerId
			) Q ON Q.ProdRecAtJobWorkerId = F.ProdRecAtJobWorkerId
			ORDER BY
				CASE WHEN @SortDirection = 'ASC'  THEN ISNULL(Q.TotalQuantity, 0) END ASC,
				CASE WHEN @SortDirection = 'DESC' THEN ISNULL(Q.TotalQuantity, 0) END DESC,
				F.ProdRecAtJobWorkerId DESC
			OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE);
		END
		ELSE
		BEGIN
			INSERT INTO #PageHeaders
			SELECT
				ProdRecAtJobWorkerId, DocumentNo, DocumentDate,
				CategoryMasterId, DivisionMasterId, LocationMasterId,
				PalletMasterId, BranchGodownMasterId, GodownMasterId,
				PartyAccountMasterId, @TotalRecords
			FROM #Filtered
			ORDER BY
				CASE WHEN @SortColumn = 'DocumentNo'       AND @SortDirection = 'ASC'  THEN DocumentNo END ASC,
				CASE WHEN @SortColumn = 'DocumentNo'       AND @SortDirection = 'DESC' THEN DocumentNo END DESC,
				CASE WHEN @SortColumn = 'DocumentDate'     AND @SortDirection = 'ASC'  THEN DocumentDate END ASC,
				CASE WHEN @SortColumn = 'DocumentDate'     AND @SortDirection = 'DESC' THEN DocumentDate END DESC,
				CASE WHEN @SortColumn = 'BranchName'       AND @SortDirection = 'ASC'  THEN BranchName END ASC,
				CASE WHEN @SortColumn = 'BranchName'       AND @SortDirection = 'DESC' THEN BranchName END DESC,
				CASE WHEN @SortColumn = 'DivisionName'     AND @SortDirection = 'ASC'  THEN DivisionName END ASC,
				CASE WHEN @SortColumn = 'DivisionName'     AND @SortDirection = 'DESC' THEN DivisionName END DESC,
				CASE WHEN @SortColumn = 'PartyAccountName' AND @SortDirection = 'ASC'  THEN PartyAccountName END ASC,
				CASE WHEN @SortColumn = 'PartyAccountName' AND @SortDirection = 'DESC' THEN PartyAccountName END DESC,
				ProdRecAtJobWorkerId DESC
			OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE);
		END

		SELECT
			PH.DocumentNo AS DocNo,
			PH.ProdRecAtJobWorkerId,
			ISNULL(CM.CategoryName, '') + ' / ' + CONVERT(VARCHAR(18), PH.DocumentNo) AS DocumentNo,
			CONVERT(VARCHAR(10), PH.DocumentDate, 105) AS DocumentDate,
			DM.DivisionName,
			LM.LocationName,
			PM.PalletName,
			ISNULL(Agg.UsedQuantity, 0)  AS UsedQuantity,
			GM.GodownName  AS BranchName,
			GM1.GodownName AS GodownName,
			AM.AccountName AS PartyAccountName,
			ISNULL(Agg.TotalQuantity, 0) AS TotalQuantity
		FROM #PageHeaders PH
		LEFT JOIN
		(
			SELECT
				SRD.ProdRecAtJobWorkerId,
				ISNULL(SUM(SRD.Quantity), 0) AS TotalQuantity,
				CASE
					WHEN ISNULL(SUM(TMP.MUsedQuantity), 0) > 0 THEN ISNULL(SUM(TMP.MUsedQuantity), 0)
					ELSE ISNULL(SUM(SRD.Quantity), 0) - ISNULL(SUM(SRD.PendingQuantity), 0)
				END AS UsedQuantity
			FROM dbo.ProdRecAtJobWorkerDetails SRD WITH (NOLOCK)
			INNER JOIN #PageHeaders P ON P.ProdRecAtJobWorkerId = SRD.ProdRecAtJobWorkerId
			LEFT JOIN
			(
				SELECT
					SRBDS.ProdRecAtJobWorkerBatchDetailsStockId,
					ISNULL(SUM(SRBD.Quantity), 0) - ISNULL(SUM(SRBDS.AvailableQuantity), 0) AS MUsedQuantity
				FROM Munim003..ProdRecAtJobWorkerBatchDetails SRBD WITH (NOLOCK)
				INNER JOIN Munim003..ProdRecAtJobWorkerBatchDetailsStock SRBDS WITH (NOLOCK)
					ON SRBD.ProdRecAtJobWorkerDetailsId = SRBDS.ProdRecAtJobWorkerDetailsId
				GROUP BY SRBDS.ProdRecAtJobWorkerBatchDetailsStockId
			) TMP ON TMP.ProdRecAtJobWorkerBatchDetailsStockId = SRD.ReferanceBatchDetailsStockId
			GROUP BY SRD.ProdRecAtJobWorkerId
		) Agg ON Agg.ProdRecAtJobWorkerId = PH.ProdRecAtJobWorkerId
		LEFT JOIN dbo.LocationMaster LM       WITH (NOLOCK) ON PH.LocationMasterId     = LM.LocationMasterId
		LEFT JOIN dbo.PalletMaster PM         WITH (NOLOCK) ON PH.PalletMasterId       = PM.PalletMasterId
		LEFT JOIN Munim003..CategoryMaster CM WITH (NOLOCK) ON PH.CategoryMasterId     = CM.CategoryMasterId
		LEFT JOIN Munim003..DivisionMaster DM WITH (NOLOCK) ON PH.DivisionMasterId     = DM.DivisionMasterId
		LEFT JOIN Munim003..GodownMaster GM   WITH (NOLOCK) ON PH.BranchGodownMasterId = GM.GodownMasterId
		LEFT JOIN Munim003..GodownMaster GM1  WITH (NOLOCK) ON PH.GodownMasterId       = GM1.GodownMasterId
		LEFT JOIN Munim003..AccountMaster AM  WITH (NOLOCK) ON PH.PartyAccountMasterId = AM.AccountMasterId
		ORDER BY
			CASE WHEN @SortColumn = 'DocumentNo'       AND @SortDirection = 'ASC'  THEN PH.DocumentNo END ASC,
			CASE WHEN @SortColumn = 'DocumentNo'       AND @SortDirection = 'DESC' THEN PH.DocumentNo END DESC,
			CASE WHEN @SortColumn = 'DocumentDate'     AND @SortDirection = 'ASC'  THEN PH.DocumentDate END ASC,
			CASE WHEN @SortColumn = 'DocumentDate'     AND @SortDirection = 'DESC' THEN PH.DocumentDate END DESC,
			CASE WHEN @SortColumn = 'BranchName'       AND @SortDirection = 'ASC'  THEN GM.GodownName END ASC,
			CASE WHEN @SortColumn = 'BranchName'       AND @SortDirection = 'DESC' THEN GM.GodownName END DESC,
			CASE WHEN @SortColumn = 'DivisionName'     AND @SortDirection = 'ASC'  THEN DM.DivisionName END ASC,
			CASE WHEN @SortColumn = 'DivisionName'     AND @SortDirection = 'DESC' THEN DM.DivisionName END DESC,
			CASE WHEN @SortColumn = 'PartyAccountName' AND @SortDirection = 'ASC'  THEN AM.AccountName END ASC,
			CASE WHEN @SortColumn = 'PartyAccountName' AND @SortDirection = 'DESC' THEN AM.AccountName END DESC,
			CASE WHEN @SortColumn = 'TotalQuantity'    AND @SortDirection = 'ASC'  THEN ISNULL(Agg.TotalQuantity, 0) END ASC,
			CASE WHEN @SortColumn = 'TotalQuantity'    AND @SortDirection = 'DESC' THEN ISNULL(Agg.TotalQuantity, 0) END DESC,
			PH.ProdRecAtJobWorkerId DESC;

		SELECT ISNULL(SUM(SRD.Quantity), 0) AS totalQuantity
		FROM dbo.ProdRecAtJobWorkerDetails SRD WITH (NOLOCK)
		INNER JOIN #Filtered F ON F.ProdRecAtJobWorkerId = SRD.ProdRecAtJobWorkerId;

		DROP TABLE #Filtered;
		DROP TABLE #PageHeaders;
		SET NOCOUNT OFF;
		RETURN;
	END

	DECLARE @sqlString NVARCHAR(max) =''

	SET @sqlString = '
		SELECT 
		SR.DocumentNo AS DocNo,
		SR.ProdRecAtJobWorkerId,
		CM.CategoryName +'' / '' +CONVERT(VARCHAR(18),SR.DocumentNo) AS DocumentNo,
		CONVERT(VARCHAR,SR.DocumentDate, 105) AS DocumentDate,
		DM.DivisionName,
		LM.LocationName,PM.PalletName,--IM.ItemName,
		ISNULL(SR1.UsedQuantity,0) AS UsedQuantity
		,GM.GodownName AS BranchName
		,GM1.GodownName
		,AM.AccountName AS PartyAccountName
		,(SELECT SUM(Quantity) FROM ProdRecAtJobWorkerDetails WHERE ProdRecAtJobWorkerId = SR.ProdRecAtJobWorkerId) AS TotalQuantity	 	
		FROM ProdRecAtJobWorker SR With (Nolock)
		LEFT JOIN  ( 
		SELECT  
		case when ISNULL(SUM(MUsedQuantity),0) > 0 then  ISNULL(SUM(MUsedQuantity),0) else
		ISNULL(SUM(SRD.Quantity),0) - ISNULL(SUM(SRD.PendingQuantity),0) end 
		AS UsedQuantity
		,SRD.ProdRecAtJobWorkerId
		FROM ProdRecAtJobWorkerDetails SRD
		LEFT JOIN (
		SELECT ISNULL(SUM(Quantity),0) - ISNULL(SUM(AvailableQuantity),0) AS MUsedQuantity,SRBDS.ProdRecAtJobWorkerBatchDetailsStockId
		FROM Munim003..ProdRecAtJobWorkerBatchDetails SRBD
		INNER JOIN Munim003..ProdRecAtJobWorkerBatchDetailsStock SRBDS
		ON SRBD.ProdRecAtJobWorkerDetailsId = SRBDS.ProdRecAtJobWorkerDetailsId
		GROUP BY SRBDS.ProdRecAtJobWorkerBatchDetailsStockId
		)TMP
		ON TMP.ProdRecAtJobWorkerBatchDetailsStockId = SRD.ReferanceBatchDetailsStockId 
		GROUP BY ProdRecAtJobWorkerId
		)SR1
		ON SR1.ProdRecAtJobWorkerId = SR.ProdRecAtJobWorkerId
		LEFT JOIN LocationMaster LM
		ON SR.LocationMasterId = LM.LocationMasterId
		LEFT JOIN PalletMaster PM
		ON SR.PalletMasterId = PM.PalletMasterId
		LEFT JOIN Munim003..CategoryMaster CM
		ON SR.CategoryMasterId = CM.CategoryMasterId
		LEFT JOIN Munim003..DivisionMaster DM
		ON SR.DivisionMasterId = DM.DivisionMasterId
		LEFT JOIN Munim003..GodownMaster GM
		ON  SR.BranchGodownMasterId = GM.GodownMasterId
		LEFT JOIN Munim003..GodownMaster GM1
		ON  SR.GodownMasterId = GM1.GodownMasterId
		LEFT JOIN Munim003..AccountMaster AM 
		ON  SR.PartyAccountMasterId = AM.AccountMasterId
		WHERE 
		SR.CompanyMasterId = ' +  CONVERT(VARCHAR(18),@companyMasterId) +' AND
		SR.BranchGodownMasterId = ' +  CONVERT(VARCHAR(18),@branchGodownMasterId) +' AND
		SR.DocumentDate >=''' + CONVERT(VARCHAR(18),@Fromdate) + ''' AND
		SR.DocumentDate <=''' + CONVERT(VARCHAR(18),@todate) +''''

		IF @categorymasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.CategoryMasterId = ' +  CONVERT(VARCHAR(18),@categorymasterId)
		END
	--IF @locationMasterId > 0
		--BEGIN
		--SET @sqlString = @sqlString + '
		--AND SR.LocationMasterId = ' +  CONVERT(VARCHAR(18),@locationMasterId) 
		--END
		--IF @palletMasterId > 0
		--BEGIN
		--SET @sqlString = @sqlString + '
		--AND SR.PalletMasterId = ' +  CONVERT(VARCHAR(18),@palletMasterId) 
		--END
		IF @divisionMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.DivisionMasterId = ' +  CONVERT(VARCHAR(18),@divisionMasterId) 
		END
		IF @partyAccountMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.PartyAccountMasterId = ' +  CONVERT(VARCHAR(18),@partyAccountMasterId) 
		END
		--IF @itemMasterId > 0
		--BEGIN
		--SET @sqlString = @sqlString + '
		--AND SRD.ItemMasterId = ' +  CONVERT(VARCHAR(18),@itemMasterId) 
		--END
		
		
		EXEC (@sqlString)


	SET NOCOUNT OFF

END
GO
-- <<<< END: WMS_ProdRecAtJobWorkerGet.sql <<<<

-- >>>> BEGIN: WMS_ItemConvertProdRecAtJobWorkerGet.sql >>>>
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name='WMS_ItemConvertProdRecAtJobWorkerGet')
BEGIN
	
	DROP PROCEDURE WMS_ItemConvertProdRecAtJobWorkerGet

END
GO
/*******************************************************************
* PROCEDURE	: WMS_ItemConvertProdRecAtJobWorkerGet 
* PURPOSE	: For get the ItemConvertProdRecAtJobWorker records 
* REMARKS	: 
* CREATED ON: 13.09.2023
* AUTHOR	: NISARGI PATEL
********************************************************************/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [WMS_ItemConvertProdRecAtJobWorkerGet]
(
	@Fromdate date='2023-04-01',
	@todate date='2023-10-30',
	@FromPalletMasterId NUMERIC(18,0)=0,
	@toPalletMasterId NUMERIC(18,0)=0,
	@FromItemMasterId NUMERIC(18,0)=0,
	@toItemMasterId NUMERIC(18,0)=0,
	@companyMasterId NUMERIC(18,0)=0,
	@branchGodownMasterId NUMERIC(18,0)=0,
	@PageNumber INT = NULL,
	@PageSize INT = NULL,
	@SearchText NVARCHAR(100) = NULL,
	@SortColumn VARCHAR(50) = 'DocumentDate',
	@SortDirection VARCHAR(4) = 'DESC',
	@TotalRecords INT = 0 OUTPUT
)
WITH ENCRYPTION
AS
BEGIN
	
	SET NOCOUNT ON;   
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF @PageNumber IS NOT NULL AND @PageSize IS NOT NULL
	BEGIN
		IF @PageNumber < 1 SET @PageNumber = 1;
		IF @PageSize < 1 SET @PageSize = 25;
		IF @PageSize > 200 SET @PageSize = 200;

		DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
		DECLARE @SearchPattern NVARCHAR(102) = CASE WHEN NULLIF(LTRIM(RTRIM(@SearchText)), '') IS NOT NULL
													THEN '%' + LTRIM(RTRIM(@SearchText)) + '%'
													ELSE NULL END;

		CREATE TABLE #PageHeaders
		(
			ItemConvertProdRecAtJobWorkerId NUMERIC(18,0) PRIMARY KEY,
			DocumentNo                      INT,
			DocumentDate                    DATE,
			FromLocationMasterId            NUMERIC(18,0),
			ToLocationMasterId              NUMERIC(18,0),
			FromPalletMasterId              NUMERIC(18,0),
			ToPalletMasterId                NUMERIC(18,0),
			BranchGodownMasterId            NUMERIC(18,0),
			TotalCount                      INT
		);

		SELECT
			SR.ItemConvertProdRecAtJobWorkerId,
			SR.DocumentNo,
			SR.DocumentDate,
			SR.FromLocationMasterId,
			SR.ToLocationMasterId,
			SR.FromPalletMasterId,
			SR.ToPalletMasterId,
			SR.BranchGodownMasterId,
			ISNULL(GM.GodownName, '') AS BranchName
		INTO #Filtered
		FROM dbo.ItemConvertProdRecAtJobWorker SR WITH (NOLOCK)
		LEFT JOIN dbo.LocationMaster LM     WITH (NOLOCK) ON SR.FromLocationMasterId = LM.LocationMasterId
		LEFT JOIN dbo.LocationMaster LM1    WITH (NOLOCK) ON SR.ToLocationMasterId   = LM1.LocationMasterId
		LEFT JOIN dbo.PalletMaster PM       WITH (NOLOCK) ON SR.FromPalletMasterId   = PM.PalletMasterId
		LEFT JOIN dbo.PalletMaster PM1      WITH (NOLOCK) ON SR.ToPalletMasterId     = PM1.PalletMasterId
		LEFT JOIN Munim003..GodownMaster GM WITH (NOLOCK) ON SR.BranchGodownMasterId = GM.GodownMasterId
		WHERE SR.CompanyMasterId      = @companyMasterId
		  AND SR.BranchGodownMasterId = @branchGodownMasterId
		  AND (@Fromdate IS NULL OR SR.DocumentDate >= @Fromdate)
		  AND (@todate   IS NULL OR SR.DocumentDate <= @todate)
		  AND (@FromPalletMasterId = 0 OR SR.FromPalletMasterId = @FromPalletMasterId)
		  AND (@toPalletMasterId   = 0 OR SR.ToPalletMasterId   = @toPalletMasterId)
		  AND (@FromItemMasterId   = 0 OR EXISTS (
				SELECT 1 FROM dbo.ItemConvertProdRecAtJobWorkerDetails d WITH (NOLOCK)
				WHERE d.ItemConvertProdRecAtJobWorkerId = SR.ItemConvertProdRecAtJobWorkerId
				  AND d.ItemMasterId = @FromItemMasterId
		  ))
		  AND (@toItemMasterId     = 0 OR EXISTS (
				SELECT 1 FROM dbo.ItemConvertProdRecAtJobWorkerDetails d WITH (NOLOCK)
				WHERE d.ItemConvertProdRecAtJobWorkerId = SR.ItemConvertProdRecAtJobWorkerId
				  AND d.ItemMasterId = @toItemMasterId
		  ))
		  AND (@SearchPattern IS NULL OR (
				CAST(SR.DocumentNo AS NVARCHAR(20)) LIKE @SearchPattern
			 OR LM.LocationName  LIKE @SearchPattern
			 OR LM1.LocationName LIKE @SearchPattern
			 OR PM.PalletName    LIKE @SearchPattern
			 OR PM1.PalletName   LIKE @SearchPattern
		  ))
		OPTION (RECOMPILE);

		SELECT @TotalRecords = COUNT(1) FROM #Filtered;

		IF @SortColumn IN ('TotalOWQuantity', 'TotalIWQuantity')
		BEGIN
			INSERT INTO #PageHeaders
			SELECT
				F.ItemConvertProdRecAtJobWorkerId, F.DocumentNo, F.DocumentDate,
				F.FromLocationMasterId, F.ToLocationMasterId,
				F.FromPalletMasterId, F.ToPalletMasterId,
				F.BranchGodownMasterId, @TotalRecords
			FROM #Filtered F
			LEFT JOIN
			(
				SELECT
					ICD.ItemConvertProdRecAtJobWorkerId,
					SUM(CASE WHEN ICD.TransactionType = 'O' THEN ISNULL(ICD.Quantity, 0) ELSE 0 END) AS TotalOWQuantity,
					SUM(CASE WHEN ICD.TransactionType = 'I' THEN ISNULL(ICD.Quantity, 0) ELSE 0 END) AS TotalIWQuantity
				FROM dbo.ItemConvertProdRecAtJobWorkerDetails ICD WITH (NOLOCK)
				INNER JOIN #Filtered F2 ON F2.ItemConvertProdRecAtJobWorkerId = ICD.ItemConvertProdRecAtJobWorkerId
				GROUP BY ICD.ItemConvertProdRecAtJobWorkerId
			) Q ON Q.ItemConvertProdRecAtJobWorkerId = F.ItemConvertProdRecAtJobWorkerId
			ORDER BY
				CASE WHEN @SortColumn = 'TotalOWQuantity' AND @SortDirection = 'ASC'  THEN ISNULL(Q.TotalOWQuantity, 0) END ASC,
				CASE WHEN @SortColumn = 'TotalOWQuantity' AND @SortDirection = 'DESC' THEN ISNULL(Q.TotalOWQuantity, 0) END DESC,
				CASE WHEN @SortColumn = 'TotalIWQuantity' AND @SortDirection = 'ASC'  THEN ISNULL(Q.TotalIWQuantity, 0) END ASC,
				CASE WHEN @SortColumn = 'TotalIWQuantity' AND @SortDirection = 'DESC' THEN ISNULL(Q.TotalIWQuantity, 0) END DESC,
				F.ItemConvertProdRecAtJobWorkerId DESC
			OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE);
		END
		ELSE
		BEGIN
			INSERT INTO #PageHeaders
			SELECT
				ItemConvertProdRecAtJobWorkerId, DocumentNo, DocumentDate,
				FromLocationMasterId, ToLocationMasterId,
				FromPalletMasterId, ToPalletMasterId,
				BranchGodownMasterId, @TotalRecords
			FROM #Filtered
			ORDER BY
				CASE WHEN @SortColumn = 'DocumentNo'   AND @SortDirection = 'ASC'  THEN DocumentNo END ASC,
				CASE WHEN @SortColumn = 'DocumentNo'   AND @SortDirection = 'DESC' THEN DocumentNo END DESC,
				CASE WHEN @SortColumn = 'DocumentDate' AND @SortDirection = 'ASC'  THEN DocumentDate END ASC,
				CASE WHEN @SortColumn = 'DocumentDate' AND @SortDirection = 'DESC' THEN DocumentDate END DESC,
				CASE WHEN @SortColumn = 'BranchName'   AND @SortDirection = 'ASC'  THEN BranchName END ASC,
				CASE WHEN @SortColumn = 'BranchName'   AND @SortDirection = 'DESC' THEN BranchName END DESC,
				ItemConvertProdRecAtJobWorkerId DESC
			OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
			OPTION (RECOMPILE);
		END

		SELECT
			PH.ItemConvertProdRecAtJobWorkerId,
			PH.DocumentNo,
			CONVERT(VARCHAR(10), PH.DocumentDate, 105) AS DocumentDate,
			LM.LocationName  AS FromLocationName,
			LM1.LocationName AS ToLocationName,
			PM.PalletName    AS FromPalletName,
			PM1.PalletName   AS ToPalletName,
			ISNULL(Agg.UsedQuantity, 0)    AS UsedQuantity,
			ISNULL(Agg.TotalOWQuantity, 0) AS TotalOWQuantity,
			ISNULL(Agg.TotalIWQuantity, 0) AS TotalIWQuantity,
			GM.GodownName AS BranchName
		FROM #PageHeaders PH
		LEFT JOIN
		(
			SELECT
				ICD.ItemConvertProdRecAtJobWorkerId,
				ISNULL(SUM(ICD.Quantity), 0) - ISNULL(SUM(ICD.PendingQuantity), 0) AS UsedQuantity,
				SUM(CASE WHEN ICD.TransactionType = 'O' THEN ISNULL(ICD.Quantity, 0) ELSE 0 END) AS TotalOWQuantity,
				SUM(CASE WHEN ICD.TransactionType = 'I' THEN ISNULL(ICD.Quantity, 0) ELSE 0 END) AS TotalIWQuantity
			FROM dbo.ItemConvertProdRecAtJobWorkerDetails ICD WITH (NOLOCK)
			INNER JOIN #PageHeaders P ON P.ItemConvertProdRecAtJobWorkerId = ICD.ItemConvertProdRecAtJobWorkerId
			GROUP BY ICD.ItemConvertProdRecAtJobWorkerId
		) Agg ON Agg.ItemConvertProdRecAtJobWorkerId = PH.ItemConvertProdRecAtJobWorkerId
		LEFT JOIN dbo.LocationMaster LM     WITH (NOLOCK) ON PH.FromLocationMasterId = LM.LocationMasterId
		LEFT JOIN Munim003..GodownMaster GM WITH (NOLOCK) ON PH.BranchGodownMasterId = GM.GodownMasterId
		LEFT JOIN dbo.LocationMaster LM1    WITH (NOLOCK) ON PH.ToLocationMasterId   = LM1.LocationMasterId
		LEFT JOIN dbo.PalletMaster PM       WITH (NOLOCK) ON PH.FromPalletMasterId   = PM.PalletMasterId
		LEFT JOIN dbo.PalletMaster PM1      WITH (NOLOCK) ON PH.ToPalletMasterId     = PM1.PalletMasterId
		ORDER BY
			CASE WHEN @SortColumn = 'DocumentNo'      AND @SortDirection = 'ASC'  THEN PH.DocumentNo END ASC,
			CASE WHEN @SortColumn = 'DocumentNo'      AND @SortDirection = 'DESC' THEN PH.DocumentNo END DESC,
			CASE WHEN @SortColumn = 'DocumentDate'    AND @SortDirection = 'ASC'  THEN PH.DocumentDate END ASC,
			CASE WHEN @SortColumn = 'DocumentDate'    AND @SortDirection = 'DESC' THEN PH.DocumentDate END DESC,
			CASE WHEN @SortColumn = 'BranchName'      AND @SortDirection = 'ASC'  THEN GM.GodownName END ASC,
			CASE WHEN @SortColumn = 'BranchName'      AND @SortDirection = 'DESC' THEN GM.GodownName END DESC,
			CASE WHEN @SortColumn = 'TotalOWQuantity' AND @SortDirection = 'ASC'  THEN ISNULL(Agg.TotalOWQuantity, 0) END ASC,
			CASE WHEN @SortColumn = 'TotalOWQuantity' AND @SortDirection = 'DESC' THEN ISNULL(Agg.TotalOWQuantity, 0) END DESC,
			CASE WHEN @SortColumn = 'TotalIWQuantity' AND @SortDirection = 'ASC'  THEN ISNULL(Agg.TotalIWQuantity, 0) END ASC,
			CASE WHEN @SortColumn = 'TotalIWQuantity' AND @SortDirection = 'DESC' THEN ISNULL(Agg.TotalIWQuantity, 0) END DESC,
			PH.ItemConvertProdRecAtJobWorkerId DESC;

		SELECT
			ISNULL(SUM(CASE WHEN ICD.TransactionType = 'O' THEN ISNULL(ICD.Quantity, 0) ELSE 0 END), 0) AS totalOWQuantity,
			ISNULL(SUM(CASE WHEN ICD.TransactionType = 'I' THEN ISNULL(ICD.Quantity, 0) ELSE 0 END), 0) AS totalIWQuantity
		FROM dbo.ItemConvertProdRecAtJobWorkerDetails ICD WITH (NOLOCK)
		INNER JOIN #Filtered F ON F.ItemConvertProdRecAtJobWorkerId = ICD.ItemConvertProdRecAtJobWorkerId;

		DROP TABLE #Filtered;
		DROP TABLE #PageHeaders;
		SET NOCOUNT OFF;
		RETURN;
	END

	DECLARE @sqlString NVARCHAR(max) =''

	SET @sqlString = '
		SELECT 
		SR.ItemConvertProdRecAtJobWorkerId,
		SR.DocumentNo,CONVERT(VARCHAR,SR.DocumentDate, 105) AS DocumentDate,
		LM.LocationName AS FromLocationName,LM1.LocationName AS ToLocationName
		,PM.PalletName AS FromPalletName,PM1.PalletName AS ToPalletName,
		--ICD2.ItemName AS FromItemName,ICD3.ItemName AS ToItemName,
		SR1.UsedQuantity
		,(SELECT SUM(Quantity) FROM ItemConvertProdRecAtJobWorkerDetails WHERE TransactionType = ''O'' AND ItemConvertProdRecAtJobWorkerId = SR.ItemConvertProdRecAtJobWorkerId) AS TotalOWQuantity
		,(SELECT SUM(Quantity) FROM ItemConvertProdRecAtJobWorkerDetails WHERE TransactionType = ''I'' AND ItemConvertProdRecAtJobWorkerId = SR.ItemConvertProdRecAtJobWorkerId) AS TotalIWQuantity
		,GM.GodownName AS BranchName
		FROM ItemConvertProdRecAtJobWorker SR With (Nolock)		
		LEFT JOIN  ( 
		SELECT  
		ISNULL(SUM(Quantity),0) - ISNULL(SUM(PendingQuantity),0) AS UsedQuantity
		,ItemConvertProdRecAtJobWorkerId
		FROM ItemConvertProdRecAtJobWorkerDetails 
		GROUP BY ItemConvertProdRecAtJobWorkerId
		)SR1
		ON SR1.ItemConvertProdRecAtJobWorkerId = SR.ItemConvertProdRecAtJobWorkerId
		LEFT JOIN LocationMaster LM
		ON SR.FromLocationMasterId = LM.LocationMasterId
		LEFT JOIN Munim003..GodownMaster GM
		ON  SR.BranchGodownMasterId = GM.GodownMasterId
		LEFT JOIN LocationMaster LM1
		ON SR.ToLocationMasterId = LM1.LocationMasterId
		LEFT JOIN PalletMaster PM
		ON SR.FromPalletMasterId = PM.PalletMasterId
		LEFT JOIN PalletMaster PM1
		ON SR.ToPalletMasterId = PM1.PalletMasterId
		WHERE 
		SR.CompanyMasterId = ' +  CONVERT(VARCHAR(18),@companyMasterId) +' AND
		SR.BranchGodownMasterId = ' +  CONVERT(VARCHAR(18),@branchGodownMasterId) +' AND
		SR.DocumentDate >=''' + CONVERT(VARCHAR(18),@Fromdate) + ''' AND
		SR.DocumentDate <=''' + CONVERT(VARCHAR(18),@todate) +''''

		IF @FromPalletMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.FromPalletMasterId = ' +  CONVERT(VARCHAR(18),@FromPalletMasterId)
		END
		IF @toPalletMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.ToPalletMasterId= ' +  CONVERT(VARCHAR(18),@toPalletMasterId) 
		END
		IF @FromItemMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.FromItemMasterId = ' +  CONVERT(VARCHAR(18),@FromItemMasterId) 
		END
		IF @toItemMasterId > 0
		BEGIN
		SET @sqlString = @sqlString + '
		AND SR.ToItemMasterId = ' +  CONVERT(VARCHAR(18),@toItemMasterId) 
		END
		
	

		
		EXEC (@sqlString)


	SET NOCOUNT OFF

END
GO
-- <<<< END: WMS_ItemConvertProdRecAtJobWorkerGet.sql <<<<
