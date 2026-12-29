SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[MaterialLoadingDetailsPalletLinkHistory](
	[MaterialLoadingDetailsPalletLinkHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[MaterialLoadingDetailsPalletLinkId] [numeric](18, 0) NOT NULL,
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
	[MaterialLoadingDetailsHistoryId] [bigint] NULL,
 CONSTRAINT [PK_MaterialLoadingDetailsPalletLinkHistory] PRIMARY KEY CLUSTERED 
(
	[MaterialLoadingDetailsPalletLinkHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[MaterialLoadingDetailsPalletLinkHistory] ADD CONSTRAINT [DF_MaterialLoadingDetailsPalletLinkHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
GO
