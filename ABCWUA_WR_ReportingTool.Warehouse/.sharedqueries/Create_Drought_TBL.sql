-- Drop the existing table if it exists
DROP TABLE IF EXISTS [ABCWUA_WR_RT].[DroughtMonitor];
GO

-- Create the new table
CREATE TABLE [ABCWUA_WR_RT].[DroughtMonitor] (
    ID INT,
    ImageURL VARCHAR(MAX)
);
GO

-- Insert data into the new table
INSERT INTO [ABCWUA_WR_RT].[DroughtMonitor] (ID, ImageURL)
VALUES 
(1, NULL)
GO
