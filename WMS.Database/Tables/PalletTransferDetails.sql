USE [WMS]
GO

/****** Object: DROP Table [dbo].[PalletTransferDetails]    Script Date: 21-04-2023 18:16:45 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[PalletTransferDetails](
	[PalletTransferDetailsId] [numeric](18, 0) IDENTITY(1,1) NOT NULL,
	[PalletTransferId] [numeric](18, 0) NOT NULL,
	[ItemMasterId] [numeric](18, 0) NOT NULL,
	[Quantity] [decimal](18, 3) NOT NULL,
	[PendingQuantity] [decimal](18, 3) NOT NULL,
	[Unit] [varchar](10) NOT NULL,
	[BatchNo] [varchar](10) NOT NULL,
	[ReferanceBatchDetailsStockId] [numeric](18, 0) NOT NULL,
	[ReferanceType] Varchar(100),			-- StockReceipt / StockTransfer	
	[Remarks] [varchar](250) NOT NULL,
	[DocumentDetailsId] Decimal(18,0),
	[DocumentType] Varchar(100),
	[DivisionMasterId] [numeric](18, 0) NOT NULL
 CONSTRAINT [PK_PalletTransferDetails_PalletTransferDetailsID] PRIMARY KEY CLUSTERED 
(
	[PalletTransferDetailsId] ASC
)WITH (PAD_INDEX = ON, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 85, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[PalletTransferDetails] ADD  CONSTRAINT [DF_PalletTransferDetails_PalletTransferId]  DEFAULT ((0)) FOR [PalletTransferId]
GO

ALTER TABLE [dbo].[PalletTransferDetails] ADD  CONSTRAINT [DF_PalletTransferDetails_ItemMasterId]  DEFAULT ((0)) FOR [ItemMasterId]
GO

ALTER TABLE [dbo].[PalletTransferDetails] ADD  CONSTRAINT [DF_PalletTransferDetails_Quantity]  DEFAULT ((0)) FOR [Quantity]
GO

ALTER TABLE [dbo].[PalletTransferDetails] ADD  CONSTRAINT [DF_PalletTransferDetails_PendingQuantity]  DEFAULT ((0)) FOR [PendingQuantity]
GO

ALTER TABLE [dbo].[PalletTransferDetails] ADD  CONSTRAINT [DF_PalletTransferDetails_Unit]  DEFAULT (space((0))) FOR [Unit]
GO

ALTER TABLE [dbo].[PalletTransferDetails] ADD  CONSTRAINT [DF_PalletTransferDetails_BatchNo]  DEFAULT (space((0))) FOR [BatchNo]
GO

ALTER TABLE [dbo].[PalletTransferDetails] ADD  CONSTRAINT [DF_PalletTransferDetails_ReferanceBatchDetailsStockId]  DEFAULT ((0)) FOR [ReferanceBatchDetailsStockId]
GO

ALTER TABLE [dbo].[PalletTransferDetails] ADD  CONSTRAINT [DF_PalletTransferDetails_ReferanceType]  DEFAULT (space((0))) FOR [ReferanceType]
GO

ALTER TABLE [dbo].[PalletTransferDetails] ADD  CONSTRAINT [DF_PalletTransferDetails_DocumentDetailsId]  DEFAULT ((0)) FOR [DocumentDetailsId]
GO

ALTER TABLE [dbo].[PalletTransferDetails] ADD  CONSTRAINT [DF_PalletTransferDetails_DocumentType]  DEFAULT (space((0))) FOR [DocumentType]
GO

ALTER TABLE [dbo].[PalletTransferDetails] ADD  CONSTRAINT [DF_PalletTransferDetails_DivisionMasterId]  DEFAULT ((0)) FOR [DivisionMasterId]
GO