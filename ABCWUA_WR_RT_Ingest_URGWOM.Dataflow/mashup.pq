[StagingDefinition = [Kind = "FastCopy"]]
section Section1;
shared Month = let
  Month = "July" meta [IsParameterQuery = true, IsParameterQueryRequired = true, Type = type any]
in
  Month;
shared Day = let
  Day = 15 meta [IsParameterQuery = true, IsParameterQueryRequired = true, Type = type any]
in
  Day;
shared Year = let
  Year = 2024 meta [IsParameterQuery = true, IsParameterQueryRequired = true, Type = type any]
in
  Year;
[Description = "Target SharePoint Site"]
shared Site = let
  Site = Variable.Value("$(/**/FabricVariables_ABCWUA/Site)")
in
  Site;
shared FolderPath = let
  FolderPath = Site & Root & "URGWOM/DMI_Export/"
in
  FolderPath;
shared SheetName = let
  SheetName = "Output" meta [IsParameterQuery = true, IsParameterQueryRequired = true, Type = type text]
in
  SheetName;
[Description = "Description of how to use at the following link:#(lf)https://www.youtube.com/watch?v=ShnWkb6e0jE"]
shared fxRunningTotal = let
  fxRunningTotal = ( RTColumnName as text, MyTable as table, ValueColumn as text) =>
let
    Source = MyTable,
    BuffValues = List.Buffer( Table.Column( MyTable, ValueColumn ) ),
    RunningTotal = 
      List.Generate ( 
        () => [ RT = BuffValues{0}, RowIndex = 0 ],
        each  [RowIndex] < List.Count(BuffValues),
        each  [ RT = List.Sum( { [RT] , BuffValues{[RowIndex] + 1} } ),
                RowIndex = [RowIndex] + 1 ],
        each  [RT] ),
    #"Combined Table + RT" = 
      Table.FromColumns( 
        Table.ToColumns( MyTable )   
           & { Value.ReplaceType( RunningTotal, type {Int64.Type} ) } , 
        Table.ColumnNames( MyTable ) & { RTColumnName } )
in
    #"Combined Table + RT"
in
  fxRunningTotal;
shared #"fxRunningTotal Documentation" = let
  #"fxRunningTotal Documentation" = "https://www.youtube.com/watch?v=ShnWkb6e0jE" meta [IsParameterQuery = true, IsParameterQueryRequired = false, Type = type text]
in
  #"fxRunningTotal Documentation";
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
shared DataSourceStatusLog = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  Navigation = Table.TransformColumnTypes(Source{[Name = "DataSourceStatusLog"]}[Data], {{"LogDate", type date}})
in
  Navigation;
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
shared URGWOM_Filename = let
    // Load the data source
    Source = DataSourceStatusLog,
    
    // Select necessary columns
    ChooseCols = Table.SelectColumns(Source, {"DataSourceID", "DataSourceFilename", "LogDate"}),
    
    // Filter for records with DataSourceID of 4
    FilterURGWOM = Table.SelectRows(ChooseCols, each ([DataSourceID] = 8)),
    
    // Retrieve the single date from LogDate table
    LogDate_Selected = LogDate[LogDate]{0}, // Extracts the first value from the Date column in LogDate table
    
    // Filter for rows where LogDate matches LogDate_Selected
    FilteredRows = Table.SelectRows(FilterURGWOM, each [LogDate] = LogDate_Selected),
  #"Choose columns" = Table.SelectColumns(FilteredRows, {"DataSourceFilename"}),
  #"Renamed columns" = Table.RenameColumns(#"Choose columns", {{"DataSourceFilename", "URGWOM_Ingest_Filename"}})
in
    #"Renamed columns";
shared URGWOM_Dim = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  Navigation_URGWOM_Dim = Source{[Name = "URGWOM_Dim"]}[Data],
  #"Sorted rows" = Table.Sort(Navigation_URGWOM_Dim, {{"ResTransIndex", Order.Ascending}})
in
  #"Sorted rows";
[Description = "TODO: If UID is 44 or 90, then convert gallons to acre-feet"]
shared URGWOM_Timeseries_History = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  Navigate_URGWOM_Res_Hist = Table.TransformColumnTypes(Source{[Name = "URGWOM_Timeseries"]}[Data], {{"LogDate", type date}, {"ImportDate", type date}}),
  Remove_UID_Null = Table.SelectRows(Navigate_URGWOM_Res_Hist, each ([ResTransIndex] <> null)),
  #"Sorted rows" = Table.Sort(Remove_UID_Null, {{"ResTransIndex", Order.Ascending}, {"LogDate", Order.Descending}})
in
  #"Sorted rows";
