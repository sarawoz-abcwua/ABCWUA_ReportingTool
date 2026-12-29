CREATE TABLE [ABCWUA_WR_RT].[ReportStatus] (
    [ReportID]             CHAR (4)      NULL,
    [LogDate]              DATE          NULL,
    [ReportFilename]       VARCHAR (500) NULL,
    [ReportGenerationDate] DATE          NULL,
    [ReportStatus]         INT           NULL,
    [ReportURL]            VARCHAR (MAX) NULL,
    [PreventRegeneration]  INT           NULL
);


GO