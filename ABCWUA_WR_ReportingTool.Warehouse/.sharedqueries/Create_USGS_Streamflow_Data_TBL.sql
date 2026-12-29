SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [ABCWUA_WR_RT].[USGS_Streamflow_Timeseries]
(
	[Date] DATE NULL,
	[GageID] [varchar](100)  NULL,
	[Value] FLOAT  NULL
)
GO