SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetailsHistory](
	[ItemConvertProdRecAtJobWorkerDetailsHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[ItemConvertProdRecAtJobWorkerDetailsId] [numeric](18, 0) NOT NULL,
	[ItemConvertProdRecAtJobWorkerId] [numeric](18, 0) NOT NULL,
	[ItemMasterId] [numeric](18, 0) NOT NULL,
	[Quantity] [decimal](18, 3) NOT NULL,
	[PendingQuantity] [decimal](18, 3) NOT NULL,
	[Unit] [varchar](10) NOT NULL,
	[BatchNo] [varchar](10) NOT NULL,
	[ReferanceBatchDetailsStockId] [numeric](18, 0) NOT NULL,
	[ReferanceType] [varchar](100) NULL,
	[TransactionType] [varchar](1) NOT NULL,
	[ParentItemConvertProdRecAtJobWorkerDetailsId] [numeric](18, 0) NOT NULL,
	[Remarks] [varchar](250) NOT NULL,
	[DocumentDetailsId] [decimal](18, 0) NULL,
	[DocumentType] [varchar](100) NULL,
	[DivisionMasterId] [numeric](18, 0) NOT NULL,
	[FromPalletMasterId] [numeric](18, 0) NULL,
	[FromLocationMasterId] [numeric](18, 0) NULL,
	[ToPalletMasterId] [numeric](18, 0) NULL,
	[ToLocationMasterId] [numeric](18, 0) NULL,
	[ItemConvertProdRecAtJobWorkerHistoryId] [bigint] NULL,
 CONSTRAINT [PK_ItemConvertProdRecAtJobWorkerDetailsHistory] PRIMARY KEY CLUSTERED 
(
	[ItemConvertProdRecAtJobWorkerDetailsHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[ItemConvertProdRecAtJobWorkerDetailsHistory] ADD CONSTRAINT [DF_ItemConvertProdRecAtJobWorkerDetailsHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
GO
