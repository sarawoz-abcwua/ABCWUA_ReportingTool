CREATE TABLE [ABCWUA_WR_RT].[MAS_Status] (
    [UID]                   INT            NULL,
    [LogDate]               DATETIME2 (7)  NULL,
    [TemplateLink]          NVARCHAR (MAX) NULL,
    [TemplateCreated]       SMALLINT       NULL,
    [TemplateSent]          SMALLINT       NULL,
    [DataReceived]          SMALLINT       NULL,
    [DataImported]          SMALLINT       NULL,
    [TemplateGeneratedDate] DATETIME2 (7)  NULL,
    [DateReceivedData]      DATETIME2 (7)  NULL,
    [DataReceivedLink]      NVARCHAR (MAX) NULL,
    [ExpectedFilename]      NVARCHAR (500) NULL
);


GO

