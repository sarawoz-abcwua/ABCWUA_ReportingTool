CREATE TABLE [ABCWUA_WR_RT].[ImportLog] (
    [DataSourceID]         INT            NULL,
    [DatasetName]          NVARCHAR (500) NULL,
    [DataSourceFilename]   NVARCHAR (500) NULL,
    [LogDate]              DATE           NULL,
    [ImportTriggered]      DATETIME2 (6)  NULL,
    [DataflowRefreshStart] DATETIME2 (6)  NULL,
    [DataflowRefreshEnd]   DATETIME2 (6)  NULL,
    [RefreshStatus]        NVARCHAR (50)  NULL
);


GO

