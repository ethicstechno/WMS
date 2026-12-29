SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[ItemConvertProdRecAtJobWorkerHistory](
	[ItemConvertProdRecAtJobWorkerHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[ItemConvertProdRecAtJobWorkerId] [numeric](18, 0) NOT NULL,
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
 CONSTRAINT [PK_ItemConvertProdRecAtJobWorkerHistory] PRIMARY KEY CLUSTERED 
(
	[ItemConvertProdRecAtJobWorkerHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorkerHistory] ADD CONSTRAINT [DF_ItemConvertProdRecAtJobWorkerHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
GO
