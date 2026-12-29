DROP TABLE IF EXISTS [ABCWUA_WR_RT].[ReportInfo];
GO

CREATE TABLE [ABCWUA_WR_RT].[ReportInfo]
(
	[Index] INT NOT NULL,
    [ReportID] VARCHAR(4),
    [ReportName] VARCHAR(250),
    [ReportFrequency] VARCHAR(50),
    [FolderPath] VARCHAR(8000)
);

INSERT INTO [ABCWUA_WR_RT].[ReportInfo] ([Index], ReportID, ReportName, ReportFrequency, FolderPath)
VALUES 
(1, 'R-1', 'MRPT', 'Monthly', '/Engineering/Reports/MRPT'), 
(2, 'R-2', 'NWSA', 'Monthly', '/Engineering/Reports/NWSA'), 
(3, 'R-3','ASR_VDS', 'Monthly', '/Engineering/Reports/ASR_VDS'), 
(4, 'R-4','USR-2', 'Monthly', '/Engineering/Reports/USR-2'), 
(5, 'R-5', 'USR-4', 'Monthly', '/Engineering/Reports/USR-4'), 
(6, 'R-6', 'Report-6', 'Monthly', null), 
(7, 'R-7', 'SP4830 Conditions 3 and 4', 'Quarterly', '/Engineering/Reports/Cond4'), 
(8, 'R-8', 'SP4830 Condition 16', 'Quarterly', '/Engineering/Reports/Cond16'), 
(9, 'R-9', 'USGS Streamflow Timeseries', 'Quarterly', '/Engineering/Reports/FlowData'), 
(10, 'R-10', 'Report-10', 'Annual', null), 
(11, 'R-11', 'Report-11', 'Annual', null);
GO