
/****** Object:  Table [dbo].[UserMaster]    Script Date: 22-09-2022 23:00:43 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[UserMaster](
	[UserMasterId] [numeric](18, 0) IDENTITY(1,1) NOT NULL,
	[UserRoleId] [numeric](18, 0) NOT NULL,
	[UserName] [varchar](50) NOT NULL,
	[Password] [nvarchar](50) NOT NULL,
	[AccountMasterId] [numeric](18, 0) NOT NULL,
	[CompanyMasterId] [numeric](18, 0) NOT NULL,
	[BranchGodownMasterId] [numeric](18, 0) NOT NULL,
	[GodownMasterId] [numeric](18, 0) NOT NULL,
	[ProfilePic] [varchar](200) NOT NULL,
	[EntryUserMasterId] [numeric](18, 0) NOT NULL,
	[EntryDateTime] [datetime] NOT NULL,
	[EntryVersion] [varchar](12) NOT NULL,
	[EditUserMasterId] [numeric](18, 0) NULL,
	[EditDateTime] [datetime] NULL,
	[EditVersion] [varchar](12) NOT NULL,
	[DeActivated] [bit] NULL,
	[RestrictedDivisionMasterId] [varchar](25) NULL,
	[HistoryId] [bigint] NULL,
 CONSTRAINT [PK_UserMaster] PRIMARY KEY CLUSTERED 
(
	[UserMasterId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[UserMaster] ADD  CONSTRAINT [DF_UserMaster_UserRoleId]  DEFAULT ((0)) FOR [UserRoleId]
GO

ALTER TABLE [dbo].[UserMaster] ADD  CONSTRAINT [DF_UserMaster_UserName]  DEFAULT (space((0))) FOR [UserName]
GO

ALTER TABLE [dbo].[UserMaster] ADD  CONSTRAINT [DF_UserMaster_Password]  DEFAULT (space((0))) FOR [Password]
GO

ALTER TABLE [dbo].[UserMaster] ADD  CONSTRAINT [DF_UserMaster_AccountMasterId]  DEFAULT ((0)) FOR [AccountMasterId]
GO

ALTER TABLE [dbo].[UserMaster] ADD  CONSTRAINT [DF_UserMaster_CompanyMasterId]  DEFAULT ((0)) FOR [CompanyMasterId]
GO

ALTER TABLE [dbo].[UserMaster] ADD  CONSTRAINT [DF_UserMaster_BranchGodownMasterId]  DEFAULT ((0)) FOR [BranchGodownMasterId]
GO

ALTER TABLE [dbo].[UserMaster] ADD  CONSTRAINT [DF_UserMaster_GodownMasterId]  DEFAULT ((0)) FOR [GodownMasterId]
GO

ALTER TABLE [dbo].[UserMaster] ADD  CONSTRAINT [DF_UserMaster_ProfilePic]  DEFAULT (space((0))) FOR [ProfilePic]
GO

ALTER TABLE [dbo].[UserMaster] ADD  CONSTRAINT [DF_UserMaster_EntryUserMasterId]  DEFAULT ((0)) FOR [EntryUserMasterId]
GO

ALTER TABLE [dbo].[UserMaster] ADD  CONSTRAINT [DF_UserMaster_EntryVersion]  DEFAULT (space((0))) FOR [EntryVersion]
GO

ALTER TABLE [dbo].[UserMaster] ADD  CONSTRAINT [DF_UserMaster_EditUserMasterId]  DEFAULT ((0)) FOR [EditUserMasterId]
GO

ALTER TABLE [dbo].[UserMaster] ADD  CONSTRAINT [DF_UserMaster_EditVersion]  DEFAULT (space((0))) FOR [EditVersion]
GO

ALTER TABLE [dbo].[UserMaster] ADD  CONSTRAINT [DF_UserMaster_DeActivated]  DEFAULT ((0)) FOR [DeActivated]
GO


