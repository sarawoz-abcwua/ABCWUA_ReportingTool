

-- Call from the app for the Quarterly and Annual views.
CREATE   PROC [ABCWUA_WR_RT].[AddPeriodRows]
@SelectedLogDate DATE
AS
BEGIN

DECLARE
    @Year INT = YEAR(@SelectedLogDate),
    @Quarter INT = DATEPART(QUARTER, @SelectedLogDate),
    @i INT = 0,
    @LogDate DATE,
    @PlanDate DATE

WHILE @i < 3
BEGIN
    SET @LogDate = DATEFROMPARTS(@Year, (@Quarter - 1) * 3 + 1 + @i, 15)
    EXEC ABCWUA_WR_RT.AddDataSourceRows @LogDate, NULL
    SET @i = @i + 1
END

-- AOP is one row per plan year (December 15). The Q4 report reads next year's plan.
SET @PlanDate = DATEFROMPARTS(@Year + CASE WHEN @Quarter = 4 THEN 1 ELSE 0 END, 12, 15)
EXEC ABCWUA_WR_RT.AddDataSourceRows @PlanDate, 14

END

GO

