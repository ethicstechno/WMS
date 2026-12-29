USE [WMS]
GO

/****** Object:  Table [dbo].[MaterialLoading]    Script Date: 21-04-2023 18:11:02 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[MaterialLoading](
	[MaterialLoadingId] [numeric](18, 0) IDENTITY(1,1) NOT NULL,
	[CompanyMasterId] [numeric](18, 0) NOT NULL,
	[BranchGodownMasterId] [numeric](18, 0) NOT NULL,
	[PartyAccountMasterId] [numeric](18, 0) NOT NULL,
	[PalletMasterId] [numeric](18, 0) NOT NULL,
	[LocationMasterId] [numeric](18, 0) NOT NULL,
	[DocumentDate] [date] NULL,
	[DocumentNo] [int] NOT NULL,
	[YearId] [int] NOT NULL,
	[EntryDateTime] [datetime] NULL,
	[EntryUserMasterId] [numeric](18, 0) NOT NULL,
	[EntryVersion] [varchar](12) NOT NULL,
	[EditDateTime] [datetime] NULL,
	[EditUserMasterId] [numeric](18, 0) NOT NULL,
	[EditVersion] [varchar](12) NOT NULL,
	[FromDate] [date] NULL,
	[ToDate] [date] NULL,
	[DocNo] [varchar](100) NULL,
	[HistoryId] [bigint] NULL,
 CONSTRAINT [PK_MaterialLoading_MaterialLoadingId] PRIMARY KEY CLUSTERED 
(
	[MaterialLoadingId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 85) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[MaterialLoading] ADD  CONSTRAINT [DF_MaterialLoading_CompanyMasterId]  DEFAULT ((0)) FOR [CompanyMasterId]
GO

ALTER TABLE [dbo].[MaterialLoading] ADD  CONSTRAINT [DF_MaterialLoading_BranchGodownMasterId]  DEFAULT ((0)) FOR [BranchGodownMasterId]
GO

ALTER TABLE [dbo].[MaterialLoading] ADD  CONSTRAINT [DF_MaterialLoading_PartyAccountMasterId]  DEFAULT ((0)) FOR [PartyAccountMasterId]
GO

ALTER TABLE [dbo].[MaterialLoading] ADD  CONSTRAINT [DF_MaterialLoading_PalletMasterId]  DEFAULT ((0)) FOR [PalletMasterId]
GO

ALTER TABLE [dbo].[MaterialLoading] ADD  CONSTRAINT [DF_MaterialLoading_LocationMasterId]  DEFAULT ((0)) FOR [LocationMasterId]
GO

ALTER TABLE [dbo].[MaterialLoading] ADD  CONSTRAINT [DF_MaterialLoading_YearId]  DEFAULT ((0)) FOR [YearId]
GO

ALTER TABLE [dbo].[MaterialLoading] ADD  CONSTRAINT [DF_MaterialLoading_DocumentNo]  DEFAULT ((0)) FOR [DocumentNo]
GO

ALTER TABLE [dbo].[MaterialLoading] ADD  CONSTRAINT [DF_MaterialLoading_EntryUserMasterId]  DEFAULT ((0)) FOR [EntryUserMasterId]
GO

ALTER TABLE [dbo].[MaterialLoading] ADD  CONSTRAINT [DF_MaterialLoading_EntryVersion]  DEFAULT (space((0))) FOR [EntryVersion]
GO

ALTER TABLE [dbo].[MaterialLoading] ADD  CONSTRAINT [DF_MaterialLoading_EditUserMasterId]  DEFAULT ((0)) FOR [EditUserMasterId]
GO

ALTER TABLE [dbo].[MaterialLoading] ADD  CONSTRAINT [DF_MaterialLoading_EditVersion]  DEFAULT (space((0))) FOR [EditVersion]
GO


