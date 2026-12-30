[StagingDefinition = [Kind = "FastCopy"]]
section Section1;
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
shared Datestamp_Start = let
  Source = if ManualDateOverride = null then Date.StartOfMonth(Date.AddMonths(Date.From(DateTime.LocalNow()), -1)) else Date.StartOfMonth(Date.AddMonths(ManualDateOverride, 0))
in
  Source;
shared Datestamp_End = let
  Source = if ManualDateOverride = null then Date.StartOfMonth(Date.AddMonths(Date.From(DateTime.LocalNow()), 0)) else Date.StartOfMonth(Date.AddMonths(ManualDateOverride, 1))
in
  Source;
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
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Source{[Name = "Totalizer_Dim_Table"]}[Data],
  #"Sorted rows" = Table.Sort(#"Navigation 1", {{"UID", Order.Ascending}})
in
  #"Sorted rows";
shared Totalizers_Source_SQL = let
  Source = Sql.Database("sql19cluster", "OPSABCWTP", [Query = "SELECT *#(lf)FROM (#(lf)    SELECT readings.datestamp AS RecordDate, #(lf)           tagid.name, #(lf)           readings.VARID, #(lf)           readings.CURVALUE AS 'KGs/Day',#(lf)           ROW_NUMBER() OVER (PARTITION BY tagid.name, CAST(readings.DATESTAMP AS DATE) ORDER BY readings.datestamp ASC) AS rn#(lf)    FROM VARDESC AS tagid#(lf)    JOIN DATADDF AS readings ON tagid.VARID = readings.VARID#(lf)    WHERE tagid.NAME IN ('ATRWP1TOT','ATRWP2TOT','ATRWP3TOT','ATRWP4TOT','BURWP1TOT','BURWP2TOT','BURWP3TOT','BURWP4TOT','BURWP5TOT','CHWWP1TOT','CHWWP2TOT','CHWWP3TOT','CHWWP4TOT','CHWWP5TOT',#(lf)  'COLWP1TOT','COLWP2TOT','CORWP1TOT','CORWP2TOT','DURWP1TOT','DURWP2TOT','DURWP3TOT','DURWP5TOT','DURWP6TOT','DURWP7TOT','EUBWP1TOT','EUBWP3TOT','EUBWP4TOT','EUBWP6TOT',#(lf)  'EUBWP7TOT','EUBWP8TOT','GONWP1TOT','GONWP2TOT','GONWP3TOT','GRIWP1TOT','GRIWP3TOT','GRIWP4TOT','LDRWP1TOT','LDRWP2TOT','LDRWP3TOT','LDRWP4TOT','LEAWP1TOT','LEAWP2TOT',#(lf)  'LEAWP3TOT','LOMWP1TOT','LOMWP5TOT','LOMWP6TOT','PONWP2TOT','RIDWP1TOT','RIDWP2TOT','RIDWP3TOT','RIDWP4TOT','RIDWP5TOT','SBAWP1TOT','THSWP1TOT','THSWP4TOT','THSWP5TOT',#(lf)  'THSWP6TOT','THSWP7TOT','THSWP8TOT','VCLWP1TOT','VCLWP2TOT','VCLWP3TOT','VLAWP1TOT','VLAWP2TOT','VLAWP3TOT','VLAWP4TOT','VLAWP5TOT','VLAWP6TOT','WAWWP1TOT','WAWWP2TOT',#(lf)  'WKRWP1TOT','WKRWP2TOT','WKRWP3TOT','WKRWP4TOT','YALWP1TOT','YALWP2TOT','YALWP3TOT','ZAMWP1TOT','ZAMWP2TOT','BCIWP1TOT','MDCWP1TOT','CRLWP1TOT','CRLWP2TOT','CRLWP3TOT',#(lf)  'CRLWP4TOT','CRLWP5TOT','CRLWP7TOT','CRLWP8TOT','CRLWP9TOT','ALAPSTOT','DFEFQIT_E02_KG','DFWFQIT_W02_KG','SWRPPS_NTOT_KG','SWRPPS_STOT_KG','ADOPSTOT') #(lf)    AND CAST(readings.DATESTAMP AS DATE) IN (#(lf)        '"&Date.ToText(Datestamp_Start)&"',#(lf)        '"&Date.ToText(Datestamp_End)&"'#(lf)    )#(lf)) ranked#(lf)WHERE rn = 1#(lf)ORDER BY RecordDate, name;", EnableCrossDatabaseFolding = true]),
  #"Replaced value" = Table.ReplaceValue(Source, "EUBWP1TOT", "LOVWP1TOT", Replacer.ReplaceText, {"name"}),
  #"Replaced value 1" = Table.ReplaceValue(#"Replaced value", "EUBWP3TOT", "LOVWP3TOT", Replacer.ReplaceText, {"name"}),
  #"Replaced value 2" = Table.ReplaceValue(#"Replaced value 1", "EUBWP4TOT", "LOVWP4TOT", Replacer.ReplaceText, {"name"}),
  #"Replaced value 3" = Table.ReplaceValue(#"Replaced value 2", "EUBWP6TOT", "LOVWP6TOT", Replacer.ReplaceText, {"name"}),
  #"Replaced value 4" = Table.ReplaceValue(#"Replaced value 3", "EUBWP7TOT", "LOVWP7TOT", Replacer.ReplaceText, {"name"}),
  #"Replaced value 5" = Table.ReplaceValue(#"Replaced value 4", "EUBWP8TOT", "LOVWP8TOT", Replacer.ReplaceText, {"name"}),
  #"Replaced value 6" = Table.ReplaceValue(#"Replaced value 5", "ADOPSTOT", "ADO Overflow TOT", Replacer.ReplaceText, {"name"})
