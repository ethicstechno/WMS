USE [WMS]
GO

/****** Object: DROP Table [dbo].[ItemConvertProdRecAtJobWorkerDetails]    Script Date: 21-04-2023 18:16:45 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetails](
	[ItemConvertProdRecAtJobWorkerDetailsId] [numeric](18, 0) IDENTITY(1,1) NOT NULL,
	[ItemConvertProdRecAtJobWorkerId] [numeric](18, 0) NOT NULL,
	[ItemMasterId] [numeric](18, 0) NOT NULL,	-- In case of Outward (FromItemMasterId) -  In case of Inward (ToItemMasterId)
	[Quantity] [decimal](18, 3) NOT NULL,
	[PendingQuantity] [decimal](18, 3) NOT NULL,
	[Unit] [varchar](10) NOT NULL,
	[BatchNo] [varchar](10) NOT NULL,
	[ReferanceBatchDetailsStockId] [numeric](18, 0) NOT NULL,
	[ReferanceType] Varchar(100),			-- StockReceipt / StockTransfer	
	[TransactionType] [varchar](1) NOT NULL,		-- O for Outward -- I for Inward  -- 
	[ParentItemConvertProdRecAtJobWorkerDetailsId] [numeric](18, 0) NOT NULL, -- In Case Of I - Inward --> ParentItemConvertProdRecAtJobWorkerId = ItemConvertProdRecAtJobWorkerID Of O (OutWard)
	[Remarks] [varchar](250) NOT NULL,
	[DocumentDetailsId] Decimal(18,0),
	[DocumentType] Varchar(100),
	[DivisionMasterId] [numeric](18, 0) NOT NULL,
	[FromPalletMasterId] [numeric](18, 0) NULL,
	[FromLocationMasterId] [numeric](18, 0) NULL,
	[ToPalletMasterId] [numeric](18, 0) NULL,
	[ToLocationMasterId] [numeric](18, 0) NULL
 CONSTRAINT [PK_ItemConvertProdRecAtJobWorkerDetails_ItemConvertProdRecAtJobWorkerDetailsID] PRIMARY KEY CLUSTERED 
(
	[ItemConvertProdRecAtJobWorkerDetailsId] ASC
)WITH (PAD_INDEX = ON, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 85, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorkerDetails_ItemConvertProdRecAtJobWorkerId]  DEFAULT ((0)) FOR [ItemConvertProdRecAtJobWorkerId]
GO

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorkerDetails_ItemMasterId]  DEFAULT ((0)) FOR [ItemMasterId]
GO


ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorkerDetails_Quantity]  DEFAULT ((0)) FOR [Quantity]
GO

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorkerDetails_PendingQuantity]  DEFAULT ((0)) FOR [PendingQuantity]
GO

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorkerDetails_Unit]  DEFAULT (space((0))) FOR [Unit]
GO

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorkerDetails_BatchNo]  DEFAULT (space((0))) FOR [BatchNo]
GO

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorkerDetails_ReferanceBatchDetailsStockId]  DEFAULT ((0)) FOR [ReferanceBatchDetailsStockId]
GO

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorkerDetails_ReferanceType]  DEFAULT (space((0))) FOR [ReferanceType]
GO

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorkerDetails_ParentItemConvertProdRecAtJobWorkerDetailsId]  DEFAULT ((0)) FOR [ParentItemConvertProdRecAtJobWorkerDetailsId]
GO

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorkerDetails_DocumentDetailsId]  DEFAULT ((0)) FOR [DocumentDetailsId]
GO

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorkerDetails_DocumentType]  DEFAULT (space((0))) FOR [DocumentType]
GO
ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetails] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorkerDetails_DivisionMasterId]  DEFAULT ((0)) FOR [DivisionMasterId]
GO



