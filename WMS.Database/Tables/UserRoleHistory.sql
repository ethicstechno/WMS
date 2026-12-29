SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[UserRoleHistory](
	[UserRoleHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[UserRoleId] [numeric](18, 0) NOT NULL,
	[UserRoleName] [varchar](100) NOT NULL,
	[EntryUserMasterId] [numeric](18, 0) NOT NULL,
	[EntryDateTime] [datetime] NOT NULL,
	[EntryVersion] [varchar](12) NOT NULL,
	[EditUserMasterId] [numeric](18, 0) NULL,
	[EditDateTime] [datetime] NULL,
	[EditVersion] [varchar](12) NOT NULL,
	[DeActivated] [bit] NULL,
	[HistoryId] [bigint] NULL,
 CONSTRAINT [PK_UserRoleHistory] PRIMARY KEY CLUSTERED 
(
	[UserRoleHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[UserRoleHistory] ADD CONSTRAINT [DF_UserRoleHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
GO