in
  #"Replaced value 6";
shared Totalizers_Cumulative_Stage = let
  Source = Totalizers_Source_SQL,
  #"Changed column type 1" = Table.TransformColumnTypes(Source, {{"RecordDate", type date}}),
  #"Removed columns" = Table.RemoveColumns(#"Changed column type 1", {"rn", "VARID"}),
  #"Renamed columns" = Table.RenameColumns(#"Removed columns", {{"RecordDate", "Date"}, {"name", "Flow Totalizers"}, {"KGs/Day", "Cumulative_KG"}}),
  #"Added custom" = Table.TransformColumnTypes(Table.AddColumn(#"Renamed columns", "LogDate", each Date.AddDays([Date], 14)), {{"LogDate", type date}}),
  #"Merged queries" = Table.NestedJoin(#"Added custom", {"Flow Totalizers"}, Totalizers_Dim, {"Totalizer_ID"}, "Totalizers_Dim", JoinKind.LeftOuter),
  #"Expanded Totalizers_Dim" = Table.ExpandTableColumn(#"Merged queries", "Totalizers_Dim", {"UID"}, {"UID"}),
  #"Changed column type" = Table.TransformColumnTypes(#"Expanded Totalizers_Dim", {{"Cumulative_KG", type number}}),
  #"Sorted rows" = Table.Sort(#"Changed column type", {{"Flow Totalizers", Order.Ascending}, {"Date", Order.Ascending}})
in
  #"Sorted rows";
shared Totalizers_Cumulative_EarlierDate = let
  Source = Totalizers_Cumulative_Stage,
  #"Sorted rows" = Table.Sort(Source, {{"Date", Order.Ascending}}),
  #"Removed other columns" = Table.SelectColumns(#"Sorted rows", {"Date"}),
  #"Kept top rows" = Table.FirstN(#"Removed other columns", 1)
in
  #"Kept top rows";
shared Totalizers_Cumulative_LaterDate = let
  Source = Totalizers_Cumulative_Stage,
  #"Sorted rows" = Table.Sort(Source, {{"Date", Order.Descending}}),
  #"Removed other columns" = Table.SelectColumns(#"Sorted rows", {"Date"}),
  #"Kept top rows" = Table.FirstN(#"Removed other columns", 1)
in
  #"Kept top rows";
