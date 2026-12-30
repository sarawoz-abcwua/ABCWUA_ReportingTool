CREATE TABLE [ABCWUA_WR_RT].[MAS_Status] (
    [UID]                   INT            NULL,
    [LogDate]               DATE           NULL,
    [TemplateLink]          NVARCHAR (MAX) NULL,
    [TemplateCreated]       SMALLINT       NULL,
    [TemplateSent]          SMALLINT       NULL,
    [DataReceived]          SMALLINT       NULL,
    [DataImported]          SMALLINT       NULL,
    [TemplateGeneratedDate] DATE           NULL,
    [DateReceivedData]      DATE           NULL,
    [DataReceivedLink]      NVARCHAR (MAX) NULL,
    [ExpectedFilename]      NVARCHAR (500) NULL
);


GO

