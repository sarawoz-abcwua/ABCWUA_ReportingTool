[StagingDefinition = [Kind = "FastCopy"]]
section Section1;
[Description = "Target SharePoint Site"]
shared Site = let
  Site = Variable.Value("$(/**/FabricVariables_ABCWUA/Site)")
in
  Site;
shared FolderPath_MAS = let
  FolderPath = Site & Root & "MAS/Application/2_File_from_External_User"
in
  FolderPath;
shared FolderPath_NWSA = let
  FolderPath_NWSA = Site & Root & "NWSA/"
in
  FolderPath_NWSA;
shared SheetName = let
  SheetName = "Input" meta [IsParameterQuery = true, IsParameterQueryRequired = true, Type = type text]
in
  SheetName;
shared WorkspaceID = let
  WorkspaceID = Variable.Value("$(/**/FabricVariables_ABCWUA/WorkspaceID)")
in
  WorkspaceID;
shared WarehouseID = let
  WarehouseID = Variable.Value("$(/**/FabricVariables_ABCWUA/WarehouseID)")
in
  WarehouseID;
[Description = "Needed to offload this to a function because Power Query did not like having a table with Tables in the Data column. The function is used instead of query step."]
shared ExcelContentExcelSheets = let
  ExcelContentExcelSheets = (NWSA_Filename as table, FolderPath_NWSA as text) =>
let
    // Load files from SharePoint
    SourceSharePoint = SharePoint.Files(Site, [ApiVersion = 15]),

    // Filter the files in SharePoint to only include those in the specified folder
    FilterNWSAFolder = Table.SelectRows(SourceSharePoint, each Text.StartsWith([Folder Path], FolderPath_NWSA)),

    // Merge Settings data with SharePoint data based on the filename (match filenames)
    MergedQueries = Table.NestedJoin(NWSA_Filename, {"NWSA_Ingest_Filename"}, FilterNWSAFolder, {"Name"}, "MatchedFiles", JoinKind.Inner),

    // Expand the matched files to get the details (Expand the matched filename)
    ExpandedFiles = Table.ExpandTableColumn(MergedQueries, "MatchedFiles", {"Name", "Folder Path", "Date modified", "Content"}),

    // Extract data from the workbook sheets
    ExtractedData = Table.AddColumn(ExpandedFiles, "TableContent", each Excel.Workbook([Content], null, true)),
    
    // Custom step to retrieve specific table data
    Sheets = ExtractedData{0}[TableContent]

    // // Replace Errors and Expand Content
    // NavigateSheet = ExtractedData{0}[TableContent]{[Item = NWSA_Sheetname, Kind = "Sheet"]}[Data],

    // ReplacedErrors = Table.ReplaceErrorValues(NavigateSheet, 
    // {{"Column1", null}, {"Column2", null}, {"Column3", null}, {"Column4", null}, {"Column5", null}, {"Column6", null}, {"Column7", null}})

in
    Sheets
in
  ExcelContentExcelSheets;
shared fxMASReadings = let
  fxUpsert = ( UID as number) =>
