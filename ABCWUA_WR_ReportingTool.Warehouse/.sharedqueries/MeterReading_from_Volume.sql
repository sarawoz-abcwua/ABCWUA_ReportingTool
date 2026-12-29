DECLARE @UID INT = 0;
DECLARE @UnitsConversion FLOAT = 325.851; 
DECLARE @JulyReading FLOAT = 104548; -- Given meter reading for July 2024 for UID=0 (325.851 unit convert)
WITH VolumeConversion AS (
    SELECT 
        LogDate,
        Volume,
        -- Convert acre-feet to kilo gallons
        Volume * @UnitsConversion AS Volume_kgal
    FROM ABCWUA_WR_RT.Totalizer_Timeseries
    WHERE UID = @UID
),
CumulativeReadings AS (
    SELECT 
        LogDate,
        Volume,
        Volume_kgal,
        -- Compute cumulative sum in descending order to backtrack readings
        @JulyReading - SUM(Volume_kgal) OVER (ORDER BY LogDate DESC 
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) + Volume_kgal AS MeterReading_kgal
    FROM VolumeConversion
)
SELECT * 
FROM CumulativeReadings
ORDER BY LogDate DESC;


