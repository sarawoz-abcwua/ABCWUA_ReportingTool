CREATE   PROC [ABCWUA_WR_RT].[UpdateReportStatus]
@SelectedLogDate DATE
AS
BEGIN

--Initialize

DECLARE
    @SelectedYear INT = YEAR(@SelectedLogDate),
    @SelectedMonth INT = MONTH(@SelectedLogDate),
    @SelectedMonthName VARCHAR(50) = FORMAT(@SelectedLogDate,'MMMM'),
    @SelectedQuarter INT = CEILING(MONTH(@SelectedLogDate)/3.00),
    @SelectedQuarterName VARCHAR(50) = CONCAT('Q',CEILING(MONTH(@SelectedLogDate)/3.00))

--Update Settings table to reflect date selection
UPDATE ABCWUA_WR_RT.Settings SET
    LogDate = @SelectedLogDate,
    CurrentDate = FORMAT(GETDATE(),'yyyy-MM-dd'),
    [Month] = @SelectedMonth,
    [Quarter] = @SelectedQuarter,
    [Year] = @SelectedYear

--Construct expected ReportStatus records
;WITH ExpectedRecords AS (
    SELECT
        ReportID,
        CASE
            WHEN ReportFrequency = 'Monthly' THEN @SelectedLogDate
            WHEN ReportFrequency = 'Quarterly' THEN @SelectedLogDate
            WHEN ReportFrequency = 'Annual' THEN CAST(CONCAT('12/15/',@SelectedYear) AS DATE)
        END AS LogDate,
        CASE
            WHEN ReportID = 'R-1' THEN CONCAT('MRPT ',@SelectedMonthName,' ',@SelectedYear)
            WHEN ReportID = 'R-2' THEN CONCAT('NWSA ',@SelectedMonthName , ' ' , @SelectedYear , ' RG-4462')
            WHEN ReportID = 'R-3' THEN CONCAT('ASR_VDS ' , @SelectedMonthName , ' ' , @SelectedYear)
            WHEN ReportID = 'R-4' THEN CONCAT('USR-2 ' , @SelectedMonthName , ' ' , @SelectedYear , ' Meter Report')
            WHEN ReportID = 'R-5' THEN CONCAT('USR-4 ' , @SelectedMonthName , ' ' , @SelectedYear , ' Meter Report')
            WHEN ReportID = 'R-6' THEN CONCAT('GoldSim_Input_' , @SelectedYear)
            WHEN ReportID = 'R-7' THEN CONCAT('Cond4 ' , @SelectedQuarterName , ' ' , @SelectedYear)
            WHEN ReportID = 'R-8' THEN CONCAT('Cond16 ' , @SelectedQuarterName , ' ' , @SelectedYear)
            WHEN ReportID = 'R-9' THEN CONCAT('Flow Data ' , @SelectedQuarterName , ' ' , @SelectedYear)
            WHEN ReportID = 'R-10' THEN CONCAT(@SelectedYear , '_' , 'AOP_FINAL')
            WHEN ReportID = 'R-11' THEN CONCAT(@SelectedYear , '_OSE_Annual_Report')
            WHEN ReportID = 'R-12' THEN CONCAT('Totalizers ' , @SelectedMonthName , ' ' , @SelectedYear)
        END AS ReportFilename,
        0 AS ReportStatus
    FROM ABCWUA_WR_RT.ReportInfo
)
INSERT INTO ABCWUA_WR_RT.ReportStatus (ReportID,LogDate,ReportFilename,ReportStatus)
SELECT
    ER.ReportID,
    ER.LogDate,
    ER.ReportFilename,
    ER.ReportStatus
FROM ExpectedRecords ER
FULL JOIN ABCWUA_WR_RT.ReportStatus RS
ON (ER.ReportID = RS.ReportID AND ER.LogDate = RS.LogDate)
WHERE RS.ReportID IS NULL

END

GO

