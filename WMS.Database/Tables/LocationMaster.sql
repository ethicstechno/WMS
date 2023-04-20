
/****** Object:  Table [dbo].[LocationMaster]    Script Date: 15-04-2023 14:43:36 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[LocationMaster](
	[LocationMasterId] [numeric](18, 0) IDENTITY(1,1) NOT NULL,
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
	
 CONSTRAINT [CMPK_LocationMaster_LocationMasterId] PRIMARY KEY CLUSTERED 
(
	[LocationMasterId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 85) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[LocationMaster] ADD  CONSTRAINT [DF_LocationMaster_GodownMasterId]  DEFAULT ((0)) FOR [GodownMasterId]
GO

ALTER TABLE [dbo].[LocationMaster] ADD  CONSTRAINT [DF_LocationMaster_LocationCode]  DEFAULT (space((0))) FOR [LocationCode]
GO

ALTER TABLE [dbo].[LocationMaster] ADD  CONSTRAINT [DF_LocationMaster_LocationName]  DEFAULT (space((0))) FOR [LocationName]
GO

ALTER TABLE [dbo].[LocationMaster] ADD  CONSTRAINT [DF_LocationMaster_DeActivated]  DEFAULT ((0)) FOR [DeActivated]
GO

ALTER TABLE [dbo].[LocationMaster] ADD  CONSTRAINT [DF_LocationMaster_EntryComputer]  DEFAULT (space((0))) FOR [EntryComputer]
GO

ALTER TABLE [dbo].[LocationMaster] ADD  CONSTRAINT [DF_LocationMaster_EntryUserMasterId]  DEFAULT ((0)) FOR [EntryUserMasterId]
GO

ALTER TABLE [dbo].[LocationMaster] ADD  CONSTRAINT [DF_LocationMaster_EntryVersion]  DEFAULT (space((0))) FOR [EntryVersion]
GO

ALTER TABLE [dbo].[LocationMaster] ADD  CONSTRAINT [DF_LocationMaster_EditComputer]  DEFAULT (space((0))) FOR [EditComputer]
GO

ALTER TABLE [dbo].[LocationMaster] ADD  CONSTRAINT [DF_LocationMaster_EditUserMasterId]  DEFAULT ((0)) FOR [EditUserMasterId]
GO

ALTER TABLE [dbo].[LocationMaster] ADD  CONSTRAINT [DF_LocationMaster_EditVersion]  DEFAULT (space((0))) FOR [EditVersion]
GO

