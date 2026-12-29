SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[UserRoleDetailsHistory](
	[UserRoleDetailsHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[UserRoleDetailsId] [numeric](18, 0) NOT NULL,
	[UserRoleId] [numeric](18, 0) NOT NULL,
	[FormId] [numeric](18, 0) NOT NULL,
	[AllowRights] [bit] NULL,
	[AllowAdd] [bit] NULL,
	[AllowView] [bit] NULL,
	[AllowEdit] [bit] NULL,
	[AllowDelete] [bit] NULL,
	[MenuType] [char](1) NOT NULL,
	[UserRoleHistoryId] [bigint] NULL,
 CONSTRAINT [PK_UserRoleDetailsHistory] PRIMARY KEY CLUSTERED 
(
	[UserRoleDetailsHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[UserRoleDetailsHistory] ADD CONSTRAINT [DF_UserRoleDetailsHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
GO
