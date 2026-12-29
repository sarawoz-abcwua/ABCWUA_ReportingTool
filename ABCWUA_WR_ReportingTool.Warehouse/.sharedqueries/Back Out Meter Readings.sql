DECLARE @UID INT = 0

INSERT INTO MAS_Readings
SELECT
    UID,
    LogDate,
    (SELECT ROUND( SUM(Volume)*325851/1000 + 102854 - 84698.9897, 4) FROM ABCWUA_WR_RT.Totalizer_Timeseries AS T2 WHERE UID = @UID AND T2.LogDate <= Totalizer_Timeseries.LogDate) AS CurrentReading,
    Comments,
    ImportDate,
    Source,
    HandEntered,
    UploadedBy
FROM ABCWUA_WR_RT.Totalizer_Timeseries
WHERE UID = @UID
ORDER BY LogDate DESC

DELETE FROM MAS_Readings WHERE CurrentReading < 0