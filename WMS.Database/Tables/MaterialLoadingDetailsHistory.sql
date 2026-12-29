SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[MaterialLoadingDetailsHistory](
	[MaterialLoadingDetailsHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[MaterialLoadingDetailsId] [numeric](18, 0) NOT NULL,
	[MaterialLoadingId] [numeric](18, 0) NOT NULL,
	[ItemMasterId] [numeric](18, 0) NOT NULL,
	[LodingQty] [decimal](18, 3) NOT NULL,
	[BreakageQty] [decimal](18, 3) NOT NULL,
	[Unit] [varchar](10) NOT NULL,
	[BatchNo] [varchar](10) NOT NULL,
	[SalesAdviceDetailsCalculationId] [decimal](18, 0) NULL,
	[DivisionMasterId] [numeric](18, 0) NOT NULL,
	[SalesAdviceDetailsId] [numeric](18, 0) NULL,
	[ShortCloseQty] [numeric](18, 3) NULL,
	[SalesAdviceCancellationBatchWiseDetailsId] [numeric](18, 0) NULL,
	[MaterialLoadingHistoryId] [bigint] NULL,
 CONSTRAINT [PK_MaterialLoadingDetailsHistory] PRIMARY KEY CLUSTERED 
(
	[MaterialLoadingDetailsHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[MaterialLoadingDetailsHistory] ADD CONSTRAINT [DF_MaterialLoadingDetailsHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
GO