shared URGWOM_Timeseries_Import = let
    // Load the filename from the Settings table
    LoadFilename = URGWOM_Filename,

    // Load files from SharePoint
    LoadSharePointFiles = SharePoint.Files(Site, [ApiVersion = 15]),
    FilterSharePointFiles = Table.SelectRows(LoadSharePointFiles, each Text.StartsWith([Folder Path], FolderPath)),

    // Merge Settings data with SharePoint data based on the filename (want to match filenames)
    MergeSettingsWithSharePoint = Table.NestedJoin(LoadFilename, {"URGWOM_Ingest_Filename"}, FilterSharePointFiles, {"Name"}, "MatchedFiles", JoinKind.Inner),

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
shared URGWOM_Timeseries = let
    Source = URGWOM_Timeseries_Import,
    RemoveNullDates = Table.SelectRows(Source, each ([LogDate] <> null)),
    Totalizer_LogDate = LogDate,
    UnpivotCols = Table.UnpivotOtherColumns(RemoveNullDates, {"LogDate"}, "Attribute", "Value"),
  #"Extracted text before delimiter" = Table.TransformColumns(UnpivotCols, {{"Attribute", each Text.BeforeDelimiter(_, " (", 0), type text}}),
    #"Merged queries" = Table.NestedJoin(#"Extracted text before delimiter", {"Attribute"}, URGWOM_Dim, {"RiverWareItems"}, "URGWOM_Reservoir_Dim", JoinKind.LeftOuter),
    Expand_URGWOM_Reservoir_Dim = Table.ExpandTableColumn(#"Merged queries", "URGWOM_Reservoir_Dim", {"ResTransIndex"}, {"ResTransIndex"}),
    Filter_Timeseries_without_Dim_Match = Table.SelectRows(Expand_URGWOM_Reservoir_Dim, each ([ResTransIndex] <> null)),
    SlotMismatch_DEBUG = Table.SelectRows(Expand_URGWOM_Reservoir_Dim, each ([ResTransIndex] = null)),
    #"Reordered columns" = Table.ReorderColumns(Filter_Timeseries_without_Dim_Match, {"ResTransIndex", "LogDate", "Attribute", "Value"}),
    #"Renamed columns" = Table.RenameColumns(#"Reordered columns", {{"Value", "Volume"}}),
  #"Changed column type" = Table.TransformColumnTypes(#"Renamed columns", {{"ResTransIndex", Int64.Type}}),
    Agreement = Table.AddColumn(#"Changed column type", "Agreement", each "", type text),
    Notes = Table.AddColumn(Agreement, "Notes", each "", type text),
    OLD_Type = Table.AddColumn(Notes, "OLD_Type", each "", type text),
    SourceCol = Table.AddColumn(OLD_Type, "Source", each "", type text),
    ImportDate = Table.AddColumn(SourceCol, "ImportDate", each DateTime.Date(DateTime.LocalNow()), type date),
    Get_UploadedBy = Table.First(Settings)[UploadedBy],
    UploadedBy = Table.AddColumn(ImportDate, "UploadedBy", each Get_UploadedBy, type text),
    #"Sorted rows" = Table.Sort(UploadedBy, {{"ResTransIndex", Order.Ascending}})
in
    #"Sorted rows";
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "URGWOM_Timeseries_Merge_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "ResTransIndex", DestinationColumnName = "ResTransIndex"], [SourceColumnName = "LogDate", DestinationColumnName = "LogDate"], [SourceColumnName = "Volume", DestinationColumnName = "Volume"], [SourceColumnName = "Agreement", DestinationColumnName = "Agreement"], [SourceColumnName = "Notes", DestinationColumnName = "Notes"], [SourceColumnName = "OLD_Type", DestinationColumnName = "OLD_Type"], [SourceColumnName = "Source", DestinationColumnName = "Source"], [SourceColumnName = "ImportDate", DestinationColumnName = "ImportDate"], [SourceColumnName = "UploadedBy", DestinationColumnName = "UploadedBy"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared URGWOM_Timeseries_Merge = let
  Source = fxUpsert(URGWOM_Timeseries,URGWOM_Timeseries_History,{"ResTransIndex", "LogDate"}),
  SortRows = Table.Sort(Source, {{"LogDate", Order.Descending}})
in
  SortRows;
shared WorkspaceID = let
  WorkspaceID = Variable.Value("$(/**/FabricVariables_ABCWUA/WorkspaceID)")
in
  WorkspaceID;
shared SQLDatabaseID = let
  SQLDatabaseID = Variable.Value("$(/**/FabricVariables_ABCWUA/SQLDatabaseID)")
in
  SQLDatabaseID;
shared Root = let
  Root = Variable.Value("$(/**/FabricVariables_ABCWUA/Root)")
in
  Root;
shared URGWOM_Timeseries_Merge_DataDestination = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "bdcf4a59-0a55-4c35-9d8b-95ec36b5b700"]}[Data],
  Navigation_2 = Navigation_1{[sqlId = "1a7bf265-227a-4269-a0c3-763ab6017e39"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  TableNavigation = Navigation_3{[Name = "URGWOM_Timeseries"]}[Data]
in
  TableNavigation;
