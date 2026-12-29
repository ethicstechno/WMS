
/****** Object: drop  Table [dbo].[StockReceipt]    Script Date: 20-04-2023 14:26:46 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[StockReceipt](
	[StockReceiptId] [numeric](18, 0) IDENTITY(1,1) NOT NULL,
	[CompanyMasterId] [numeric](18, 0) NOT NULL,
	[BranchGodownMasterId] [numeric](18, 0) NOT NULL,
	[GodownMasterId] [numeric](18, 0) NOT NULL,
	[CategoryMasterId] [numeric](18, 0) NOT NULL,
	[DivisionMasterId] [numeric](18, 0) NOT NULL,	
	[LocationMasterId] [numeric](18, 0) NOT NULL,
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
	[PartyAccountMasterId] [numeric](18, 0) NULL,
	[HistoryId] [bigint] NULL,
 CONSTRAINT [PK_StockReceipt_StockReceiptId] PRIMARY KEY CLUSTERED 
(
	[StockReceiptId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 85) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[StockReceipt] ADD  CONSTRAINT [DF_StockReceipt_CompanyMasterId]  DEFAULT ((0)) FOR [CompanyMasterId]
GO

ALTER TABLE [dbo].[StockReceipt] ADD  CONSTRAINT [DF_StockReceipt_DivisionMasterId]  DEFAULT ((0)) FOR [DivisionMasterId]
GO

ALTER TABLE [dbo].[StockReceipt] ADD  CONSTRAINT [DF_StockReceipt_BranchGodownMasterId]  DEFAULT ((0)) FOR [BranchGodownMasterId]
GO

ALTER TABLE [dbo].[StockReceipt] ADD  CONSTRAINT [DF_StockReceipt_GodownMasterId]  DEFAULT ((0)) FOR [GodownMasterId]
GO

ALTER TABLE [dbo].[StockReceipt] ADD  CONSTRAINT [DF_StockReceipt_CategoryMasterId]  DEFAULT ((0)) FOR [CategoryMasterId]
GO

ALTER TABLE [dbo].[StockReceipt] ADD  CONSTRAINT [DF_StockReceipt_LocationMasterId]  DEFAULT ((0)) FOR [LocationMasterId]
GO

ALTER TABLE [dbo].[StockReceipt] ADD  CONSTRAINT [DF_StockReceipt_PalletMasterId]  DEFAULT ((0)) FOR [PalletMasterId]
GO

ALTER TABLE [dbo].[StockReceipt] ADD  CONSTRAINT [DF_StockReceipt_DocumentNo]  DEFAULT ((0)) FOR [DocumentNo]
GO

ALTER TABLE [dbo].[StockReceipt] ADD  CONSTRAINT [DF_StockReceipt_EntryUserMasterId]  DEFAULT ((0)) FOR [EntryUserMasterId]
GO

ALTER TABLE [dbo].[StockReceipt] ADD  CONSTRAINT [DF_StockReceipt_EntryVersion]  DEFAULT (space((0))) FOR [EntryVersion]
GO

ALTER TABLE [dbo].[StockReceipt] ADD  CONSTRAINT [DF_StockReceipt_EditUserMasterId]  DEFAULT ((0)) FOR [EditUserMasterId]
GO

ALTER TABLE [dbo].[StockReceipt] ADD  CONSTRAINT [DF_StockReceipt_EditVersion]  DEFAULT (space((0))) FOR [EditVersion]
GO
