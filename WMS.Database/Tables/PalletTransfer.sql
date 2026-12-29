USE [WMS]
GO

/****** Object:  Table [dbo].[PalletTransfer]    Script Date: 21-04-2023 18:11:02 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[PalletTransfer](
	[PalletTransferId] [numeric](18, 0) IDENTITY(1,1) NOT NULL,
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
 CONSTRAINT [PK_PalletTransfer_PalletTransferId] PRIMARY KEY CLUSTERED 
(
	[PalletTransferId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 85, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[PalletTransfer] ADD  CONSTRAINT [DF_PalletTransfer_CompanyMasterId]  DEFAULT ((0)) FOR [CompanyMasterId]
GO

ALTER TABLE [dbo].[PalletTransfer] ADD  CONSTRAINT [DF_PalletTransfer_BranchGodownMasterId]  DEFAULT ((0)) FOR [BranchGodownMasterId]
GO

ALTER TABLE [dbo].[PalletTransfer] ADD  CONSTRAINT [DF_PalletTransfer_FromPalletMasterId]  DEFAULT ((0)) FOR [FromPalletMasterId]
GO

ALTER TABLE [dbo].[PalletTransfer] ADD  CONSTRAINT [DF_PalletTransfer_ToPalletMasterId]  DEFAULT ((0)) FOR [ToPalletMasterId]
GO

ALTER TABLE [dbo].[PalletTransfer] ADD  CONSTRAINT [DF_PalletTransfer_FromLocationMasterId]  DEFAULT ((0)) FOR [FromLocationMasterId]
GO
ALTER TABLE [dbo].[PalletTransfer] ADD  CONSTRAINT [DF_PalletTransfer_ToLocationMasterId]  DEFAULT ((0)) FOR [ToLocationMasterId]
GO

ALTER TABLE [dbo].[PalletTransfer] ADD  CONSTRAINT [DF_PalletTransfer_DocumentNo]  DEFAULT ((0)) FOR [DocumentNo]
GO

ALTER TABLE [dbo].[PalletTransfer] ADD  CONSTRAINT [DF_PalletTransfer_EntryUserMasterId]  DEFAULT ((0)) FOR [EntryUserMasterId]
GO

ALTER TABLE [dbo].[PalletTransfer] ADD  CONSTRAINT [DF_PalletTransfer_EntryVersion]  DEFAULT (space((0))) FOR [EntryVersion]
GO

ALTER TABLE [dbo].[PalletTransfer] ADD  CONSTRAINT [DF_PalletTransfer_EditUserMasterId]  DEFAULT ((0)) FOR [EditUserMasterId]
GO

ALTER TABLE [dbo].[PalletTransfer] ADD  CONSTRAINT [DF_PalletTransfer_EditVersion]  DEFAULT (space((0))) FOR [EditVersion]
GO


