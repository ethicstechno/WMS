-------------------------------FUNCTION 
--WMSF_SplitNumeric
------------------------------- RECORD 
-- MenuScript
-------------------------------SP FOLDER NAME
--Global
--LocationMaster
--Login
--MenuMaster
--PalletMaster
--UserMaster
--UserRole
--UserRoleDetails
-----------------------------TABLE
--LocationMaster
--MasterCode
--MenuMaster
--PalletMaster
--StockReceipt
--StockReceiptDetails
--UserMaster
--UserRole
--UserRoleDetails
---------------------------------------------------------------------------------END 20/04/2023


-- WMS_LocationMasterInsertUpdate.sql
-- WMS_PalletMasterInsertUpdate.sql
-- ALTER TABLE LocationMaster ADD QRCodeUrl varchar(1000)
-- ALTER TABLE PalletMaster ADD QRCodeUrl varchar(1000)
----------------------------------------------------------------------------------------------------------------------------------8/8/2023 NISARGI
--WMS_MaterialLoadingDetailsDataGet
--WMS_MaterialLoadingAdviceDetailsDataGet
 
---WMS_MaterialLoadingAdviceDetailsDataGet  9/8/2023 NISARGI

-------------------------------------------------------------------------------------------11/08/2023
--WMS_LocationTransferDetailsDataGet
--WMS_MaterialLoadingAdviceDetailsDataGet

-------------------------------------------------------------------------------------------12/08/2023
ALTER TABLE WMS..MaterialLoadingDetailsPalletLink ADD LodingQty numeric(18, 3) DEFAULT 0
ALTER TABLE WMS..MaterialLoadingDetailsPalletLink ADD BreakageQty numeric(18, 3) DEFAULT 0
--WMS_MaterialLoadingDetailsPalletLinkInsertUpdate
--WMS_MaterialLoadingAdviceDetailsDataGet

-----------------------------------------------------------------------------------------------14/08/2023
--WMS_MaterialLoadingAdviceDetailsDataGet
--WMS_MaterialLoadingAdviceDetailsDelete
--WMS_MaterialLoadingDelete
--
------------------------------------------------------------------------------------------------- 17/8/2023
--WMS_MaterialLoadingDetailsDataGet
--WMS_MaterialLoadingAdviceDetailsDataGet

------------------------------------------------------------------------------NITIN SIR SP
--WMS_PalletTransferDetailsGet
--WMS_MunimStockReceiptInsertUpdate
--WMS_MaterialLoadingDetailsPalletLinkInsertUpdate
--WMS_GetDropDown
--WMS_StockReceiptGet
--WMS_MaterialLoadingDetailsDataGet
--WMS_MaterialLoadingAdviceDetailsDataGet
--WMS_MaterialLoadingDetailsGet
--WMS_PalletGlobalGet old sp by hiral medam
-------------------------------------------------------------------------- 18/08/2023
--WMS_StockReceiptGet
--WMS_LocationTransferGet
--WMS_PalletTransferGet
--WMS_MaterialLoadingGet
--WMS_ItemConvertGet
--WMS_PalletGlobalGet
-------------------------------------------------------------------------- 21/08/2023
--WMS_MaterialLoadingDetailsDataGet
--WMS_LocationTransferDetailsDataGet
--WMS_PalletGlobalGet
--WMS_LocationTransferDetailsDataGet
--------------------------------------------------------------------------22/08/2023
--WMS_MunimStockTransferInsertUpdate -- HIRAL MEDAM
--WMS_MaterialLoadingAdviceDetailsDataGet
--WMS_MaterialLoadingDetailsGet
--WMS_MaterialLoadingGet
-----------------------------------------------------------------------  -- HV / 24/08/2023
-- WMS_MunimStockReceiptInsertUpdate
-- WMS_StockReceiptDelete
-- WMS_StockReceiptDetailsDelete
--WMS_MunimStockTransferInsertUpdate		-- YEarID Bug solved
-----------------------------------------------------------------------  -- HV / 25/08/2023
-- WMS_MunimStockReceiptInsertUpdate		-- Same Item & Batchno for Same day Entry - Bug solved
-- WMS_MunimStockTransferInsertUpdate

