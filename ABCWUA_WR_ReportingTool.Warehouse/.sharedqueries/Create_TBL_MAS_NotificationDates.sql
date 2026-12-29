-- Step 1: Drop the table if it exists and recreate it
IF OBJECT_ID('ABCWUA_WR_RT.MAS_NotificationDates') IS NOT NULL
    DROP TABLE ABCWUA_WR_RT.MAS_NotificationDates;

-- Create the table
CREATE TABLE ABCWUA_WR_RT.MAS_NotificationDates (
    TemplateGenerationDate DATE,
    TemplateEmailDate DATE,
    TemplateIngestDate DATE
);

-- Step 2: Create a numbers table using CROSS JOIN to generate enough rows
WITH Numbers AS (
    SELECT ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS n
    FROM (VALUES (0),(0),(0),(0),(0),(0),(0),(0),(0),(0)) AS a(n)
    CROSS JOIN (VALUES (0),(0),(0),(0),(0),(0),(0),(0),(0),(0)) AS b(n)
    CROSS JOIN (VALUES (0),(0),(0),(0),(0),(0),(0),(0),(0),(0)) AS c(n)
    CROSS JOIN (VALUES (0),(0),(0),(0)) AS d(n)
)
-- Step 3: Populate the Table with Dates from January 2024 to December 2050
INSERT INTO ABCWUA_WR_RT.MAS_NotificationDates (
    TemplateGenerationDate, 
    TemplateEmailDate, 
    TemplateIngestDate
)
SELECT 
    CAST(DATEADD(DAY, -10, EOMONTH(DATEADD(MONTH, n, CAST('2024-01-01' AS DATE)))) AS DATE) AS TemplateGenerationDate,  -- 10 days before end of the month
    CAST(DATEADD(DAY, -7, EOMONTH(DATEADD(MONTH, n, CAST('2024-01-01' AS DATE)))) AS DATE) AS TemplateEmailDate,       -- 7 days before end of the month
    CAST(DATEFROMPARTS(YEAR(DATEADD(MONTH, n+1, CAST('2024-01-01' AS DATE))), MONTH(DATEADD(MONTH, n+1, CAST('2024-01-01' AS DATE))), 5) AS DATE) AS TemplateIngestDate  -- 5th day of the following month
FROM Numbers
WHERE n < 312;  -- 312 months (26 years)

-- Optional: View the results
SELECT 
    TemplateGenerationDate,
    TemplateEmailDate,
    TemplateIngestDate
FROM ABCWUA_WR_RT.MAS_NotificationDates
ORDER BY TemplateGenerationDate;