

CREATE   PROC [ABCWUA_WR_RT].[UpdateDataSourceStatus]
@SelectedLogDate DATE
AS
BEGIN

--Initialize

DECLARE
    @SelectedYear INT = YEAR(@SelectedLogDate),
    @SelectedMonth INT = MONTH(@SelectedLogDate),
    @SelectedMonthName VARCHAR(50) = FORMAT(@SelectedLogDate,'MMMM'),
    @SelectedQuarter INT = CEILING(MONTH(@SelectedLogDate)/3.00),
    @SelectedQuarterName VARCHAR(50) = CONCAT('Q',CEILING(MONTH(@SelectedLogDate)/3.00)),
    @SelectedDay INT = 15,
    @SelectedMonthYear VARCHAR(50) = UPPER(FORMAT(@SelectedLogDate,'MMMM yyyy'))

--Update Settings table to reflect date selection
UPDATE ABCWUA_WR_RT.Settings SET
    LogDate = @SelectedLogDate,
    CurrentDate = FORMAT(GETDATE(),'yyyy-MM-dd'),
    [Month] = @SelectedMonth,
    [Quarter] = @SelectedQuarter,
    [Year] = @SelectedYear

EXEC ABCWUA_WR_RT.AddDataSourceRows @SelectedLogDate, NULL

--Construct expected MAS Status records
;WITH ExpectedRecords AS (
    SELECT
        UID,
        @SelectedLogDate AS LogDate,
        CASE
            WHEN UID = 0 THEN '0_OPEN SPACE WELL_'
            WHEN UID = 4 THEN '4_SOIL AMENDMENT_'
            WHEN UID = 89 THEN '89_SW TO NSWA_'
            WHEN UID = 15 THEN '15_WW INTEL_'
            WHEN UID = 122 THEN '122_LADERA WELL_'
            WHEN UID = 129 THEN '129_WW VILLAGE OF TIJERAS_'
            WHEN UID = 67 THEN '67_MESA DEL SOL_'
            WHEN UID = 64 THEN '64_LOVE WELL 2_'
            WHEN UID = 3 THEN '3_CERRO COLORADO_'
            WHEN UID = 80 THEN '80_ALTAMONT FIELD_'
        END + FORMAT(@SelectedLogDate,'yyyy-MM-dd') + '.xlsx' AS ExpectedFilename
    FROM ABCWUA_WR_RT.MAS_Totalizers
    WHERE UID IN (0, 4, 89, 15, 122, 129, 67, 64, 3, 80)
)
INSERT INTO ABCWUA_WR_RT.MAS_Status (UID,LogDate,ExpectedFilename)
SELECT
    ER.UID,
    ER.LogDate,
    ER.ExpectedFilename
FROM ExpectedRecords ER
FULL JOIN ABCWUA_WR_RT.MAS_Status MS
ON (ER.UID = MS.UID AND ER.LogDate = MS.LogDate)
WHERE MS.UID IS NULL

END

GO

