-- Auto-Fix: The VARCHAR column in the [ReportStatus] table should have a specified length.
-- Assuming a length of 100 characters.
DROP TABLE IF EXISTS [ABCWUA_WR_RT].[ReportStatus]
GO
-- Create the table [ABCWUA_WR_RT].[ReportStatus]
CREATE TABLE [ABCWUA_WR_RT].[ReportStatus]
(
    [ReportID] CHAR(4),
    [LogDate] DATE,
    [ReportFilename] VARCHAR(500),
    [ReportGenerationDate] DATE,
    [ReportStatus] INT,
    [ReportURL] VARCHAR(MAX) -- Auto-Fix: Added length to VARCHAR column
);

-- Insert data into the [ABCWUA_WR_RT].[ReportStatus] table
INSERT INTO [ABCWUA_WR_RT].[ReportStatus] (ReportID, LogDate, ReportFilename, ReportGenerationDate, ReportStatus, ReportURL)
VALUES 
    ('R-1', '2024-07-15', 'MRPT July 2024', '2024-10-31', 0, 'https://hazenandsawyer.sharepoint.com/:x:/r/teams/70133-001/Engineering/Reports/MRPT/NWSA%20July%202024%20RG-4462.xlsx?d=wd394cf947cc44785a6e3f2099fc59dd8&csf=1&web=1&e=bSNAjG'), 
    ('R-2', '2024-07-15', 'NWSA July 2024 RG-4462', '2024-10-31', 0, 'https://hazenandsawyer.sharepoint.com/:x:/r/teams/70133-001/Engineering/Reports/NWSA/NWSA%20July%202024%20RG-4462.xlsx?d=w9f0addfe44b24fa28d7b78a30b85c048&csf=1&web=1&e=FrfJjo');
 