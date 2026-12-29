USE [WMS]
GO

/****** Object:  Table [dbo].[UserRole]    Script Date: 27-08-2022 12:15:40 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[UserRole](
	[UserRoleId] [numeric](18, 0) IDENTITY(1,1) NOT NULL,
	[UserRoleName] [varchar](100) NOT NULL,
	[EntryUserMasterId] [numeric](18, 0) NOT NULL,
	[EntryDateTime] [datetime] NOT NULL,
	[EntryVersion] [varchar](12) NOT NULL,
	[EditUserMasterId] [numeric](18, 0) NULL,
	[EditDateTime] [datetime] NULL,
	[EditVersion] [varchar](12) NOT NULL,
	[DeActivated] [bit] NULL,
	[HistoryId] [bigint] NULL,
 CONSTRAINT [PK_UserRole] PRIMARY KEY CLUSTERED 
(
	[UserRoleId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[UserRole] ADD  CONSTRAINT [DF_UserRole_UserRoleName]  DEFAULT (space((0))) FOR [UserRoleName]
GO

ALTER TABLE [dbo].[UserRole] ADD  CONSTRAINT [DF_UserRole_EntryUserMasterId]  DEFAULT ((0)) FOR [EntryUserMasterId]
GO

ALTER TABLE [dbo].[UserRole] ADD  CONSTRAINT [DF_UserRole_EntryVersion]  DEFAULT (space((0))) FOR [EntryVersion]
GO

ALTER TABLE [dbo].[UserRole] ADD  CONSTRAINT [DF_UserRole_EditUserMasterId]  DEFAULT ((0)) FOR [EditUserMasterId]
GO

ALTER TABLE [dbo].[UserRole] ADD  CONSTRAINT [DF_UserRole_EditVersion]  DEFAULT (space((0))) FOR [EditVersion]
GO

ALTER TABLE [dbo].[UserRole] ADD  CONSTRAINT [DF_UserRole_DeActivated]  DEFAULT ((0)) FOR [DeActivated]
GO


