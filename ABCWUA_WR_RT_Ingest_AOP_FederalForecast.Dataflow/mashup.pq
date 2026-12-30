[StagingDefinition = [Kind = "FastCopy"]]
section Section1;
[Description = "Target SharePoint Site"]
shared Site = let
  Site = Variable.Value("$(/**/FabricVariables_ABCWUA/Site)")
in
  Site;
shared FolderPath = let
  FolderPath = Site & Root & "AOP/Federal Forecast"
in
  FolderPath;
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
shared LogDate = let
  Source = Settings,
  #"Choose columns" = Table.SelectColumns(Source, {"LogDate"})
in
  #"Choose columns";
shared UploadedBy = let
  Source = Settings,
  #"Choose columns" = Table.SelectColumns(Source, {"UploadedBy"})
in
  #"Choose columns";
shared FederalForecast_Filename = let
  Source = "AOPForPowerBI_"&Number.ToText(Date.Year(Table.FirstValue(LogDate)))&".xlsx",
  #"Converted to table" = #table(1, {{Source}}),
  #"Renamed columns" = Table.RenameColumns(#"Converted to table", {{"Column1", "Cond4_CentralForecast"}}),
  #"Changed column type" = Table.TransformColumnTypes(#"Renamed columns", {{"Cond4_CentralForecast", type text}})
in
    #"Changed column type";
shared FederalForecast_File = let
    // Load the filename from the Settings table
    CentralForecast_Filename = FederalForecast_Filename,

    // Load files from SharePoint
    SourceSharePoint = SharePoint.Files(Site, [ApiVersion = 15]),

    // Filter the files in SharePoint to only include those in the specified folder
    FilterFolder = Table.SelectRows(SourceSharePoint, each Text.StartsWith([Folder Path], FolderPath)),

    // Merge Settings data with SharePoint data based on the filename (want to match filenames)
    MergedQueries = Table.NestedJoin(CentralForecast_Filename, {"Cond4_CentralForecast"}, FilterFolder, {"Name"}, "MatchedFiles", JoinKind.Inner),

    // Expand the matched files to get the details (Expand the matched filename)
    ExpandedFiles = Table.ExpandTableColumn(MergedQueries, "MatchedFiles", {"Name", "Folder Path", "Date modified", "Content"}),

    // Extract data from the workbook sheets
    ExtractedData = Table.AddColumn(ExpandedFiles, "TableContent", each Excel.Workbook([Content], null, true)),
  Buffer = Table.Buffer(ExtractedData)
in
    Buffer;
shared FederalForecast_50 = let
    Source = FederalForecast_File,
    NavigationCombined = Source{0}[TableContent]{[Item = "50", Kind = "Sheet"]}[Data],
  #"Promoted headers" = Table.PromoteHeaders(NavigationCombined, [PromoteAllScalars = true]),
  #"Renamed columns" = Table.RenameColumns(#"Promoted headers", {{"Column1", "Date"}}),
  #"Select Timeseries" = Table.SelectColumns(#"Renamed columns", {"Date", "Abiquiu.Inflow", "Abiquiu.Outflow", "Abiquiu.Storage", "Central.Gage Outflow"}),
  #"Renamed columns 1" = Table.RenameColumns(#"Select Timeseries", {{"Abiquiu.Inflow", "Abiquiu_Inflow_50"}, {"Abiquiu.Outflow", "Abiquiu_Outflow_50"}, {"Abiquiu.Storage", "Abiquiu_Storage_50"}, {"Central.Gage Outflow", "Central_Outflow_50"}}),
  #"Changed column type" = Table.TransformColumnTypes(#"Renamed columns 1", {{"Date", type date}, {"Abiquiu_Inflow_50", type number}, {"Abiquiu_Outflow_50", type number}, {"Abiquiu_Storage_50", type number}, {"Central_Outflow_50", type number}})
in
    #"Changed column type";
shared FederalForecast = let
    Source = FederalForecast_50,
    FilterSelectedYear = Table.SelectRows(Source, each Date.Year([Date]) = Settings{0}[Year]),
  Year_AOP = Table.TransformColumnTypes(Table.AddColumn(FilterSelectedYear, "Year_AOP", each Date.Year(Table.FirstValue(LogDate))), {{"Year_AOP", Int64.Type}}),
  #"Unpivoted other columns" = Table.UnpivotOtherColumns(Year_AOP, {"Date", "Year_AOP"}, "Tag", "Value")
in
    #"Unpivoted other columns";
shared FederalForecast_History = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Table.TransformColumnTypes(Source{[Name = "AOP_FederalForecast"]}[Data], {{"Date", type date}})
in
  #"Navigation 1";
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "FederalForecast_Merge_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "Year_AOP", DestinationColumnName = "Year_AOP"], [SourceColumnName = "Date", DestinationColumnName = "Date"], [SourceColumnName = "Tag", DestinationColumnName = "Tag"], [SourceColumnName = "Value", DestinationColumnName = "Value"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared FederalForecast_Merge = let
  Source = fxUpsert(FederalForecast,FederalForecast_History,{"Date","Year_AOP","Tag"}),
  #"Changed column type" = Table.TransformColumnTypes(Source, {{"Year_AOP", Int64.Type}})
in
  #"Changed column type";
shared WorkspaceID = let
  WorkspaceID = Variable.Value("$(/**/FabricVariables_ABCWUA/WorkspaceID)")
in
  WorkspaceID;
shared WarehouseID = let
  WarehouseID = Variable.Value("$(/**/FabricVariables_ABCWUA/WarehouseID)")
in
  WarehouseID;
shared SQLDatabaseID = let
  SQLDatabaseID = Variable.Value("$(/**/FabricVariables_ABCWUA/SQLDatabaseID)")
in
  SQLDatabaseID;
shared Root = let
  Root = Variable.Value("$(/**/FabricVariables_ABCWUA/Root)")
in
  Root;
shared FederalForecast_Merge_DataDestination = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "bdcf4a59-0a55-4c35-9d8b-95ec36b5b700"]}[Data],
  Navigation_2 = Navigation_1{[sqlId = "1a7bf265-227a-4269-a0c3-763ab6017e39"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  TableNavigation = Navigation_3{[Name = "AOP_FederalForecast"]}[Data]
in
  TableNavigation;
