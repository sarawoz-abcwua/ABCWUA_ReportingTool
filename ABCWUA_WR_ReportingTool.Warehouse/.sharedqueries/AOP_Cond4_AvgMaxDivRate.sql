-- Drop the table if it exists
IF OBJECT_ID('ABCWUA_WR_RT.AOP_Cond4_AvgMaxDivRate', 'U') IS NOT NULL
    DROP TABLE ABCWUA_WR_RT.AOP_Cond4_AvgMaxDivRate;

-- Create the table without using PRIMARY KEY keyword
CREATE TABLE ABCWUA_WR_RT.AOP_Cond4_AvgMaxDivRate
(
    ID INT NOT NULL,
    LogDate DATE NOT NULL,
    Month INT NOT NULL,
    Value FLOAT NOT NULL
);

-- Insert data into the table
INSERT INTO ABCWUA_WR_RT.AOP_Cond4_AvgMaxDivRate
    (ID, LogDate, Month, Value)
VALUES
    (1, '2024-01-15', 1, 130),
    (1, '2024-02-15', 2, 130),
    (1, '2024-03-15', 3, 130),
    (1, '2024-04-15', 4, 130),
    (1, '2024-05-15', 5, 130),
    (1, '2024-06-15', 6, 127.6267),
    (1, '2024-07-15', 7, 5.750323),
    (1, '2024-08-15', 8, 75.97419),
    (1, '2024-09-15', 9, 0),
    (1, '2024-10-15', 10, 49.82968),
    (1, '2024-11-15', 11, 130),
    (1, '2024-12-15', 12, 130);