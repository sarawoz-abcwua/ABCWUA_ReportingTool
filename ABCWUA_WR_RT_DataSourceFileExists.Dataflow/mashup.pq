[StagingDefinition = [Kind = "FastCopy"]]
section Section1;
[Description = "Target SharePoint Site"]
shared Site = let
  Site = Variable.Value("$(/**/FabricVariables_ABCWUA/Site)")
in
  Site;
shared Root = let
  Root = Variable.Value("$(/**/FabricVariables_ABCWUA/Root)")
in
  Root;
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
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = WorkspaceID]}[Data],
  Navigation_2 = Navigation_1{[sqlId = SQLDatabaseID]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Navigation_3{[Name = "Settings"]}[Data]
in
  #"Navigation 1";
shared LogDate = let
  Source = Settings,
  #"Choose columns" = Table.SelectColumns(Source, {"LogDate"})
in
  #"Choose columns";
shared Files_NWSA = let
    // Load data from SharePoint
    SourceSharePoint = SharePoint.Files(Site, [ApiVersion = 15]),

    // Filter to the NWSA data sources folder
    FilterNWSADataSources = Table.SelectRows(SourceSharePoint, each ([Folder Path] = Site & Root & "NWSA/")),

    // Keep only necessary columns
    KeepFilenameCols = Table.RemoveColumns(FilterNWSADataSources, {"Content", "Extension", "Date accessed", "Date modified", "Date created", "Attributes", "Folder Path"}),

    // Rename columns
    RenameCols = Table.RenameColumns(KeepFilenameCols, {{"Name", "DataSourceFilename"}}),

    // Add DataSourceID column
    Add_DataSourceID_Col = Table.AddColumn(RenameCols, "DataSourceID", each 4, Int64.Type),

    // Add LogDate column
    Add_LogDate_Col = Table.AddColumn(Add_DataSourceID_Col, "LogDate", each 
        let
            Filename = [DataSourceFilename],
            MonthYear = Text.AfterDelimiter(Filename, "NWSA "),         // Extracts "July 2024.xlsx"
            MonthText = Text.BeforeDelimiter(MonthYear, " "),           // Extracts "July"
            YearText = Text.Middle(MonthYear, Text.Length(MonthText) + 1, 4), // Extracts "2024"
            MonthNumber = 
                if MonthText = "January" then "01" else
                if MonthText = "February" then "02" else
                if MonthText = "March" then "03" else
                if MonthText = "April" then "04" else
                if MonthText = "May" then "05" else
                if MonthText = "June" then "06" else
                if MonthText = "July" then "07" else
                if MonthText = "August" then "08" else
                if MonthText = "September" then "09" else
                if MonthText = "October" then "10" else
                if MonthText = "November" then "11" else
                if MonthText = "December" then "12" else null,
            LogDate = Date.FromText(YearText & "-" & MonthNumber & "-15") // Set to 15th of the month
        in
            LogDate
    ),

    // Convert LogDate to date type if needed
    ChangeLogDateType = Table.TransformColumnTypes(Add_LogDate_Col, {{"LogDate", type date}}),

    // Add DataSourceSheetname column based on LogDate, with uppercase month name
    Add_SheetName_Col = Table.AddColumn(ChangeLogDateType, "DataSourceSheetname", each 
        let
            LogMonth = Text.Upper(Date.MonthName([LogDate])),
            LogYear = Date.Year([LogDate])
        in
            LogMonth & " " & Text.From(LogYear)  // Format as "MONTH YEAR"
    ),
  #"Changed column type" = Table.TransformColumnTypes(Add_SheetName_Col, {{"DataSourceSheetname", type text}}),

    // Add other columns as needed
    Add_FileExists = Table.AddColumn(#"Changed column type", "FileExists", each 1, Int64.Type),
    Add_ImportStatus = Table.AddColumn(Add_FileExists, "ImportStatus", each null, Int64.Type),

    // Reorder columns
    ReorderCols = Table.ReorderColumns(Add_ImportStatus, {"DataSourceID", "DataSourceFilename", "DataSourceSheetname", "LogDate", "FileExists", "ImportStatus"})
in
    ReorderCols;
shared Files_MAS_ExpectedSpreadsheetCount = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = WorkspaceID]}[Data],
  Navigation_2 = Navigation_1{[sqlId = SQLDatabaseID]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Navigation_3{[Name = "MAS_Totalizers"]}[Data],
  #"Filtered rows" = Table.SelectRows(#"Navigation 1", each ([ImportMethod] = "Spreadsheet")),
  #"Calculated distinct count" = List.NonNullCount(List.Distinct(#"Filtered rows"[UID])),
  #"Converted to table" = #table(1, {{#"Calculated distinct count"}}),
  #"Renamed columns" = Table.RenameColumns(#"Converted to table", {{"Column1", "ExpectedCount"}}),
  #"Changed column type" = Table.TransformColumnTypes(#"Renamed columns", {{"ExpectedCount", Int64.Type}})
in
  #"Changed column type";
shared Files_MAS = let
   SourceSharePoint = SharePoint.Files(Site, [ApiVersion = 15]),
   FilterMASDataSources = Table.SelectRows(SourceSharePoint, each ([Folder Path] = Site & Root & "MAS/Application/2_File_from_External_User/")),
  #"Removed other columns" = Table.SelectColumns(FilterMASDataSources, {"Name"}),
  #"Duplicated column" = Table.DuplicateColumn(#"Removed other columns", "Name", "Name - Copy"),
  #"Extracted text before delimiter" = Table.TransformColumns(#"Duplicated column", {{"Name - Copy", each Text.AfterDelimiter(_, "_", {0, RelativePosition.FromEnd}), type text}}),
  #"Extracted text before delimiter 1" = Table.TransformColumns(#"Extracted text before delimiter", {{"Name - Copy", each Text.BeforeDelimiter(_, ".", 0), type text}}),
  #"Renamed columns" = Table.RenameColumns(#"Extracted text before delimiter 1", {{"Name - Copy", "LogDate"}}),
  #"Changed column type" = Table.TransformColumnTypes(#"Renamed columns", {{"LogDate", type date}}),
  #"Grouped rows" = Table.Group(#"Changed column type", {"LogDate"}, {{"FileCount", each List.Count(List.Distinct([Name])), Int64.Type}}),
  #"Inserted conditional column" = Table.AddColumn(#"Grouped rows", "FileExists", each if [FileCount] >= Table.FirstValue(Files_MAS_ExpectedSpreadsheetCount) then 1 else 0),
  #"Changed column type 1" = Table.TransformColumnTypes(#"Inserted conditional column", {{"FileExists", Int64.Type}}),
  #"Removed columns" = Table.RemoveColumns(#"Changed column type 1", {"FileCount"}),
  #"Added custom" = Table.TransformColumnTypes(Table.AddColumn(#"Removed columns", "DataSourceFilename", each "MAS Templates " & Date.ToText([LogDate])), {{"DataSourceFilename", type text}}),
  #"Added custom 1" = Table.TransformColumnTypes(Table.AddColumn(#"Added custom", "DataSourceID", each 3), {{"DataSourceID", Int64.Type}}),
  #"Added custom 2" = Table.TransformColumnTypes(Table.AddColumn(#"Added custom 1", "DataSourceSheename", each null), {{"DataSourceSheename", type text}}),
  #"Added custom 3" = Table.TransformColumnTypes(Table.AddColumn(#"Added custom 2", "ImportStatus", each null), {{"ImportStatus", type text}}),
  #"Reordered columns" = Table.ReorderColumns(#"Added custom 3", {"DataSourceID", "DataSourceFilename", "DataSourceSheename", "LogDate", "ImportStatus", "FileExists"})
in
   #"Reordered columns";
shared Files_AOP_CSD_Billing = let
    SourceSharePoint = SharePoint.Files(Site, [ApiVersion = 15]),
    FilterCSDDataSources = Table.SelectRows(SourceSharePoint, each ([Folder Path] = Site & Root & "AOP/CSD_Billing/")),
    KeepFilenameCols = Table.RemoveColumns(FilterCSDDataSources, {"Content", "Extension", "Date accessed", "Date modified", "Date created", "Attributes", "Folder Path"}),
    RenameCols = Table.RenameColumns(KeepFilenameCols, {{"Name", "DataSourceFilename"}}),
  LogDate = Date.From(LogDate[LogDate]{0}),
  Year = Date.Year(LogDate),
  MonthNumber = Date.Month(LogDate),
  FilterCSDFiles = Table.SelectRows(RenameCols, each Text.Contains([DataSourceFilename], "CSD End of year Billing Report_" & Text.From(Year) & ".xlsx")),

   // Generate dates list
   LogDateList = List.Transform({1..MonthNumber}, each #date(Year, _, 15)),
   
   // Convert to table
   LogDateTable = Table.FromList(LogDateList, Splitter.SplitByNothing(), {"LogDate"}),
   Expanded = Table.ExpandTableColumn(
       Table.AddColumn(FilterCSDFiles, "LogDate", each LogDateTable),
       "LogDate", {"LogDate"}
   ),
   
   Add_DataSourceID_Col = Table.AddColumn(Expanded, "DataSourceID", each 2),
   Add_FileExists = Table.AddColumn(Add_DataSourceID_Col, "FileExists", each 1),
   Add_ImportStatus = Table.AddColumn(Add_FileExists, "ImportStatus", each null),
   
   ChangeTypes = Table.TransformColumnTypes(Add_ImportStatus, {
       {"ImportStatus", Int64.Type}, 
       {"FileExists", Int64.Type}, 
       {"LogDate", type date}, 
       {"DataSourceFilename", type text}, 
       {"DataSourceID", Int64.Type}
   }),
   AddSheetName = Table.TransformColumnTypes(Table.AddColumn(ChangeTypes, "DataSourceSheetname", each "Conservation"), {{"DataSourceSheetname", type text}}),
   ReorderColumns = Table.ReorderColumns(AddSheetName, {"DataSourceFilename", "DataSourceSheetname", "LogDate", "DataSourceID", "FileExists", "ImportStatus"})
in
   ReorderColumns;
shared Files_AOP_Plan = let
    SourceSharePoint = SharePoint.Files(Site, [ApiVersion = 15]),
    FilterCSDDataSources = Table.SelectRows(SourceSharePoint, each ([Folder Path] = Site & Root & "AOP/Cond4_Input/")),
    KeepFilenameCols = Table.RemoveColumns(FilterCSDDataSources, {"Content", "Extension", "Date accessed", "Date modified", "Date created", "Attributes", "Folder Path"}),
    RenameCols = Table.RenameColumns(KeepFilenameCols, {{"Name", "DataSourceFilename"}}),
  LogDate = Date.From(LogDate[LogDate]{0}),
  Year = Date.Year(LogDate),
  MonthNumber = Date.Month(LogDate),
  FilterCSDFiles = Table.SelectRows(RenameCols, each Text.Contains([DataSourceFilename], Text.From(Year) & "_AOP_Demand_MaxDiv.xlsx")),

   // Generate dates list
   LogDateList = List.Transform({1..MonthNumber}, each #date(Year, _, 15)),
   
   // Convert to table
   LogDateTable = Table.FromList(LogDateList, Splitter.SplitByNothing(), {"LogDate"}),
   Expanded = Table.ExpandTableColumn(
       Table.AddColumn(FilterCSDFiles, "LogDate", each LogDateTable),
       "LogDate", {"LogDate"}
   ),
   
   Add_DataSourceID_Col = Table.AddColumn(Expanded, "DataSourceID", each 14),
   Add_FileExists = Table.AddColumn(Add_DataSourceID_Col, "FileExists", each 1),
   Add_ImportStatus = Table.AddColumn(Add_FileExists, "ImportStatus", each null),
   
   ChangeTypes = Table.TransformColumnTypes(Add_ImportStatus, {
       {"ImportStatus", Int64.Type}, 
       {"FileExists", Int64.Type}, 
       {"LogDate", type date}, 
       {"DataSourceFilename", type text}, 
       {"DataSourceID", Int64.Type}
   }),
   AddSheetName = Table.TransformColumnTypes(Table.AddColumn(ChangeTypes, "DataSourceSheetname", each Year), {{"DataSourceSheetname", type text}}),
   ReorderColumns = Table.ReorderColumns(AddSheetName, {"DataSourceFilename", "DataSourceSheetname", "LogDate", "DataSourceID", "FileExists", "ImportStatus"})
in
   ReorderColumns;
shared Files_Cond4_CentralForecast = let
    SourceSharePoint = SharePoint.Files(Site, [ApiVersion = 15]),
    FilterCond4DataSources = Table.SelectRows(SourceSharePoint, each ([Folder Path] = Site & Root & "Cond4/")),
    KeepFilenameCols = Table.RemoveColumns(FilterCond4DataSources, {"Content", "Extension", "Date accessed", "Date modified", "Date created", "Attributes", "Folder Path"}),
    RenameCols = Table.RenameColumns(KeepFilenameCols, {{"Name", "DataSourceFilename"}}),
  LogDate = Date.From(LogDate[LogDate]{0}),
  Year = Date.Year(LogDate),
  MonthNumber = Date.Month(LogDate),
  FilterCond4Files = Table.SelectRows(RenameCols, each Text.Contains([DataSourceFilename], "Apr" & Text.From(Year)& "_Exceedance" & ".xlsx")),

   // Generate dates list
   LogDateList = List.Transform({1..MonthNumber}, each #date(Year, _, 15)),
   
   // Convert to table
   LogDateTable = Table.FromList(LogDateList, Splitter.SplitByNothing(), {"LogDate"}),
   Expanded = Table.ExpandTableColumn(
       Table.AddColumn(FilterCond4Files, "LogDate", each LogDateTable),
       "LogDate", {"LogDate"}
   ),
   
   Add_DataSourceID_Col = Table.AddColumn(Expanded, "DataSourceID", each 10),
   Add_FileExists = Table.AddColumn(Add_DataSourceID_Col, "FileExists", each 1),
   Add_ImportStatus = Table.AddColumn(Add_FileExists, "ImportStatus", each null),
   
   ChangeTypes = Table.TransformColumnTypes(Add_ImportStatus, {
       {"ImportStatus", Int64.Type}, 
       {"FileExists", Int64.Type}, 
       {"LogDate", type date}, 
       {"DataSourceFilename", type text}, 
       {"DataSourceID", Int64.Type}
   }),
   AddSheetName = Table.TransformColumnTypes(Table.AddColumn(ChangeTypes, "DataSourceSheetname", each "70%"), {{"DataSourceSheetname", type text}}),
   ReorderColumns = Table.ReorderColumns(AddSheetName, {"DataSourceFilename", "DataSourceSheetname", "LogDate", "DataSourceID", "FileExists", "ImportStatus"})
in
   ReorderColumns;
shared Files_URGWOM_Export = let
    SourceSharePoint = SharePoint.Files(Site, [ApiVersion = 15]),
    FilterFolder = Table.SelectRows(SourceSharePoint, each [Folder Path] = Site & Root & "URGWOM/DMI_Export/"),
    KeepName = Table.SelectColumns(FilterFolder, {"Name"}),
    RenameCols = Table.RenameColumns(KeepName, {{"Name", "DataSourceFilename"}}),
    OnlyExports = Table.SelectRows(RenameCols, each
        Text.StartsWith([DataSourceFilename], "URGWOM_Export_", Comparer.OrdinalIgnoreCase)
        and Text.EndsWith([DataSourceFilename], ".xlsx", Comparer.OrdinalIgnoreCase)),
 
    MonthNames = {"January","February","March","April","May","June",
                  "July","August","September","October","November","December"},
 
    // URGWOM_Export_October2026.xlsx -> 2026-10-15
    AddLogDate = Table.AddColumn(OnlyExports, "LogDate", each
        let
            name     = [DataSourceFilename],
            // strip "URGWOM_Export_" (14 chars) and ".xlsx" (5 chars) -> "October2026"
            stem     = Text.Middle(name, 14, Text.Length(name) - 19),
            yr       = try Number.From(Text.End(stem, 4)) otherwise null,
            monthTxt = Text.Start(stem, Text.Length(stem) - 4),
            mo       = List.PositionOf(MonthNames, Text.Proper(monthTxt)) + 1
        in
            if yr <> null and mo > 0 then #date(yr, mo, 15) else null,
        type date),
    KeepValid = Table.SelectRows(AddLogDate, each [LogDate] <> null),
 
    AddCols = Table.AddColumn(Table.AddColumn(Table.AddColumn(Table.AddColumn(KeepValid,
        "DataSourceID", each 8, Int64.Type),
        "FileExists", each 1, Int64.Type),
        "ImportStatus", each null, Int64.Type),
        "DataSourceSheetname", each "Output", type text),
 
    Reordered = Table.ReorderColumns(AddCols,
        {"DataSourceFilename", "DataSourceSheetname", "LogDate", "DataSourceID", "FileExists", "ImportStatus"})
in
    Reordered;
shared DataSourceStatusLog = let
  Source = Table.Combine({Files_MAS, Files_NWSA, Files_URGWOM_Export, Files_Cond4_CentralForecast, Files_AOP_CSD_Billing, Files_AOP_Plan}),
  #"Sorted rows" = Table.Sort(Source, {{"LogDate", Order.Descending}, {"DataSourceID", Order.Ascending}})
in
  #"Sorted rows";
shared DataSourceStatusLog_History = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = WorkspaceID]}[Data],
  Navigation_2 = Navigation_1{[sqlId = SQLDatabaseID]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Navigation_3{[Name = "DataSourceStatusLog"]}[Data],
  #"Changed LogDate type" = Table.TransformColumnTypes(#"Navigation 1", {{"LogDate", type date}}),
  #"Sorted rows" = Table.Sort(#"Changed LogDate type", {{"LogDate", Order.Descending}, {"DataSourceID", Order.Ascending}})
in
  #"Sorted rows";
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "DataSourceStatusLog_MergeImportStatus_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "DataSourceID", DestinationColumnName = "DataSourceID"], [SourceColumnName = "DataSourceFilename", DestinationColumnName = "DataSourceFilename"], [SourceColumnName = "DataSourceSheetname", DestinationColumnName = "DataSourceSheetname"], [SourceColumnName = "LogDate", DestinationColumnName = "LogDate"], [SourceColumnName = "FileExists", DestinationColumnName = "FileExists"], [SourceColumnName = "ImportStatus", DestinationColumnName = "ImportStatus"], [SourceColumnName = "ImportTriggered", DestinationColumnName = "ImportTriggered"], [SourceColumnName = "DataflowRefreshStart", DestinationColumnName = "DataflowRefreshStart"], [SourceColumnName = "DataflowRefreshEnd", DestinationColumnName = "DataflowRefreshEnd"], [SourceColumnName = "RefreshStatus", DestinationColumnName = "RefreshStatus"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared DataSourceStatusLog_MergeImportStatus = let
  Source = Table.NestedJoin(DataSourceStatusLog_History, {"DataSourceID", "LogDate", "DataSourceFilename"}, DataSourceStatusLog, {"DataSourceID", "LogDate", "DataSourceFilename"}, "DataSourceStatusLog", JoinKind.LeftOuter),
  #"Removed columns" = Table.RemoveColumns(Source, {"FileExists"}),
  #"Expanded DataSourceStatusLog" = Table.ExpandTableColumn(#"Removed columns", "DataSourceStatusLog", {"FileExists"}, {"FileExists"})
in
  #"Expanded DataSourceStatusLog";
shared DataSourceStatusLog_MergeImportStatus_DataDestination = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "bdcf4a59-0a55-4c35-9d8b-95ec36b5b700"]}[Data],
  Navigation_2 = Navigation_1{[sqlId = "1a7bf265-227a-4269-a0c3-763ab6017e39"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  TableNavigation = Navigation_3{[Name = "DataSourceStatusLog"]}[Data]
in
  TableNavigation;
