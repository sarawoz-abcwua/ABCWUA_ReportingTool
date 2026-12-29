CREATE TABLE [ABCWUA_WR_RT].[DataSourceStatusLog] (
    [DataSourceID]         INT            NULL,
    [DataSourceFilename]   NVARCHAR (250) NULL,
    [DataSourceSheetname]  NVARCHAR (250) NULL,
    [LogDate]              DATETIME2 (7)  NULL,
    [FileExists]           INT            NULL,
    [ImportStatus]         INT            NULL,
    [ImportTriggered]      DATETIME2 (0)  NULL,
    [DataflowRefreshStart] DATETIME2 (0)  NULL,
    [DataflowRefreshEnd]   DATETIME2 (0)  NULL,
    [RefreshStatus]        NVARCHAR (100) NULL
);


GO