--WMS_LocationTransferDetailsDataGet
-----------------------------------------------------------------------  -- HV / 26/08/2023
-- WMS_MunimStockTransferInsertUpdate		-- Add mode - MultipleItems Issue Done
-- WMS_MunimStockTransferInsertUpdate		-- Edit mode -  Done

-----------------------------------------------------------------------  28/08/2023
--WMS_LocationTransferDetailsDataGet
--WMS_PalletGlobalGet
----------------------------------------------------------------------- HV/ 29/08/2023
-- WMS_MunimStockTransferInsertUpdate		-- Edit -- AvailableQty Issue
-- WMS_ItemConvertDelete
-- WMS_ItemConvertDetailsDelete
------------------------------------------------------------------ 31/08/2023
-- WMS_ItemConvertDetailsGet CHANGE FOR JOINS UNNECESSARY REMOVES


------------- DEVELOPER 2023-09-02 ------------
---------------------- TABLE -----------------------
-- dbo.Report.Table.sql
-- dbo.ReportParameterDetails.Table.sql
-- dbo.ReportUpdate.Table.sql
-- dbo.ReportUpdateParameter.Table.sql

---------------- STOREPOCEDURE CREATE ------------------------
-- WMS_ReportGet.sql
-- WMS_ReportParameterDetailsByReportGET.sql
-- WMS_ReportUpdateGet.sql
-- WMS_ReportUpdateParameterGet.sql
-- RptSp_PalletMasterGet.sql
-- RptSP_PalletMaster.sql
-- WMS_MenuMasterGet.sql
------------------------------------------------------------------ 31/08/2023
--WMS_MaterialLoadingDetailsGet
--WMS_MaterialLoadingDetailsInsertUpdate
--WMS_MaterialLoadingDetailsPalletLinkInsertUpdate
--WMS_MaterialLoadingAdviceDetailsDataGet
----------------------------------------------------------------------- HV/ 02.09.2023
-- WMS_MunimStockReceiptInsertUpdate		-- GodownMaster changes
-- WMS_MunimStockTransferInsertUpdate		-- GodownMaster changes
--------------------------------------------------------------------- 04/09/2023
--WMS_MaterialLoadingAdviceDetailsDataGet
--WMS_MaterialLoadingDetailsGet
--WMS_MaterialLoadingInsertUpdate
--------------------------------------------------------------------- 05/09/2023
--WMS_MaterialLoadingDetailsGet
----------------------------------------------------------------- 06/09/2023
--WMS_MaterialLoadingDetailsInsertUpdate

--WMS_MaterialLoadingAdviceDetailsDataGet
-------------------------------------------------------------------08/09/2023
--WMS_MaterialLoadingAdviceDetailsDataGet
--WMS_MaterialLoadingDetailsDataGet
--WMS_MaterialLoadingDetailsGet
-------------------------------------------------------------------09/09/2023
--WMS_MaterialLoadingAdviceDetailsDataGet

--WMS_MunimStockTransferInsertUpdate 12/09/2023

-------------------------------------------------------------- 13/09/2023 ---------------------------------------------------------------------------
ALTER TABLE WMS..StockReceipt ADD PartyAccountMasterId numeric(18, 0) DEFAULT 0
--WMS_GetDropDown
--WMS_StockReceiptInsertUpdate
--WMS_StockReceiptDetailsInsertUpdate
--WMS_MunimStockReceiptInsertUpdate

 --SP FOLDER ProdRecAtJobWorker
 -- TABLE ProdRecAtJobWorker,ProdRecAtJobWorkerDetails

 --SP FOLDER ItemConvertProdRecAtJobWorker
 -- TABLE ItemConvertProdRecAtJobWorker,ItemConvertProdRecAtJobWorkerDetails

 ALTER TABLE WMS..MaterialLoadingDetails ADD SalesAdviceDetailsId numeric(18, 0) DEFAULT 0
 --WMS_MaterialLoadingDetailsDataGet
 --WMS_MaterialLoadingDetailsInsertUpdate
