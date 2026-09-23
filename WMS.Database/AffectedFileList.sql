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
