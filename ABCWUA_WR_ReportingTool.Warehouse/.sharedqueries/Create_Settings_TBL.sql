-- Create the table
DROP TABLE [ABCWUA_WR_RT].[Settings]
GO

CREATE TABLE ABCWUA_WR_RT.Settings (
    ID INT,
    Password VARCHAR(50),
    CurrentDate date,
    LogDate date,
    [Month] SMALLINT,
    [Quarter] SMALLINT,
    [Year] INT,
    UploadedBy VARCHAR(200),
    ServerName VARCHAR(500),
    DatabaseName VARCHAR(500),
    DataflowGroupID VARCHAR(500),
    Email_Admin VARCHAR(1000),
    Email_User VARCHAR (1000),
    URL_Prefix VARCHAR(8000)
    
);

-- Insert the values
INSERT INTO ABCWUA_WR_RT.Settings (ID, Password, CurrentDate, LogDate, [Month], [Quarter], [Year], UploadedBy, ServerName, DatabaseName, DataflowGroupID, Email_Admin, Email_User , URL_Prefix)
VALUES (1, 'DynamicRT', '7-15-2024', '7-15-2024', 7, 3, 2024, 'Nolan Townsend', '2lcd6cfnoivudlt5noa3qoiw3u-woecxsvk6izejn477fpfyr375a.datawarehouse.fabric.microsoft.com', 'ABCWUA_WR_ReportingTool', 'ca2b88b3-f2aa-4432-b79f-f95e5c477fe8', 'ntownsend@hazenandsawyer.com', 'ntownsend@hazenandsawyer.com' ,'https://hazenandsawyer.sharepoint.com/teams/70133-001');