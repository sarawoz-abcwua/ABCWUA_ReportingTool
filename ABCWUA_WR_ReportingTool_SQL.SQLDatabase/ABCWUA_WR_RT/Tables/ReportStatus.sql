CREATE TABLE [ABCWUA_WR_RT].[ReportStatus] (
    [ReportID]             NVARCHAR (4)   NULL,
    [LogDate]              DATE           NULL,
    [ReportFilename]       NVARCHAR (500) NULL,
    [ReportGenerationDate] DATE           NULL,
    [ReportStatus]         INT            NULL,
    [ReportURL]            NVARCHAR (MAX) NULL,
    [PreventRegeneration]  INT            NULL
);


GO

