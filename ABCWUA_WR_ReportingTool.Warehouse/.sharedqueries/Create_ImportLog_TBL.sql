SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [ABCWUA_WR_RT].[ImportLog]
(
	[DatasetName] [varchar](100)  NULL,
	[ImportTriggered] datetime2(0)  NULL,
	[FilePosted] datetime2(0)  NULL,
	[DataflowRefreshStart] datetime2(0)   NULL,
    [DataflowRefreshEnd] datetime2(0)   NULL,
	[RefreshStatus] [varchar](100)  NULL
)
GO