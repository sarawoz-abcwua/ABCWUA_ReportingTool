[StagingDefinition = [Kind = "FastCopy"]]
section Section1;
[Description = "Target SharePoint Site"]
shared Site = let
  Site = Variable.Value("$(/**/FabricVariables_ABCWUA/Site)")
in
  Site;
shared FolderPath = let
  FolderPath = Site & Root & "AOP/Final Accounting Model/"
in
  FolderPath;
shared SheetName = let
  SheetName = "Output" meta [IsParameterQuery = true, IsParameterQueryRequired = true, Type = type text]
in
  SheetName;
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
shared Filename = let
    // Load the data source
    Source = "URGWOM_FinalAccounting_"&Number.ToText(Date.Year(Settings{0}[LogDate]))&".xlsx",
  #"Converted to table" = #table(1, {{Source}}),
  #"Renamed columns" = Table.RenameColumns(#"Converted to table", {{"Column1", "Filename"}}),
  #"Changed column type" = Table.TransformColumnTypes(#"Renamed columns", {{"Filename", type text}})
in
    #"Changed column type";
shared Import = let
    // Load the filename from the Settings table
    LoadFilename = Filename,

    // Load files from SharePoint
    LoadSharePointFiles = SharePoint.Files(Site, [ApiVersion = 15]),
    FilterSharePointFiles = Table.SelectRows(LoadSharePointFiles, each Text.StartsWith([Folder Path], FolderPath)),

    // Merge Settings data with SharePoint data based on the filename (want to match filenames)
    MergeSettingsWithSharePoint = Table.NestedJoin(LoadFilename, {"Filename"}, FilterSharePointFiles, {"Name"}, "MatchedFiles", JoinKind.Inner),

    // Expand the matched files to get the details (Expand the matched filename)
    ExpandMatchedFiles = Table.ExpandTableColumn(MergeSettingsWithSharePoint, "MatchedFiles", {"Name", "Folder Path", "Date modified", "Content"}),

    // Extract data from the workbook sheets
    ExtractWorkbookData = Table.AddColumn(ExpandMatchedFiles, "TableContent", each Excel.Workbook([Content], null, true)),

    // Combine navigation steps: Extract the relevant sheet "Totalizers"
    CombineNavigationSteps = ExtractWorkbookData{0}[TableContent]{[Item = SheetName, Kind = "Sheet"]}[Data],

    // Promote the first row to headers
    PromoteHeaders = Table.PromoteHeaders(CombineNavigationSteps, [PromoteAllScalars = true]),

    // Dynamically rename the first column to "LogDate"
    FirstColumnName = Table.ColumnNames(PromoteHeaders){0},
    RenameFirstColumn = Table.RenameColumns(PromoteHeaders, {{FirstColumnName, "LogDate"}}),

    // Identify all numeric columns (excluding "LogDate")
    OtherColumns = List.RemoveFirstN(Table.ColumnNames(RenameFirstColumn), 1),

    // Replace "NaN" (text) with null in all numeric columns before type conversion
    ReplaceNaNValues = Table.ReplaceValue(RenameFirstColumn, "NaN", null, Replacer.ReplaceValue, OtherColumns),

    // Change LogDate to date format
    EnsureLogDateFormat = Table.TransformColumnTypes(ReplaceNaNValues, {{"LogDate", type date}}),

    // Convert numeric columns to number type
    ChangeColumnTypes = Table.TransformColumnTypes(EnsureLogDateFormat, List.Transform(OtherColumns, each {_, type number}))

in
    ChangeColumnTypes;
shared AOP_FinalAccountingModel = let
  Source = Import,
  #"Choose columns" = Table.SelectColumns(Source, {"LogDate", "Heron.Storage", "Abiquiu^Albuquerque.Gain Loss", "ElephantButte^Albuquerque.Gain Loss", "Abiquiu^Albuquerque.Storage", "ElephantButte^Albuquerque.Storage", "ElVado^Albuquerque.Storage", "Heron^Albuquerque.Storage"}),
  #"Unpivoted other columns" = Table.UnpivotOtherColumns(#"Choose columns", {"LogDate"}, "Tag", "Value"),
  #"Renamed columns" = Table.RenameColumns(#"Unpivoted other columns", {{"LogDate", "Date"}})
in
  #"Renamed columns";
shared AOP_FinalAccountingModel_History = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  Navigation = Table.TransformColumnTypes(Source{[Name = "AOP_FinalAccountingModel"]}[Data], {{"Date", type date}})
in
  Navigation;
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "AOP_FinalAccountingModel_Merge_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "Date", DestinationColumnName = "Date"], [SourceColumnName = "Tag", DestinationColumnName = "Tag"], [SourceColumnName = "Value", DestinationColumnName = "Value"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared AOP_FinalAccountingModel_Merge = let
  Source = fxUpsert(AOP_FinalAccountingModel,AOP_FinalAccountingModel_History,{"Date", "Tag"})
in
  Source;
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
shared AOP_FinalAccountingModel_Merge_DataDestination = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "bdcf4a59-0a55-4c35-9d8b-95ec36b5b700"]}[Data],
  Navigation_2 = Navigation_1{[sqlId = "1a7bf265-227a-4269-a0c3-763ab6017e39"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  TableNavigation = Navigation_3{[Name = "AOP_FinalAccountingModel"]}[Data]
in
  TableNavigation;
