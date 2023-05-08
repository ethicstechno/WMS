USE [WMS]
GO

/****** Object: drop  Table [dbo].[MaterialLoadingDetails]    Script Date: 21-04-2023 18:16:45 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[MaterialLoadingDetails](
	[MaterialLoadingDetailsId] [numeric](18, 0) IDENTITY(1,1) NOT NULL,
	[MaterialLoadingId] [numeric](18, 0) NOT NULL,
	[ItemMasterId] [numeric](18, 0) NOT NULL,
	[Quantity] [decimal](18, 3) NOT NULL,
	[PendingQuantity] [decimal](18, 3) NOT NULL,
	[Unit] [varchar](10) NOT NULL,
	[BatchNo] [varchar](10) NOT NULL,
	[PalletMasterId] [numeric](18, 0) NOT NULL,
	[LocationMasterId] [numeric](18, 0) NOT NULL,
	[ReferanceBatchDetailsStockId] [numeric](18, 0) NOT NULL,
	[ReferanceType] Varchar(100),			-- StockReceipt / StockTransfer	
	[Remarks] [varchar](250) NOT NULL,
	[DocumentDetailsId] Decimal(18,0),
	[DocumentType] Varchar(100),
	[SalesAdviceDetailsCalculationId] Decimal(18,0),
	[DivisionMasterId] [numeric](18, 0) NOT NULL	
 CONSTRAINT [PK_MaterialLoadingDetails_MaterialLoadingDetailsID] PRIMARY KEY CLUSTERED 
(
	[MaterialLoadingDetailsId] ASC
)WITH (PAD_INDEX = ON, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 85, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[MaterialLoadingDetails] ADD  CONSTRAINT [DF_MaterialLoadingDetails_MaterialLoadingId]  DEFAULT ((0)) FOR [MaterialLoadingId]
GO

ALTER TABLE [dbo].[MaterialLoadingDetails] ADD  CONSTRAINT [DF_MaterialLoadingDetails_ItemMasterId]  DEFAULT ((0)) FOR [ItemMasterId]
GO

ALTER TABLE [dbo].[MaterialLoadingDetails] ADD  CONSTRAINT [DF_MaterialLoadingDetails_Quantity]  DEFAULT ((0)) FOR [Quantity]
GO

ALTER TABLE [dbo].[MaterialLoadingDetails] ADD  CONSTRAINT [DF_MaterialLoadingDetails_PendingQuantity]  DEFAULT ((0)) FOR [PendingQuantity]
GO

ALTER TABLE [dbo].[MaterialLoadingDetails] ADD  CONSTRAINT [DF_MaterialLoadingDetails_Unit]  DEFAULT (space((0))) FOR [Unit]
GO

ALTER TABLE [dbo].[MaterialLoadingDetails] ADD  CONSTRAINT [DF_MaterialLoadingDetails_BatchNo]  DEFAULT (space((0))) FOR [BatchNo]
GO

ALTER TABLE [dbo].[MaterialLoadingDetails] ADD  CONSTRAINT [DF_MaterialLoadingDetails_PalletMasterId]  DEFAULT ((0)) FOR [PalletMasterId]
GO

ALTER TABLE [dbo].[MaterialLoadingDetails] ADD  CONSTRAINT [DF_MaterialLoadingDetails_LocationMasterId]  DEFAULT ((0)) FOR [LocationMasterId]
GO

ALTER TABLE [dbo].[MaterialLoadingDetails] ADD  CONSTRAINT [DF_MaterialLoadingDetails_ReferanceBatchDetailsStockId]  DEFAULT ((0)) FOR [ReferanceBatchDetailsStockId]
GO

ALTER TABLE [dbo].[MaterialLoadingDetails] ADD  CONSTRAINT [DF_MaterialLoadingDetails_ReferanceType]  DEFAULT (space((0))) FOR [ReferanceType]
GO

ALTER TABLE [dbo].[MaterialLoadingDetails] ADD  CONSTRAINT [DF_MaterialLoadingDetails_DocumentDetailsId]  DEFAULT ((0)) FOR [DocumentDetailsId]
GO

ALTER TABLE [dbo].[MaterialLoadingDetails] ADD  CONSTRAINT [DF_MaterialLoadingDetails_DocumentType]  DEFAULT (space((0))) FOR [DocumentType]
GO

ALTER TABLE [dbo].[MaterialLoadingDetails] ADD  CONSTRAINT [DF_MaterialLoadingDetails_SalesAdviceDetailsCalculationId]  DEFAULT ((0)) FOR [SalesAdviceDetailsCalculationId]
GO

ALTER TABLE [dbo].[MaterialLoadingDetails] ADD  CONSTRAINT [DF_MaterialLoadingDetails_DivisionMasterId]  DEFAULT ((0)) FOR [DivisionMasterId]
GO