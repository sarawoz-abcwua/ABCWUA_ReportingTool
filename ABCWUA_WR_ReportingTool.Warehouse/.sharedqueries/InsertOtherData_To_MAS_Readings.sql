DECLARE @UID INT = 129;

INSERT INTO ABCWUA_WR_RT.MAS_Readings (UID, LogDate, CurrentReading, Comments, ImportDate, Source, HandEntered, UploadedBy)
SELECT
    UID,
    LogDate,
    ROUND(Volume * 1, 4) AS CurrentReading,
    Comments,
    ImportDate,
    Source,
    HandEntered,
    UploadedBy
FROM ABCWUA_WR_RT.Totalizer_Timeseries
WHERE UID = @UID
ORDER BY LogDate DESC;
