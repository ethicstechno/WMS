USE [WMS]
GO
/****** Object: drop Table  [dbo].[ProdRecAtJobWorkerDetails]    Script Date: 20-04-2023 15:02:44 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[ProdRecAtJobWorkerDetails](
	[ProdRecAtJobWorkerDetailsId] [numeric](18, 0) IDENTITY(1,1) NOT NULL,
	[ProdRecAtJobWorkerId] [numeric](18, 0) NOT NULL,
	[ItemMasterId] [numeric](18, 0) NOT NULL,
	[Quantity] [decimal](18, 3) NOT NULL,
	[PendingQuantity] [decimal](18, 3) NOT NULL,
	[Unit] [varchar](10) NOT NULL,
	[BatchNo] [varchar](10) NOT NULL,
	[ReferanceBatchDetailsStockId] [numeric](18, 0) NOT NULL,
	[ReferanceType] Varchar(100),			-- ProdRecAtJobWorker / StockTransfer	
	[Remarks] [varchar](250) NOT NULL,
	[DivisionMasterId] [numeric](18, 0) NOT NULL,
	[PalletMasterId] [numeric](18, 0) NULL,
	[LocationMasterId] [numeric](18, 0) NULL,
	[BatchStatus] [varchar](25) NULL
 CONSTRAINT [PK_ProdRecAtJobWorkerDetails_ProdRecAtJobWorkerDetailsID] PRIMARY KEY CLUSTERED 
(
	[ProdRecAtJobWorkerDetailsId] ASC
)WITH (PAD_INDEX = ON, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 85) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[ProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ProdRecAtJobWorkerDetails_ProdRecAtJobWorkerId]  DEFAULT ((0)) FOR [ProdRecAtJobWorkerId]
GO

ALTER TABLE [dbo].[ProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ProdRecAtJobWorkerDetails_ItemMasterId]  DEFAULT ((0)) FOR [ItemMasterId]
GO

ALTER TABLE [dbo].[ProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ProdRecAtJobWorkerDetails_Quantity]  DEFAULT ((0)) FOR [Quantity]
GO

ALTER TABLE [dbo].[ProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ProdRecAtJobWorkerDetails_PendingQuantity]  DEFAULT ((0)) FOR [PendingQuantity]
GO

ALTER TABLE [dbo].[ProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ProdRecAtJobWorkerDetails_Unit]  DEFAULT (space((0))) FOR [Unit]
GO

ALTER TABLE [dbo].[ProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ProdRecAtJobWorkerDetails_Remarks]  DEFAULT (space((0))) FOR [Remarks]
GO

ALTER TABLE [dbo].[ProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ProdRecAtJobWorkerDetails_BatchNo]  DEFAULT (space((0))) FOR [BatchNo]
GO

ALTER TABLE [dbo].[ProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ProdRecAtJobWorkerDetails_ReferanceBatchDetailsStockId]  DEFAULT ((0)) FOR [ReferanceBatchDetailsStockId]
GO

ALTER TABLE [dbo].[ProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ProdRecAtJobWorkerDetails_ReferanceType]  DEFAULT (space((0))) FOR [ReferanceType]
GO

ALTER TABLE [dbo].[ProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ProdRecAtJobWorkerDetails_DivisionMasterId]  DEFAULT ((0)) FOR [DivisionMasterId]
GO