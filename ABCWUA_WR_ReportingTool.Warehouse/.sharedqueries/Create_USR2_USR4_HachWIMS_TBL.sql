-- Drop the existing table if it exists
DROP TABLE IF EXISTS [ABCWUA_WR_RT].[USR2_USR4_HachWIMS];
GO

-- Create the new table
CREATE TABLE [ABCWUA_WR_RT].[USR2_USR4_HachWIMS] (
    Totalizer_ID VARCHAR(50),
    LogDate DATE,
    Volume Float
);
GO
