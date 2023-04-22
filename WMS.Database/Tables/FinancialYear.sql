USE [WMS]
GO

/****** Object: drop Table [FinancialYear]    Script Date: 27-08-2022 5:16:25 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[FinancialYear](
	[FinancialYearId] [numeric](18, 0) IDENTITY(1,1) NOT NULL,
	[StartDate] [datetime] NULL,
	[EndDate] [datetime] NULL,
	[YearId] [int] NULL,
	[DeActivated] [bit] NOT NULL,
	[EntryUserMasterId] [varchar](25) NULL,
	[EntryDateTime] [datetime] NULL,
	[EntryVersion] [varchar](50) NULL,
	[UpdateUserMasterId] [varchar](25) NULL,
	[UpdateDateTime] [datetime] NULL,
	[UpdateVersion] [varchar](50) NULL,
 CONSTRAINT [PK_FinancialYear] PRIMARY KEY CLUSTERED 
(
	[FinancialYearId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO


