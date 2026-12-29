USE [WMS]
GO

/****** Object:  Table [dbo].[LocationTransfer]    Script Date: 21-04-2023 18:11:02 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[LocationTransfer](
	[LocationTransferId] [numeric](18, 0) IDENTITY(1,1) NOT NULL,
	[CompanyMasterId] [numeric](18, 0) NOT NULL,
	[BranchGodownMasterId] [numeric](18, 0) NOT NULL,
	[GodownMasterId] [numeric](18, 0) NOT NULL,
	[CurrentLocationMasterId] [numeric](18, 0) NOT NULL,
	[ToLocationMasterId] [numeric](18, 0) NOT NULL,
	[PalletMasterId] [numeric](18, 0) NOT NULL,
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
 CONSTRAINT [PK_LocationTransfer_LocationTransferId] PRIMARY KEY CLUSTERED 
(
	[LocationTransferId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 85, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[LocationTransfer] ADD  CONSTRAINT [DF_LocationTransfer_CompanyMasterId]  DEFAULT ((0)) FOR [CompanyMasterId]
GO

ALTER TABLE [dbo].[LocationTransfer] ADD  CONSTRAINT [DF_LocationTransfer_BranchGodownMasterId]  DEFAULT ((0)) FOR [BranchGodownMasterId]
GO

ALTER TABLE [dbo].[LocationTransfer] ADD  CONSTRAINT [DF_LocationTransfer_GodownMasterId]  DEFAULT ((0)) FOR [GodownMasterId]
GO

ALTER TABLE [dbo].[LocationTransfer] ADD  CONSTRAINT [DF_LocationTransfer_CurrentLocationMasterId]  DEFAULT ((0)) FOR [CurrentLocationMasterId]
GO

ALTER TABLE [dbo].[LocationTransfer] ADD  CONSTRAINT [DF_LocationTransfer_ToLocationMasterId]  DEFAULT ((0)) FOR [ToLocationMasterId]
GO

ALTER TABLE [dbo].[LocationTransfer] ADD  CONSTRAINT [DF_LocationTransfer_PalletMasterId]  DEFAULT ((0)) FOR [PalletMasterId]
GO

ALTER TABLE [dbo].[LocationTransfer] ADD  CONSTRAINT [DF_LocationTransfer_DocumentNo]  DEFAULT ((0)) FOR [DocumentNo]
GO

ALTER TABLE [dbo].[LocationTransfer] ADD  CONSTRAINT [DF_LocationTransfer_EntryUserMasterId]  DEFAULT ((0)) FOR [EntryUserMasterId]
GO

ALTER TABLE [dbo].[LocationTransfer] ADD  CONSTRAINT [DF_LocationTransfer_EntryVersion]  DEFAULT (space((0))) FOR [EntryVersion]
GO

ALTER TABLE [dbo].[LocationTransfer] ADD  CONSTRAINT [DF_LocationTransfer_EditUserMasterId]  DEFAULT ((0)) FOR [EditUserMasterId]
GO

ALTER TABLE [dbo].[LocationTransfer] ADD  CONSTRAINT [DF_LocationTransfer_EditVersion]  DEFAULT (space((0))) FOR [EditVersion]
GO


