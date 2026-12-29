--TRUNCATE TABLE ABCWUA_WR_RT.ImportLog;
--TRUNCATE TABLE ABCWUA_WR_RT.DataSourceStatusLog;

UPDATE ABCWUA_WR_RT.DataSourceStatusLog
SET [FileExists] = 0;