-- Adds any missing status rows for one month. Does not touch Settings or MAS_Status.
CREATE   PROC [ABCWUA_WR_RT].[AddDataSourceRows]
@LogDate DATE,
@DataSourceID INT  -- NULL = every source
AS
BEGIN

DECLARE
    @Year INT = YEAR(@LogDate),
    @MonthName VARCHAR(50) = FORMAT(@LogDate,'MMMM'),
    @MonthYear VARCHAR(50) = UPPER(FORMAT(@LogDate,'MMMM yyyy'))

--Construct expected DataSourceStatus records
;WITH ExpectedRecords AS (
    SELECT
        DataSourceID,
        @LogDate AS LogDate,
        CASE
            WHEN DataSourceID = 1 THEN CONCAT('Totalizers ' , @MonthName , ' ' , @Year , '.xlsx')
            WHEN DataSourceID = 2 THEN CONCAT('CSD End of year Billing Report_' , @Year , '.xlsx')
            WHEN DataSourceID = 3 THEN CONCAT('MAS Templates ' , FORMAT(@LogDate,'M/d/yyyy'))
            WHEN DataSourceID = 4 THEN CONCAT('NWSA ' , @MonthName , ' ' , @Year , ' RG-4462 RF1.xlsx')
            WHEN DataSourceID = 8 THEN CONCAT('URGWOM_Export_' , @MonthName , '' , @Year , '.xlsx')
            WHEN DataSourceID = 10 THEN CONCAT('Apr' , '' , @Year , '_Exceedance' , '.xlsx')
        END AS DataSourceFilename,
        CASE
            WHEN DataSourceID = 8 THEN 'Output' --URGWOM
            WHEN DataSourceID = 10 THEN '70%' --Cond4
            WHEN DataSourceID = 2 THEN 'Conservation' --AOP Demands
            WHEN DataSourceID = 4 THEN @MonthYear --NWSA
        END AS DataSourceSheetname
    FROM ABCWUA_WR_RT.DataSourceInfo
    WHERE @DataSourceID IS NULL OR DataSourceID = @DataSourceID
)
INSERT INTO ABCWUA_WR_RT.DataSourceStatusLog (DataSourceID,LogDate,DataSourceFilename,DataSourceSheetname)
SELECT
    ER.DataSourceID,
    ER.LogDate,
    ER.DataSourceFilename,
    ER.DataSourceSheetname
FROM ExpectedRecords ER
LEFT JOIN ABCWUA_WR_RT.DataSourceStatusLog DS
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

END

GO

