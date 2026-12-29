SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

DROP TABLE IF EXISTS [ABCWUA_WR_RT].[MAS_Status]
GO

CREATE TABLE [ABCWUA_WR_RT].[MAS_Status] (
    UID INT,
    LogDate DATE,
    TemplateLink VARCHAR(8000),
    TemplateCreated SMALLINT,
    TemplateSent SMALLINT,
    DataReceived SMALLINT,
    DataImported SMALLINT,
    TemplateGeneratedDate DATE NULL,
    DateReceivedData DATE NULL,
    DataReceivedLink VARCHAR(8000) NULL,
    ExpectedFilename VARCHAR(500)
);

INSERT INTO [ABCWUA_WR_RT].[MAS_Status] 
(UID, LogDate, TemplateLink, TemplateCreated, TemplateSent, DataReceived, DataImported, TemplateGeneratedDate, DateReceivedData, DataReceivedLink, ExpectedFilename)
VALUES 
(4, '2024-07-15', 'https://hazenandsawyer.sharepoint.com/teams/70133-001/Engineering/Data Sources/MAS/Application/1_File_to_External_User/4_SOIL AMENDMENT_2024-07-15.xlsx', 1, 1, 0, 0, '2025-02-06', NULL, NULL, '4_SOIL AMENDMENT_2024-07-15.xlsx'),
(89, '2024-07-15', 'https://hazenandsawyer.sharepoint.com/teams/70133-001/Engineering/Data Sources/MAS/Application/1_File_to_External_User/89_SW TO NSWA_2024-07-15.xlsx', 1, 1, 1, 1, '2025-02-06', NULL, NULL, '89_SW TO NSWA_2024-07-15.xlsx'),
(15, '2024-07-15', 'https://hazenandsawyer.sharepoint.com/teams/70133-001/Engineering/Data Sources/MAS/Application/1_File_to_External_User/15_WW INTEL_2024-07-15.xlsx', 1, 0, 0, 0, '2025-02-06', NULL, NULL, '15_WW INTEL_2024-07-15.xlsx'),
(129, '2024-07-15', 'https://hazenandsawyer.sharepoint.com/teams/70133-001/Engineering/Data Sources/MAS/Application/1_File_to_External_User/129_WW VILLAGE OF TIJERAS_2024-07-15.xlsx', 1, 0, 0, 1, '2025-02-06', NULL, NULL, '129_WW VILLAGE OF TIJERAS_2024-07-15.xlsx'),
(122, '2024-07-15', 'https://hazenandsawyer.sharepoint.com/teams/70133-001/Engineering/Data Sources/MAS/Application/1_File_to_External_User/122_LADERA WELL_2024-07-15.xlsx', 1, 1, 1, 1, '2025-02-06', NULL, NULL, '122_LADERA WELL_2024-07-15.xlsx'),
(67, '2024-07-15', 'https://hazenandsawyer.sharepoint.com/teams/70133-001/Engineering/Data Sources/MAS/Application/1_File_to_External_User/67_MESA DEL SOL_2024-07-15.xlsx', 1, 1, 1, 0, '2025-02-06', NULL, NULL, '67_MESA DEL SOL_2024-07-15.xlsx'),
(64, '2024-07-15', 'https://hazenandsawyer.sharepoint.com/teams/70133-001/Engineering/Data Sources/MAS/Application/1_File_to_External_User/64_LOVE WELL 2_2024-07-15.xlsx', 1, 0, 1, 1, '2025-02-06', NULL, NULL, '64_LOVE WELL 2_2024-07-15.xlsx'),
(3, '2024-07-15', 'https://hazenandsawyer.sharepoint.com/teams/70133-001/Engineering/Data Sources/MAS/Application/1_File_to_External_User/3_CERRO COLORADO_2024-07-15.xlsx', 1, 1, 0, 0, '2025-02-06', NULL, NULL, '3_CERRO COLORADO_2024-07-15.xlsx'),
(0, '2024-07-15', 'https://hazenandsawyer.sharepoint.com/teams/70133-001/Engineering/Data Sources/MAS/Application/1_File_to_External_User/0_OPEN SPACE WELL_2024-07-15.xlsx', 1, 0, 1, 0, '2025-02-06', NULL, NULL, '0_OPEN SPACE WELL_2024-07-15.xlsx'),
(80, '2024-07-15', 'https://hazenandsawyer.sharepoint.com/teams/70133-001/Engineering/Data Sources/MAS/Application/1_File_to_External_User/80_ALTAMONT FIELD_2024-07-15.xlsx', 1, 1, 0, 1, '2025-02-06', NULL, NULL, '80_ALTAMONT FIELD_2024-07-15.xlsx');

