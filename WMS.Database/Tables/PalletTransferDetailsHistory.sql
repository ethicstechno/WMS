SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[PalletTransferDetailsHistory](
	[PalletTransferDetailsHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[PalletTransferDetailsId] [numeric](18, 0) NOT NULL,
	[PalletTransferId] [numeric](18, 0) NOT NULL,
	[ItemMasterId] [numeric](18, 0) NOT NULL,
	[Quantity] [decimal](18, 3) NOT NULL,
	[PendingQuantity] [decimal](18, 3) NOT NULL,
	[Unit] [varchar](10) NOT NULL,
	[BatchNo] [varchar](10) NOT NULL,
	[ReferanceBatchDetailsStockId] [numeric](18, 0) NOT NULL,
	[ReferanceType] [varchar](100) NULL,
	[Remarks] [varchar](250) NOT NULL,
	[DocumentDetailsId] [decimal](18, 0) NULL,
	[DocumentType] [varchar](100) NULL,
	[DivisionMasterId] [numeric](18, 0) NOT NULL,
	[PalletTransferHistoryId] [bigint] NULL,
 CONSTRAINT [PK_PalletTransferDetailsHistory] PRIMARY KEY CLUSTERED 
(
	[PalletTransferDetailsHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[PalletTransferDetailsHistory] ADD CONSTRAINT [DF_PalletTransferDetailsHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
GO
