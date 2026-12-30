[StagingDefinition = [Kind = "FastCopy"]]
section Section1;
[Description = "Target SharePoint Site"]
shared Site = let
  Site = Variable.Value("$(/**/FabricVariables_ABCWUA/Site)")
in
  Site;
shared FolderPath = let
  FolderPath = Site & Root & "AOP/CSD_Billing"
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
shared AOP_Demand_Dim = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Source{[Name = "AOP_Demand_Dim"]}[Data]
in
  #"Navigation 1";
shared AOP_Demand_Data = let
    // Step 1: Load source data with volumes in KG (will need conversion to Acre Feet later)
    Source = BillingData_Demands,
    
    // Step 2: Unpivot all columns except "Customer Class" to transform data from wide to long format
    UnpivotedMonthColumns = Table.UnpivotOtherColumns(Source, {"Customer Class"}, "Attribute", "Value"),
    
    // Step 3: Rename the unpivoted columns to more meaningful names
    RenamedMonthAndVolume = Table.RenameColumns(UnpivotedMonthColumns, {
        {"Attribute", "Month"}, 
        {"Value", "Volume"}
    }),
    
    // Step 4: Retrieve the selected year from Settings table (first row)
    SelectedYear = Settings{0}[Year] - 1,
    
    // Step 5: Add Year column with the value from Settings as a whole number
    AddedYearColumn = Table.AddColumn(
        RenamedMonthAndVolume, 
        "Year", 
        each SelectedYear, 
        Int64.Type
    ),
    
    // Step 6: Add Day column with a constant value of 15 (mid-month)
    AddedDayColumn = Table.AddColumn(
        AddedYearColumn, 
        "Day", 
        each 15, 
        Int64.Type
    ),
    
    // Step 7: Create a reference table mapping month names to their numeric values
    MonthNameToNumberMap = #table(
        {"MonthName", "MonthNumber"},
        {
            {"January", 1}, {"February", 2}, {"March", 3}, {"April", 4},
            {"May", 5}, {"June", 6}, {"July", 7}, {"August", 8},
            {"September", 9}, {"October", 10}, {"November", 11}, {"December", 12}
        }
    ),
    
    // Simplified Month Number Mapping
    AddedMonthNumberColumn = Table.AddColumn(
        AddedDayColumn, 
        "MonthNumber", 
        each 
            if [Month] = "January" then "01"
            else if [Month] = "February" then "02"
            else if [Month] = "March" then "03"
            else if [Month] = "April" then "04"
            else if [Month] = "May" then "05"
            else if [Month] = "June" then "06"
            else if [Month] = "July" then "07"
            else if [Month] = "August" then "08"
            else if [Month] = "September" then "09"
            else if [Month] = "October" then "10"
            else if [Month] = "November" then "11"
            else if [Month] = "December" then "12"
            else error "Invalid month: " & [Month],
        type text
    ),
    
    // Step: Create Date column
    AddedDateColumn = Table.AddColumn(
        AddedMonthNumberColumn, 
        "LogDate", 
        each Date.FromText(
            Text.PadStart(Text.From([MonthNumber]), 2, "0") & "-" & 
            Text.PadStart(Text.From([Day]), 2, "0") & "-" & 
            Text.From([Year])
        ),
        type date
    ),
  RemoveCols = Table.RemoveColumns(AddedDateColumn, {"MonthNumber", "Day", "Year", "Month"}),
  ReorderCols = Table.ReorderColumns(RemoveCols, {"LogDate", "Customer Class", "Volume"}),
  #"Merged queries" = Table.NestedJoin(ReorderCols, {"Customer Class"}, AOP_Demand_Dim, {"ClassName"}, "AOP_Demands_Dim", JoinKind.LeftOuter),
  #"Expanded AOP_Demands_Dim" = Table.ExpandTableColumn(#"Merged queries", "AOP_Demands_Dim", {"ClassID"}, {"ClassID"}),
  ReorderCols2 = Table.ReorderColumns(#"Expanded AOP_Demands_Dim", {"ClassID", "LogDate", "Customer Class", "Volume"}),
  RemoveClassNameCol = Table.RemoveColumns(ReorderCols2, {"Customer Class"}),
  Convert_KG_to_AcreFeet = Table.TransformColumns(RemoveClassNameCol, {{"Volume", each _ * 1000 * 3.06889e-6, type number}}),
  Add_ImportDate_Column = Table.AddColumn(Convert_KG_to_AcreFeet, "ImportDate", each Date.From(DateTime.LocalNow()), type date),
  AOP_Filename = BillingData_Filename,
  TotalizerFilename_Record = AOP_Filename{0}[AOP_Demands_Ingest_Filename],
  Add_Source_Column = Table.AddColumn(Add_ImportDate_Column, "Source", each TotalizerFilename_Record, type text),
  Add_HandEntered_Column = Table.AddColumn(Add_Source_Column, "Comments", each null, type text),
  UploadedBy = UploadedBy,
  UploadedBy_Record = UploadedBy{0}[UploadedBy],
  Add_UploadedBy_Column = Table.AddColumn(Add_HandEntered_Column, "UploadedBy", each UploadedBy_Record, type text),
  Reorder_Cols = Table.ReorderColumns(Add_UploadedBy_Column, {"ClassID", "LogDate", "Volume", "Comments", "ImportDate", "Source", "UploadedBy"})
in
    Reorder_Cols;
shared AOP_Demand_Data_History = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Table.TransformColumnTypes(Source{[Name = "AOP_Demand_Data"]}[Data], {{"LogDate", type date}, {"ImportDate", type date}})
in
  #"Navigation 1";
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "AOP_Demand_Data_Merge_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "ClassID", DestinationColumnName = "ClassID"], [SourceColumnName = "LogDate", DestinationColumnName = "LogDate"], [SourceColumnName = "Volume", DestinationColumnName = "Volume"], [SourceColumnName = "Comments", DestinationColumnName = "Comments"], [SourceColumnName = "ImportDate", DestinationColumnName = "ImportDate"], [SourceColumnName = "Source", DestinationColumnName = "Source"], [SourceColumnName = "UploadedBy", DestinationColumnName = "UploadedBy"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared AOP_Demand_Data_Merge = let
  MergeAOPDemands = fxUpsert(AOP_Demand_Data,AOP_Demand_Data_History,{"ClassID", "LogDate"}),
  #"Sorted rows" = Table.Sort(MergeAOPDemands, {{"LogDate", Order.Descending}, {"ClassID", Order.Ascending}})
in
  #"Sorted rows";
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
shared BillingData_Filename = let
    // Load the data source
    Source = "CSD End of year Billing Report_"&Number.ToText(Date.Year(Table.FirstValue(LogDate)) - 1)&".xlsx",
  #"Converted to table" = #table(1, {{Source}}),
  #"Renamed columns" = Table.RenameColumns(#"Converted to table", {{"Column1", "AOP_Demands_Ingest_Filename"}})
in
    #"Renamed columns";
shared BillingData_File = let
    // Load the filename from the Settings table
    AOP_Filename = BillingData_Filename,

    // Load files from SharePoint
    SourceSharePoint = SharePoint.Files(Site, [ApiVersion = 15]),

    // Filter the files in SharePoint to only include those in the specified folder
    FilterAOPFolder = Table.SelectRows(SourceSharePoint, each Text.StartsWith([Folder Path], FolderPath)),

    // Merge Settings data with SharePoint data based on the filename (want to match filenames)
    MergedQueries = Table.NestedJoin(AOP_Filename, {"AOP_Demands_Ingest_Filename"}, FilterAOPFolder, {"Name"}, "MatchedFiles", JoinKind.Inner),

    // Expand the matched files to get the details (Expand the matched filename)
    ExpandedFiles = Table.ExpandTableColumn(MergedQueries, "MatchedFiles", {"Name", "Folder Path", "Date modified", "Content"}),

    // Extract data from the workbook sheets
    ExtractedData = Table.AddColumn(ExpandedFiles, "TableContent", each Excel.Workbook([Content], null, true))

in
    ExtractedData;
shared BillingData_Demands = let
    // Load the filename from the Settings table
    Source = BillingData_File,

    // Combine navigation steps: Extract the relevant sheet "Totalizers"
    NavigationCombined = Source{0}[TableContent]{[Item = "Conservation", Kind = "Sheet"]}[Data],

    // Remove columns beyond column 9
    RemovedColumns = Table.RemoveColumns(NavigationCombined, List.Skip(Table.ColumnNames(NavigationCombined), 13)),
  #"Removed top rows" = Table.Skip(RemovedColumns, 16),
  #"Removed bottom rows" = Table.FirstN(#"Removed top rows", 7),
  #"Promoted headers" = Table.PromoteHeaders(#"Removed bottom rows", [PromoteAllScalars = true]),
  #"Changed column type" = Table.TransformColumnTypes(#"Promoted headers", {{"Customer Class", type text}, {"January", type number}, {"February", type number}, {"March", type number}, {"April", type number}, {"May", type number}, {"June", type number}, {"July", type number}, {"August", type number}, {"September", type number}, {"October", type number}, {"November", type number}, {"December", type number}})

in
    #"Changed column type";
shared AOP_Accounts = let
    // Load the filename from the Settings table
    Source = BillingData_File,

    // Combine navigation steps: Extract the relevant sheet "Totalizers"
    NavigationCombined = Source{0}[TableContent]{[Item = "Conservation", Kind = "Sheet"]}[Data],
  #"Removed top rows" = Table.Skip(NavigationCombined, 4),
  #"Promoted headers" = Table.PromoteHeaders(#"Removed top rows", [PromoteAllScalars = true]),
  #"Kept top rows" = Table.FirstN(#"Promoted headers", 8),
  #"Filtered rows" = Table.SelectRows(#"Kept top rows", each ([Customer Class] = "Total")),
  #"Removed other columns" = Table.SelectColumns(#"Filtered rows", {"December"}),
  #"Renamed columns" = Table.RenameColumns(#"Removed other columns", {{"December", "TotalAccounts"}}),
  #"Changed column type" = Table.TransformColumnTypes(#"Renamed columns", {{"TotalAccounts", type number}}),
  #"Added custom" = Table.TransformColumnTypes(Table.AddColumn(#"Changed column type", "Year", each Date.Year(Table.FirstValue(LogDate))-1), {{"Year", Int64.Type}})

in
    #"Added custom";
shared AOP_Accounts_History = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Source{[Name = "AOP_Accounts"]}[Data]
in
  #"Navigation 1";
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "AOP_Accounts_Merge_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "Year", DestinationColumnName = "Year"], [SourceColumnName = "TotalAccounts", DestinationColumnName = "TotalAccounts"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared AOP_Accounts_Merge = let
  MergeAOPDemands = fxUpsert(AOP_Accounts,AOP_Accounts_History,{"Year"}),
  #"Changed column type" = Table.TransformColumnTypes(MergeAOPDemands, {{"Year", Int64.Type}})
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
shared AOP_Accounts_Merge_DataDestination = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "bdcf4a59-0a55-4c35-9d8b-95ec36b5b700"]}[Data],
  Navigation_2 = Navigation_1{[sqlId = "1a7bf265-227a-4269-a0c3-763ab6017e39"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  TableNavigation = Navigation_3{[Name = "AOP_Accounts"]}[Data]
in
  TableNavigation;
shared AOP_Demand_Data_Merge_DataDestination = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "bdcf4a59-0a55-4c35-9d8b-95ec36b5b700"]}[Data],
  Navigation_2 = Navigation_1{[sqlId = "1a7bf265-227a-4269-a0c3-763ab6017e39"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  TableNavigation = Navigation_3{[Name = "AOP_Demand_Data"]}[Data]
in
  TableNavigation;
