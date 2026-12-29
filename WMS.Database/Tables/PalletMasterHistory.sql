SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[PalletMasterHistory](
	[PalletMasterHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[PalletMasterId] [numeric](18, 0) NOT NULL,
	[PalletCode] [char](10) NOT NULL,
	[PalletName] [varchar](50) NOT NULL,
	[DeActivated] [bit] NOT NULL,
	[EntryComputer] [varchar](25) NOT NULL,
	[EntryDateTime] [datetime] NULL,
	[EntryUserMasterId] [numeric](18, 0) NOT NULL,
	[EntryVersion] [varchar](12) NOT NULL,
	[EditComputer] [varchar](25) NOT NULL,
	[EditDateTime] [datetime] NULL,
	[EditUserMasterId] [numeric](18, 0) NOT NULL,
	[EditVersion] [varchar](12) NOT NULL,
	[QRCodeUrl] [varchar](1000) NULL,
	[HistoryId] [bigint] NULL,
 CONSTRAINT [PK_PalletMasterHistory] PRIMARY KEY CLUSTERED 
(
	[PalletMasterHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[PalletMasterHistory] ADD CONSTRAINT [DF_PalletMasterHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
GO
