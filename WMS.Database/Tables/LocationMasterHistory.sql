SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[LocationMasterHistory](
	[LocationMasterHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[LocationMasterId] [numeric](18, 0) NOT NULL,
	[GodownMasterId] [numeric](18, 0) NOT NULL,
	[LocationCode] [char](10) NOT NULL,
	[LocationName] [varchar](50) NOT NULL,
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
 CONSTRAINT [PK_LocationMasterHistory] PRIMARY KEY CLUSTERED 
(
	[LocationMasterHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[LocationMasterHistory] ADD CONSTRAINT [DF_LocationMasterHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
GO
