USE [WMS]
GO

/****** Object:  Table [dbo].[MenuMaster]    Script Date: 19-08-2022 1:48:16 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[MenuMaster](
	[MenuHierarchy] [hierarchyid] NOT NULL,
	[MenuLevel]  AS ([MenuHierarchy].[GetLevel]()),
	[FormId] [numeric](18, 0) NOT NULL,
	[MenuText] [nvarchar](50) NULL,
	[MenuDescription] [nvarchar](255) NULL,
	[NavigationUrl] [nvarchar](255) NULL,
	[ParentId] [int] NULL,
	[Controller] [nvarchar](255) NULL,
	[Action] [nvarchar](255) NULL,
	[Class] [nvarchar](50) NULL,
	[ImageSrc] [nvarchar](100) NULL,
	[DisplayRank] [int] NULL,
	[DeActivated] [bit] NOT NULL,
 CONSTRAINT [PK_MenuMaster_1] PRIMARY KEY CLUSTERED 
(
	[MenuHierarchy] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[MenuMaster] ADD  CONSTRAINT [DF_MenuMaster_IsActive]  DEFAULT ((1)) FOR [DeActivated]
GO


