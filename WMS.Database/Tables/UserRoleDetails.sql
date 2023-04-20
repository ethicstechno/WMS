USE [WMS]
GO

/****** Object:  Table [dbo].[UserRoleDetails]    Script Date: 27-08-2022 12:15:07 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[UserRoleDetails](
	[UserRoleDetailsId] [numeric](18, 0) IDENTITY(1,1) NOT NULL,
	[UserRoleId] [numeric](18, 0) NOT NULL,
	[FormId] [numeric](18, 0) NOT NULL,
	[MenuType] char,
	[AllowRights] [bit] NULL,
	[AllowAdd] [bit] NULL,
	[AllowView] [bit] NULL,
	[AllowEdit] [bit] NULL,
	[AllowDelete] [bit] NULL,
 CONSTRAINT [PK_UserRoleDetails] PRIMARY KEY CLUSTERED 
(
	[UserRoleDetailsId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[UserRoleDetails] ADD  CONSTRAINT [DF_UserRoleDetails_UserRoleId]  DEFAULT ((0)) FOR [UserRoleId]
GO

ALTER TABLE [dbo].[UserRoleDetails] ADD  CONSTRAINT [DF_UserRoleDetails_FormId]  DEFAULT ((0)) FOR [FormId]
GO

ALTER TABLE [dbo].[UserRoleDetails] ADD  CONSTRAINT [DF_UserRoleDetails_AllowRights]  DEFAULT ((0)) FOR [AllowRights]
GO

ALTER TABLE [dbo].[UserRoleDetails] ADD  CONSTRAINT [DF_UserRoleDetails_AllowAdd]  DEFAULT ((0)) FOR [AllowAdd]
GO

ALTER TABLE [dbo].[UserRoleDetails] ADD  CONSTRAINT [DF_UserRoleDetails_AllowView]  DEFAULT ((0)) FOR [AllowView]
GO

ALTER TABLE [dbo].[UserRoleDetails] ADD  CONSTRAINT [DF_UserRoleDetails_AllowEdit]  DEFAULT ((0)) FOR [AllowEdit]
GO

ALTER TABLE [dbo].[UserRoleDetails] ADD  CONSTRAINT [DF_UserRoleDetails_AllowDelete]  DEFAULT ((0)) FOR [AllowDelete]
GO

ALTER TABLE [dbo].[UserRoleDetails]  WITH CHECK ADD  CONSTRAINT [FK_UserRoleDetails_UserRole] FOREIGN KEY([UserRoleId])
REFERENCES [dbo].[UserRole] ([UserRoleId])
GO

ALTER TABLE [dbo].[UserRoleDetails] CHECK CONSTRAINT [FK_UserRoleDetails_UserRole]
GO


