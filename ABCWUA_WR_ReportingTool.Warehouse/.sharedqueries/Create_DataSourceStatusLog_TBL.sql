DROP TABLE IF EXISTS [ABCWUA_WR_RT].[DataSourceStatusLog]
GO

CREATE TABLE [ABCWUA_WR_RT].[DataSourceStatusLog] (
    DataSourceID INT,
    DataSourceFilename VARCHAR(250),
    DataSourceSheetname VARCHAR(250),
    LogDate DATE,
    FileExists INT,
    ImportStatus INT,
    [ImportTriggered] datetime2(0)  NULL,
	[DataflowRefreshStart] datetime2(0)   NULL,
    [DataflowRefreshEnd] datetime2(0)   NULL,
	[RefreshStatus] [varchar](100)  NULL
);

--INSERT INTO [ABCWUA_WR_RT].[DataSourceStatusLog] (DataSourceID, DataSourceFilename, DataSourceSheetname, LogDate, FileExists, ImportStatus, ImportTriggered, DataflowRefreshStart, DataflowRefreshEnd, RefreshStatus)
--VALUES 
--(1, 'Totalizers August 2024.xlsx', NULL, '2024-08-15', NULL, NULL, NULL, NULL, NULL, NULL),
--(3, 'MAS_24.xlsx', NULL, '2024-08-15', NULL, NULL, NULL, NULL, NULL, NULL),
--(4, 'NWSA August 2024 RG-4462 RF1.xlsx', 'AUGUST 2024','2024-08-15', NULL, NULL, NULL, NULL, NULL, NULL),
--(1, 'Totalizers July 2024.xlsx', NULL,'2024-07-15', NULL, NULL, NULL, NULL, NULL, NULL),
--(3, 'MAS_24.xlsx', NULL,'2024-07-15', NULL, NULL, NULL, NULL, NULL, NULL),
--(4, 'NWSA July 2024 RG-4462 RF1.xlsx', 'JULY 2024', '2024-07-15', NULL, NULL, NULL, NULL, NULL, NULL),
--(1, 'Totalizers June 2024.xlsx', NULL,'2024-06-15', NULL, NULL, NULL, NULL, NULL, NULL),
--(3, 'MAS_24.xlsx',NULL,'2024-06-15', NULL, NULL, NULL, NULL, NULL, NULL),
--(4, 'NWSA June 2024 RG-4462 RF1.xlsx','JUNE 2024','2024-06-15', NULL, NULL, NULL, NULL, NULL, NULL)

GO