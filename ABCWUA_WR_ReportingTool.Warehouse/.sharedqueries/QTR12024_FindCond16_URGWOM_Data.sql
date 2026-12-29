-- Looks like the Total SJC Heron Release Corresponds to UID = 28 and Total SJC Abiquiu Release is UID = 2 (with negative volume)
SELECT 
    ResTransIndex, 
    SUM(Volume) AS TotalVolume,
    DATEPART(QUARTER, LogDate) AS Quarter
FROM 
    ABCWUA_WR_RT.URGWOM_Timeseries
WHERE 
    DATEPART(YEAR, LogDate) = 2024 AND 
    DATEPART(QUARTER, LogDate) = 1
    --AND ResTransInd = 38
    --AND ResTransInd IN (28,2)
GROUP BY 
    ResTransIndex, 
    DATEPART(QUARTER, LogDate);