let
    // Load the MAS_Status table
    SourceData = MAS_Status_History,

    // Select relevant columns
    SelectedColumns = Table.SelectColumns(SourceData, {"UID", "ExpectedFilename", "LogDate"}),

    // Filter records where UID is correct
    FilteredUID = Table.SelectRows(SelectedColumns, each ([UID] = UID)),

    // Retrieve the first LogDate from the LogDate table
    SelectedLogDate = Settings{0}[LogDate],

    // Filter rows where LogDate matches SelectedLogDate
    FilteredByLogDate = Table.SelectRows(FilteredUID, each [LogDate] = SelectedLogDate),

    // Extract ExpectedFilename as a record
    ExpectedFilenameTable = Table.SelectColumns(FilteredByLogDate, {"ExpectedFilename"}),
    ExpectedFilenameRecord = ExpectedFilenameTable{0}[ExpectedFilename],

    // Load files from SharePoint
    SharePointFiles = SharePoint.Files(Site, [ApiVersion = 15]),

    // Filter SharePoint files to include only those in the specified folder
    FilteredSharePointFolder = Table.SelectRows(SharePointFiles, each Text.StartsWith([Folder Path], FolderPath_MAS)),

    // Merge MAS_Status filenames with SharePoint files based on ExpectedFilename
    MergedFiles = Table.NestedJoin(
        FilteredByLogDate, 
        {"ExpectedFilename"}, 
        FilteredSharePointFolder, 
        {"Name"}, 
        "MatchedFiles", 
        JoinKind.Inner
    ),

    // Expand matched files to extract file details
    ExpandedFileDetails = Table.ExpandTableColumn(
        MergedFiles, 
        "MatchedFiles", 
        {"Name", "Folder Path", "Date modified", "Content"}
    ),

    // Extract data from the workbook content
    ExtractedWorkbookData = Table.AddColumn(
        ExpandedFileDetails, 
        "WorkbookContent", 
        each Excel.Workbook([Content], null, true)
    ),

    // Navigate to the specified sheet within the extracted workbook
    ExtractedSheetData = ExtractedWorkbookData{0}[WorkbookContent]{[Item = SheetName, Kind = "Sheet"]}[Data],

    // Select relevant columns from the extracted sheet
    SelectedSheetColumns = Table.SelectColumns(ExtractedSheetData, {"Column1", "Column2"}),
  #"Renamed columns" = Table.RenameColumns(SelectedSheetColumns, {{"Column1", "Date"}, {"Column2", "Reading Value"}}),

    // Remove the last row from the extracted sheet data (assumed to be unnecessary)
    SelectSheetRows = Table.FirstN(#"Renamed columns", 2),
  #"Removed top rows" = Table.Skip(SelectSheetRows, 1),

    // Convert column data types
    TransformedData = Table.TransformColumnTypes(
        #"Removed top rows", 
        {{"Date", type date}, {"Reading Value", type number}}
    ),

    // Rename columns for better clarity
    RenamedColumns = Table.RenameColumns(TransformedData, {
        {"Date", "LogDate"},
        {"Reading Value", "CurrentReading"}
    }),

    // Add UID column with a default value of 0
    UIDColumn = Table.AddColumn(RenamedColumns, "UID", each UID, Int64.Type),

    // Add Comments column with an empty string as default value
    CommentsColumn = Table.AddColumn(UIDColumn, "Comments", each "", type text),

    // Add Source column containing the extracted ExpectedFilename
    SourceColumn = Table.AddColumn(CommentsColumn, "Source", each ExpectedFilenameRecord, type text),

    // Add HandEntered column with a default value of 0
    HandEnteredColumn = Table.AddColumn(SourceColumn, "HandEntered", each 0, Int64.Type),

    // Add ImportDate column with the current timestamp
    ImportDateColumn = Table.AddColumn(HandEnteredColumn, "ImportDate", each Date.From(DateTime.LocalNow()), type date)
,

    // Retrieve UploadedBy value from the UploadedBy table
    UploadedByRecord = UploadedBy{0}[UploadedBy],

    // Add UploadedBy column with the extracted value
    UploadedByColumn = Table.AddColumn(ImportDateColumn, "UploadedBy", each UploadedByRecord, type text),

    // Ensure UID column is of Int64 type (if necessary)
    UpdatedColumnTypes = Table.TransformColumnTypes(UploadedByColumn, {{"UID", Int64.Type}}),

    // Reorder columns for consistency
    ReorderedColumns = Table.ReorderColumns(UpdatedColumnTypes, {
        "UID", "LogDate", "CurrentReading", "Comments", "ImportDate", 
        "Source", "HandEntered", "UploadedBy"
    })
in
    ReorderedColumns
in
  fxUpsert;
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
shared MAS_Readings_Templates = let
  Source = {0,3,4,15,64,67,80,89,122,129},
  #"Converted to table" = Table.FromList(Source, Splitter.SplitByNothing(), null, null, ExtraValues.Error),
  #"Renamed columns" = Table.RenameColumns(#"Converted to table", {{"Column1", "UID"}}),
  #"Changed column type" = Table.TransformColumnTypes(#"Renamed columns", {{"UID", Int64.Type}}),
  #"Added custom" = Table.AddColumn(#"Changed column type", "Contents", each try fxMASReadings([UID]) otherwise #table({}, {})),
  #"Expanded Contents" = Table.ExpandTableColumn(#"Added custom", "Contents", {"LogDate", "CurrentReading", "Comments", "ImportDate", "Source", "HandEntered", "UploadedBy"}, {"LogDate", "CurrentReading", "Comments", "ImportDate", "Source", "HandEntered", "UploadedBy"}),
  #"Changed column type 1" = Table.TransformColumnTypes(#"Expanded Contents", {{"LogDate", type date}, {"CurrentReading", type number}, {"ImportDate", type date}, {"HandEntered", Int64.Type}, {"Comments", type text}, {"Source", type text}, {"UploadedBy", type text}})
in
  #"Changed column type 1";
shared CCB_Sandia_Oracle = let
  Source = Oracle.Database("CCBPRD-DB-OCI.ABCWUA.ORG:1521/CCBPROD.CCBPRDDBSUB1.PRODUCTION.ORACLEVCN.COM", [Query = "select to_char(trunc(bseg.end_dt - 5, 'MONTH')+14, 'MM/DD/YYYY') as ""NOMINAL DATE"", calcln.BILL_SQ as ""SANDIA PEAK SERVICE QUANTITY"" from#(lf)cisadm.ci_bill bill inner join#(lf)cisadm.ci_bseg bseg on bill.bill_id = bseg.bill_id#(lf)inner join cisadm.ci_bseg_calc calc on calc.bseg_id = bseg.bseg_id#(lf)inner join cisadm.ci_bseg_calc_ln calcln on calcln.bseg_id = bseg.bseg_id#(lf)where bill.acct_id in ('5556579560')#(lf)and trunc(bseg.end_dt - 5, 'MONTH') > add_months(trunc(sysdate, 'MONTH'), -13)#(lf)and bseg.bseg_stat_flg = '50'#(lf)and calcln.descr_on_bill like 'Commodity Charge%'#(lf)order by trunc(bseg.end_dt - 5, 'MONTH')", HierarchicalNavigation = true])
in
  Source;
shared CCB_Tierra_Oracle = let
  Source = Oracle.Database("CCBPRD-DB-OCI.ABCWUA.ORG:1521/CCBPROD.CCBPRDDBSUB1.PRODUCTION.ORACLEVCN.COM", [Query = "select to_char(trunc(bseg.end_dt - 5, 'MONTH')+14, 'MM/DD/YYYY') as ""NOMINAL DATE"", calcln.BILL_SQ as ""TIERRA WEST SERVICE QUANTITY"" from#(lf)cisadm.ci_bill bill inner join#(lf)cisadm.ci_bseg bseg on bill.bill_id = bseg.bill_id#(lf)inner join cisadm.ci_bseg_calc calc on calc.bseg_id = bseg.bseg_id#(lf)inner join cisadm.ci_bseg_calc_ln calcln on calcln.bseg_id = bseg.bseg_id#(lf)where bill.acct_id in ('9066579560')#(lf)and trunc(bseg.end_dt - 5, 'MONTH') > add_months(trunc(sysdate, 'MONTH'), -13)#(lf)and bseg.bseg_stat_flg = '50'#(lf)and calcln.descr_on_bill like 'Commodity Charge%'#(lf)order by trunc(bseg.end_dt - 5, 'MONTH')", HierarchicalNavigation = true])
in
  Source;
shared MAS_Readings_16 = let
  Source = CCB_Sandia_Oracle,
  #"Renamed columns" = Table.RenameColumns(Source, {{"NOMINAL DATE", "LogDate"}, {"SANDIA PEAK SERVICE QUANTITY", "CurrentReading"}}),
  #"Added custom" = Table.TransformColumnTypes(Table.AddColumn(#"Renamed columns", "UID", each 16), {{"UID", Int64.Type}}),
  #"Reordered columns" = Table.ReorderColumns(#"Added custom", {"UID", "LogDate", "CurrentReading"}),
  #"Added custom 1" = Table.TransformColumnTypes(Table.AddColumn(#"Reordered columns", "ImportDate", each DateTime.LocalNow()), {{"ImportDate", type date}}),
  #"Added custom 2" = Table.TransformColumnTypes(Table.AddColumn(#"Added custom 1", "Source", each "CC&B"), {{"Source", type text}}),
  #"Added custom 3" = Table.TransformColumnTypes(Table.AddColumn(#"Added custom 2", "HandEntered", each 0), {{"HandEntered", Int64.Type}}),
  #"Added custom 4" = Table.TransformColumnTypes(Table.AddColumn(#"Added custom 3", "UploadedBy", each Table.FirstValue(UploadedBy)), {{"UploadedBy", type text}}),
  #"Changed column type" = Table.TransformColumnTypes(#"Added custom 4", {{"UID", Int64.Type}, {"LogDate", type date}, {"CurrentReading", Int64.Type}, {"ImportDate", type date}, {"Source", type text}, {"HandEntered", Int64.Type}, {"UploadedBy", type text}})
in
  #"Changed column type";
shared MAS_Readings_61 = let
  Source = CCB_Tierra_Oracle,
  #"Renamed columns" = Table.RenameColumns(Source, {{"NOMINAL DATE", "LogDate"}, {"TIERRA WEST SERVICE QUANTITY", "CurrentReading"}}),
  #"Added custom" = Table.TransformColumnTypes(Table.AddColumn(#"Renamed columns", "UID", each 61), {{"UID", Int64.Type}}),
  #"Reordered columns" = Table.ReorderColumns(#"Added custom", {"UID", "LogDate", "CurrentReading"}),
  #"Added custom 1" = Table.TransformColumnTypes(Table.AddColumn(#"Reordered columns", "ImportDate", each DateTime.LocalNow()), {{"ImportDate", type date}}),
  #"Added custom 2" = Table.TransformColumnTypes(Table.AddColumn(#"Added custom 1", "Source", each "CC&B"), {{"Source", type text}}),
  #"Added custom 3" = Table.TransformColumnTypes(Table.AddColumn(#"Added custom 2", "HandEntered", each 0), {{"HandEntered", Int64.Type}}),
  #"Added custom 4" = Table.TransformColumnTypes(Table.AddColumn(#"Added custom 3", "UploadedBy", each Table.FirstValue(UploadedBy)), {{"UploadedBy", type text}}),
  #"Changed column type" = Table.TransformColumnTypes(#"Added custom 4", {{"UID", Int64.Type}, {"LogDate", type date}, {"CurrentReading", Int64.Type}, {"ImportDate", type date}, {"Source", type text}, {"HandEntered", Int64.Type}, {"UploadedBy", type text}})
in
  #"Changed column type";
shared MAS_Readings = let
  Append_Readings = MAS_Readings_Templates,
  // We do not want to allow null readings in the readings table.
  DropNULL_Readings = Table.SelectRows(Append_Readings, each [CurrentReading] <> null),
  #"Renamed columns" = Table.RenameColumns(DropNULL_Readings, {{"LogDate", "LogDate_Raw"}}),
  #"Added custom" = Table.TransformColumnTypes(Table.AddColumn(#"Renamed columns", "LogDate", each Table.FirstValue(LogDate)), {{"LogDate", type date}}),
  #"Removed columns" = Table.RemoveColumns(#"Added custom", {"LogDate_Raw"}),
  #"Reordered columns" = Table.ReorderColumns(#"Removed columns", {"UID", "LogDate", "CurrentReading", "Comments", "ImportDate", "Source", "HandEntered", "UploadedBy"}),
  #"Append CCB" = Table.Combine({#"Reordered columns", MAS_Readings_16, MAS_Readings_61}),
  Buffer = Table.Buffer(#"Append CCB")
in
    Buffer;
shared MAS_Readings_History = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Table.TransformColumnTypes(Source{[Name = "MAS_Readings"]}[Data], {{"LogDate", type date}, {"ImportDate", type date}})
in
  #"Navigation 1";
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "MAS_Readings_Merge_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "UID", DestinationColumnName = "UID"], [SourceColumnName = "LogDate", DestinationColumnName = "LogDate"], [SourceColumnName = "CurrentReading", DestinationColumnName = "CurrentReading"], [SourceColumnName = "Comments", DestinationColumnName = "Comments"], [SourceColumnName = "ImportDate", DestinationColumnName = "ImportDate"], [SourceColumnName = "Source", DestinationColumnName = "Source"], [SourceColumnName = "HandEntered", DestinationColumnName = "HandEntered"], [SourceColumnName = "UploadedBy", DestinationColumnName = "UploadedBy"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared MAS_Readings_Merge = let
  Source = fxUpsert(MAS_Readings, MAS_Readings_History, {"UID", "LogDate"}),
  #"Changed column type" = Table.TransformColumnTypes(Source, {{"LogDate", type date}, {"HandEntered", type logical}}),
  SortRows = Table.Sort(#"Changed column type", {{"LogDate", Order.Descending}})
in
  SortRows;
shared MAS_Status = let
    // Load the source table containing appended readings
    SourceData = MAS_Readings,

    // Remove unnecessary columns to keep only UID and LogDate for joining
    CleanedData = Table.RemoveColumns(SourceData, {"CurrentReading", "Comments", "ImportDate", "Source", "HandEntered", "UploadedBy"}),

    // Perform a left join with MAS_Status_Hist to bring in additional status-related columns
    MergedStatusHistory = Table.NestedJoin(
        CleanedData, 
        {"UID", "LogDate"}, 
        MAS_Status_History, 
        {"UID", "LogDate"}, 
        "MAS_Status_Hist", 
        JoinKind.LeftOuter
    ),

    // Expand the joined table to include relevant status tracking columns
    ExpandedStatusHistory = Table.ExpandTableColumn(
        MergedStatusHistory, 
        "MAS_Status_Hist", 
        {"TemplateLink", "TemplateCreated", "TemplateSent", "DataReceived", "DataImported", 
         "TemplateGeneratedDate", "DateReceivedData", "DataReceivedLink", "ExpectedFilename"},
        {"TemplateLink", "TemplateCreated", "TemplateSent", "DataReceived", "DataImported", 
         "TemplateGeneratedDate", "DateReceivedData", "DataReceivedLink", "ExpectedFilename"}
    ),

    // Replace all values in the DateReceived column with 1
    UpdatedDataImported = Table.TransformColumns(
        ExpandedStatusHistory, 
        {{"DataImported", each 1, Int64.Type}}
    )
in
    UpdatedDataImported;
shared MAS_Status_History = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  Navigation = Table.TransformColumnTypes(Source{[Name = "MAS_Status"]}[Data], {{"LogDate", type date}, {"TemplateGeneratedDate", type date}, {"DateReceivedData", type date}})
in
  Navigation;
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "MAS_Status_Merge_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "UID", DestinationColumnName = "UID"], [SourceColumnName = "LogDate", DestinationColumnName = "LogDate"], [SourceColumnName = "TemplateLink", DestinationColumnName = "TemplateLink"], [SourceColumnName = "TemplateCreated", DestinationColumnName = "TemplateCreated"], [SourceColumnName = "TemplateSent", DestinationColumnName = "TemplateSent"], [SourceColumnName = "DataReceived", DestinationColumnName = "DataReceived"], [SourceColumnName = "DataImported", DestinationColumnName = "DataImported"], [SourceColumnName = "TemplateGeneratedDate", DestinationColumnName = "TemplateGeneratedDate"], [SourceColumnName = "DateReceivedData", DestinationColumnName = "DateReceivedData"], [SourceColumnName = "DataReceivedLink", DestinationColumnName = "DataReceivedLink"], [SourceColumnName = "ExpectedFilename", DestinationColumnName = "ExpectedFilename"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared MAS_Status_Merge = let
  Source = fxUpsert(MAS_Status, MAS_Status_History, {"UID", "LogDate"}),
  ChangeType = Table.TransformColumnTypes(Source, {{"UID", Int64.Type}, {"DataImported", Int64.Type}, {"LogDate", type date}}),
  #"Sorted rows" = Table.Sort(ChangeType, {{"LogDate", Order.Descending}})
in
  #"Sorted rows";
shared MAS_Totalizers = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Table.TransformColumnTypes(Source{[Name = "MAS_Totalizers"]}[Data], {{"MeterInstalled", type date}})
in
  #"Navigation 1";
shared Totalizers_Timeseries_MAS = let
  Source = Table.TransformColumnTypes(MAS_Readings_Merge, {{"LogDate", type date}, {"ImportDate", type date}}),
  #"Get Totalizer Properties" = Table.NestedJoin(Source, {"UID"}, MAS_Totalizers, {"UID"}, "UID (2)", JoinKind.LeftOuter),
  Expand = Table.ExpandTableColumn(#"Get Totalizer Properties", "UID (2)", {"MeterUnit", "MeterInstalled", "ConversionFactor", "CumulativeValues"}, {"MeterUnit", "MeterInstalled", "ConversionFactor", "CumulativeValues"}),
  #"Ignore Dates Before Install" = Table.SelectRows(Expand, each [LogDate] >= [MeterInstalled] or [MeterInstalled] = null),
  #"Removed columns" = Table.RemoveColumns(#"Ignore Dates Before Install", {"MeterInstalled"}),
  #"Group by Totalizer" = Table.Group(#"Removed columns", {"UID"}, {{"Records", each _, type nullable table[UID = nullable Int64.Type, LogDate = nullable date, CurrentReading = nullable number, Comments = nullable text, ImportDate = nullable date, Source = nullable text, HandEntered = nullable logical, UploadedBy = nullable text, MeterUnit = nullable number, ConversionFactor = nullable number]}}),

    #"Previous Reading Column" = Table.TransformColumns(
        #"Group by Totalizer",
        {
            "Records",
            each
                let
                    // Sort nested table by LogDate
                    SortedTable = Table.Sort(_, {{"LogDate", Order.Ascending}}),
                    
                    // Add PreviousReading column
                    AddedPreviousReading = Table.AddColumn(
                        SortedTable, 
                        "PreviousReading", 
                        each try SortedTable[CurrentReading]{List.PositionOf(SortedTable[LogDate], [LogDate]) - 1} otherwise null,
                        type number
                    )
                in
                    AddedPreviousReading
        }
    ),
  #"Expanded Records" = Table.ExpandTableColumn(#"Previous Reading Column", "Records", {"LogDate", "CurrentReading", "Comments", "ImportDate", "Source", "HandEntered", "UploadedBy", "MeterUnit", "ConversionFactor", "PreviousReading", "CumulativeValues"}, {"LogDate", "CurrentReading", "Comments", "ImportDate", "Source", "HandEntered", "UploadedBy", "MeterUnit", "ConversionFactor", "PreviousReading", "CumulativeValues"}),
  #"Set Types" = Table.TransformColumnTypes(#"Expanded Records", {{"LogDate", type date}, {"CurrentReading", type number}, {"Comments", type text}, {"ImportDate", type date}, {"Source", type text}, {"HandEntered", type logical}, {"UploadedBy", type text}, {"MeterUnit", type number}, {"ConversionFactor", type number}, {"PreviousReading", type number}, {"CumulativeValues", Int64.Type}}),
  #"Calculate Volume" = Table.TransformColumnTypes(Table.AddColumn(#"Set Types", "Volume", each 
    if [CumulativeValues] = 1 then ([CurrentReading]-[PreviousReading]) * [MeterUnit] / [ConversionFactor] //volume is difference of current and previous reading
    else [CurrentReading] * [MeterUnit] / [ConversionFactor] //current reading is already a volume
), {{"Volume", type number}}),
  #"Choose columns" = Table.SelectColumns(#"Calculate Volume", {"UID", "LogDate", "Comments", "ImportDate", "Source", "HandEntered", "UploadedBy", "Volume"}),
  #"Reordered columns" = Table.ReorderColumns(#"Choose columns", {"UID", "LogDate", "Volume", "Comments", "ImportDate", "Source", "HandEntered", "UploadedBy"}),
  #"Sorted rows" = Table.Sort(#"Reordered columns", {{"LogDate", Order.Descending}})

in
    #"Sorted rows";
shared MAS_Readings_Other = let
    // Load the MAS_Status table
    SourceData = MAS_Status_History,

    // Select relevant columns
    SelectedColumns = Table.SelectColumns(SourceData, {"UID", "ExpectedFilename", "LogDate"}),
    
    // Filter records where UID
    UID = 15,
    FilteredUID = Table.SelectRows(SelectedColumns, each ([UID] = UID)),

    // Retrieve the first LogDate from the LogDate table
    SelectedLogDate = LogDate[LogDate]{0},

    // Filter rows where LogDate matches SelectedLogDate
    FilteredByLogDate = Table.SelectRows(FilteredUID, each [LogDate] = SelectedLogDate),

    // Extract ExpectedFilename as a record
    ExpectedFilenameTable = Table.SelectColumns(FilteredByLogDate, {"ExpectedFilename"}),
    ExpectedFilenameRecord = ExpectedFilenameTable{0}[ExpectedFilename],

    // Load files from SharePoint
    SharePointFiles = SharePoint.Files(Site, [ApiVersion = 15]),

    // Filter SharePoint files to include only those in the specified folder
    FilteredSharePointFolder = Table.SelectRows(SharePointFiles, each Text.StartsWith([Folder Path], FolderPath_MAS)),

    // Merge MAS_Status filenames with SharePoint files based on ExpectedFilename
    MergedFiles = Table.NestedJoin(
        FilteredByLogDate, 
        {"ExpectedFilename"}, 
        FilteredSharePointFolder, 
        {"Name"}, 
        "MatchedFiles", 
        JoinKind.Inner
    ),

    // Expand matched files to extract file details
    ExpandedFileDetails = Table.ExpandTableColumn(
        MergedFiles, 
        "MatchedFiles", 
        {"Name", "Folder Path", "Date modified", "Content"}
    ),

    // Extract data from the workbook content
    ExtractedWorkbookData = Table.AddColumn(
        ExpandedFileDetails, 
        "WorkbookContent", 
        each Excel.Workbook([Content], null, true)
    ),

    // Navigate to the specified sheet within the extracted workbook
    ExtractedSheetData = ExtractedWorkbookData{0}[WorkbookContent]{[Item = SheetName, Kind = "Sheet"]}[Data],

    // Select relevant columns from the extracted sheet
    SelectedSheetColumns = Table.SelectColumns(ExtractedSheetData, {"Column1", "Column2"}),
  #"Renamed columns" = Table.RenameColumns(SelectedSheetColumns, {{"Column1", "Date"}, {"Column2", "Reading Value"}}),

    // Remove the last row from the extracted sheet data (assumed to be unnecessary)
    SelectSheetRows = Table.FirstN(#"Renamed columns", 7),
  #"Removed top rows" = Table.Skip(SelectSheetRows, 6),

    // Convert column data types
    TransformedData = Table.TransformColumnTypes(
        #"Removed top rows", 
        {{"Date", type date}, {"Reading Value", type number}}
    ),

    // Rename columns for better clarity
    RenamedColumns = Table.RenameColumns(TransformedData, {
        {"Date", "LogDate"},
        {"Reading Value", "CurrentReading"}
    }),

    // Add UID column with a default value of 0
    UIDColumn = Table.AddColumn(RenamedColumns, "UID", each UID, Int64.Type),
  Tag = Table.TransformColumnTypes(Table.AddColumn(UIDColumn, "Tag", each "Water Authority Return Flow (af) (WaRF)"), {{"Tag", type text}}),
  Unit = Table.TransformColumnTypes(Table.AddColumn(Tag, "Unit", each "af"), {{"Unit", type text}}),
  ImportDate = Table.TransformColumnTypes(Table.AddColumn(Unit, "ImportDate", each DateTime.LocalNow()), {{"ImportDate", type date}}),
  AlternateTitle = Table.TransformColumnTypes(Table.AddColumn(ImportDate, "AlternateTitle", each "Reading Value (af) (iRFC)"), {{"AlternateTitle", type text}}),
  Comments = Table.TransformColumnTypes(Table.AddColumn(AlternateTitle, "Comments", each null), {{"Comments", type text}}),
  #"Reordered columns" = Table.ReorderColumns(Comments, {"UID", "LogDate", "Tag", "CurrentReading", "Unit", "Comments", "ImportDate", "AlternateTitle"}),
  #"Handle Errors" = try #"Reordered columns" otherwise #table({}, {})
in
    #"Handle Errors";
shared MAS_Readings_Other_History = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Table.TransformColumnTypes(Source{[Name = "MAS_Readings_Other"]}[Data], {{"LogDate", type date}, {"ImportDate", type date}})
in
  #"Navigation 1";
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "MAS_Readings_Other_Merge_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "UID", DestinationColumnName = "UID"], [SourceColumnName = "LogDate", DestinationColumnName = "LogDate"], [SourceColumnName = "Tag", DestinationColumnName = "Tag"], [SourceColumnName = "CurrentReading", DestinationColumnName = "CurrentReading"], [SourceColumnName = "Unit", DestinationColumnName = "Unit"], [SourceColumnName = "Comments", DestinationColumnName = "Comments"], [SourceColumnName = "ImportDate", DestinationColumnName = "ImportDate"], [SourceColumnName = "AlternateTitle", DestinationColumnName = "AlternateTitle"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared MAS_Readings_Other_Merge = let
  Source = fxUpsert(MAS_Readings_Other, MAS_Readings_Other_History, {"UID", "LogDate"}),
  #"Changed column type" = Table.TransformColumnTypes(Source, {{"UID", Int64.Type}})
in
  #"Changed column type";
shared Totalizers_Dim = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Source{[Name = "Totalizer_Dim_Table"]}[Data],
  #"Sorted rows" = Table.Sort(#"Navigation 1", {{"UID", Order.Ascending}})
in
  #"Sorted rows";
[Description = "TODO: If UID is 44 or 90, then convert gallons to acre-feet"]
shared NWSA_Filename = let
    // Load the data source
    Source = DataSourceStatusLog,
    
    // Select necessary columns
    ChooseCols = Table.SelectColumns(Source, {"DataSourceID", "DataSourceFilename", "LogDate"}),
    
    // Filter for records with DataSourceID of 4
    FilterNWSA = Table.SelectRows(ChooseCols, each ([DataSourceID] = 4)),
    
    // Retrieve the single date from LogDate table
    LogDate_Selected = LogDate[LogDate]{0}, // Extracts the first value from the Date column in LogDate table
    
    // Filter for rows where LogDate matches LogDate_Selected
    FilteredRows = Table.SelectRows(FilterNWSA, each [LogDate] = LogDate_Selected),
  #"Choose columns" = Table.SelectColumns(FilteredRows, {"DataSourceFilename"}),
  #"Renamed columns" = Table.RenameColumns(#"Choose columns", {{"DataSourceFilename", "NWSA_Ingest_Filename"}})
in
    #"Renamed columns";
[Description = "TODO: If UID is 44 or 90, then convert gallons to acre-feet"]
shared NWSA_Sheetname = let
    // Load the data source
    Source = DataSourceStatusLog,
    
    // Select necessary columns
    ChooseCols = Table.SelectColumns(Source, {"DataSourceID", "DataSourceSheetname", "LogDate"}),
    
    // Filter for records with DataSourceID of 4
    FilterNWSA = Table.SelectRows(ChooseCols, each ([DataSourceID] = 4)),
    
    // Retrieve the single date from LogDate table
    LogDate_Selected = LogDate[LogDate]{0}, // Extracts the first value from the Date column in LogDate table
    
    // Filter for rows where LogDate matches LogDate_Selected
    FilteredRows = Table.SelectRows(FilterNWSA, each [LogDate] = LogDate_Selected),
  #"Choose columns" = Table.SelectColumns(FilteredRows, {"DataSourceSheetname"}),
  #"Renamed columns" = Table.RenameColumns(#"Choose columns", {{"DataSourceSheetname", "NWSA_Ingest_SheetName"}})
in
    #"Renamed columns";
shared NWSA_Month = let
  Source = ExcelContentExcelSheets(NWSA_Filename, FolderPath_NWSA),
  SheetName = NWSA_Sheetname{0}[NWSA_Ingest_SheetName],
  NavigateSheet = Source{[Item = SheetName, Kind = "Sheet"]}[Data],
  ReplacedErrors = Table.ReplaceErrorValues(NavigateSheet, {{"Column1", null}, {"Column2", null}, {"Column3", null}, {"Column4", null}, {"Column5", null}}),
  IndexRows = Table.AddIndexColumn(ReplacedErrors, "Index", 1, 1, Int64.Type),
  Custom = Table.SelectRows(IndexRows, each List.Contains({2, 7, 8, 9, 14, 15, 16, 18}, [Index])),
  #"Kept top rows" = Table.FirstN(Custom, 1),
  #"Choose columns" = Table.SelectColumns(#"Kept top rows", {"Column1"}),
  #"Renamed columns" = Table.RenameColumns(#"Choose columns", {{"Column1", "Value"}}),
  #"Added custom" = Table.AddColumn(#"Renamed columns", "CellName", each "A2"),
  #"Reordered columns" = Table.ReorderColumns(#"Added custom", {"CellName", "Value"}),
  ChangeType = Table.TransformColumnTypes(#"Reordered columns", {{"CellName", type text}, {"Value", type text}}),
  LogDate = LogDate,
  Add_LogDateCol = Table.AddColumn(ChangeType, "Date", each List.First(LogDate[LogDate]), type date),
  ReorderCols = Table.ReorderColumns(Add_LogDateCol, {"Date", "CellName", "Value"})
in
  ReorderCols;
shared NWSA_MeterReading = let
    Source = ExcelContentExcelSheets(NWSA_Filename, FolderPath_NWSA),
    SheetName = NWSA_Sheetname{0}[NWSA_Ingest_SheetName],
    NavigateSheet = Source{[Item = SheetName, Kind = "Sheet"]}[Data],
    ReplacedErrors = Table.ReplaceErrorValues(NavigateSheet, {{"Column1", null}, {"Column2", null}, {"Column3", null}, {"Column4", null}, {"Column5", null}}),
    IndexRows = Table.AddIndexColumn(ReplacedErrors, "Index", 1, 1, Int64.Type),
    Custom = Table.SelectRows(IndexRows, each List.Contains({2, 7, 8, 9, 14, 15, 16, 18}, [Index])),
    #"Removed top rows" = Table.Skip(Custom, 1),
    #"Removed bottom rows" = Table.RemoveLastN(#"Removed top rows", 4),
    #"Choose columns" = Table.SelectColumns(#"Removed bottom rows", {"Column2", "Column4"}),
    #"Changed column type" = Table.TransformColumnTypes(#"Choose columns", {{"Column2", type number}, {"Column4", type number}}),
    #"Unpivoted columns" = Table.UnpivotOtherColumns(#"Changed column type", {}, "Attribute", "Value"),
    #"Added index" = Table.AddIndexColumn(#"Unpivoted columns", "Index", 0, 1, Int64.Type),
    #"Renamed columns" = Table.RenameColumns(#"Added index", {{"Attribute", "CellName"}}),
    #"Merged columns" = Table.CombineColumns(Table.TransformColumnTypes(#"Renamed columns", {{"Index", type text}}), {"CellName", "Index"}, Combiner.CombineTextByDelimiter("_", QuoteStyle.None), "CellName (2)"),
    #"Reordered columns" = Table.ReorderColumns(#"Merged columns", {"CellName (2)", "Value"}),
    #"Renamed columns 1" = Table.RenameColumns(#"Reordered columns", {{"CellName (2)", "CellName"}}),
    // List of old and new values
    replacements = {
        {"Column2_0", "B7"},
        {"Column4_1", "D7"},
        {"Column2_2", "B8"},
        {"Column4_3", "D8"},
        {"Column2_4", "B9"},
        {"Column4_5", "D9"}
    },
    // Function to apply replacements
    ReplaceValues = List.Accumulate(replacements, #"Renamed columns 1", (state, current) =>
        Table.ReplaceValue(state, current{0}, current{1}, Replacer.ReplaceText, {"CellName"})
    ),
  #"Changed column type 1" = Table.TransformColumnTypes(ReplaceValues, {{"Value", type text}}),
    LogDate = LogDate,
  Add_LogDateCol = Table.AddColumn(#"Changed column type 1", "Date", each List.First(LogDate[LogDate]), type date),
  ReorderCols = Table.ReorderColumns(Add_LogDateCol, {"Date", "CellName", "Value"})
in
    ReorderCols;
shared NWSA_ReturnFlow = let
  Source = ExcelContentExcelSheets(NWSA_Filename, FolderPath_NWSA),
  SheetName = NWSA_Sheetname{0}[NWSA_Ingest_SheetName],
  NavigateSheet = Source{[Item = SheetName, Kind = "Sheet"]}[Data],
  ReplacedErrors = Table.ReplaceErrorValues(NavigateSheet, {{"Column1", null}, {"Column2", null}, {"Column3", null}, {"Column4", null}, {"Column5", null}}),
  IndexRows = Table.AddIndexColumn(ReplacedErrors, "Index", 1, 1, Int64.Type),
  Custom = Table.SelectRows(IndexRows, each List.Contains({14, 15, 16}, [Index])),
  #"Choose columns" = Table.SelectColumns(Custom, {"Column4", "Column5"}),
  #"Changed column type" = Table.TransformColumnTypes(#"Choose columns", {{"Column4", type number}, {"Column5", type number}}),
  #"Rounded off" = Table.TransformColumns(#"Changed column type", {{"Column5", each Number.Round(_, 4), type number}}),
  #"Replaced value" = Table.ReplaceValue(#"Rounded off", null, -999999, Replacer.ReplaceValue, {"Column5"}),
  #"Unpivoted columns" = Table.UnpivotOtherColumns(#"Replaced value", {}, "Attribute", "Value"),
  #"Changed column type 1" = Table.TransformColumnTypes(#"Unpivoted columns", {{"Value", type text}}),
  #"Replaced value 1" = Table.ReplaceValue(#"Changed column type 1", "-999999", "ReplaceWithNull", Replacer.ReplaceText, {"Value"}),
  #"Added index" = Table.AddIndexColumn(#"Replaced value 1", "Index", 0, 1, Int64.Type),
  #"Merged columns" = Table.CombineColumns(Table.TransformColumnTypes(#"Added index", {{"Index", type text}}), {"Attribute", "Index"}, Combiner.CombineTextByDelimiter("_", QuoteStyle.None), "CellName"),
  #"Reordered columns" = Table.ReorderColumns(#"Merged columns", {"CellName", "Value"}),
      // List of old and new values
    replacements = {
        {"Column4_0", "D14"},
        {"Column5_1", "E14"},
        {"Column4_2", "D15"},
        {"Column5_3", "E15"},
        {"Column4_4", "D16"},
        {"Column5_5", "E16"}
    },
    // Function to apply replacements
    ReplaceValues = List.Accumulate(replacements, #"Reordered columns", (state, current) =>
        Table.ReplaceValue(state, current{0}, current{1}, Replacer.ReplaceText, {"CellName"})
    ),
    LogDate = LogDate,
  Add_LogDateCol = Table.AddColumn(ReplaceValues, "Date", each List.First(LogDate[LogDate]), type date),
  ReorderCols = Table.ReorderColumns(Add_LogDateCol, {"Date", "CellName", "Value"})
in
    ReorderCols;
[Description = "Be sure MAS and Totalizer are imported. This step gets the data imported from the totalizer data and sums over UIDs: 26, 106, 70, 96, 69, 24, 109, 65."]
shared NWSA_TotalRG4462 = let
  Source = Totalizers_Timeseries_History,
  FilterIntel = Table.SelectRows(Source, each List.Contains({26, 106, 70, 96, 69, 24, 109, 65}, [UID])),
  LogDate = LogDate,
  RecordLogDate = if Table.RowCount(LogDate) > 0 then LogDate{0}[LogDate] else null,
  MatchLogDate = Table.SelectRows(FilterIntel, each [LogDate] = RecordLogDate),
  RemoveCols = Table.RemoveColumns(MatchLogDate, {"Comments", "ImportDate", "Source", "HandEntered", "UploadedBy", "UID"}),
  Group_Sum_GW_Provided = Table.Group(RemoveCols, {"LogDate"}, {{"Volume", each List.Sum([Volume]), type nullable number}}),
  Convert_to_KG = Table.TransformColumns(Group_Sum_GW_Provided, {{"Volume", each _ * 325851, type number}}),
  AddCellNameCol = Table.AddColumn(Convert_to_KG, "CellName", each "D22"),
  ReorderCols = Table.ReorderColumns(AddCellNameCol, {"LogDate", "CellName", "Volume"}),
  #"Changed column type" = Table.TransformColumnTypes(ReorderCols, {{"CellName", type text}, {"Volume", type text}}),
  #"Renamed columns" = Table.RenameColumns(#"Changed column type", {{"Volume", "Value"}, {"LogDate", "Date"}})
in
  #"Renamed columns";
[Description = "Need to Import MAS File first for this value to be up to date!"]
shared NWSA_MAS_Intel = let
  Source = Totalizers_Timeseries_MAS,
  FilterIntel = Table.SelectRows(Source, each ([UID] = 15)),
  LogDate = LogDate,
  RecordLogDate = if Table.RowCount(LogDate) > 0 then LogDate{0}[LogDate] else null,
  MatchLogDate = Table.SelectRows(FilterIntel, each [LogDate] = RecordLogDate),
  RemoveCols = Table.RemoveColumns(MatchLogDate, {"Comments", "ImportDate", "Source", "HandEntered", "UploadedBy", "UID"}),
  AddCellNameCol = Table.AddColumn(RemoveCols, "CellName", each "E17"),
  ReorderCols = Table.ReorderColumns(AddCellNameCol, {"LogDate", "CellName", "Volume"}),
  #"Changed column type" = Table.TransformColumnTypes(ReorderCols, {{"CellName", type text}, {"Volume", type text}}),
  #"Renamed columns" = Table.RenameColumns(#"Changed column type", {{"Volume", "Value"}, {"LogDate", "Date"}})
in
  #"Renamed columns";
[Description = "Be sure MAS is imported first. This gets the data imported from MAS ""OtherInput"" tab and grabs the SW to NWSA data. We need it to fill in the report."]
shared NWSA_MAS_SWtoNWSA = let
  Source = Totalizers_Timeseries_MAS,
  FilterIntel = Table.SelectRows(Source, each ([UID] = 89)),
  LogDate = LogDate,
  RecordLogDate = if Table.RowCount(LogDate) > 0 then LogDate{0}[LogDate] else null,
  MatchLogDate = Table.SelectRows(FilterIntel, each [LogDate] = RecordLogDate),
  RemoveCols = Table.RemoveColumns(MatchLogDate, {"Comments", "ImportDate", "Source", "HandEntered", "UploadedBy", "UID"}),
  Convert_to_KG = Table.TransformColumns(RemoveCols, {{"Volume", each _ * 325851, type number}}),
  AddCellNameCol = Table.AddColumn(Convert_to_KG, "CellName", each "D21"),
  ReorderCols = Table.ReorderColumns(AddCellNameCol, {"LogDate", "CellName", "Volume"}),
  #"Changed column type" = Table.TransformColumnTypes(ReorderCols, {{"CellName", type text}, {"Volume", type text}}),
  #"Renamed columns" = Table.RenameColumns(#"Changed column type", {{"Volume", "Value"}, {"LogDate", "Date"}})
in
  #"Renamed columns";
shared IncomingReportScrape_NWSA = let
  Source = Table.Combine({NWSA_Month, NWSA_MeterReading, NWSA_ReturnFlow, NWSA_TotalRG4462, NWSA_MAS_Intel, NWSA_MAS_SWtoNWSA}),
  #"Renamed columns" = Table.RenameColumns(Source, {{"Date", "LogDate"}}),
  #"File Exists" = try ExcelContentExcelSheets(NWSA_Filename, FolderPath_NWSA) otherwise "FileDoesNotExist",
  // Cases:
  // 1. File exists, no transformation errors - This query should return data (Success)
  // 2. File does not exist - This query should return an empty table (Success)
  // ---> We want to be able to ingest MAS even if NWSA file is not present yet.
  // 3. File exists, but has transformation errors - This query should surface the error (Error)
  #"Handle Errors" = if #"File Exists" = "FileDoesNotExist" then #table({}, {}) else #"Renamed columns"
in
  #"Handle Errors";
[Description = "TODO: If UID is 44 or 90, then convert gallons to acre-feet"]
shared IncomingReportScrape_NWSA_History = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Table.TransformColumnTypes(Source{[Name = "IncomingReportScrape_NWSA"]}[Data], {{"LogDate", type date}})
in
  #"Navigation 1";
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "IncomingReportScrape_NWSA_Merge_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "LogDate", DestinationColumnName = "LogDate"], [SourceColumnName = "CellName", DestinationColumnName = "CellName"], [SourceColumnName = "Value", DestinationColumnName = "Value"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared IncomingReportScrape_NWSA_Merge = let
  Source = fxUpsert(IncomingReportScrape_NWSA, IncomingReportScrape_NWSA_History, {"LogDate", "CellName"}),
  #"Sorted rows" = Table.Sort(Source, {{"LogDate", Order.Descending}, {"CellName", Order.Ascending}})
in
  #"Sorted rows";
shared Totalizers_Timeseries_MeterReadings = let
  Source = ExcelContentExcelSheets(NWSA_Filename, FolderPath_NWSA),
  SheetName = NWSA_Sheetname{0}[NWSA_Ingest_SheetName],
  NavigateSheet = Source{[Item = SheetName, Kind = "Sheet"]}[Data],
  ReplacedErrors = Table.ReplaceErrorValues(NavigateSheet, {{"Column1", null}, {"Column2", null}, {"Column3", null}, {"Column4", null}, {"Column5", null}}),
  #"Removed top rows" = Table.Skip(ReplacedErrors, 6),
  #"Removed other columns" = Table.SelectColumns(#"Removed top rows", {"Column2", "Column4"}),
  #"Renamed columns" = Table.RenameColumns(#"Removed other columns", {{"Column2", "90"}, {"Column4", "44"}}),
  #"Kept top rows" = Table.FirstN(#"Renamed columns", 1),
  #"Unpivoted columns" = Table.UnpivotOtherColumns(#"Kept top rows", {}, "Attribute", "Value"),
  #"Renamed columns 1" = Table.RenameColumns(#"Unpivoted columns", {{"Attribute", "UID"}, {"Value", "Volume"}}),
  ChangeType = Table.TransformColumnTypes(#"Renamed columns 1", {{"Volume", type number}, {"UID", Int64.Type}}),
  Totalizer_LogDate = LogDate,
  Add_LogDate_Columns = Table.AddColumn(ChangeType, "Date", each List.First(Totalizer_LogDate[LogDate]), type date),
  Add_Comments_Col = Table.AddColumn(Add_LogDate_Columns, "Comments", each ""),
  Add_ImportDate_Col = Table.AddColumn(Add_Comments_Col, "ImportDate", each Date.From(DateTime.LocalNow())),
  NWSA_Filename = NWSA_Filename,
  NWSA_Filename_Record = NWSA_Filename{0}[NWSA_Ingest_Filename],
  Add_Source_Col = Table.AddColumn(Add_ImportDate_Col, "Source", each NWSA_Filename_Record),
  Add_HandEntered_Col = Table.AddColumn(Add_Source_Col, "HandEntered", each "FALSE"),
  UploadedBy = UploadedBy,
  UploadedBy_Record = UploadedBy{0}[UploadedBy],
  Add_UploadedBy_Col = Table.AddColumn(Add_HandEntered_Col, "UploadedBy", each UploadedBy_Record),
  Change_NewCol_Type = Table.TransformColumnTypes(Add_UploadedBy_Col, {{"UploadedBy", type text}, {"HandEntered", type logical}, {"Source", type text}, {"ImportDate", type date}, {"Comments", type text}}),
  #"Reordered columns" = Table.ReorderColumns(Change_NewCol_Type, {"UID", "Date", "Volume", "Comments", "ImportDate", "Source", "HandEntered", "UploadedBy"}),
  #"Renamed columns 2" = Table.RenameColumns(#"Reordered columns", {{"Date", "LogDate"}}),
  #"Catch Errors" = try #"Renamed columns 2" otherwise #table({}, {})

in
  #"Catch Errors";
shared Totalizers_Timeseries_ReturnFlowRG4462 = let
    Source = Table.TransformColumnTypes(IncomingReportScrape_NWSA_Merge, {{"LogDate", type date}}),
    #"Filtered rows 1" = Table.SelectRows(Source, each ([CellName] = "D21" or [CellName] = "D22" or [CellName] = "E16" or [CellName] = "E17")),
  #"Filtered rows 2" = Table.SelectRows(#"Filtered rows 1", each [LogDate] = Settings{0}[LogDate]),
    #"Changed column type" = Table.TransformColumnTypes(#"Filtered rows 2", {{"Value", type number}}),
    ConvertD21D22_to_AcreFeet = Table.TransformColumnTypes(Table.AddColumn(#"Changed column type", "Adjusted Value", each if [CellName] = "D21" or [CellName] = "D22" then [Value] / 325851 else [Value]), {{"Adjusted Value", type number}}),
    RemoveCols = Table.RemoveColumns(ConvertD21D22_to_AcreFeet, {"Value"}),
    RenameCols = Table.RenameColumns(RemoveCols, {{"Adjusted Value", "Value"}}),
    
    // Summing the values for D21 and D22
    Sum_D21_D22 = Table.AddColumn(RenameCols, "SumD21D22", each if [CellName] = "D21" or [CellName] = "D22" then [Value] else 0),
    Group_Sum = Table.Group(Sum_D21_D22, {}, {{"Sum", each List.Sum([SumD21D22]), type number}}),
    
    LogDate = try RenameCols{0}[LogDate] otherwise null,

    // Prepare the new row to be added
    NewRow = [
        LogDate = LogDate,  
        CellName = "E23",
        Value = Group_Sum{0}[Sum]
    ],
    
    // Debugging: Inspect the structure of RenameCols and NewRow
    RenameCols_ColumnNames = Table.ColumnNames(RenameCols),
    RenameCols_Sample = Table.FirstN(RenameCols, 5),
    NewRow_Structure = NewRow,

    // Append the new row
    AddRowForE23 = Table.InsertRows(RenameCols, Table.RowCount(RenameCols), {NewRow}),

    // Safeguard for D22 and E23
    D22_Records = Table.SelectRows(AddRowForE23, each [CellName] = "D22"),
    Value_D22 = if Table.RowCount(D22_Records) > 0 then List.First(D22_Records[Value]) else null,

    E23_Records = Table.SelectRows(AddRowForE23, each [CellName] = "E23"),
    Value_E23 = if Table.RowCount(E23_Records) > 0 then List.First(E23_Records[Value]) else null,

    NewRow_B24 = [
        LogDate = LogDate,
        CellName = "B24",
        Value = if Value_D22 <> null and Value_E23 <> null then Value_D22 / Value_E23 else null
    ],
    
    // Append the new row for B24
    AddRowForB24 = Table.InsertRows(AddRowForE23, Table.RowCount(AddRowForE23), {NewRow_B24}),

    // Safeguard for E16 and E17
    E16_Records = Table.SelectRows(AddRowForB24, each [CellName] = "E16"),
    Value_E16 = if Table.RowCount(E16_Records) > 0 then List.First(E16_Records[Value]) else null,

    E17_Records = Table.SelectRows(AddRowForB24, each [CellName] = "E17"),
    Value_E17 = if Table.RowCount(E17_Records) > 0 then List.First(E17_Records[Value]) else null,

    NewRow_E18 = [
        LogDate = LogDate,
        CellName = "E18",
        Value = if Value_E16 <> null and Value_E17 <> null then Value_E16 - Value_E17 else null
    ],
    
    // Append the new row for E18
    AddRowForE18 = Table.InsertRows(AddRowForB24, Table.RowCount(AddRowForB24), {NewRow_E18}),

    // Safeguard for E18 and B24
    E18_Records = Table.SelectRows(AddRowForE18, each [CellName] = "E18"),
    Value_E18 = if Table.RowCount(E18_Records) > 0 then List.First(E18_Records[Value]) else null,

    B24_Records = Table.SelectRows(AddRowForE18, each [CellName] = "B24"),
    Value_B24 = if Table.RowCount(B24_Records) > 0 then List.First(B24_Records[Value]) else null,

    NewRow_E26 = [
        LogDate = LogDate,
        CellName = "E26",
        Value = if Value_E18 <> null and Value_B24 <> null then Value_E18 * Value_B24 else null
    ],
    
    // Append the new row for E26
    AddRowForE26 = Table.InsertRows(AddRowForE18, Table.RowCount(AddRowForE18), {NewRow_E26}),
    
    // Continue with the rest of your steps...
    #"Filtered rows" = Table.SelectRows(AddRowForE26, each ([CellName] = "E26")),
    #"Renamed columns" = Table.RenameColumns(#"Filtered rows", {{"CellName", "UID"}, {"Value", "Volume"}}),
    #"Replaced value" = Table.ReplaceValue(#"Renamed columns", "E26", "60", Replacer.ReplaceText, {"UID"}),
    #"Changed column type 1" = Table.TransformColumnTypes(#"Replaced value", {{"UID", Int64.Type}}),
    Add_Comments_Col = Table.AddColumn(#"Changed column type 1", "Comments", each ""),
    Add_ImportDate_Col = Table.AddColumn(Add_Comments_Col, "ImportDate", each Date.From(DateTime.LocalNow())),
    NWSA_Filename = NWSA_Filename,
    NWSA_Filename_Record = NWSA_Filename{0}[NWSA_Ingest_Filename],
    Add_Source_Col = Table.AddColumn(Add_ImportDate_Col, "Source", each NWSA_Filename_Record),
    Add_HandEntered_Col = Table.AddColumn(Add_Source_Col, "HandEntered", each "FALSE"),
    UploadedBy = UploadedBy,
    UploadedBy_Record = UploadedBy{0}[UploadedBy],
    Add_UploadedBy_Col = Table.AddColumn(Add_HandEntered_Col, "UploadedBy", each UploadedBy_Record),
    Change_NewCol_Type = Table.TransformColumnTypes(Add_UploadedBy_Col, {{"UploadedBy", type text}, {"HandEntered", type logical}, {"Source", type text}, {"ImportDate", type date}, {"Comments", type text}}),
    #"Reordered columns" = Table.ReorderColumns(Change_NewCol_Type, {"UID", "LogDate", "Volume", "Comments", "ImportDate", "Source", "HandEntered", "UploadedBy"}),
  #"Catch Errors" = try #"Reordered columns" otherwise #table({}, {})
in
    #"Catch Errors";
shared Totalizers_Timeseries = let
  Source = Table.Combine({Totalizers_Timeseries_MeterReadings, Totalizers_Timeseries_ReturnFlowRG4462, Totalizers_Timeseries_MAS}),
  #"Filtered rows" = Table.SelectRows(Source, each [LogDate] <> null and [LogDate] <> "")
in
  #"Filtered rows";
[Description = "TODO: If UID is 44 or 90, then convert gallons to acre-feet"]
shared Totalizers_Timeseries_History = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Table.TransformColumnTypes(Source{[Name = "Totalizer_Timeseries"]}[Data], {{"LogDate", type date}, {"ImportDate", type date}})
in
  #"Navigation 1";
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "Totalizers_Timeseries_Merge_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "UID", DestinationColumnName = "UID"], [SourceColumnName = "LogDate", DestinationColumnName = "LogDate"], [SourceColumnName = "Volume", DestinationColumnName = "Volume"], [SourceColumnName = "Comments", DestinationColumnName = "Comments"], [SourceColumnName = "ImportDate", DestinationColumnName = "ImportDate"], [SourceColumnName = "Source", DestinationColumnName = "Source"], [SourceColumnName = "HandEntered", DestinationColumnName = "HandEntered"], [SourceColumnName = "UploadedBy", DestinationColumnName = "UploadedBy"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared Totalizers_Timeseries_Merge = let
  Source = fxUpsert(Totalizers_Timeseries, Totalizers_Timeseries_History, {"UID", "LogDate"}),
  #"Sorted rows" = Table.Sort(Source, {{"LogDate", Order.Descending}})
in
  #"Sorted rows";
shared SQLDatabaseID = let
  SQLDatabaseID = Variable.Value("$(/**/FabricVariables_ABCWUA/SQLDatabaseID)")
in
  SQLDatabaseID;
shared Root = let
  Root = Variable.Value("$(/**/FabricVariables_ABCWUA/Root)")
in
  Root;
shared MAS_Readings_Other_Merge_DataDestination = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "bdcf4a59-0a55-4c35-9d8b-95ec36b5b700"]}[Data],
  Navigation_2 = Navigation_1{[sqlId = "1a7bf265-227a-4269-a0c3-763ab6017e39"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  TableNavigation = Navigation_3{[Name = "MAS_Readings_Other"]}[Data]
in
  TableNavigation;
shared MAS_Readings_Merge_DataDestination = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "bdcf4a59-0a55-4c35-9d8b-95ec36b5b700"]}[Data],
  Navigation_2 = Navigation_1{[sqlId = "1a7bf265-227a-4269-a0c3-763ab6017e39"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  TableNavigation = Navigation_3{[Name = "MAS_Readings"]}[Data]
in
  TableNavigation;
shared MAS_Status_Merge_DataDestination = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "bdcf4a59-0a55-4c35-9d8b-95ec36b5b700"]}[Data],
  Navigation_2 = Navigation_1{[sqlId = "1a7bf265-227a-4269-a0c3-763ab6017e39"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  TableNavigation = Navigation_3{[Name = "MAS_Status"]}[Data]
in
  TableNavigation;
shared IncomingReportScrape_NWSA_Merge_DataDestination = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "bdcf4a59-0a55-4c35-9d8b-95ec36b5b700"]}[Data],
  Navigation_2 = Navigation_1{[sqlId = "1a7bf265-227a-4269-a0c3-763ab6017e39"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  TableNavigation = Navigation_3{[Name = "IncomingReportScrape_NWSA"]}[Data]
in
  TableNavigation;
shared Totalizers_Timeseries_Merge_DataDestination = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "bdcf4a59-0a55-4c35-9d8b-95ec36b5b700"]}[Data],
  Navigation_2 = Navigation_1{[sqlId = "1a7bf265-227a-4269-a0c3-763ab6017e39"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  TableNavigation = Navigation_3{[Name = "Totalizer_Timeseries"]}[Data]
in
  TableNavigation;
