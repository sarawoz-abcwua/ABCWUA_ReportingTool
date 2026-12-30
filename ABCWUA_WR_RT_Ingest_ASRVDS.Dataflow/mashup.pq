[StagingDefinition = [Kind = "FastCopy"]]
section Section1;
shared fxUpsert = let
  fxUpsert = ( CalcTable as table, HistoryTable as table, MatchColumns as list) =>
let
  Source = Table.Combine({CalcTable, HistoryTable}),
  #"Removed duplicates" = Table.Distinct(Source, MatchColumns),
  #"Sorted rows" = Table.Sort(#"Removed duplicates", {{List.First(MatchColumns), Order.Ascending}})
in
  #"Sorted rows"
in
  fxUpsert;
shared Settings = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Table.TransformColumnTypes(Source{[Name = "Settings"]}[Data], {{"CurrentDate", type date}, {"LogDate", type date}})
in
  #"Navigation 1";
shared UploadedBy = let
  Source = Settings,
  #"Choose columns" = Table.SelectColumns(Source, {"UploadedBy"})
in
  #"Choose columns";
shared Totalizers_Dim = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation = Source{[workspaceId = WorkspaceID]}[Data],
  #"Navigation 1" = Navigation{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 2" = #"Navigation 1"{[Name = "Totalizer_Dim_Table"]}[Data]
in
  #"Navigation 2";
shared Data_ASR_KG_xlsx = let
  Source = Sql.Database("sql19cluster", "OPSABCWTP", [Query = "select#(lf)case#(lf)       when CAST(VARID AS varchar) = 91344 then 'VDSW1ITOT'#(lf)       when CAST(VARID AS varchar) = 91343 then 'ASRW1ETOT'#(lf)       when CAST(VARID AS varchar) = 91341 then 'ASRW1ITOT'#(lf)       when CAST(VARID AS varchar) = 91345 then 'ADOPSTOT'#(lf)          end#(lf)AS TagID,#(lf)DATESTAMP Date,#(lf)CURVALUE as Final_Daily_Reading#(lf)from DATATBL#(lf)where VARID in (91343, 91341, 91344, 91345)#(lf)and DATESTAMP>= DATEADD(#(lf)    MONTH, DATEDIFF(MONTH, 0,GETDATE())-12,0)#(lf)       order by TagID, Date desc"])
in
  Source;
shared ASR_VDS_Daily_Timeseries_KG = let
  Source = Data_ASR_KG_xlsx,
  #"Changed column type" = Table.TransformColumnTypes(Source, {{"Date", type date}}),
  #"Reordered columns" = Table.ReorderColumns(#"Changed column type", {"Date", "TagID", "Final_Daily_Reading"}),
  #"Renamed columns" = Table.RenameColumns(#"Reordered columns", {{"Final_Daily_Reading", "Volume (KG)"}}),
  #"Merged queries" = Table.NestedJoin(#"Renamed columns", {"TagID"}, Totalizers_Dim, {"Totalizer_ID"}, "Totalizer_Dim_Table", JoinKind.LeftOuter),
  #"Expanded Totalizer_Dim_Table" = Table.ExpandTableColumn(#"Merged queries", "Totalizer_Dim_Table", {"UID"}, {"UID"}),
  #"Removed columns" = Table.RemoveColumns(#"Expanded Totalizer_Dim_Table", {"TagID"}),
  #"Reordered columns 1" = Table.ReorderColumns(#"Removed columns", {"Date", "UID", "Volume (KG)"}),
  #"Renamed columns 1" = Table.RenameColumns(#"Reordered columns 1", {{"Volume (KG)", "Volume_KG"}}),
  #"Sorted rows" = Table.Sort(#"Renamed columns 1", {{"Date", Order.Descending}})
in
  #"Sorted rows";
shared ASR_VDS_Daily_Timeseries_KG_History = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation = Source{[workspaceId = WorkspaceID]}[Data],
  #"Navigation 1" = Navigation{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 2" = Table.TransformColumnTypes(#"Navigation 1"{[Name = "ASR_VDS_Daily_Timeseries_KG"]}[Data], {{"Date", type date}})
