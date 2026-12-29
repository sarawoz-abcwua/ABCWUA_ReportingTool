-- Drop tables if they exist
IF OBJECT_ID('ABCWUA_WR_RT.AOP_Cond4_InputValues', 'U') IS NOT NULL
    DROP TABLE ABCWUA_WR_RT.AOP_Cond4_InputValues;

IF OBJECT_ID('ABCWUA_WR_RT.AOP_Cond4_InputDim', 'U') IS NOT NULL
    DROP TABLE ABCWUA_WR_RT.AOP_Cond4_InputDim;

-- Create the dimension table without using PRIMARY KEY keyword
CREATE TABLE ABCWUA_WR_RT.AOP_Cond4_InputDim
(
    ID INT NOT NULL,
    InputName VARCHAR(100) NOT NULL,
    Description VARCHAR(255),
    Units VARCHAR(10) NOT NULL,
    InputType VARCHAR(20) NOT NULL
);

-- Insert data into the dimension table
INSERT INTO ABCWUA_WR_RT.AOP_Cond4_InputDim
    (ID, InputName, Description, Units, InputType)
VALUES
    (1, 'Minimum Native Flow', NULL, 'cfs', 'Manual'),
    (2, 'Native flow above which maximum diversion is allowed', NULL, 'cfs', 'Manual'),
    (3, 'Diversion at minimum flow', NULL, 'cfs', 'Manual'),
    (4, 'Diversion at maximum flow', NULL, 'cfs', 'Manual'),
    (5, 'Minimum groundwater', NULL, 'mgd', 'Manual'),
    (6, 'Reuse', 'Average of previous 3 years', 'af', 'Calculated'),
    (7, 'Non-Potable project', 'Average of previous 3 years', 'af', 'Calculated'),
    (8, 'ASR Max Recovery', 'Only Used when DWP input is below 50%', 'af', 'Manual'),
    (9, 'DWP Diversion to large-scale ASR', NULL, 'af', 'Manual'),
    (10, 'N I-25 non-potable diversion to Bear Canyon ASR', NULL, 'af', 'Manual');

-- Create the values table without using PRIMARY KEY keyword
CREATE TABLE ABCWUA_WR_RT.AOP_Cond4_InputValues
(
    ID INT NOT NULL,
    Value FLOAT NOT NULL
);

-- Insert data into the values table
INSERT INTO ABCWUA_WR_RT.AOP_Cond4_InputValues
    (ID, Value)
VALUES
    (1, 130),
    (2, 195),
    (3, 0),
    (4, 130),
    (5, 8),
    (6, 2500),
    (7, 2700),
    (8, 0),
    (9, 1820),
    (10, 0);