shared Totalizers_Cumulative_Corrections = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Table.TransformColumnTypes(Source{[Name = "Totalizer_Timeseries_Cumulative_Corrections"]}[Data], {{"Date", type date}}),
  #"Sorted rows" = Table.Sort(#"Navigation 1", {{"UID", Order.Ascending}}),
  #"Filtered rows" = Table.SelectRows(#"Sorted rows", each [Date] = Table.FirstValue(Totalizers_Cumulative_EarlierDate) or [Date] = Table.FirstValue(Totalizers_Cumulative_LaterDate)),
  #"Renamed columns" = Table.RenameColumns(#"Filtered rows", {{"Cumulative_KG_Corrected", "Cumulative_KG"}}),
  LogDate = Table.TransformColumnTypes(Table.AddColumn(#"Renamed columns", "LogDate", each #date(Date.Year([Date]), Date.Month([Date]), 15)), {{"LogDate", type date}}),
  #"Merged queries" = Table.NestedJoin(LogDate, {"UID"}, Totalizers_Dim, {"UID"}, "Totalizers_Dim", JoinKind.LeftOuter),
  #"Expanded Totalizers_Dim" = Table.ExpandTableColumn(#"Merged queries", "Totalizers_Dim", {"Totalizer_ID"}, {"Totalizer_ID"}),
  #"Renamed columns 1" = Table.RenameColumns(#"Expanded Totalizers_Dim", {{"Totalizer_ID", "Flow Totalizers"}}),
  #"Reordered columns" = Table.ReorderColumns(#"Renamed columns 1", {"Date", "Flow Totalizers", "Cumulative_KG", "LogDate", "UID"})
in
  #"Reordered columns";
shared Totalizers_Cumulative_Stage_Corrected = let
  Source = fxUpsert(Totalizers_Cumulative_Corrections, Totalizers_Cumulative_Stage, {"Date","UID"}),
  #"Sorted rows" = Table.Sort(Source, {{"Flow Totalizers", Order.Ascending}, {"Date", Order.Ascending}})
in
  #"Sorted rows";
shared Totalizers_Cumulative = let
  Source = Totalizers_Cumulative_Stage_Corrected,
  #"Removed other columns" = Table.SelectColumns(Source, {"Cumulative_KG", "Date", "UID"}),
  #"Reordered columns" = Table.ReorderColumns(#"Removed other columns", {"Date", "UID", "Cumulative_KG"}),
  #"Sorted rows" = Table.Sort(#"Reordered columns", {{"UID", Order.Ascending}, {"Date", Order.Ascending}})
in
  #"Sorted rows";
[Description = "TODO: If UID is 44 or 90, then convert gallons to acre-feet"]
shared Totalizers_Cumulative_History = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Table.TransformColumnTypes(Source{[Name = "Totalizer_Timeseries_Cumulative"]}[Data], {{"Date", type date}})
in
  #"Navigation 1";
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "Totalizers_Cumulative_Merge_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "Date", DestinationColumnName = "Date"], [SourceColumnName = "UID", DestinationColumnName = "UID"], [SourceColumnName = "Cumulative_KG", DestinationColumnName = "Cumulative_KG"], [SourceColumnName = "Comments", DestinationColumnName = "Comments"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared Totalizers_Cumulative_Merge = let
  Source = fxUpsert(Totalizers_Cumulative, Totalizers_Cumulative_History, {"UID", "Date"}),
  #"Changed column type" = Table.TransformColumnTypes(Source, {{"UID", Int64.Type}})
in
  #"Changed column type";
shared Totalizers_Cumulative_Resets = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Source{[Name = "Totalizer_Timeseries_Cumulative_Resets"]}[Data],
  #"Sorted rows" = Table.Sort(#"Navigation 1", {{"UID", Order.Ascending}}),
  #"Filtered rows" = Table.SelectRows(#"Sorted rows", each ([Month] = Date.Month(Datestamp_Start) and [Year] = Date.Year(Datestamp_Start))),
  #"Choose columns" = Table.SelectColumns(#"Filtered rows", {"UID", "PreResetFinalReading", "PostResetInitialReading", "Comments"})
in
  #"Choose columns";
shared Totalizers_Volume = let
  Source = Totalizers_Cumulative_Stage_Corrected,
  #"Filtered rows" = Table.SelectRows(Source, each ([Date] = Table.FirstValue(Totalizers_Cumulative_LaterDate))),
  #"Renamed columns" = Table.RenameColumns(#"Filtered rows", {{"Date", "Date_Later"}, {"Cumulative_KG", "Cumulative_KG_Later"}}),
  #"Added custom" = Table.TransformColumnTypes(Table.AddColumn(#"Renamed columns", "Date_Earlier", each Table.FirstValue(Totalizers_Cumulative_EarlierDate)), {{"Date_Earlier", type date}}),
  #"Merged queries" = Table.NestedJoin(#"Added custom", {"Date_Earlier", "Flow Totalizers"}, Totalizers_Cumulative_Stage_Corrected, {"Date", "Flow Totalizers"}, "Totalizers_Cumulative", JoinKind.LeftOuter),
  #"Expanded Totalizers_Cumulative" = Table.ExpandTableColumn(#"Merged queries", "Totalizers_Cumulative", {"Cumulative_KG"}, {"Cumulative_KG_Earlier"}),
  #"Changed column type" = Table.TransformColumnTypes(#"Expanded Totalizers_Cumulative", {{"Cumulative_KG_Later", type number}, {"Cumulative_KG_Earlier", type number}}),
  #"Merged queries 1" = Table.NestedJoin(#"Changed column type", {"UID"}, Totalizers_Cumulative_Resets, {"UID"}, "Totalizers_Cumulative_Resets", JoinKind.LeftOuter),
  #"Expanded Totalizers_Cumulative_Resets" = Table.ExpandTableColumn(#"Merged queries 1", "Totalizers_Cumulative_Resets", {"PreResetFinalReading", "PostResetInitialReading", "Comments"}, {"Reset.PreResetFinalReading", "Reset.PostResetInitialReading", "Reset.Comments"}),
  Volume_KG = Table.TransformColumnTypes(Table.AddColumn(#"Expanded Totalizers_Cumulative_Resets", "Volume_KG", each if [Reset.PreResetFinalReading] = null then
[Cumulative_KG_Later] - [Cumulative_KG_Earlier] else [Cumulative_KG_Later] + [Reset.PreResetFinalReading] - [Reset.PostResetInitialReading] - [Cumulative_KG_Earlier]), {{"Volume_KG", type number}}),
  #"Sorted rows" = Table.Sort(Volume_KG, {{"UID", Order.Ascending}}),
  #"Added custom 2" = Table.TransformColumnTypes(Table.AddColumn(#"Sorted rows", "Volume_AF", each [Volume_KG] * 1000 / 325851.43), {{"Volume_AF", type number}}),
  #"Added custom 3" = Table.TransformColumnTypes(Table.AddColumn(#"Added custom 2", "Date", each Date.AddDays([Date_Earlier], 14)), {{"Date", type date}}),
  #"Added custom 4" = Table.TransformColumnTypes(Table.AddColumn(#"Added custom 3", "Comments", each [#"Reset.Comments"]), {{"Comments", type text}}),
  #"Removed other columns" = Table.SelectColumns(#"Added custom 4", {"Date", "Volume_AF", "Comments", "Flow Totalizers"}),
  #"Renamed columns 1" = Table.RenameColumns(#"Removed other columns", {{"Volume_AF", "Volume"}})
in
  #"Renamed columns 1";
shared Totalizers = let
  Source = Totalizers_Volume,
  RemoveNullTotalizerID = Table.SelectRows(Source, each ([Flow Totalizers] <> null)),
  OrderColumns = Table.ReorderColumns( RemoveNullTotalizerID, {Table.ColumnNames(RemoveNullTotalizerID){3}, Table.ColumnNames(RemoveNullTotalizerID){0}, Table.ColumnNames(RemoveNullTotalizerID){1}, Table.ColumnNames(RemoveNullTotalizerID){2}} ),
  #"Merged queries" = Table.NestedJoin(OrderColumns, {"Flow Totalizers"}, Totalizers_Dim, {"Totalizer_ID"}, "Totalizers_Dim", JoinKind.LeftOuter),
  #"Expanded Totalizers_Dim" = Table.ExpandTableColumn(#"Merged queries", "Totalizers_Dim", {"UID"}, {"UID"}),
  #"Reordered columns 1" = Table.ReorderColumns(#"Expanded Totalizers_Dim", {"UID", "Date", "Flow Totalizers", "Volume", "Comments"}),
  #"Sorted rows 1" = Table.Sort(#"Reordered columns 1", {{"UID", Order.Ascending}}),
  #"Removed columns 2" = Table.RemoveColumns(#"Sorted rows 1", {"Flow Totalizers"}),
  Add_ImportDate_Column = Table.AddColumn(#"Removed columns 2", "ImportDate", each Date.From(DateTime.LocalNow())),
  Add_Source_Column = Table.AddColumn(Add_ImportDate_Column, "Source", each "sql19cluster/OPSABCWTP"),
  Add_HandEntered_Column = Table.AddColumn(Add_Source_Column, "HandEntered", each "FALSE"),
  UploadedBy = UploadedBy,
  UploadedBy_Record = UploadedBy{0}[UploadedBy],
  Add_UploadedBy_Column = Table.AddColumn(Add_HandEntered_Column, "UploadedBy", each UploadedBy_Record),
  ChangeColTypes = Table.TransformColumnTypes(Add_UploadedBy_Column, {{"UploadedBy", type text}, {"HandEntered", type logical}, {"Source", type text}, {"ImportDate", type date}, {"Comments", type text}}),
  #"Sorted rows" = Table.Sort(ChangeColTypes, {{"UID", Order.Ascending}}),
  #"Calculated start of month" = Table.TransformColumns(#"Sorted rows", {{"Date", each Date.StartOfMonth(_), type nullable date}}),
  #"Added custom" = Table.TransformColumnTypes(Table.AddColumn(#"Calculated start of month", "LogDate", each Date.AddDays([Date], 14)), {{"LogDate", type date}}),
  #"Removed columns" = Table.RemoveColumns(#"Added custom", {"Date"}),
  #"Reordered columns" = Table.ReorderColumns(#"Removed columns", {"UID", "LogDate", "Volume", "Comments", "ImportDate", "Source", "HandEntered", "UploadedBy"})
in
    #"Reordered columns";
[Description = "TODO: If UID is 44 or 90, then convert gallons to acre-feet"]
shared Totalizers_History = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Table.TransformColumnTypes(Source{[Name = "Totalizer_Timeseries"]}[Data], {{"LogDate", type date}, {"ImportDate", type date}}),
  #"Sorted rows" = Table.Sort(#"Navigation 1", {{"ImportDate", Order.Descending}})
in
  #"Sorted rows";
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "Totalizers_Merge_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "UID", DestinationColumnName = "UID"], [SourceColumnName = "LogDate", DestinationColumnName = "LogDate"], [SourceColumnName = "Volume", DestinationColumnName = "Volume"], [SourceColumnName = "Comments", DestinationColumnName = "Comments"], [SourceColumnName = "ImportDate", DestinationColumnName = "ImportDate"], [SourceColumnName = "Source", DestinationColumnName = "Source"], [SourceColumnName = "HandEntered", DestinationColumnName = "HandEntered"], [SourceColumnName = "UploadedBy", DestinationColumnName = "UploadedBy"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared Totalizers_Merge = let
  Source = fxUpsert(Totalizers, Totalizers_History, {"UID", "LogDate"}),
  #"Sorted rows" = Table.Sort(Source, {{"UID", Order.Ascending}, {"LogDate", Order.Descending}})
in
  #"Sorted rows";
shared WorkspaceID = let
  WorkspaceID = Variable.Value("$(/**/FabricVariables_ABCWUA/WorkspaceID)")
in
  WorkspaceID;
shared WarehouseID = let
  WarehouseID = Variable.Value("$(/**/FabricVariables_ABCWUA/WarehouseID)")
in
  WarehouseID;
[Description = "Use this parameter to run the Totalizers dataflow for a month retroactively. For example, if you want to calculate usage for October 2025, set this parameter to 10/1/2025. To use the current date, set to null."]
shared ManualDateOverride = null meta [IsParameterQuery = true, IsParameterQueryRequired = false, Type = type date];
shared SQLDatabaseID = let
  SQLDatabaseID = Variable.Value("$(/**/FabricVariables_ABCWUA/SQLDatabaseID)")
in
  SQLDatabaseID;
shared Totalizers_Cumulative_Merge_DataDestination = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "bdcf4a59-0a55-4c35-9d8b-95ec36b5b700"]}[Data],
  Navigation_2 = Navigation_1{[sqlId = "1a7bf265-227a-4269-a0c3-763ab6017e39"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  TableNavigation = Navigation_3{[Name = "Totalizer_Timeseries_Cumulative"]}[Data]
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