in
  #"Navigation 2";
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "ASR_VDS_Daily_Timeseries_KG_Merge_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "Date", DestinationColumnName = "Date"], [SourceColumnName = "UID", DestinationColumnName = "UID"], [SourceColumnName = "Volume_KG", DestinationColumnName = "Volume_KG"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared ASR_VDS_Daily_Timeseries_KG_Merge = let
  Source = fxUpsert(ASR_VDS_Daily_Timeseries_KG, ASR_VDS_Daily_Timeseries_KG_History, {"UID", "Date"})
in
  Source;
shared Data_ASR_AF_xlsx = let
  Source = Sql.Database("sql19cluster", "OPSABCWTP", [Query = "Select  DATESTAMP  Date,#(lf)case#(lf)      when CAST(VARID AS varchar) = 91118 then 'VDSW1ITOT'#(lf)      when CAST(VARID AS varchar) = 91237 then 'ASRW1ETOT'#(lf)      when CAST(VARID AS varchar) = 91117 then 'ASRW1ITOT'#(lf)      when CAST(VARID AS varchar) = 90697 then 'ADOPSTOT'#(lf)      else CAST(VARID AS varchar)#(lf)      end#(lf)AS TagID,#(lf)CAST(CURVALUE AS INT) / 325.851 --CONVERT TO ACRE FT FROM KG#(lf)as 'Acre-Feet/Day'#(lf)from DATATBL#(lf)where VARID in (91118, 91237, 91117, 90697)#(lf)and DATESTAMP>= DATEADD(#(lf)   MONTH, DATEDIFF(MONTH, 0,GETDATE())-12,0)#(lf)      order by TagID, Date desc"])
in
  Source;
shared USR2_USR4_HachWIMS = let
  Source = Data_ASR_AF_xlsx,
  #"Changed column type" = Table.TransformColumnTypes(Source, {{"Date", type date}}),
  #"Renamed columns" = Table.RenameColumns(#"Changed column type", {{"Date", "LogDate"}, {"TagID", "Totalizer_ID"}, {"Acre-Feet/Day", "Volume"}}),
  #"Reordered columns" = Table.ReorderColumns(#"Renamed columns", {"Totalizer_ID", "LogDate", "Volume"}),
  #"Sorted rows" = Table.Sort(#"Reordered columns", {{"Totalizer_ID", Order.Ascending}, {"LogDate", Order.Descending}})
in
  #"Sorted rows";
shared USR2_USR4_HachWIMS_History = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation = Source{[workspaceId = WorkspaceID]}[Data],
  #"Navigation 1" = Navigation{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 2" = Table.TransformColumnTypes(#"Navigation 1"{[Name = "USR2_USR4_HachWIMS"]}[Data], {{"LogDate", type date}})
in
  #"Navigation 2";
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "USR2_USR4_HachWIMS_Merge_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "Totalizer_ID", DestinationColumnName = "Totalizer_ID"], [SourceColumnName = "LogDate", DestinationColumnName = "LogDate"], [SourceColumnName = "Volume", DestinationColumnName = "Volume"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared USR2_USR4_HachWIMS_Merge = let
  Source = #"fxUpsert"(USR2_USR4_HachWIMS, USR2_USR4_HachWIMS_History, {"Totalizer_ID", "LogDate"})
in
  Source;