--WMS_MaterialLoadingDetailsGet
--WMS_MaterialLoadingAdviceDetailsDataGet
-------------------------------------------------------------- 14/09/2023 ---------------------------------------------------------------------------
--WMS_MaterialLoadingDetailsGet

--WMS_PalletGlobalGet
--WMS_LocationTransferDetailsDataGet to WMS_GlobalDetailsDataGet
DROP PROCEDURE WMS_LocationTransferDetailsDataGet 

--WMS_ItemConvertDetailsInsertUpdate
--WMS_PalletTransferDetailsInsertUpdate
--WMS_MaterialLoadingDetailsPalletLinkInsertUpdate
--WMS_LocationTransferDetailsInsertUpdate
--WMS_ItemConvertProdRecAtJobWorkerDetailsInsertUpdate

---WMS_StockReceiptGet re run this sp
-----------------------------------------------------------HV/ 18/09/2023 ---------------------------------------------------------------------------
-- WMS_MunimStockTransferInsertUpdate.sql
-- WMS_MunimItemConvertProdRecAtJobWorkerInsertUpdate
-- WMS_MunimProdRecAtJobWorkerInsertUpdate
-- WMS_ItemConvertProdRecAtJobWorkerDetailsInsertUpdate
-----------------------------------------------------------HV/ 20/09/2023 ---------------------------------------------------------------------------
-- WMS_ItemConvertProdRecAtJobWorkerDelete
-- WMS_ItemConvertProdRecAtJobWorkerDetailsDelete
-- WMS_ItemConvertProdRecAtJobWorkerDetailsGet

------------------------------------------------------NISARGI 20/09/2023 ---------------------------
--WMS_GetDropDown
------------------------------------------------------NISARGI 21/09/2023 ---------------------------
--WMS_MaterialLoadingAdviceDetailsDataGet
--WMS_GetDropDown

--WMS_MunimStockTransferInsertUpdate  manu and expiry date set as null

------------------------------------------------------------change by nitin sir 23/09/2023
--WMS_PalletTransferDetailsDelete
--WMS_PalletTransferDelete
--WMS_MunimStockTransferInsertUpdate
--WMS_GlobalDetailsDataGet
--WMS_PalletTransferDetailsInsertUpdate

------------------------------------------------------NISARGI 06/10/2023 ---------------------------
--WMS_GetDropDown

--WMS_GlobalDetailsDataGet
--WMS_PalletGlobalGet
--WMS_StockReceiptDetailsInsertUpdate

ALTER TABLE WMS..StockReceiptDetails ADD PalletMasterId numeric(18, 0) 
ALTER TABLE WMS..StockReceiptDetails ADD LocationMasterId numeric(18, 0) 
ALTER TABLE WMS..StockReceiptDetails ADD BatchStatus VARCHAR(25) 

ALTER TABLE [dbo].[StockReceiptDetails] ADD  CONSTRAINT [DF_StockReceiptDetails_PalletMasterId]  DEFAULT ((0)) FOR [PalletMasterId]
GO
ALTER TABLE [dbo].[StockReceiptDetails] ADD  CONSTRAINT [DF_StockReceiptDetails_LocationMasterId]  DEFAULT ((0)) FOR [LocationMasterId]
GO
ALTER TABLE [dbo].[StockReceiptDetails] ADD  CONSTRAINT [DF_StockReceiptDetails_BatchStatus]  DEFAULT (space((0))) FOR [BatchStatus]
GO

ALTER TABLE WMS..ProdRecAtJobWorkerDetails ADD PalletMasterId numeric(18, 0) 
ALTER TABLE WMS..ProdRecAtJobWorkerDetails ADD LocationMasterId numeric(18, 0) 
ALTER TABLE WMS..ProdRecAtJobWorkerDetails ADD BatchStatus VARCHAR(25) 

