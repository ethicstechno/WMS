USE [WMS]
GO

/****** Object:  Table [dbo].[ItemConvertProdRecAtJobWorker]    Script Date: 21-04-2023 18:11:02 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[ItemConvertProdRecAtJobWorker](
	[ItemConvertProdRecAtJobWorkerId] [numeric](18, 0) IDENTITY(1,1) NOT NULL,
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
 CONSTRAINT [PK_ItemConvertProdRecAtJobWorker_ItemConvertProdRecAtJobWorkerId] PRIMARY KEY CLUSTERED 
(
	[ItemConvertProdRecAtJobWorkerId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 85, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorker] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorker_CompanyMasterId]  DEFAULT ((0)) FOR [CompanyMasterId]
GO

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorker] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorker_BranchGodownMasterId]  DEFAULT ((0)) FOR [BranchGodownMasterId]
GO

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorker] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorker_FromPalletMasterId]  DEFAULT ((0)) FOR [FromPalletMasterId]
GO

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorker] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorker_ToPalletMasterId]  DEFAULT ((0)) FOR [ToPalletMasterId]
GO

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorker] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorker_FromLocationMasterId]  DEFAULT ((0)) FOR [FromLocationMasterId]
GO

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorker] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorker_ToLocationMasterId]  DEFAULT ((0)) FOR [ToLocationMasterId]
GO

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorker] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorker_YearId]  DEFAULT ((0)) FOR [YearId]
GO

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorker] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorker_DocumentNo]  DEFAULT ((0)) FOR [DocumentNo]
GO

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorker] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorker_EntryUserMasterId]  DEFAULT ((0)) FOR [EntryUserMasterId]
GO

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorker] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorker_EntryVersion]  DEFAULT (space((0))) FOR [EntryVersion]
GO

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorker] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorker_EditUserMasterId]  DEFAULT ((0)) FOR [EditUserMasterId]
GO

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorker] ADD  CONSTRAINT [DF_ItemConvertProdRecAtJobWorker_EditVersion]  DEFAULT (space((0))) FOR [EditVersion]
GO


