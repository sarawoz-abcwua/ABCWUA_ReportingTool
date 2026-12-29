CREATE TABLE [ABCWUA_WR_RT].[ImportLog] (
    [DataSourceID]         INT           NULL,
    [DatasetName]          VARCHAR (500) NULL,
    [DataSourceFilename]   VARCHAR (500) NULL,
    [LogDate]              DATE          NULL,
    [ImportTriggered]      DATETIME2 (6) NULL,
    [DataflowRefreshStart] DATETIME2 (6) NULL,
    [DataflowRefreshEnd]   DATETIME2 (6) NULL,
    [RefreshStatus]        VARCHAR (50)  NULL
);


GO