ALTER TABLE [dbo].[ProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ProdRecAtJobWorkerDetails_PalletMasterId]  DEFAULT ((0)) FOR [PalletMasterId]
GO
ALTER TABLE [dbo].[ProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ProdRecAtJobWorkerDetails_LocationMasterId]  DEFAULT ((0)) FOR [LocationMasterId]
GO
ALTER TABLE [dbo].[ProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ProdRecAtJobWorkerDetails_BatchStatus]  DEFAULT (space((0))) FOR [BatchStatus]
GO

----------------------
Update SRD 
Set SRD.PalletMasterId = sr.PalletMasterId
,srd.LocationMasterId = sr.LocationMasterId
From StockReceiptDetails SRD 
Inner Join StockReceipt SR On SR.StockReceiptId = srd.StockReceiptId
Where ISNull(SRD.PalletMasterId,0) = 0

Update SRD 
Set SRD.PalletMasterId = sr.PalletMasterId
,srd.LocationMasterId = sr.LocationMasterId
From ProdRecAtJobWorkerDetails SRD 
Inner Join ProdRecAtJobWorker SR On SR.ProdRecAtJobWorkerId = srd.ProdRecAtJobWorkerId
Where ISNull(SRD.PalletMasterId,0) = 0
------------------------------------------------------NISARGI 07/10/2023 ---------------------------

--WMS_PalletTransferDetailsGet
--WMS_LocationTransferDetailsGet
--WMS_ItemConvertProdRecAtJobWorkerDetailsGet
--WMS_ItemConvertDetailsGet
--WMS_GlobalDetailsDataGet

ALTER TABLE WMS..UserMaster ADD RestrictedDivisionMasterId VARCHAR(25) 
ALTER TABLE [dbo].[UserMaster] ADD  CONSTRAINT [DF_UserMaster_RestrictedDivisionMasterId]  DEFAULT (((0))) FOR [RestrictedDivisionMasterId]
GO

------------------------------------------------------NISARGI 09/10/2023 ---------------------------
--WMS_MaterialLoadingAdviceDetailsDelete
--WMS_MaterialLoadingDelete
--WMS_MaterialLoadingDetailsPalletLinkInsertUpdate
--WMS_LocationTransferDelete
--WMS_LocationTransferDetailsDelete
--WMS_LocationTransferDetailsInsertUpdate
--WMS_ItemConvertProdRecAtJobWorkerDelete
--WMS_ItemConvertProdRecAtJobWorkerDetailsDelete
--WMS_ItemConvertProdRecAtJobWorkerDetailsInsertUpdate
--WMS_ItemConvertDelete
--WMS_ItemConvertDetailsDelete
--WMS_ItemConvertDetailsInsertUpdate


--WMS_ItemGlobalGet NITIN SIR
--WMS_MunimStockReceiptInsertUpdate NITIN SIR

--WMS_UserMasterInsertUpdate pavan 11/10/2023
--WMS_GetDropDown nitinsir
--WMS_MunimItemConvertProdRecAtJobWorkerInsertUpdate nitinsir
--WMS_MunimProdRecAtJobWorkerInsertUpdate nitinsir
------------------------------------------------------NISARGI 07/12/2023 ---------------------------
--WMS_StockReceiptGet
--WMS_ProdRecAtJobWorkerGet
--WMS_PalletTransferGet
--WMS_MaterialLoadingGet
--WMS_LocationTransferGet
--WMS_ItemConvertProdRecAtJobWorkerGet
--WMS_ItemConvertGet
------------------------------------------------------NISARGI 12/12/2023 ---------------------------
--WMS_GlobalDetailsDataGet
--WMS_ItemConvertDetailsInsertUpdate
--WMS_ItemConvertGet
--WMS_ItemConvertDetailsGet
------------------------------------------------------NISARGI 13/12/2023 ---------------------------
--WMS_ItemConvertProdRecAtJobWorkerGet
--WMS_ItemConvertProdRecAtJobWorkerDetailsInsertUpdate
--WMS_ItemConvertProdRecAtJobWorkerDetailsGet

