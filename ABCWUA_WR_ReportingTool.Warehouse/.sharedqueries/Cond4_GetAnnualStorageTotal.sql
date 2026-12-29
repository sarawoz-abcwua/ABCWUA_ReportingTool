Select Reservoir, YEAR(LogDate) as [Year], SUM(Volume) as Volume
FROM ABCWUA_WR_RT.URGWOM_Storage_Timeseries
WHERE YEAR(LogDate) = 1999 and Reservoir = 'Abiquiu'
GROUP BY 
   YEAR(LogDate),
   Reservoir