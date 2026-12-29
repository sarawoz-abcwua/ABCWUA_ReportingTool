CREATE TABLE [ABCWUA_WR_RT].[DataSourceInfo] (
    [DataSourceID]    INT            NULL,
    [DataSourceName]  NVARCHAR (500) NULL,
    [ReportID]        NVARCHAR (50)  NULL,
    [ImportMethod]    NVARCHAR (50)  NULL,
    [FolderPath]      NVARCHAR (MAX) NULL,
    [DataflowID]      NVARCHAR (50)  NULL,
    [UsedMonthly]     BIT            NULL,
    [UsedQuarterly]   BIT            NULL,
    [UsedAnnual]      BIT            NULL,
    [IngestFrequency] NVARCHAR (10)  NULL
);


GO