ALTER TABLE WMS..ItemConvertDetails ADD FromPalletMasterId numeric(18, 0) 
ALTER TABLE WMS..ItemConvertDetails ADD FromLocationMasterId numeric(18, 0) 
ALTER TABLE WMS..ItemConvertDetails ADD ToPalletMasterId numeric(18, 0) 
ALTER TABLE WMS..ItemConvertDetails ADD ToLocationMasterId numeric(18, 0) 

ALTER TABLE [dbo].[ItemConvertDetails] ADD  CONSTRAINT [DF_ItemConvertDetails_FromPalletMasterId]  DEFAULT ((0)) FOR [FromPalletMasterId]
GO
ALTER TABLE [dbo].[ItemConvertDetails] ADD  CONSTRAINT [DF_ItemConvertDetails_FromLocationMasterId]  DEFAULT ((0)) FOR [FromLocationMasterId]
GO
ALTER TABLE [dbo].[ItemConvertDetails] ADD  CONSTRAINT [DF_ItemConvertDetails_ToPalletMasterId]  DEFAULT ((0)) FOR [ToPalletMasterId]
GO
ALTER TABLE [dbo].[ItemConvertDetails] ADD  CONSTRAINT [DF_ItemConvertDetails_ToLocationMasterId]  DEFAULT ((0)) FOR [ToLocationMasterId]
GO


UPDATE ICD 
SET ICD.FromPalletMasterId = I.FromPalletMasterId,
ICD.ToPalletMasterId  = I.ToPalletMasterId,
ICD.FromLocationMasterId  = I.FromLocationMasterId,
ICD.ToLocationMasterId  = I.ToLocationMasterId
FROM ItemConvert I
INNER JOIN ItemConvertDetails ICD
ON I.ItemConvertId = ICD.ItemConvertId


ALTER TABLE WMS..ItemConvertProdRecAtJobWorkerDetails ADD FromPalletMasterId numeric(18, 0) 
ALTER TABLE WMS..ItemConvertProdRecAtJobWorkerDetails ADD FromLocationMasterId numeric(18, 0) 
ALTER TABLE WMS..ItemConvertProdRecAtJobWorkerDetails ADD ToPalletMasterId numeric(18, 0) 
ALTER TABLE WMS..ItemConvertProdRecAtJobWorkerDetails ADD ToLocationMasterId numeric(18, 0) 

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorkerDetails_FromPalletMasterId]  DEFAULT ((0)) FOR [FromPalletMasterId]
GO
ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorkerDetails_FromLocationMasterId]  DEFAULT ((0)) FOR [FromLocationMasterId]
GO
ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorkerDetails_ToPalletMasterId]  DEFAULT ((0)) FOR [ToPalletMasterId]
GO
ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorkerDetails_ToLocationMasterId]  DEFAULT ((0)) FOR [ToLocationMasterId]
GO


UPDATE ICD 
SET ICD.FromPalletMasterId = I.FromPalletMasterId,
ICD.ToPalletMasterId  = I.ToPalletMasterId,
ICD.FromLocationMasterId  = I.FromLocationMasterId,
ICD.ToLocationMasterId  = I.ToLocationMasterId
FROM ItemConvertProdRecAtJobWorker I
INNER JOIN ItemConvertProdRecAtJobWorkerDetails ICD
ON I.ItemConvertProdRecAtJobWorkerId = ICD.ItemConvertProdRecAtJobWorkerId

--WMS_PalletGlobalGet
--WMS_GlobalDetailsDataGet
--WMS_MaterialLoadingAdviceDetailsDataGet

------------------------------------------------------NISARGI 14/12/2023 ---------------------------
---WMS_MunimStockTransferInsertUpdate
--WMS_ItemConvertDetailsInsertUpdate

