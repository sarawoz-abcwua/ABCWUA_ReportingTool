CREATE TABLE [ABCWUA_WR_RT].[DataSourceInfo] (
    [DataSourceID]    INT            NULL,
    [DataSourceName]  VARCHAR (500)  NULL,
    [ReportID]        VARCHAR (50)   NULL,
    [ImportMethod]    VARCHAR (50)   NULL,
    [FolderPath]      VARCHAR (8000) NULL,
    [DataflowID]      VARCHAR (50)   NULL,
    [UsedMonthly]     BIT            NULL,
    [UsedQuarterly]   BIT            NULL,
    [UsedAnnual]      BIT            NULL,
    [IngestFrequency] VARCHAR (10)   NULL
);


GO