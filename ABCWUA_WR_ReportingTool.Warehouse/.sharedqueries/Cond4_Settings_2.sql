IF EXISTS (SELECT * FROM sys.tables WHERE name = 'Cond4_Settings')
   DROP TABLE [ABCWUA_WR_RT].[Cond4_Settings]
GO

CREATE TABLE ABCWUA_WR_RT.Cond4_Settings (
   ID INT,
   InputName VARCHAR(50) NOT NULL,
   Description VARCHAR(255),
   Value FLOAT,
   Units VARCHAR(10) NOT NULL
);

-- Insert the values with manually assigned ID numbers and units
INSERT INTO ABCWUA_WR_RT.Cond4_Settings (ID, InputName, Description, Value, Units)
VALUES 
   (1, 'MinNativeFlow', 'Minimum native flow', 130.0, 'af'),
   (2, 'NativeFlowMaxDiversion', 'Native flow above which maximum diversion is allowed', 195.0, 'af'),
   (3, 'DiversionMinFlow', 'Diversion at minimum flow', 0.0, 'af'),
   (4, 'DiversionMaxFlow', 'Diversion at maximum flow', 130.0, 'af'),
   (5, 'MinGroundwater', 'Minimum groundwater', 8.0, 'mgd'),
   (6, 'Reuse', 'Reuse', 2500.0, 'af'),
   (7, 'NonPotableProject', 'Non-Potable project', 2700.0, 'af'),
   (8, 'ASR_Recovery', 'Maximum ASR Recovery', 0.0, 'af'),
   (9, 'DWPDiversionLargeScaleASR', 'DWP Diversion to large-scale ASR', 1820.0, 'af'),
   (10, 'NI25NonPotableDiversion', 'N I-25 non-potable diversion to Bear Canyon ASR', 0.0, 'af');
