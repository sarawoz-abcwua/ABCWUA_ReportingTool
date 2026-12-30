CREATE TABLE [ABCWUA_WR_RT].[MAS_Totalizers] (
    [UID]                         INT             NULL,
    [TotalizerName]               NVARCHAR (100)  NULL,
    [MeterUnit]                   FLOAT (53)      NULL,
    [MeterUnitName]               NVARCHAR (100)  NULL,
    [MeterInstalled]              DATE            NULL,
    [ConversionFactor]            FLOAT (53)      NULL,
    [ResponsibleUsername]         NVARCHAR (100)  NULL,
    [TemplateFolderPath]          NVARCHAR (MAX)  NULL,
    [DataReceivedFolderPath]      NVARCHAR (MAX)  NULL,
    [CumulativeValues]            INT             NULL,
    [SecondaryUser]               NVARCHAR (100)  NULL,
    [TemplateGeneratedFolderPath] NVARCHAR (1000) NULL,
    [ImportMethod]                NVARCHAR (50)   NULL
);


GO

