DROP TABLE [ABCWUA_WR_RT].[IncomingReportScrape_NWSA]
GO;

CREATE TABLE [ABCWUA_WR_ReportingTool].[ABCWUA_WR_RT].[IncomingReportScrape_NWSA] (
    [LogDate] date,
    [CellName] VARCHAR(500),
    [Value] VARCHAR(500)
);