--WMS_ItemConvertProdRecAtJobWorkerDetailsInsertUpdate
--WMS_MunimItemConvertProdRecAtJobWorkerInsertUpdate

------------------------------------------------------NISARGI 20/12/2023 ---------------------------

--WMS_MunimItemConvertProdRecAtJobWorkerInsertUpdate
--WMS_ItemConvertProdRecAtJobWorkerDelete
--WMS_MunimStockTransferInsertUpdate
--WMS_ItemConvertDetailsInsertUpdate
--WMS_ItemConvertDetailsDelete
--WMS_ItemConvertDelete

----------------------------------------------------- release version  23/12/2023
--WMS_ProdRecAtJobWorkerDetailsInsertUpdate -- send in skype 
--WMS_StockReceiptDetailsInsertUpdate -- send in skype 
-- stockrecerpit view
-- projobworker  view

---
ALTER TABLE WMS..MaterialLoadingDetails ADD ShortCloseQty numeric(18, 3) DEFAULT 0

------------------------------------------------------mohit 23/09/2026 ---------------------------
--RptSp_PalletMasterGet.sql
--RptSP_PalletMaster.sql

------------------------------------------------------Deep 22/12/2026 START-------------------------
-- Option A: Server-side Pagination, Search & Sorting added (backward-compatible)
-- Transactions (7):
--WMS_StockReceiptGet.sql
--WMS_ItemConvertGet.sql
--WMS_PalletTransferGet.sql
--WMS_LocationTransferGet.sql
--WMS_MaterialLoadingGet.sql
--WMS_ProdRecAtJobWorkerGet.sql
--WMS_ItemConvertProdRecAtJobWorkerGet.sql
-- Masters (4):
--WMS_PalletMasterGet.sql
--WMS_LocationMasterGet.sql
--WMS_UserMasterGet.sql
--WMS_UserRoleGet.sql
-- Dropdown (Search + Pagination + Criteria):
--WMS_GetDropDown.sql
-- Edit Mode Labels (no extra dropdown API call):
--WMS_UserMasterObj.sql
--WMS_LocationMasterObj.sql
--WMS_StockReceiptDetailsGet.sql
--WMS_ProdRecAtJobWorkerDetailsGet.sql
-- Fast set-based Pallet lookup (original WMS_PalletGlobalGet untouched):
--WMS_PalletGlobalGet2.sql
-- Global Search Dropdowns (Option A: backward-compatible pagination):
--WMS_LocationGlobalGet.sql
--WMS_ItemGlobalGet.sql
--WMS_PartyAccountGlobalGet.sql


-- Synced from DB_22Dec26_WMS_SP (minor WHERE/AND & SELECT * lines)
--ERP_CheckMasterDeleteValidation.sql
--WMS_CheckMasterDeleteValidation.sql
--WMS_GlobalDetailsDataGet.sql
--WMS_ItemConvertDelete.sql
--WMS_ItemConvertDetailsDelete.sql
--WMS_ItemConvertDetailsGet.sql
--WMS_MunimStockTransferInsertUpdate.sql
--WMS_LocationMasterInsertUpdate.sql
--WMS_PalletMasterInsertUpdate.sql
--WMS_UserMasterInsertUpdate.sql
------------------------------------------------------Deep 22/12/2026 END---------------------------

------------------------------------------------------Deep 24/12/2026 START-------------------------
-- Material Loading Edit Mode: return CategoryName for dropdown label
--WMS_MaterialLoadingDetailsGet.sql
-- Material Loading List: added BranchName & AccountName sorting
--WMS_MaterialLoadingGet.sql
-- Material Loading Advice Popup: fixed temp table collation conflict (Msg 468)
--WMS_MaterialLoadingAdviceDetailsDataGet.sql
------------------------------------------------------Deep 24/12/2026 END---------------------------

