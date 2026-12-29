CREATE       PROC [ABCWUA_WR_RT].[UpdateDataSourceStatus]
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

--Construct expected DataSourceStatus records
;WITH ExpectedRecords AS (
    SELECT
        DataSourceID,
        @SelectedLogDate AS LogDate,
        CASE
            WHEN DataSourceID = 1 THEN CONCAT('Totalizers ' , @SelectedMonthName , ' ' , @SelectedYear , '.xlsx')
            WHEN DataSourceID = 2 THEN CONCAT('CSD End of year Billing Report_' , @SelectedYear , '.xlsx')
            WHEN DataSourceID = 3 THEN CONCAT('MAS Templates ' , FORMAT(@SelectedLogDate,'M/d/yyyy'))
            WHEN DataSourceID = 4 THEN CONCAT('NWSA ' , @SelectedMonthName , ' ' , @SelectedYear , ' RG-4462 RF1.xlsx')
            WHEN DataSourceID = 8 THEN CONCAT('URGWOM_Export_' , @SelectedMonthName , '' , @SelectedYear , '.xlsx')
            WHEN DataSourceID = 10 THEN CONCAT('Apr' , '' , @SelectedYear , '_Exceedance' , '.xlsx')
        END AS DataSourceFilename,
        CASE
            WHEN DataSourceID = 8 THEN 'Output' --URGWOM
            WHEN DataSourceID = 10 THEN '70%' --Cond4
            WHEN DataSourceID = 2 THEN 'Conservation' --AOP Demands
            WHEN DataSourceID = 4 THEN @SelectedMonthYear --NWSA
        END AS DataSourceSheetname
    FROM ABCWUA_WR_RT.DataSourceInfo
)
INSERT INTO ABCWUA_WR_RT.DataSourceStatusLog (DataSourceID,LogDate,DataSourceFilename,DataSourceSheetname)
SELECT
    ER.DataSourceID,
    ER.LogDate,
    ER.DataSourceFilename,
    ER.DataSourceSheetname
FROM ExpectedRecords ER
FULL JOIN ABCWUA_WR_RT.DataSourceStatusLog DS
ON (ER.DataSourceID = DS.DataSourceID AND ER.LogDate = DS.LogDate)
WHERE DS.DataSourceID IS NULL

--Populate AOP records in the DataSourceStatusLog table according to the AOP_Status table
UPDATE dssl
SET ImportStatus =
    CASE
        WHEN EXISTS (
            SELECT 1
            FROM ABCWUA_WR_RT.AOP_Values a
            WHERE a.[Date] = dssl.LogDate
        )
        THEN 1
        ELSE 0
    END
FROM ABCWUA_WR_RT.DataSourceStatusLog dssl
WHERE dssl.DataSourceID = 14;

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