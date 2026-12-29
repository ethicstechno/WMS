USE [WMS]
GO

/****** Object: drop  Table [dbo].[MaterialLoadingDetails]    Script Date: 21-04-2023 18:16:45 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[MaterialLoadingDetails](
	[MaterialLoadingDetailsId] [numeric](18, 0) IDENTITY(1,1) NOT NULL,
	[MaterialLoadingId] [numeric](18, 0) NOT NULL,
	[ItemMasterId] [numeric](18, 0) NOT NULL,
	[LodingQty] [decimal](18, 3) NOT NULL,
	[BreakageQty] [decimal](18, 3) NOT NULL,
	[Unit] [varchar](10) NOT NULL,
	[BatchNo] [varchar](10) NOT NULL,
	[SalesAdviceDetailsCalculationId] Decimal(18,0),
	[DivisionMasterId] [numeric](18, 0) NOT NULL,
	[SalesAdviceDetailsId] [numeric](18, 0) NULL,
	[ShortCloseQty] [numeric](18, 3) NULL,
	[SalesAdviceCancellationBatchWiseDetailsId] [numeric](18, 0) NULL
 CONSTRAINT [PK_MaterialLoadingDetails_MaterialLoadingDetailsID] PRIMARY KEY CLUSTERED 
(
	[MaterialLoadingDetailsId] ASC
)WITH (PAD_INDEX = ON, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 85, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[MaterialLoadingDetails] ADD  CONSTRAINT [DF_MaterialLoadingDetails_MaterialLoadingId]  DEFAULT ((0)) FOR [MaterialLoadingId]
GO

ALTER TABLE [dbo].[MaterialLoadingDetails] ADD  CONSTRAINT [DF_MaterialLoadingDetails_ItemMasterId]  DEFAULT ((0)) FOR [ItemMasterId]
GO

ALTER TABLE [dbo].[MaterialLoadingDetails] ADD  CONSTRAINT [DF_MaterialLoadingDetails_LodingQty]  DEFAULT ((0)) FOR [LodingQty]
GO

ALTER TABLE [dbo].[MaterialLoadingDetails] ADD  CONSTRAINT [DF_MaterialLoadingDetails_BreakageQty]  DEFAULT ((0)) FOR [BreakageQty]
GO

ALTER TABLE [dbo].[MaterialLoadingDetails] ADD  CONSTRAINT [DF_MaterialLoadingDetails_Unit]  DEFAULT (space((0))) FOR [Unit]
GO

ALTER TABLE [dbo].[MaterialLoadingDetails] ADD  CONSTRAINT [DF_MaterialLoadingDetails_BatchNo]  DEFAULT (space((0))) FOR [BatchNo]
GO


ALTER TABLE [dbo].[MaterialLoadingDetails] ADD  CONSTRAINT [DF_MaterialLoadingDetails_SalesAdviceDetailsCalculationId]  DEFAULT ((0)) FOR [SalesAdviceDetailsCalculationId]
GO

ALTER TABLE [dbo].[MaterialLoadingDetails] ADD  CONSTRAINT [DF_MaterialLoadingDetails_DivisionMasterId]  DEFAULT ((0)) FOR [DivisionMasterId]
GO