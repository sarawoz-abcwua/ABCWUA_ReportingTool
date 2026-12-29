-- SELECT
--     FORMAT(f.[LogDate], 'M/d/yyyy') AS [Date],
--     SUM(f.Volume) AS TotalVolume,
--     d.Descr
-- FROM 
--     ABCWUA_WR_RT.Totalizer_Timeseries f 
-- JOIN 
--     ABCWUA_WR_RT.Totalizer_Dim_Table d ON f.UID = d.UID 
-- WHERE 
--     f.[LogDate] = '2024-07-15'
-- GROUP BY 
--     FORMAT(f.[LogDate], 'M/d/yyyy'),
--     d.Descr;

SELECT
    FORMAT(f.[LogDate], 'M/d/yyyy') AS [Date],
    SUM(f.Volume) AS TotalVolume,
    d.Descr
FROM 
    ABCWUA_WR_RT.Totalizer_Timeseries f 
JOIN 
    ABCWUA_WR_RT.Totalizer_Dim_Table d ON f.UID = d.UID 
WHERE 
    YEAR(f.[LogDate]) = '2024'
    AND f.[LogDate] <= '2024-07-15'
GROUP BY 
    FORMAT(f.[LogDate], 'M/d/yyyy'),
    d.Descr
ORDER BY [Date];


