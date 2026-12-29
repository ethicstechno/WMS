SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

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
GO

ALTER TABLE [dbo].[MaterialLoadingDetailsPalletLink] ADD  CONSTRAINT [DF_MaterialLoadingDetailsPalletLink_MaterialLoadingDetailsId]  DEFAULT ((0)) FOR [MaterialLoadingDetailsId]
GO
ALTER TABLE [dbo].[MaterialLoadingDetailsPalletLink] ADD  CONSTRAINT [DF_MaterialLoadingDetailsPalletLink_MaterialLoadingId]  DEFAULT ((0)) FOR [MaterialLoadingId]
GO
ALTER TABLE [dbo].[MaterialLoadingDetailsPalletLink] ADD  CONSTRAINT [DF_MaterialLoadingDetailsPalletLink_PalletMasterId]  DEFAULT ((0)) FOR [PalletMasterId]
GO
ALTER TABLE [dbo].[MaterialLoadingDetailsPalletLink] ADD  CONSTRAINT [DF_MaterialLoadingDetailsPalletLink_LocationMasterId]  DEFAULT ((0)) FOR [LocationMasterId]
GO
ALTER TABLE [dbo].[MaterialLoadingDetailsPalletLink] ADD  CONSTRAINT [DF_MaterialLoadingDetailsPalletLink_DocumentDetailsId]  DEFAULT ((0)) FOR [DocumentDetailsId]
GO
ALTER TABLE [dbo].[MaterialLoadingDetailsPalletLink] ADD  CONSTRAINT [DF_MaterialLoadingDetailsPalletLink_DocumentType]  DEFAULT (space((0))) FOR [DocumentType]
GO
ALTER TABLE [dbo].[MaterialLoadingDetailsPalletLink] ADD  CONSTRAINT [DF_MaterialLoadingDetailsPalletLink_ReferanceBatchDetailsStockId]  DEFAULT ((0)) FOR [ReferanceBatchDetailsStockId]
GO
ALTER TABLE [dbo].[MaterialLoadingDetailsPalletLink] ADD  CONSTRAINT [DF_MaterialLoadingDetailsPalletLink_ReferanceType]  DEFAULT (space((0))) FOR [ReferanceType]
GO
ALTER TABLE [dbo].[MaterialLoadingDetailsPalletLink] ADD  CONSTRAINT [DF_MaterialLoadingDetailsPalletLink_Quantity]  DEFAULT ((0)) FOR [Quantity]
GO
ALTER TABLE [dbo].[MaterialLoadingDetailsPalletLink] ADD  CONSTRAINT [DF_MaterialLoadingDetailsPalletLink_LodingQty]  DEFAULT ((0)) FOR [LodingQty]
GO
ALTER TABLE [dbo].[MaterialLoadingDetailsPalletLink] ADD  CONSTRAINT [DF_MaterialLoadingDetailsPalletLink_BreakageQty]  DEFAULT ((0)) FOR [BreakageQty]
GO
