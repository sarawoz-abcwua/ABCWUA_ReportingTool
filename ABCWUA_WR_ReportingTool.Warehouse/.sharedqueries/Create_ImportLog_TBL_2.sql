-- Drop the table if it already exists
DROP TABLE IF EXISTS [ABCWUA_WR_RT].[ImportLog];
GO

-- Create the new table
CREATE TABLE [ABCWUA_WR_RT].[ImportLog] (
    DataSourceID INT,
    DatasetName VARCHAR(500),
    DataSourceFilename VARCHAR(500),
    LogDate DATE,
    ImportTriggered DATETIME2(6),
    DataflowRefreshStart DATETIME2(6),
    DataflowRefreshEnd DATETIME2(6),
    RefreshStatus VARCHAR(50)
);
GO