------------------------------------------------------Deep 26/12/2026 START-------------------------
-- History Tables (20 tables created in WMS.Database\Tables\ — EthicsConnect pattern)
--MaterialLoadingDetailsPalletLink.sql
--ItemConvertHistory.sql
--ItemConvertDetailsHistory.sql
--ItemConvertProdRecAtJobWorkerHistory.sql
--ItemConvertProdRecAtJobWorkerDetailsHistory.sql
--LocationTransferHistory.sql
--LocationTransferDetailsHistory.sql
--MaterialLoadingHistory.sql
--MaterialLoadingDetailsHistory.sql
--MaterialLoadingDetailsPalletLinkHistory.sql
--PalletTransferHistory.sql
--PalletTransferDetailsHistory.sql
--ProdRecAtJobWorkerHistory.sql
--ProdRecAtJobWorkerDetailsHistory.sql
--StockReceiptHistory.sql
--StockReceiptDetailsHistory.sql
--LocationMasterHistory.sql
--PalletMasterHistory.sql
--UserMasterHistory.sql
--UserRoleHistory.sql
--UserRoleDetailsHistory.sql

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

-- History Logging added (UPDATE & DELETE only — EthicsConnect pattern) in 40 SPs:
-- Phase 1: PalletTransfer & LocationTransfer (8 SPs)
--WMS_PalletTransferInsertUpdate.sql
--WMS_PalletTransferDelete.sql
--WMS_PalletTransferDetailsInsertUpdate.sql
--WMS_PalletTransferDetailsDelete.sql
--WMS_LocationTransferInsertUpdate.sql
--WMS_LocationTransferDelete.sql
--WMS_LocationTransferDetailsInsertUpdate.sql
--WMS_LocationTransferDetailsDelete.sql
-- Phase 2: ItemConvert & ItemConvertProdRecAtJobWorker (8 SPs)
--WMS_ItemConvertInsertUpdate.sql
--WMS_ItemConvertDelete.sql
--WMS_ItemConvertDetailsInsertUpdate.sql
--WMS_ItemConvertDetailsDelete.sql
--WMS_ItemConvertProdRecAtJobWorkerInsertUpdate.sql
--WMS_ItemConvertProdRecAtJobWorkerDelete.sql
--WMS_ItemConvertProdRecAtJobWorkerDetailsInsertUpdate.sql
--WMS_ItemConvertProdRecAtJobWorkerDetailsDelete.sql
-- Phase 3: StockReceipt, ProdRecAtJobWorker & MaterialLoading (14 SPs)
--WMS_StockReceiptInsertUpdate.sql
--WMS_StockReceiptDelete.sql
--WMS_StockReceiptDetailsInsertUpdate.sql
--WMS_StockReceiptDetailsDelete.sql
--WMS_ProdRecAtJobWorkerInsertUpdate.sql
--WMS_ProdRecAtJobWorkerDelete.sql
--WMS_ProdRecAtJobWorkerDetailsInsertUpdate.sql
--WMS_ProdRecAtJobWorkerDetailsDelete.sql
--WMS_MaterialLoadingInsertUpdate.sql
--WMS_MaterialLoadingDelete.sql
--WMS_MaterialLoadingDetailsInsertUpdate.sql
--WMS_MaterialLoadingDetailsDelete.sql
--WMS_MaterialLoadingDetailsPalletLinkInsertUpdate.sql
--WMS_MaterialLoadingAdviceDetailsDelete.sql
-- Phase 4: Masters & UserRole (10 SPs)
--WMS_LocationMasterInsertUpdate.sql
--WMS_LocationMasterDelete.sql
--WMS_PalletMasterInsertUpdate.sql
--WMS_PalletMasterDelete.sql
--WMS_UserMasterInsertUpdate.sql
--WMS_UserMasterDelete.sql
--WMS_UserChangePassword.sql
--WMS_UserChangeProfile.sql
--WMS_UserRoleInsertUpdate.sql
--WMS_UserRoleDelete.sql
--WMS_UserRoleDetailsInsertUpdate.sql
--WMS_UserRoleDetailsDelete.sql

