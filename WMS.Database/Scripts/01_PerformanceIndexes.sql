/*
================================================================================
WMS Performance Indexes Script (Idempotent)
Target: SQL Server 2016+
Purpose: Eliminate full table/clustered index scans on transaction headers,
         detail aggregations, and master lookups.
================================================================================
*/

-- 1. StockReceipt & StockReceiptDetails
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_StockReceipt_Company_Branch_Date' AND object_id = OBJECT_ID('dbo.StockReceipt'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_StockReceipt_Company_Branch_Date
    ON dbo.StockReceipt (CompanyMasterId, BranchGodownMasterId, DocumentDate DESC, StockReceiptId DESC)
    INCLUDE (DocumentNo, CategoryMasterId, DivisionMasterId, LocationMasterId, PalletMasterId, GodownMasterId);
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_StockReceiptDetails_StockReceiptId' AND object_id = OBJECT_ID('dbo.StockReceiptDetails'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_StockReceiptDetails_StockReceiptId
    ON dbo.StockReceiptDetails (StockReceiptId)
    INCLUDE (Quantity, PendingQuantity, ReferanceBatchDetailsStockId);
END
GO

-- 2. ItemConvert & ItemConvertDetails
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_ItemConvert_Company_Branch_Date' AND object_id = OBJECT_ID('dbo.ItemConvert'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_ItemConvert_Company_Branch_Date
    ON dbo.ItemConvert (CompanyMasterId, BranchGodownMasterId, DocumentDate DESC, ItemConvertId DESC)
    INCLUDE (DocumentNo, FromLocationMasterId, ToLocationMasterId, FromPalletMasterId, ToPalletMasterId);
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_ItemConvertDetails_ItemConvertId_Type' AND object_id = OBJECT_ID('dbo.ItemConvertDetails'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_ItemConvertDetails_ItemConvertId_Type
    ON dbo.ItemConvertDetails (ItemConvertId, TransactionType)
    INCLUDE (Quantity, PendingQuantity);
END
GO

-- 3. LocationTransfer & LocationTransferDetails
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_LocationTransfer_Company_Branch_Date' AND object_id = OBJECT_ID('dbo.LocationTransfer'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_LocationTransfer_Company_Branch_Date
    ON dbo.LocationTransfer (CompanyMasterId, BranchGodownMasterId, DocumentDate DESC, LocationTransferId DESC)
    INCLUDE (DocumentNo);
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_LocationTransferDetails_HeaderId' AND object_id = OBJECT_ID('dbo.LocationTransferDetails'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_LocationTransferDetails_HeaderId
    ON dbo.LocationTransferDetails (LocationTransferId)
    INCLUDE (Quantity, PendingQuantity);
END
GO

-- 4. PalletTransfer & PalletTransferDetails
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_PalletTransfer_Company_Branch_Date' AND object_id = OBJECT_ID('dbo.PalletTransfer'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_PalletTransfer_Company_Branch_Date
    ON dbo.PalletTransfer (CompanyMasterId, BranchGodownMasterId, DocumentDate DESC, PalletTransferId DESC)
    INCLUDE (DocumentNo);
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_PalletTransferDetails_HeaderId' AND object_id = OBJECT_ID('dbo.PalletTransferDetails'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_PalletTransferDetails_HeaderId
    ON dbo.PalletTransferDetails (PalletTransferId)
    INCLUDE (Quantity, PendingQuantity);
END
GO

-- 5. MaterialLoading & MaterialLoadingDetails
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_MaterialLoading_Company_Branch_Date' AND object_id = OBJECT_ID('dbo.MaterialLoading'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_MaterialLoading_Company_Branch_Date
    ON dbo.MaterialLoading (CompanyMasterId, BranchGodownMasterId, DocumentDate DESC, MaterialLoadingId DESC)
    INCLUDE (DocumentNo);
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_MaterialLoadingDetails_HeaderId' AND object_id = OBJECT_ID('dbo.MaterialLoadingDetails'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_MaterialLoadingDetails_HeaderId
    ON dbo.MaterialLoadingDetails (MaterialLoadingId)
    INCLUDE (Quantity, PendingQuantity);
END
GO

-- 6. ProdRecAtJobWorker & ProdRecAtJobWorkerDetails
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_ProdRecAtJobWorker_Company_Branch_Date' AND object_id = OBJECT_ID('dbo.ProdRecAtJobWorker'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_ProdRecAtJobWorker_Company_Branch_Date
    ON dbo.ProdRecAtJobWorker (CompanyMasterId, BranchGodownMasterId, DocumentDate DESC, ProdRecAtJobWorkerId DESC)
    INCLUDE (DocumentNo);
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_ProdRecAtJobWorkerDetails_HeaderId' AND object_id = OBJECT_ID('dbo.ProdRecAtJobWorkerDetails'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_ProdRecAtJobWorkerDetails_HeaderId
    ON dbo.ProdRecAtJobWorkerDetails (ProdRecAtJobWorkerId)
    INCLUDE (Quantity, PendingQuantity);
END
GO

-- 7. ItemConvertProdRecAtJobWorker & Details
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_ItemConvertProdRecAtJobWorker_Company_Branch_Date' AND object_id = OBJECT_ID('dbo.ItemConvertProdRecAtJobWorker'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_ItemConvertProdRecAtJobWorker_Company_Branch_Date
    ON dbo.ItemConvertProdRecAtJobWorker (CompanyMasterId, BranchGodownMasterId, DocumentDate DESC, ItemConvertProdRecAtJobWorkerId DESC)
    INCLUDE (DocumentNo);
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_ItemConvertProdRecAtJobWorkerDetails_HeaderId' AND object_id = OBJECT_ID('dbo.ItemConvertProdRecAtJobWorkerDetails'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_ItemConvertProdRecAtJobWorkerDetails_HeaderId
    ON dbo.ItemConvertProdRecAtJobWorkerDetails (ItemConvertProdRecAtJobWorkerId)
    INCLUDE (Quantity, PendingQuantity);
END
GO

-- 8. Master Lookups
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_LocationMaster_Company_Branch' AND object_id = OBJECT_ID('dbo.LocationMaster'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_LocationMaster_Company_Branch
    ON dbo.LocationMaster (CompanyMasterId, BranchGodownMasterId)
    INCLUDE (LocationName);
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_PalletMaster_Company_Branch' AND object_id = OBJECT_ID('dbo.PalletMaster'))
BEGIN
    CREATE NONCLUSTERED INDEX IX_PalletMaster_Company_Branch
    ON dbo.PalletMaster (CompanyMasterId, BranchGodownMasterId)
    INCLUDE (PalletName);
END
GO
