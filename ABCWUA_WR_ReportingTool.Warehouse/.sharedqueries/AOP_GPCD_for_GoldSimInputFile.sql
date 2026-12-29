SELECT 
    d.Name,
    YEAR(a.Date) AS Year,
    a.Value
FROM [ABCWUA_WR_RT].[AOP_Annual_GPCD_Data] a
JOIN [ABCWUA_WR_RT].[AOP_Annual_GPCD_Dim] d 
    ON a.ID = d.ID
WHERE YEAR(a.Date) IN (2023, 2024)
AND d.Name IN ('Total GPCD', 'Total Annual Population')
ORDER BY d.Name, a.Date;
