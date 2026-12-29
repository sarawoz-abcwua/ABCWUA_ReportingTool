Select f.UID, f.LogDate, f.Volume, d.Descr
FROM ABCWUA_WR_RT.Totalizer_Timeseries f
JOIN ABCWUA_WR_RT.Totalizer_Dim_Table d ON f.UID = d.UID
WHERE Descr = 'RG-48351' 