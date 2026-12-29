-- Step 1: Create a CTE to calculate the total volume
WITH TotalVolumes AS (
    SELECT 
        'Total SW provided to NWSA' AS UID, 
        LogDate, 
        'E21' AS CellName,  
        Volume AS TotalVolume
    FROM [ABCWUA_WR_RT].[Totalizer_Timeseries]
    WHERE LogDate = '2024-03-15' AND UID = 89

    UNION

    SELECT 
        'Total GW provided by RG-4462 wells' AS UID, 
        LogDate, 
        'E22' AS CellName,  
        SUM(Volume) AS TotalVolume
    FROM [ABCWUA_WR_RT].[Totalizer_Timeseries]
    WHERE LogDate = '2024-03-15' AND UID IN (26, 106, 70, 96, 69, 24, 109, 65)
    GROUP BY LogDate
),

-- Step 2: Calculate the total volume
TotalSum AS (
    SELECT 
        SUM(TotalVolume) AS TotalVolumeSum
    FROM TotalVolumes
),

-- Step 3: Calculate the percentage and add it to the result
Percentages AS (
    SELECT 
        'Percent GW (From RG-4462 wells)' AS UID,
        LogDate,
        'E22' AS CellName,
        (SELECT TotalVolume FROM TotalVolumes WHERE UID = 'Total GW provided by RG-4462 wells') / TotalVolumeSum * 100 AS TotalVolume
    FROM TotalSum, TotalVolumes
    WHERE UID = 'Total GW provided by RG-4462 wells'
)

-- Step 4: Combine the results
SELECT * FROM TotalVolumes
UNION ALL
SELECT * FROM Percentages;
