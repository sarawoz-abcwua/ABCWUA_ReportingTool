CREATE TABLE [ABCWUA_WR_RT].[MAS_Status] (
    [UID]                   INT            NULL,
    [LogDate]               DATE           NULL,
    [TemplateLink]          VARCHAR (8000) NULL,
    [TemplateCreated]       SMALLINT       NULL,
    [TemplateSent]          SMALLINT       NULL,
    [DataReceived]          SMALLINT       NULL,
    [DataImported]          SMALLINT       NULL,
    [TemplateGeneratedDate] DATE           NULL,
    [DateReceivedData]      DATE           NULL,
    [DataReceivedLink]      VARCHAR (8000) NULL,
    [ExpectedFilename]      VARCHAR (500)  NULL
);


GO