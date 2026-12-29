CREATE TABLE [ABCWUA_WR_RT].[DataSourceStatusLog] (
    [DataSourceID]         INT           NULL,
    [DataSourceFilename]   VARCHAR (250) NULL,
    [DataSourceSheetname]  VARCHAR (250) NULL,
    [LogDate]              DATE          NULL,
    [FileExists]           INT           NULL,
    [ImportStatus]         INT           NULL,
    [ImportTriggered]      DATETIME2 (0) NULL,
    [DataflowRefreshStart] DATETIME2 (0) NULL,
    [DataflowRefreshEnd]   DATETIME2 (0) NULL,
    [RefreshStatus]        VARCHAR (100) NULL
);


GO