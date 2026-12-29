SELECT 'Total SW provided to NWSA' AS UID, LogDate, 'E21' AS CellName, Volume AS TotalVolume
FROM [ABCWUA_WR_RT].[Totalizer_Timeseries]
WHERE LogDate = '2024-07-15' AND UID = 89

UNION

SELECT 'Total GW provided by RG-4462 wells' AS UID, LogDate, 'E22' AS CellName, SUM(Volume) AS TotalVolume
FROM [ABCWUA_WR_RT].[Totalizer_Timeseries]
WHERE LogDate = '2024-07-15' AND UID IN (26, 106, 70, 96, 69, 24, 109, 65)
GROUP BY LogDate;