-- UserDefineValidation & UserDefineEvent SPs (EthicsConnect pattern)
--WMS_UserDefineValidation.sql
--WMS_UserDefineEvent.sql

-- Ignore *History tables in delete usage validation
--WMS_CheckMasterDeleteValidation.sql
--ERP_CheckMasterDeleteValidation.sql
------------------------------------------------------Deep 26/12/2026 END---------------------------

------------------------------------------------------Deep 30/12/2026 START-------------------------
-- Dynamic Audit History SP (Header & Detail diffs, lookup name resolution, pagination)
--WMS_GetAuditHistory.sql

-- Data Lock SP (NOTE: currently returns static test data; replace with Munim003..CategoryWiseDataLock query before production)
--WMS_DataLockGet.sql
------------------------------------------------------Deep 30/12/2026 END---------------------------

------------------------------------------------------Deep 31/12/2026 START-------------------------
-- Transaction Header InsertUpdate SPs updated with @detailsJson support (save header + details in single call) -- Insert-only duplicate DocumentNo check with continuous WHILE EXISTS auto-increment (WITH UPDLOCK, HOLDLOCK)
--WMS_PalletTransferInsertUpdate.sql
--WMS_LocationTransferInsertUpdate.sql
--WMS_ItemConvertInsertUpdate.sql
--WMS_ItemConvertProdRecAtJobWorkerInsertUpdate.sql
--WMS_StockReceiptInsertUpdate.sql
--WMS_ProdRecAtJobWorkerInsertUpdate.sql
--WMS_MaterialLoadingInsertUpdate.sql

-- Removed default 'ChangeProfile' ActionReason fallback
--WMS_UserChangeProfile.sql

-- Insert-only duplicate DocumentNo check centralized in WMS_GetMaxDocumentNo (Company + Branch + Category + Year, WITH NOLOCK)
--WMS_GetMaxDocumentNo.sql

-- Transaction DetailsGet SPs: added CompanyName & BranchGodownName LEFT JOINs (Munim003..CompanyMaster, Munim003..GodownMaster)
--WMS_LocationTransferDetailsGet.sql
--WMS_PalletTransferDetailsGet.sql
--WMS_ItemConvertDetailsGet.sql (also fixed misplaced WHERE clause in second SELECT)
--WMS_ItemConvertProdRecAtJobWorkerDetailsGet.sql
--WMS_MaterialLoadingDetailsGet.sql
------------------------------------------------------Deep 31/12/2026 END---------------------------

------------------------------------------------------Deep 01/01/2027 START---------------------------
-- WMS_MunimSalesAdviceCancellationFromMaterialLoading.sql
-- WMS_MaterialLoadingAdviceDetailsDataGet.sql
-- WMS_MaterialLoadingGet.sql
-- WMS_MaterialLoadingDetailsPalletLinkInsertUpdate.sql (link MaterialLoadingDetailsHistoryId)
-- WMS_MaterialLoadingAdviceDetailsDelete.sql (link MaterialLoadingDetailsHistoryId)
-- WMS_MaterialLoadingDelete.sql (link MaterialLoadingDetailsHistoryId)
-- WMS_GetAuditHistory.sql (fix off-by-one UPDATE timestamp/user, friendly qty labels, MaterialLoadingDetailsPalletLinkHistory diff)
-- Transaction list Get SPs: added @SortColumn sorting for all grid columns (matching WMS.Web)
-- WMS_StockReceiptGet.sql
-- WMS_StockReceiptGetPaged.sql
-- WMS_LocationTransferGet.sql
-- WMS_PalletTransferGet.sql
-- WMS_ItemConvertGet.sql
-- WMS_ItemConvertGetPaged.sql
-- WMS_MaterialLoadingGet.sql (added AdviceNo, AdviceDate, DivisionName sort)
-- WMS_ProdRecAtJobWorkerGet.sql
-- WMS_ItemConvertProdRecAtJobWorkerGet.sql
------------------------------------------------------Deep 01/01/2027 END---------------------------
