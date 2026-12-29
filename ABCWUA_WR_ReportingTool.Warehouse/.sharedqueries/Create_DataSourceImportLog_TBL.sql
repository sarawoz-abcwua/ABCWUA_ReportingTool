DROP TABLE IF EXISTS [ABCWUA_WR_RT].[DataSourceImportLog]
GO

CREATE TABLE [ABCWUA_WR_RT].[DataSourceImportLog] (
    ImportDate DATE,
    DataSourceID INT,
    ImportStatus INT
);

INSERT INTO [ABCWUA_WR_RT].[DataSourceImportLog] (ImportDate, DataSourceID, ImportStatus)
VALUES 
('2024-08-15', 1, 0),
('2024-08-15', 2, 0),
('2024-08-15', 3, 0),
('2024-08-15', 4, 0),
('2024-07-15', 1, 0),
('2024-07-15', 2, 0),
('2024-07-15', 3, 0),
('2024-07-15', 4, 0),
('2024-06-15', 1, 1),
('2024-06-15', 2, 1),
('2024-06-15', 3, 1),
('2024-06-15', 4, 1);

GO