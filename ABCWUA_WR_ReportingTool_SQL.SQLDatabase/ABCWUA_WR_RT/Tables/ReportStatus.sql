CREATE TABLE [ABCWUA_WR_RT].[ReportStatus] (
    [ReportID]             NVARCHAR (4)   NULL,
    [LogDate]              DATETIME2 (7)  NULL,
    [ReportFilename]       NVARCHAR (500) NULL,
    [ReportGenerationDate] DATETIME2 (7)  NULL,
    [ReportStatus]         INT            NULL,
    [ReportURL]            NVARCHAR (MAX) NULL,
    [PreventRegeneration]  INT            NULL
);


GO

