SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[ProdRecAtJobWorkerDetailsHistory](
	[ProdRecAtJobWorkerDetailsHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[ProdRecAtJobWorkerDetailsId] [numeric](18, 0) NOT NULL,
	[ProdRecAtJobWorkerId] [numeric](18, 0) NOT NULL,
	[ItemMasterId] [numeric](18, 0) NOT NULL,
	[Quantity] [decimal](18, 3) NOT NULL,
	[PendingQuantity] [decimal](18, 3) NOT NULL,
	[Unit] [varchar](10) NOT NULL,
	[BatchNo] [varchar](10) NOT NULL,
	[ReferanceBatchDetailsStockId] [numeric](18, 0) NOT NULL,
	[ReferanceType] [varchar](100) NULL,
	[Remarks] [varchar](250) NOT NULL,
	[DivisionMasterId] [numeric](18, 0) NOT NULL,
	[PalletMasterId] [numeric](18, 0) NULL,
	[LocationMasterId] [numeric](18, 0) NULL,
	[BatchStatus] [varchar](25) NULL,
	[ProdRecAtJobWorkerHistoryId] [bigint] NULL,
 CONSTRAINT [PK_ProdRecAtJobWorkerDetailsHistory] PRIMARY KEY CLUSTERED 
(
	[ProdRecAtJobWorkerDetailsHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[ProdRecAtJobWorkerDetailsHistory] ADD CONSTRAINT [DF_ProdRecAtJobWorkerDetailsHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
GO
