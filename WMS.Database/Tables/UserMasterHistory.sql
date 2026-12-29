SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[UserMasterHistory](
	[UserMasterHistoryId] [bigint] IDENTITY(1,1) NOT NULL,
	[ActionByUserMasterId] [bigint] NOT NULL,
	[ActionDateTime] [datetime] NOT NULL,
	[ActionType] [varchar](20) NOT NULL,
	[ActionReason] [varchar](1000) NULL,
	[UserMasterId] [numeric](18, 0) NOT NULL,
	[UserRoleId] [numeric](18, 0) NOT NULL,
	[UserName] [varchar](50) NOT NULL,
	[Password] [nvarchar](50) NOT NULL,
	[AccountMasterId] [numeric](18, 0) NOT NULL,
	[CompanyMasterId] [numeric](18, 0) NOT NULL,
	[BranchGodownMasterId] [numeric](18, 0) NOT NULL,
	[GodownMasterId] [numeric](18, 0) NOT NULL,
	[EntryUserMasterId] [numeric](18, 0) NOT NULL,
	[EntryDateTime] [datetime] NOT NULL,
	[EntryVersion] [varchar](12) NOT NULL,
	[EditUserMasterId] [numeric](18, 0) NULL,
	[EditDateTime] [datetime] NULL,
	[EditVersion] [varchar](12) NOT NULL,
	[DeActivated] [bit] NULL,
	[ProfilePic] [varchar](200) NULL,
	[RestrictedDivisionMasterId] [varchar](25) NULL,
	[HistoryId] [bigint] NULL,
 CONSTRAINT [PK_UserMasterHistory] PRIMARY KEY CLUSTERED 
(
	[UserMasterHistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[UserMasterHistory] ADD CONSTRAINT [DF_UserMasterHistory_ActionDateTime] DEFAULT (getdate()) FOR [ActionDateTime]
GO
