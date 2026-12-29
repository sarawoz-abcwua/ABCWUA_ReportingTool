-- Create the table with defined ReportID size
CREATE TABLE [ABCWUA_WR_ReportingTool].[ABCWUA_WR_RT].[StatusAggregateScores]
(
   ReportID char(4) NOT NULL,
   Ingestion_Status int,
   ReportGeneration_Status int,
   QAQC_Status int,
   Overall_Status int
)
GO

-- Insert data into the table
INSERT INTO [ABCWUA_WR_ReportingTool].[ABCWUA_WR_RT].[StatusAggregateScores] (ReportID, Ingestion_Status, ReportGeneration_Status, QAQC_Status, Overall_Status)
VALUES
('R-1', 0, 1, 2, 3),
('R-2', 1, 2, 0, 3),
('R-3', 2, 0, 1, 3),
('R-4', 0, 2, 1, 3),
('R-5', 1, 0, 2, 3),
('R-6', 2, 1, 0, 3),
('R-7', 0, 1, 2, 3),
('R-8', 1, 2, 0, 3),
('R-9', 2, 0, 1, 3)
GO
