SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[MaterialLoadingHistory](
	[MaterialLoadingHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[MaterialLoadingId] [numeric](18, 0) NOT NULL,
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
 CONSTRAINT [PK_MaterialLoadingHistory] PRIMARY KEY CLUSTERED 
(
	[MaterialLoadingHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[MaterialLoadingHistory] ADD CONSTRAINT [DF_MaterialLoadingHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
GO
