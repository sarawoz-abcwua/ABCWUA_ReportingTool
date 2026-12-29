CREATE TABLE [ABCWUA_WR_RT].[MAS_Totalizers] (
    [UID]                         INT            NULL,
    [TotalizerName]               VARCHAR (100)  NULL,
    [MeterUnit]                   FLOAT (53)     NULL,
    [MeterUnitName]               VARCHAR (100)  NULL,
    [MeterInstalled]              DATE           NULL,
    [ConversionFactor]            FLOAT (53)     NULL,
    [ResponsibleUsername]         VARCHAR (100)  NULL,
    [TemplateFolderPath]          VARCHAR (8000) NULL,
    [DataReceivedFolderPath]      VARCHAR (8000) NULL,
    [CumulativeValues]            INT            NULL,
    [SecondaryUser]               VARCHAR (100)  NULL,
    [TemplateGeneratedFolderPath] VARCHAR (1000) NULL,
    [ImportMethod]                VARCHAR (50)   NULL
);


GO