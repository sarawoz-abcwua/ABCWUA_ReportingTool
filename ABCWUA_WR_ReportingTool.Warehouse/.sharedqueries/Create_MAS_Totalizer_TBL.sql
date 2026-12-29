SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

DROP TABLE IF EXISTS [ABCWUA_WR_RT].[MAS_Totalizers]
GO

CREATE TABLE [ABCWUA_WR_RT].[MAS_Totalizers] (
    UID INT,
    TotalizerName VARCHAR(100),
    MeterUnit FLOAT,
    MeterUnitName VARCHAR(100),
    MeterInstalled DATE,
    ConversionFactor FLOAT,
    ResponsibleUsername VARCHAR(100),
    TemplateFolderPath VARCHAR(8000),
    DataReceivedFolderPath VARCHAR(8000)
);

INSERT INTO [ABCWUA_WR_RT].[MAS_Totalizers] (UID, TotalizerName, MeterUnit, MeterUnitName, MeterInstalled, ConversionFactor, ResponsibleUsername, TemplateFolderPath, DataReceivedFolderPath) VALUES
(80, 'ALTAMONT FIELD', 7.48, 'cf', '2021-10-15', 325851, 'User80@example.org', '/Engineering/Data Sources/MAS/Application/1_File_to_External_User', '/Engineering/Data Sources/MAS/Application/2_File_from_External_User'),
(0, 'OPEN SPACE WELL', 1000, 'kGal', '2000-01-15', 325851, 'User0@example.org', '/Engineering/Data Sources/MAS/Application/1_File_to_External_User', '/Engineering/Data Sources/MAS/Application/2_File_from_External_User'),
(3, 'CERRO COLORADO', 1, 'gallons', '2004-08-15', 325851, 'User3@example.org', '/Engineering/Data Sources/MAS/Application/1_File_to_External_User', '/Engineering/Data Sources/MAS/Application/2_File_from_External_User'),
(64, 'LOVE WELL #2', 1000, 'kGal', '2014-04-15', 325851, 'User64@example.org', '/Engineering/Data Sources/MAS/Application/1_File_to_External_User', '/Engineering/Data Sources/MAS/Application/2_File_from_External_User'),
(67, 'MESA DEL SOL', 1000, 'kGal', '2021-08-15', 325851, 'User67@example.org', '/Engineering/Data Sources/MAS/Application/1_File_to_External_User', '/Engineering/Data Sources/MAS/Application/2_File_from_External_User'),
(122, 'LADERA WELL', 1000, 'kGal', '2004-09-15', 325851, 'User122@example.org', '/Engineering/Data Sources/MAS/Application/1_File_to_External_User', '/Engineering/Data Sources/MAS/Application/2_File_from_External_User'),
(129, 'WW VILLAGE OF TIJERAS', 1, 'af', '', 1, 'User122@example.org', '/Engineering/Data Sources/MAS/Application/1_File_to_External_User', '/Engineering/Data Sources/MAS/Application/2_File_from_External_User'),
(15, 'WW INTEL', 1, 'af', '', 1, 'User122@example.org', '/Engineering/Data Sources/MAS/Application/1_File_to_External_User', '/Engineering/Data Sources/MAS/Application/2_File_from_External_User'),
(89, 'SW TO NSWA', 1, 'gallons', '', 325851, 'User122@example.org', '/Engineering/Data Sources/MAS/Application/1_File_to_External_User', '/Engineering/Data Sources/MAS/Application/2_File_from_External_User'),
(4, 'SOIL AMENDMENT', 1, 'gallons', '', 325851, 'User122@example.org', '/Engineering/Data Sources/MAS/Application/1_File_to_External_User', '/Engineering/Data Sources/MAS/Application/2_File_from_External_User');
GO
