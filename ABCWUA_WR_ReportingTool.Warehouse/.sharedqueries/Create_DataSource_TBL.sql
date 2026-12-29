-- Drop the existing table if it exists
DROP TABLE IF EXISTS [ABCWUA_WR_RT].[DataSourceInfo];
GO

-- Create the new table
CREATE TABLE [ABCWUA_WR_RT].[DataSourceInfo] (
    DataSourceID INT,
    DataSourceName VARCHAR(500),
    ReportID VARCHAR(50),
    ImportMethod VARCHAR(50),
    FolderPath VARCHAR(8000)
);
GO

-- Insert data into the new table
INSERT INTO [ABCWUA_WR_RT].[DataSourceInfo] (DataSourceID, DataSourceName, ReportID, ImportMethod, FolderPath)
VALUES 
(1, 'MRPT System Wells', 'R-1', 'Excel', '/Engineering/Data Sources/MRPT'),
--(2, 'MRPT Non-System Wells', 'R-1', 'Manual', '/Engineering/Data Sources/MRPT'),
(3, 'MAS', 'R-1', 'Excel', '/Engineering/Data Sources/MAS'),
(4, 'NWSA RG-4462', 'R-2', 'Excel', '/Engineering/Data Sources/NWSA'),
(5, 'ASR VDS', 'R-3', 'Hach WIMS', null),
(6, 'USR-2', 'R-4', 'Hach WIMS', null),
(7, 'USR-4', 'R-5', 'Hach WIMS', null),
(8, 'URGWOM Accounting', null, 'Excel', '/Engineering/Data Sources/URGWOM'),
(2, 'AOP Demands', null, 'Excel', '/Engineering/Data Sources/AOP/CSD_Billing'),
(9, 'AOP Population', null, 'Manual', null),
(10, 'Cond4 Central Forecast', 'R-6', 'Excel', '/Engineering/Data Sources/Cond4');
GO