shared Totalizers = let
  Source = USR2_USR4_HachWIMS_Merge,
  #"Merged queries" = Table.NestedJoin(Source, {"Totalizer_ID"}, Totalizers_Dim, {"Totalizer_ID"}, "Totalizers_Dim", JoinKind.LeftOuter),
  #"Expanded Totalizers_Dim" = Table.ExpandTableColumn(#"Merged queries", "Totalizers_Dim", {"UID"}, {"UID"}),
  #"Reordered columns 1" = Table.ReorderColumns(#"Expanded Totalizers_Dim", {"UID", "LogDate", "Totalizer_ID", "Volume"}),
  #"Sorted rows 1" = Table.Sort(#"Reordered columns 1", {{"UID", Order.Ascending}}),
  #"Removed columns 2" = Table.RemoveColumns(#"Sorted rows 1", {"Totalizer_ID"}),
  Add_Comments_Column = Table.AddColumn(#"Removed columns 2", "Comments", each null),
  Add_ImportDate_Column = Table.AddColumn(Add_Comments_Column, "ImportDate", each Date.From(DateTime.LocalNow())),
  Add_Source_Column = Table.AddColumn(Add_ImportDate_Column, "Source", each "Hach WIMS"),
  Add_HandEntered_Column = Table.AddColumn(Add_Source_Column, "HandEntered", each "FALSE"),
  UploadedBy = UploadedBy,
  UploadedBy_Record = UploadedBy{0}[UploadedBy],
  Add_UploadedBy_Column = Table.AddColumn(Add_HandEntered_Column, "UploadedBy", each UploadedBy_Record),
  ChangeColTypes = Table.TransformColumnTypes(Add_UploadedBy_Column, {{"UploadedBy", type text}, {"HandEntered", type logical}, {"Source", type text}, {"ImportDate", type date}, {"Comments", type text}}),
  #"Sorted rows" = Table.Sort(ChangeColTypes, {{"UID", Order.Ascending}, {"LogDate", Order.Descending}})
in
    #"Sorted rows";
shared Totalizers_History = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Table.TransformColumnTypes(Source{[Name = "Totalizer_Timeseries"]}[Data], {{"LogDate", type date}, {"ImportDate", type date}})
in
  #"Navigation 1";
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "Totalizers_Merge_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "UID", DestinationColumnName = "UID"], [SourceColumnName = "LogDate", DestinationColumnName = "LogDate"], [SourceColumnName = "Volume", DestinationColumnName = "Volume"], [SourceColumnName = "Comments", DestinationColumnName = "Comments"], [SourceColumnName = "ImportDate", DestinationColumnName = "ImportDate"], [SourceColumnName = "Source", DestinationColumnName = "Source"], [SourceColumnName = "HandEntered", DestinationColumnName = "HandEntered"], [SourceColumnName = "UploadedBy", DestinationColumnName = "UploadedBy"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared Totalizers_Merge = let
  Source = #"fxUpsert"(Totalizers, Totalizers_History, {"UID", "LogDate"}),
  #"Sorted rows" = Table.Sort(Source, {{"LogDate", Order.Descending}})
in
  #"Sorted rows";
shared WorkspaceID = let
  WorkspaceID = Variable.Value("$(/**/FabricVariables_ABCWUA/WorkspaceID)")
in
  WorkspaceID;
shared SQLDatabaseID = let
  SQLDatabaseID = Variable.Value("$(/**/FabricVariables_ABCWUA/SQLDatabaseID)")
in
  SQLDatabaseID;
shared ASR_VDS_Daily_Timeseries_KG_Merge_DataDestination = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "bdcf4a59-0a55-4c35-9d8b-95ec36b5b700"]}[Data],
  Navigation_2 = Navigation_1{[sqlId = "1a7bf265-227a-4269-a0c3-763ab6017e39"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  TableNavigation = Navigation_3{[Name = "ASR_VDS_Daily_Timeseries_KG"]}[Data]
in
  TableNavigation;
shared USR2_USR4_HachWIMS_Merge_DataDestination = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "bdcf4a59-0a55-4c35-9d8b-95ec36b5b700"]}[Data],
  Navigation_2 = Navigation_1{[sqlId = "1a7bf265-227a-4269-a0c3-763ab6017e39"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  TableNavigation = Navigation_3{[Name = "USR2_USR4_HachWIMS"]}[Data]
in
  TableNavigation;
shared Totalizers_Merge_DataDestination = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "bdcf4a59-0a55-4c35-9d8b-95ec36b5b700"]}[Data],
  Navigation_2 = Navigation_1{[sqlId = "1a7bf265-227a-4269-a0c3-763ab6017e39"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  TableNavigation = Navigation_3{[Name = "Totalizer_Timeseries"]}[Data]
in
  TableNavigation;
