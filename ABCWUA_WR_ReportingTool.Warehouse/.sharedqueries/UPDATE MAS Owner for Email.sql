SELECT TOP (100) [UID],
			[TotalizerName],
			[MeterUnit],
			[MeterUnitName],
			[MeterInstalled],
			[ConversionFactor],
			[ResponsibleUsername],
			[TemplateFolderPath],
			[DataReceivedFolderPath],
			[CumulativeValues],
			[SecondaryUser],
			[TemplateGeneratedFolderPath]
FROM [ABCWUA_WR_ReportingTool].[ABCWUA_WR_RT].[MAS_Totalizers]
;

--OLD 
--UPDATE [ABCWUA_WR_RT].[MAS_Totalizers] SET [ResponsibleUsername] = 'janderson@abcwua.org' WHERE [TotalizerName] = 'ALTAMONT FIELD';


--New
--UPDATE [ABCWUA_WR_RT].[MAS_Totalizers] SET [ResponsibleUsername] = 'mlouissena@abcwua.org' WHERE [TotalizerName] = 'ALTAMONT FIELD';

--UPDATE [ABCWUA_WR_RT].[MAS_Totalizers] SET [SecondaryUser] = 'janderson@abcwua.org' WHERE [TotalizerName] = 'ALTAMONT FIELD';