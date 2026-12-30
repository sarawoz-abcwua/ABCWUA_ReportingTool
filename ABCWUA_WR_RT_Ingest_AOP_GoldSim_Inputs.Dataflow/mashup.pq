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
shared Totalizer_Dim = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Source{[Name = "Totalizer_Dim_Table"]}[Data]
in
  #"Navigation 1";
shared Totalizer_Total_GW = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  Navigate = Table.TransformColumnTypes(Source{[Name = "Totalizer_Timeseries"]}[Data], {{"LogDate", type date}, {"ImportDate", type date}}),
  SelectedYear = Settings{0}[Year],
  RemoveCols = Table.RemoveColumns(Navigate, {"Comments", "ImportDate", "Source", "HandEntered", "UploadedBy"}),
  Filtered_by_Year = Table.SelectRows(RemoveCols, each Date.Year([LogDate]) = Settings{0}[Year] - 1),
  Merged_Queries = Table.NestedJoin(Filtered_by_Year, {"UID"}, Totalizer_Dim, {"UID"}, "Totalizer_Dim", JoinKind.LeftOuter),
  Expand_Totalizer_Dim = Table.ExpandTableColumn(Merged_Queries, "Totalizer_Dim", {"Totalizer_ID", "Descr", "Type", "SubType"}, {"Totalizer_ID", "Descr", "Type", "SubType"}),
  Filter_System_NonSystemWells = Table.SelectRows(Expand_Totalizer_Dim, each [SubType] <> "Alamo Reading" and [SubType] <> "ASR PERMIT NO. DP-26" and [SubType] <> "ASR USR-2 Recharge" and [SubType] <> "ASR USR-4 Recharge" and [SubType] <> "ASR USR-4 Recovery" and [SubType] <> "INTEL" and [SubType] <> "Martinsburg Reading" and [SubType] <> "MONTESSA PARK" and [SubType] <> "NPSWRP PERMIT SP 4819" and [SubType] <> "RG-4462 RF" and [SubType] <> "Sandia Peak Svcs" and [SubType] <> "SW to NWSA" and [SubType] <> "SYSTEM TOTAL DWP" and [SubType] <> "Tierra West MHP" and [SubType] <> "TOTAL SWRP DISCHARGE" and [SubType] <> "TOTAL, other entities" and [SubType] <> "Village of Tijeras"),
  RemoveCols2 = Table.RemoveColumns(Filter_System_NonSystemWells, {"Totalizer_ID", "Descr", "Type", "SubType"}),
  AddMonthCol = Table.AddColumn(RemoveCols2, "Month", each Date.Month([LogDate]), Int32.Type),
  #"Grouped by Month" = Table.Group(AddMonthCol, 
    {"Month"}, 
    {{"TotalVolume", each List.Sum([Volume]), type number}}
  ),
  SortRows2 = Table.Sort(#"Grouped by Month", {{"Month", Order.Ascending}})
in
  SortRows2;
shared Totalizer_Total_DWP = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  Navigate = Table.TransformColumnTypes(Source{[Name = "Totalizer_Timeseries"]}[Data], {{"LogDate", type date}, {"ImportDate", type date}}),
  SelectedYear = Settings{0}[Year],
  RemoveCols = Table.RemoveColumns(Navigate, {"Comments", "ImportDate", "Source", "HandEntered", "UploadedBy"}),
  Filtered_by_Year = Table.SelectRows(RemoveCols, each Date.Year([LogDate]) = Settings{0}[Year] - 1),
  Merged_Queries = Table.NestedJoin(Filtered_by_Year, {"UID"}, Totalizer_Dim, {"UID"}, "Totalizer_Dim", JoinKind.LeftOuter),
  Expand_Totalizer_Dim = Table.ExpandTableColumn(Merged_Queries, "Totalizer_Dim", {"Totalizer_ID", "Descr", "Type", "SubType"}, {"Totalizer_ID", "Descr", "Type", "SubType"}),
  FilterSystem_DWP = Table.SelectRows(Expand_Totalizer_Dim, each ([SubType] = "SYSTEM TOTAL DWP")),
  RemoveCols2 = Table.RemoveColumns(FilterSystem_DWP, {"Totalizer_ID", "Descr", "Type", "SubType"}),
  AddMonthCol = Table.AddColumn(RemoveCols2, "Month", each Date.Month([LogDate]), Int32.Type),
  #"Grouped by Month" = Table.Group(AddMonthCol, 
    {"Month"}, 
    {{"TotalVolume", each List.Sum([Volume]), type number}}
  ),
  Rows2 = Table.Sort(#"Grouped by Month", {{"Month", Order.Ascending}})
in
  Rows2;
shared Totalizer_Total_SP4819 = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  Navigate = Table.TransformColumnTypes(Source{[Name = "Totalizer_Timeseries"]}[Data], {{"LogDate", type date}, {"ImportDate", type date}}),
  SelectedYear = Settings{0}[Year],
  RemoveCols = Table.RemoveColumns(Navigate, {"Comments", "ImportDate", "Source", "HandEntered", "UploadedBy"}),
  Filtered_by_Year = Table.SelectRows(RemoveCols, each Date.Year([LogDate]) = Settings{0}[Year] - 1),
  Merged_Queries = Table.NestedJoin(Filtered_by_Year, {"UID"}, Totalizer_Dim, {"UID"}, "Totalizer_Dim", JoinKind.LeftOuter),
  Expand_Totalizer_Dim = Table.ExpandTableColumn(Merged_Queries, "Totalizer_Dim", {"Totalizer_ID", "Descr", "Type", "SubType"}, {"Totalizer_ID", "Descr", "Type", "SubType"}),
  FilterSystem_SP4819 = Table.SelectRows(Expand_Totalizer_Dim, each ([SubType] = "NPSWRP PERMIT SP 4819")),
  RemoveCols2 = Table.RemoveColumns(FilterSystem_SP4819, {"Totalizer_ID", "Descr", "Type", "SubType"}),
  AddMonthCol = Table.AddColumn(RemoveCols2, "Month", each Date.Month([LogDate]), Int32.Type),
  #"Grouped by Month" = Table.Group(AddMonthCol, 
    {"Month"}, 
    {{"TotalVolume", each List.Sum([Volume]), type number}}
  ),
  SortedRows2 = Table.Sort(#"Grouped by Month", {{"Month", Order.Ascending}})
in
  SortedRows2;
shared Totalizer_Total_ASR_to_Storage = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  Navigate = Table.TransformColumnTypes(Source{[Name = "Totalizer_Timeseries"]}[Data], {{"LogDate", type date}, {"ImportDate", type date}}),
  SelectedYear = Settings{0}[Year],
  RemoveCols = Table.RemoveColumns(Navigate, {"Comments", "ImportDate", "Source", "HandEntered", "UploadedBy"}),
  Filtered_by_Year = Table.SelectRows(RemoveCols, each Date.Year([LogDate]) = Settings{0}[Year] - 1),
  Merged_Queries = Table.NestedJoin(Filtered_by_Year, {"UID"}, Totalizer_Dim, {"UID"}, "Totalizer_Dim", JoinKind.LeftOuter),
  Expand_Totalizer_Dim = Table.ExpandTableColumn(Merged_Queries, "Totalizer_Dim", {"Totalizer_ID", "Descr", "Type", "SubType"}, {"Totalizer_ID", "Descr", "Type", "SubType"}),
  FilterSystem_ASR_to_Storage = Table.SelectRows(Expand_Totalizer_Dim, each ([SubType] = "ASR PERMIT NO. DP-26")),
  RemoveCols2 = Table.RemoveColumns(FilterSystem_ASR_to_Storage, {"Totalizer_ID", "Descr", "Type", "SubType"}),
  AddMonthCol = Table.AddColumn(RemoveCols2, "Month", each Date.Month([LogDate]), Int32.Type),
  #"Grouped by Month" = Table.Group(AddMonthCol, 
    {"Month"}, 
    {{"TotalVolume", each List.Sum([Volume]), type number}}
  ),
  #"Sorted rows" = Table.Sort(#"Grouped by Month", {{"Month", Order.Ascending}})
in
  #"Sorted rows";
shared AOP_Demands_Reuse = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  Navigation = Table.TransformColumnTypes(Source{[Name = "AOP_Demand_Data"]}[Data], {{"LogDate", type date}, {"ImportDate", type date}}),
  FilterReuse = Table.SelectRows(Navigation, each ([ClassID] = 8)),
  RemoveCols = Table.RemoveColumns(FilterReuse, {"Comments", "ImportDate", "Source", "UploadedBy"}),
  #"Sorted rows" = Table.Sort(RemoveCols, {{"LogDate", Order.Ascending}})
in
  #"Sorted rows";
shared AOP_Demands_Reuse_RecentYear = let
  Source = AOP_Demands_Reuse,
  Filter_Year = Table.SelectRows(Source, each Date.Year([LogDate]) = Settings{0}[Year] - 1),
  AddMonthCol = Table.AddColumn(Filter_Year, "Month", each Date.Month([LogDate]), Int32.Type),
  GroupbyMonth = Table.Group(AddMonthCol, 
    {"Month"}, 
    {{"TotalVolume", each List.Sum([Volume]), type number}}
  ),
  SortRows2 = Table.Sort(GroupbyMonth, {{"Month", Order.Ascending}})
in
  SortRows2;
shared AOP_Demands_NonRevenueWater = let
    Reuse = AOP_Demands_Reuse_RecentYear,
    GW = Totalizer_Total_GW,
    DWP = Totalizer_Total_DWP,
    SP4819 = Totalizer_Total_SP4819,
    ASR_to_Storage = Totalizer_Total_ASR_to_Storage,

    // Append all tables together except ASR_to_Storage
    CombinedTables = Table.Combine({Reuse, GW, DWP, SP4819}),

    // Group by Month and sum the TotalVolume
    GroupedTable = Table.Group(CombinedTables, 
        {"Month"}, 
        {{"TotalVolume", each List.Sum([TotalVolume]), type number}}
    ),

    // Group ASR_to_Storage table by Month and sum the TotalVolume
    GroupedASR = Table.Group(ASR_to_Storage, 
        {"Month"}, 
        {{"TotalVolume", each List.Sum([TotalVolume]), type number}}
    ),

    // Merge the GroupedTable with GroupedASR on Month
    MergedTable = Table.NestedJoin(GroupedTable, "Month", GroupedASR, "Month", "GroupedASR", JoinKind.LeftOuter),
    ExpandedTable = Table.ExpandTableColumn(MergedTable, "GroupedASR", {"TotalVolume"}, {"ASR_TotalVolume"}),

    // Subtract the ASR_to_Storage values from the combined total
    NetRevenueWaterCalc = Table.AddColumn(ExpandedTable, "Volume", each [TotalVolume] - [ASR_TotalVolume], type number),
    RemoveCols = Table.RemoveColumns(NetRevenueWaterCalc, {"TotalVolume", "ASR_TotalVolume"}),
    SortRows = Table.Sort(RemoveCols, {{"Month", Order.Ascending}}),
    SelectedYear = Settings{0}[Year],

    // Add Year and Day columns
    AddYearColumn = Table.AddColumn(SortRows, "Year", each Settings{0}[Year] - 1, Int32.Type),
    AddDayColumn = Table.AddColumn(AddYearColumn, "Day", each 15, Int32.Type),

    // Create LogDate column
    AddLogDateColumn = Table.AddColumn(AddDayColumn, "LogDate", each #date([Year], [Month], [Day]), type date),
  ReorderCols = Table.ReorderColumns(AddLogDateColumn, {"LogDate", "Month", "Volume", "Year", "Day"}),
  RemoveCols2 = Table.RemoveColumns(ReorderCols, {"Month", "Year", "Day"}),
  ClassID_Col = Table.AddColumn(RemoveCols2, "ClassID", each 4, Int32.Type),

    Add_ImportDate_Column = Table.AddColumn(ClassID_Col, "ImportDate", each Date.From(DateTime.LocalNow()), type date),
  Add_Source_Column = Table.AddColumn(Add_ImportDate_Column, "Source", each "Calculated", type text),
  Add_HandEntered_Column = Table.AddColumn(Add_Source_Column, "Comments", each null, type text),
  UploadedBy_Record = Settings{0}[UploadedBy],
  Add_UploadedBy_Column = Table.AddColumn(Add_HandEntered_Column, "UploadedBy", each UploadedBy_Record, type text),
  Reorder_Cols = Table.ReorderColumns(Add_UploadedBy_Column, {"ClassID", "LogDate", "Volume", "Comments", "ImportDate", "Source", "UploadedBy"})
in
    Reorder_Cols;
shared AOP_Demands_History = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Table.TransformColumnTypes(Source{[Name = "AOP_Demand_Data"]}[Data], {{"LogDate", type date}, {"ImportDate", type date}})
in
  #"Navigation 1";
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "AOP_Demands_Merge_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "ClassID", DestinationColumnName = "ClassID"], [SourceColumnName = "LogDate", DestinationColumnName = "LogDate"], [SourceColumnName = "Volume", DestinationColumnName = "Volume"], [SourceColumnName = "Comments", DestinationColumnName = "Comments"], [SourceColumnName = "ImportDate", DestinationColumnName = "ImportDate"], [SourceColumnName = "Source", DestinationColumnName = "Source"], [SourceColumnName = "UploadedBy", DestinationColumnName = "UploadedBy"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared AOP_Demands_Merge = let
  MergeAOPDemands = fxUpsert(AOP_Demands_NonRevenueWater,#"AOP_Demands_History",{"ClassID", "LogDate"}),
  #"Changed column type" = Table.TransformColumnTypes(MergeAOPDemands, {{"ClassID", Int64.Type}}),
  Buffer = Table.Buffer(#"Changed column type")
in
  Buffer;
shared AOP_GoldSim_Inputs_Distribution_Dim = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  Navigation = Source{[Name = "AOP_GoldSim_Inputs_Distribution_Dim"]}[Data],
  #"Sorted rows" = Table.Sort(Navigation, {{"ClassID", Order.Ascending}})
in
  #"Sorted rows";
shared AOP_GoldSim_Inputs_Distribution_Annual = let
  Source = Demand_Calcs_Outputs,
  #"Unpivoted other columns" = Table.UnpivotOtherColumns(Source, {"LogDate", "Year"}, "Attribute", "Value"),
  #"Annual Sum" = Table.Group(#"Unpivoted other columns", {"Year", "Attribute"}, {{"Sum", each List.Sum([Value]), type nullable number}}),
  #"Totals Only" = Table.SelectRows(#"Annual Sum", each ([Attribute] = "Total")),
  #"No Totals" = Table.SelectRows(#"Annual Sum", each ([Attribute] <> "Total")),
  #"Merged queries" = Table.NestedJoin(#"No Totals", {"Year"}, #"Totals Only", {"Year"}, "Total", JoinKind.LeftOuter),
  #"Expanded Total" = Table.ExpandTableColumn(#"Merged queries", "Total", {"Sum"}, {"Total"}),
  Ratios = Table.TransformColumnTypes(Table.AddColumn(#"Expanded Total", "Ratio", each if [Total] = 0 then 0 else [Sum] / [Total]), {{"Ratio", Percentage.Type}}),
  #"Choose columns" = Table.SelectColumns(Ratios, {"Year", "Attribute", "Ratio"}),
  #"Merged queries 1" = Table.NestedJoin(#"Choose columns", {"Attribute"}, AOP_GoldSim_Inputs_Distribution_Dim, {"ClassName"}, "AOP_GoldSim_Inputs_Distribution_Dim", JoinKind.LeftOuter),
  #"Expanded AOP_GoldSim_Inputs_Distribution_Dim" = Table.ExpandTableColumn(#"Merged queries 1", "AOP_GoldSim_Inputs_Distribution_Dim", {"ClassID"}, {"ClassID"}),
  #"Removed columns" = Table.RemoveColumns(#"Expanded AOP_GoldSim_Inputs_Distribution_Dim", {"Attribute"}),
  #"Reordered columns" = Table.ReorderColumns(#"Removed columns", {"ClassID", "Year", "Ratio"}),
  #"Renamed columns" = Table.RenameColumns(#"Reordered columns", {{"Ratio", "Value"}}),
  #"Sorted rows" = Table.Sort(#"Renamed columns", {{"ClassID", Order.Ascending}, {"Year", Order.Ascending}}),
  #"3-Yr Average" = Table.Group(#"Sorted rows", {"ClassID"}, {{"Value", each List.Average([Value]), type nullable number}}),
  #"Changed column type" = Table.TransformColumnTypes(#"3-Yr Average", {{"Value", Percentage.Type}}),
  #"Sorted rows 1" = Table.Sort(#"Changed column type", {{"ClassID", Order.Ascending}}),
  #"Added custom" = Table.TransformColumnTypes(Table.AddColumn(#"Sorted rows 1", "Year", each Date.Year(Settings{0}[LogDate])), {{"Year", Int64.Type}}),
  #"Reordered columns 1" = Table.ReorderColumns(#"Added custom", {"ClassID", "Year", "Value"})
in
  #"Reordered columns 1";
shared AOP_Demand_Dim = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  Navigation = Source{[Name = "AOP_Demand_Dim"]}[Data]
in
  Navigation;
shared ThreeYearsOfDemandData = let
  Source = AOP_Demands_Merge,
  #"Removed other columns" = Table.SelectColumns(Source, {"ClassID", "LogDate", "Volume"}),
  // For the 2025 run, get data for 2022, 2023, and 2024
  #"Three Years" = Table.SelectRows(#"Removed other columns", each [LogDate] >= #date(Date.Year(Settings{0}[LogDate]) - 3, 1, 1) and [LogDate] <= #date(Date.Year(Settings{0}[LogDate]) - 1, 12, 31)),
  #"Merged queries" = Table.NestedJoin(#"Three Years", {"ClassID"}, AOP_Demand_Dim, {"ClassID"}, "AOP_Demand_Dim", JoinKind.LeftOuter),
  #"Expanded AOP_Demand_Dim" = Table.ExpandTableColumn(#"Merged queries", "AOP_Demand_Dim", {"ClassName"}, {"ClassName"}),
  #"Removed columns" = Table.RemoveColumns(#"Expanded AOP_Demand_Dim", {"ClassID"}),
  #"Pivoted column" = Table.Pivot(Table.TransformColumnTypes(#"Removed columns", {{"ClassName", type text}}), List.Distinct(Table.TransformColumnTypes(#"Removed columns", {{"ClassName", type text}})[ClassName]), "ClassName", "Volume"),
  #"Removed columns 1" = Table.RemoveColumns(#"Pivoted column", {"Reuse"}),
  Year = Table.TransformColumnTypes(Table.AddColumn(#"Removed columns 1", "Year", each Date.Year([LogDate])), {{"Year", Int64.Type}}),
  #"Reordered columns" = Table.ReorderColumns(Year, {"LogDate", "Year","Commercial", "Industrial", "Institutional", "Multi-Family", "Nonrevenue", "Other", "Residential"}),
  Buffer = Table.Buffer(#"Reordered columns")
in
  Buffer;
shared Totalizer_Timeseries = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Table.TransformColumnTypes(Source{[Name = "Totalizer_Timeseries"]}[Data], {{"LogDate", type date}, {"ImportDate", type date}})
in
  #"Navigation 1";
shared Totalizer_Timeseries_Wastewater = let
  Source = Totalizer_Dim,
  #"Get UIDs" = Table.SelectRows(Source, each List.Contains({15,16,61,95,107,128,129,149},[UID])),
  #"Added custom" = Table.TransformColumnTypes(Table.AddColumn(#"Get UIDs", "Bin", each if [SubType] = "TOTAL SWRP DISCHARGE" then "Return Flow - Total SWRP Discharge" else "Return Flow - Other Entities"), {{"Bin", type text}}),
  #"Choose columns" = Table.SelectColumns(#"Added custom", {"UID", "Bin"}),
  #"Merged queries" = Table.NestedJoin(#"Choose columns", {"UID"}, Totalizer_Timeseries, {"UID"}, "Totalizer_Timeseries", JoinKind.LeftOuter),
  #"Expanded Totalizer_Timeseries" = Table.ExpandTableColumn(#"Merged queries", "Totalizer_Timeseries", {"LogDate", "Volume"}, {"LogDate", "Volume"}),
  #"Grouped rows" = Table.Group(#"Expanded Totalizer_Timeseries", {"Bin", "LogDate"}, {{"Volume", each List.Sum([Volume]), type nullable number}}),
  #"Reordered columns" = Table.ReorderColumns(#"Grouped rows", {"LogDate", "Volume", "Bin"}),
  #"Pivoted column 1" = Table.Pivot(Table.TransformColumnTypes(#"Reordered columns", {{"Bin", type text}}), List.Distinct(Table.TransformColumnTypes(#"Reordered columns", {{"Bin", type text}})[Bin]), "Bin", "Volume"),
  #"Sorted rows" = Table.Sort(#"Pivoted column 1", {{"LogDate", Order.Ascending}})
in
  #"Sorted rows";
shared WastewaterFactor = let
  Source = AOP_Demands_Merge,
  #"Removed other columns" = Table.SelectColumns(Source, {"LogDate"}),
  ThreeYears = Table.SelectRows(#"Removed other columns", each [LogDate] >= #date(Date.Year(Settings{0}[LogDate]) - 3, 1, 1) and [LogDate] <= #date(Date.Year(Settings{0}[LogDate]) - 1, 12, 31)),
  #"Removed duplicates" = Table.Distinct(ThreeYears, {"LogDate"}),
  #"Sorted rows" = Table.Sort(#"Removed duplicates", {{"LogDate", Order.Ascending}}),
  #"Wastewater Other (e.g. NMU)" = Table.TransformColumnTypes(Table.AddColumn(#"Sorted rows", "Wastewater Other (e.g. NMU)", each 0), {{"Wastewater Other (e.g. NMU)", type number}}),
  #"Merged queries 1" = Table.NestedJoin(#"Wastewater Other (e.g. NMU)", {"LogDate"}, AOP_Demands_Reuse, {"LogDate"}, "AOP_Demands_Reuse", JoinKind.LeftOuter),
  #"Wastewater Reuse" = Table.ExpandTableColumn(#"Merged queries 1", "AOP_Demands_Reuse", {"Volume"}, {"Wastewater Reuse"}),
  #"Merged queries 2" = Table.NestedJoin(#"Wastewater Reuse", {"LogDate"}, Totalizer_Timeseries_Wastewater, {"LogDate"}, "Totalizer_Timeseries_Wastewater", JoinKind.LeftOuter),
  #"Expanded Totalizer_Timeseries_Wastewater" = Table.ExpandTableColumn(#"Merged queries 2", "Totalizer_Timeseries_Wastewater", {"Return Flow - Total SWRP Discharge", "Return Flow - Other Entities"}, {"Return Flow - Total SWRP Discharge", "Return Flow - Other Entities"}),
  #"Renamed columns" = Table.RenameColumns(#"Expanded Totalizer_Timeseries_Wastewater", {{"Return Flow - Other Entities", "Wastewater Other (no credit)"}, {"Return Flow - Total SWRP Discharge", "Wastewater Total at Plant"}}),
  #"Wastewater Actual" = Table.TransformColumnTypes(Table.AddColumn(#"Renamed columns", "Wastewater Actual", each [Wastewater Total at Plant]+[Wastewater Reuse]-[#"Wastewater Other (no credit)"]-[#"Wastewater Other (e.g. NMU)"]), {{"Wastewater Actual", type number}}),
  #"Choose columns 1" = Table.SelectColumns(#"Wastewater Actual", {"LogDate", "Wastewater Actual"}),
  #"Replaced value" = Table.ReplaceValue(#"Choose columns 1", null, 0, Replacer.ReplaceValue, {"Wastewater Actual"}),
  Year = Table.TransformColumnTypes(Table.AddColumn(#"Replaced value", "Year", each Date.Year([LogDate])), {{"Year", Int64.Type}}),
  #"Average Wastewater" = Table.Group(Year, {"Year"}, {{"Average Wastewater", each List.Average([Wastewater Actual]), type nullable number}}),
  #"Custom 1" = #"Replaced value",
  #"Merged queries" = Table.NestedJoin(Year, {"Year"}, #"Average Wastewater", {"Year"}, "Average Wastewater", JoinKind.LeftOuter),
  #"Expanded Average Wastewater" = Table.ExpandTableColumn(#"Merged queries", "Average Wastewater", {"Average Wastewater"}, {"Average Wastewater"}),
  #"WW Factor" = Table.TransformColumnTypes(Table.AddColumn(#"Expanded Average Wastewater", "WW Factor", each [Wastewater Actual] / [Average Wastewater]), {{"WW Factor", type number}}),
  #"Choose columns" = Table.SelectColumns(#"WW Factor", {"LogDate", "Wastewater Actual", "WW Factor"}),
  Buffer = Table.Buffer(#"Choose columns")
in
  Buffer;
shared TrueAveragesWinterSeasonUsage = let
  Source = ThreeYearsOfDemandData,
  #"Filtered rows" = Table.SelectRows(Source, each Date.Month([LogDate]) = 12 or Date.Month([LogDate]) = 1 or Date.Month([LogDate]) = 2 or Date.Month([LogDate]) = 3),
  #"Grouped rows" = Table.Group(#"Filtered rows", {"Year"}, {{"Commercial", each List.Average([Commercial]), type nullable number}, {"Industrial", each List.Average([Industrial]), type nullable number}, {"Institutional", each List.Average([Institutional]), type nullable number}, {"Multi-Family", each List.Average([#"Multi-Family"]), type nullable number}, {"Other", each List.Average([Other]), type nullable number}, {"Residential", each List.Average([Residential]), type nullable number}})
in
  #"Grouped rows";
shared Step1_NonConsumptiveUseWinter = let
  Source = ThreeYearsOfDemandData,
  #"Removed columns" = Table.RemoveColumns(Source, {"Nonrevenue"}),
  #"Renamed columns" = Table.RenameColumns(#"Removed columns", {{"Commercial", "Raw_Commercial"}, {"Industrial", "Raw_Industrial"}, {"Institutional", "Raw_Institutional"}, {"Multi-Family", "Raw_Multi-Family"}, {"Other", "Raw_Other"}, {"Residential", "Raw_Residential"}}),
  #"Merged queries" = Table.NestedJoin(#"Renamed columns", {"LogDate"}, WastewaterFactor, {"LogDate"}, "WastewaterFactor", JoinKind.LeftOuter),
  #"Expanded WastewaterFactor" = Table.ExpandTableColumn(#"Merged queries", "WastewaterFactor", {"WW Factor"}, {"WW Factor"}),
  #"Merged queries 1" = Table.NestedJoin(#"Expanded WastewaterFactor", {"Year"}, TrueAveragesWinterSeasonUsage, {"Year"}, "TrueAveragesWinterSeasonUsage", JoinKind.LeftOuter),
  #"Expanded TrueAveragesWinterSeasonUsage" = Table.ExpandTableColumn(#"Merged queries 1", "TrueAveragesWinterSeasonUsage", {"Commercial", "Industrial", "Institutional", "Multi-Family", "Other", "Residential"}, {"TrueAveragesWinterSeasonUsage.Commercial", "TrueAveragesWinterSeasonUsage.Industrial", "TrueAveragesWinterSeasonUsage.Institutional", "TrueAveragesWinterSeasonUsage.Multi-Family", "TrueAveragesWinterSeasonUsage.Other", "TrueAveragesWinterSeasonUsage.Residential"}),
  Commercial = Table.TransformColumnTypes(Table.AddColumn(#"Expanded TrueAveragesWinterSeasonUsage", "Commercial", each List.Max({List.Min({[Raw_Commercial],[TrueAveragesWinterSeasonUsage.Commercial] * [WW Factor]}),0})), {{"Commercial", type number}}),
  Industrial = Table.TransformColumnTypes(Table.AddColumn(Commercial, "Industrial", each List.Max({List.Min({[Raw_Industrial],[TrueAveragesWinterSeasonUsage.Industrial] * [WW Factor]}),0})), {{"Industrial", type number}}),
  Institutional = Table.TransformColumnTypes(Table.AddColumn(Industrial, "Institutional", each List.Max({List.Min({[Raw_Institutional],[TrueAveragesWinterSeasonUsage.Institutional] * [WW Factor]}),0})), {{"Institutional", type number}}),
  #"Multi-Family" = Table.TransformColumnTypes(Table.AddColumn(Institutional, "Multi-Family", each List.Max({List.Min({[#"Raw_Multi-Family"],[#"TrueAveragesWinterSeasonUsage.Multi-Family"] * [WW Factor]}),0})), {{"Multi-Family", type number}}),
  Other = Table.TransformColumnTypes(Table.AddColumn(#"Multi-Family", "Other", each List.Max({List.Min({[Raw_Other],[TrueAveragesWinterSeasonUsage.Other] * [WW Factor]}),0})), {{"Other", type number}}),
  Residential = Table.TransformColumnTypes(Table.AddColumn(Other, "Residential", each List.Max({List.Min({[Raw_Residential],[TrueAveragesWinterSeasonUsage.Residential] * [WW Factor]}),0})), {{"Residential", type number}}),
  #"Choose columns" = Table.SelectColumns(Residential, {"LogDate", "Year", "Commercial", "Industrial", "Institutional", "Multi-Family", "Other", "Residential"}),
  #"Sorted rows" = Table.Sort(#"Choose columns", {{"LogDate", Order.Ascending}}),
  Buffer = Table.Buffer(#"Sorted rows")
in
  Buffer;
shared WastewaterCalibration = let
  Source = ThreeYearsOfDemandData,
  #"Total Demand" = Table.TransformColumnTypes(Table.AddColumn(Source, "Total Demand", each [Commercial]+[Industrial]+[Institutional]+[#"Multi-Family"]+[Nonrevenue]+[Other]+[Residential]), {{"Total Demand", type number}}),
  #"Choose columns" = Table.SelectColumns(#"Total Demand", {"LogDate", "Year", "Total Demand"}),
  #"Merged queries" = Table.NestedJoin(#"Choose columns", {"LogDate"}, WastewaterFactor, {"LogDate"}, "WastewaterFactor", JoinKind.LeftOuter),
  #"Wastewater Actual" = Table.ExpandTableColumn(#"Merged queries", "WastewaterFactor", {"Wastewater Actual"}, {"Wastewater Actual"}),
  #"Merged queries 1" = Table.NestedJoin(#"Wastewater Actual", {"LogDate"}, Step1_NonConsumptiveUseWinter, {"LogDate"}, "Step1_NonConsumptiveUse_Winter", JoinKind.LeftOuter),
  #"Expanded Step1_NonConsumptiveUse_Winter" = Table.ExpandTableColumn(#"Merged queries 1", "Step1_NonConsumptiveUse_Winter", {"Commercial", "Industrial", "Institutional", "Multi-Family", "Other", "Residential"}, {"Step1_NonConsumptiveUse_Winter.Commercial", "Step1_NonConsumptiveUse_Winter.Industrial", "Step1_NonConsumptiveUse_Winter.Institutional", "Step1_NonConsumptiveUse_Winter.Multi-Family", "Step1_NonConsumptiveUse_Winter.Other", "Step1_NonConsumptiveUse_Winter.Residential"}),
  #"Total WW Winter Average Revenue Only" = Table.TransformColumnTypes(Table.AddColumn(#"Expanded Step1_NonConsumptiveUse_Winter", "Total WW Winter Average Revenue Only", each [Step1_NonConsumptiveUse_Winter.Commercial]+[Step1_NonConsumptiveUse_Winter.Industrial]+[Step1_NonConsumptiveUse_Winter.Institutional]+[#"Step1_NonConsumptiveUse_Winter.Multi-Family"]+[Step1_NonConsumptiveUse_Winter.Other]+[Step1_NonConsumptiveUse_Winter.Residential]), {{"Total WW Winter Average Revenue Only", type number}}),
  #"Choose columns 1" = Table.SelectColumns(#"Total WW Winter Average Revenue Only", {"LogDate", "Year", "Total Demand", "Wastewater Actual", "Total WW Winter Average Revenue Only"}),
  Totals = Table.Group(#"Choose columns 1", {"Year"}, {{"Total Actual Demand", each List.Sum([Total Demand]), type nullable number}, {"WW Produced", each List.Sum([Wastewater Actual]), type nullable number}, {"WW Winter Average Revenue Only", each List.Sum([Total WW Winter Average Revenue Only]), type nullable number}}),
  #"Scale Back Amount" = Table.TransformColumnTypes(Table.AddColumn(Totals, "Scale Back Amount", each List.Max({[WW Winter Average Revenue Only]-[WW Produced],0})), {{"Scale Back Amount", type number}}),
  #"Scale Back Percent" = Table.TransformColumnTypes(Table.AddColumn(#"Scale Back Amount", "Scale Back Percent", each [Scale Back Amount] / [WW Winter Average Revenue Only]), {{"Scale Back Percent", Percentage.Type}})
in
  #"Scale Back Percent";
shared Step2_NonConsumptiveUseModified = let
  Source = Step1_NonConsumptiveUseWinter,
  #"Renamed columns" = Table.RenameColumns(Source, {{"Commercial", "Unmodified_Commercial"}, {"Industrial", "Unmodified_Industrial"}, {"Institutional", "Unmodified_Institutional"}, {"Multi-Family", "Unmodified_Multi-Family"}, {"Other", "Unmodified_Other"}, {"Residential", "Unmodified_Residential"}}),
  #"Merged queries" = Table.NestedJoin(#"Renamed columns", {"Year"}, WastewaterCalibration, {"Year"}, "WastewaterCalibration", JoinKind.LeftOuter),
  #"Scale Back Percent" = Table.ExpandTableColumn(#"Merged queries", "WastewaterCalibration", {"Scale Back Percent"}, {"Scale Back Percent"}),
  Commercial = Table.TransformColumnTypes(Table.AddColumn(#"Scale Back Percent", "Commercial", each [Unmodified_Commercial] * (1-[Scale Back Percent])), {{"Commercial", type number}}),
  Industrial = Table.TransformColumnTypes(Table.AddColumn(Commercial, "Industrial", each [Unmodified_Industrial] * (1-[Scale Back Percent])), {{"Industrial", type number}}),
  Institutional = Table.TransformColumnTypes(Table.AddColumn(Industrial, "Institutional", each [Unmodified_Institutional] * (1-[Scale Back Percent])), {{"Institutional", type number}}),
  #"Multi-Family" = Table.TransformColumnTypes(Table.AddColumn(Institutional, "Multi-Family", each [#"Unmodified_Multi-Family"] * (1-[Scale Back Percent])), {{"Multi-Family", type number}}),
  Other = Table.TransformColumnTypes(Table.AddColumn(#"Multi-Family", "Other", each [Unmodified_Other] * (1-[Scale Back Percent])), {{"Other", type number}}),
  Residential = Table.TransformColumnTypes(Table.AddColumn(Other, "Residential", each [Unmodified_Residential] * (1-[Scale Back Percent])), {{"Residential", type number}}),
  #"Choose columns" = Table.SelectColumns(Residential, {"LogDate", "Year", "Commercial", "Industrial", "Institutional", "Multi-Family", "Other", "Residential"}),
  #"Sorted rows" = Table.Sort(#"Choose columns", {{"LogDate", Order.Ascending}}),
  Buffer = Table.Buffer(#"Sorted rows")
in
  Buffer;
shared Step3_WastewaterCalibration = let
  Source = Step2_NonConsumptiveUseModified,
  Total = Table.TransformColumnTypes(Table.AddColumn(Source, "Total", each [Commercial]+[Institutional]+[Industrial]+[#"Multi-Family"]+[Other]+[Residential]), {{"Total", type number}}),
  #"Total NonConsumptive Revenue Only" = Table.Group(Total, {"Year"}, {{"Total NonConsumptive Revenue Only", each List.Sum([Total]), type nullable number}}),
  #"Merged queries" = Table.NestedJoin(#"Total NonConsumptive Revenue Only", {"Year"}, WastewaterCalibration, {"Year"}, "WastewaterCalibration", JoinKind.LeftOuter),
  #"WW Produced" = Table.ExpandTableColumn(#"Merged queries", "WastewaterCalibration", {"WW Produced"}, {"WW Produced"}),
  #"Required NonRevenue NonConsumptive" = Table.TransformColumnTypes(Table.AddColumn(#"WW Produced", "Required NonRevenue NonConsumptive", each [WW Produced] - [Total NonConsumptive Revenue Only]), {{"Required NonRevenue NonConsumptive", type number}})
in
  #"Required NonRevenue NonConsumptive";
shared Step1_NonConsumptiveUseWinter_NonRevenue = let
  Source = Step1_NonConsumptiveUseWinter,
  #"Merged queries" = Table.NestedJoin(Source, {"Year"}, Step3_WastewaterCalibration, {"Year"}, "Step3_WastewaterCalibration", JoinKind.LeftOuter),
  #"Required NonRevenue NonConsumptive" = Table.ExpandTableColumn(#"Merged queries", "Step3_WastewaterCalibration", {"Required NonRevenue NonConsumptive"}, {"Required NonRevenue NonConsumptive"}),
  #"Merged queries 1" = Table.NestedJoin(#"Required NonRevenue NonConsumptive", {"LogDate"}, ThreeYearsOfDemandData, {"LogDate"}, "ThreeYearsOfDemandData", JoinKind.LeftOuter),
  ThreeYearsOfDemandData.Nonrevenue = Table.ExpandTableColumn(#"Merged queries 1", "ThreeYearsOfDemandData", {"Nonrevenue"}, {"ThreeYearsOfDemandData.Nonrevenue"}),
  Nonrevenue = Table.TransformColumnTypes(Table.AddColumn(ThreeYearsOfDemandData.Nonrevenue, "Nonrevenue", each List.Max({0,List.Min({[Required NonRevenue NonConsumptive]/12,[ThreeYearsOfDemandData.Nonrevenue]})})), {{"Nonrevenue", type number}}),
  #"Rounded off" = Table.TransformColumns(Nonrevenue, {{"Nonrevenue", each Number.Round(_, 5), type number}}),
  #"Choose columns" = Table.SelectColumns(#"Rounded off", {"LogDate", "Year", "Commercial", "Industrial", "Institutional", "Multi-Family", "Other", "Residential", "Nonrevenue"}),
  Buffer = Table.Buffer(#"Choose columns")
in
  Buffer;
[Description = "This query assembles calculations from various orange-highlighted cells"]
shared NonRevenueAnalysis = let
  Source = Step1_NonConsumptiveUseWinter_NonRevenue,
  WinterSeasonUsage = Table.Group(Source, {"Year"}, {{"WinterSeasonUsage", each List.Max([Nonrevenue]), type nullable number}, {"TotalNonRevenue", each List.Sum([Nonrevenue]), type nullable number}}),
  #"Merged queries" = Table.NestedJoin(WinterSeasonUsage, {"Year"}, Step3_WastewaterCalibration, {"Year"}, "Step3_WastewaterCalibration", JoinKind.LeftOuter),
  #"Expanded Step3_WastewaterCalibration" = Table.ExpandTableColumn(#"Merged queries", "Step3_WastewaterCalibration", {"Required NonRevenue NonConsumptive"}, {"Required NonRevenue NonConsumptive"}),
  #"Add Amount" = Table.TransformColumnTypes(Table.AddColumn(#"Expanded Step3_WastewaterCalibration", "Add Amount", each [TotalNonRevenue] - [Required NonRevenue NonConsumptive]), {{"Add Amount", type number}}),
  Step1 = Step1_NonConsumptiveUseWinter_NonRevenue,
  #"Merged queries 1" = Table.NestedJoin(Step1, {"Year"}, #"Add Amount", {"Year"}, "Add Amount", JoinKind.LeftOuter),
  #"Expanded Add Amount" = Table.ExpandTableColumn(#"Merged queries 1", "Add Amount", {"WinterSeasonUsage"}, {"WinterSeasonUsage"}),
  #"Filtered rows" = Table.SelectRows(#"Expanded Add Amount", each [Nonrevenue] >= [WinterSeasonUsage]),
  Months = Table.Group(#"Filtered rows", {"Year"}, {{"Months", each Table.RowCount(_), Int64.Type}}),
  #"Merged queries 2" = Table.NestedJoin(Months, {"Year"}, #"Add Amount", {"Year"}, "Add Amount", JoinKind.LeftOuter),
  #"WinterSeasonUsage 2" = Table.ExpandTableColumn(#"Merged queries 2", "Add Amount", {"WinterSeasonUsage"}, {"WinterSeasonUsage"}),
  #"Rounded off" = Table.TransformColumns(#"WinterSeasonUsage 2", {{"WinterSeasonUsage", each Number.Round(_, 5), type number}}),
  #"Add Amount Monthly" = Table.TransformColumnTypes(Table.AddColumn(#"Rounded off", "Add Amount Monthly", each if [Months] = 0 then 0 else [WinterSeasonUsage]/[Months]), {{"Add Amount Monthly", type number}}),
  Buffer = Table.Buffer(#"Add Amount Monthly")
in
  Buffer;
shared Step2_NonConsumptiveUseModified_NonRevenue = let
  Source = Step2_NonConsumptiveUseModified,
  #"Merged queries" = Table.NestedJoin(Source, {"Year"}, NonRevenueAnalysis, {"Year"}, "NonRevenueAnalysis", JoinKind.LeftOuter),
  #"Expanded NonRevenueAnalysis" = Table.ExpandTableColumn(#"Merged queries", "NonRevenueAnalysis", {"WinterSeasonUsage", "Add Amount Monthly"}, {"WinterSeasonUsage", "Add Amount Monthly"}),
  #"Merged queries 2" = Table.NestedJoin(#"Expanded NonRevenueAnalysis", {"LogDate"}, ThreeYearsOfDemandData, {"LogDate"}, "ThreeYearsOfDemandData", JoinKind.LeftOuter),
  #"Expanded ThreeYearsOfDemandData" = Table.ExpandTableColumn(#"Merged queries 2", "ThreeYearsOfDemandData", {"Nonrevenue"}, {"ThreeYearsOfDemandData.Nonrevenue"}),
  #"Merged queries 1" = Table.NestedJoin(#"Expanded ThreeYearsOfDemandData", {"LogDate"}, Step1_NonConsumptiveUseWinter_NonRevenue, {"LogDate"}, "Step1_NonConsumptiveUseWinter_NonRevenue", JoinKind.LeftOuter),
  #"Expanded Step1_NonConsumptiveUseWinter_NonRevenue" = Table.ExpandTableColumn(#"Merged queries 1", "Step1_NonConsumptiveUseWinter_NonRevenue", {"Nonrevenue"}, {"Step1.Nonrevenue"}),
  Nonrevenue = Table.TransformColumnTypes(Table.AddColumn(#"Expanded Step1_NonConsumptiveUseWinter_NonRevenue", "Nonrevenue", each if [Step1.Nonrevenue] = 0 or [Step1.Nonrevenue] < [WinterSeasonUsage] then [Step1.Nonrevenue] else List.Min({[ThreeYearsOfDemandData.Nonrevenue],[Step1.Nonrevenue] - [Add Amount Monthly]})), {{"Nonrevenue", type number}}),
  #"Choose columns" = Table.SelectColumns(Nonrevenue, {"LogDate", "Year", "Commercial", "Industrial", "Institutional", "Multi-Family", "Other", "Residential", "Nonrevenue"}),
  Buffer = Table.Buffer(#"Choose columns")
in
  Buffer;
shared Step4_ConsumptiveUse = let
  Source = Step2_NonConsumptiveUseModified_NonRevenue,
  #"Renamed columns" = Table.RenameColumns(Source, {{"Commercial", "Step2_Commercial"}, {"Industrial", "Step2_Industrial"}, {"Institutional", "Step2_Institutional"}, {"Multi-Family", "Step2_Multi-Family"}, {"Other", "Step2_Other"}, {"Residential", "Step2_Residential"}, {"Nonrevenue", "Step2_Nonrevenue"}}),
  #"Merged queries" = Table.NestedJoin(#"Renamed columns", {"LogDate"}, ThreeYearsOfDemandData, {"LogDate"}, "ThreeYearsOfDemandData", JoinKind.LeftOuter),
  #"Expanded ThreeYearsOfDemandData" = Table.ExpandTableColumn(#"Merged queries", "ThreeYearsOfDemandData", {"Commercial", "Industrial", "Institutional", "Multi-Family", "Nonrevenue", "Other", "Residential"}, {"ThreeYearsOfDemandData.Commercial", "ThreeYearsOfDemandData.Industrial", "ThreeYearsOfDemandData.Institutional", "ThreeYearsOfDemandData.Multi-Family", "ThreeYearsOfDemandData.Nonrevenue", "ThreeYearsOfDemandData.Other", "ThreeYearsOfDemandData.Residential"}),
  Commercial = Table.TransformColumnTypes(Table.AddColumn(#"Expanded ThreeYearsOfDemandData", "Commercial", each List.Max({0,[ThreeYearsOfDemandData.Commercial] - [Step2_Commercial]})), {{"Commercial", type number}}),
  Industrial = Table.TransformColumnTypes(Table.AddColumn(Commercial, "Industrial", each List.Max({0,[ThreeYearsOfDemandData.Industrial] - [Step2_Industrial]})), {{"Industrial", type number}}),
  Institutional = Table.TransformColumnTypes(Table.AddColumn(Industrial, "Institutional", each List.Max({0,[ThreeYearsOfDemandData.Institutional] - [Step2_Institutional]})), {{"Institutional", type number}}),
  #"Multi-Family" = Table.TransformColumnTypes(Table.AddColumn(Institutional, "Multi-Family", each List.Max({0,[#"ThreeYearsOfDemandData.Multi-Family"] - [#"Step2_Multi-Family"]})), {{"Multi-Family", type number}}),
  Nonrevenue = Table.TransformColumnTypes(Table.AddColumn(#"Multi-Family", "Nonrevenue", each [ThreeYearsOfDemandData.Nonrevenue] - [Step2_Nonrevenue]), {{"Nonrevenue", type number}}),
  Other = Table.TransformColumnTypes(Table.AddColumn(Nonrevenue, "Other", each List.Max({0,[ThreeYearsOfDemandData.Other] - [Step2_Other]})), {{"Other", type number}}),
  Residential = Table.TransformColumnTypes(Table.AddColumn(Other, "Residential", each List.Max({0,[ThreeYearsOfDemandData.Residential] - [Step2_Residential]})), {{"Residential", type number}}),
  #"Choose columns" = Table.SelectColumns(Residential, {"LogDate", "Year", "Commercial", "Industrial", "Institutional", "Multi-Family", "Nonrevenue", "Other", "Residential"})
in
  #"Choose columns";
shared Demand_Calcs_Outputs = let
  Source = Step4_ConsumptiveUse,
  #"Removed other columns" = Table.SelectColumns(Source, {"LogDate", "Year"}),
  #"Merged queries" = Table.NestedJoin(#"Removed other columns", {"LogDate"}, Step2_NonConsumptiveUseModified_NonRevenue, {"LogDate"}, "NonConsumptive", JoinKind.LeftOuter),
  #"Merged queries 1" = Table.NestedJoin(#"Merged queries", {"LogDate"}, Step4_ConsumptiveUse, {"LogDate"}, "Consumptive", JoinKind.LeftOuter),
  #"Expanded NonConsumptive" = Table.ExpandTableColumn(#"Merged queries 1", "NonConsumptive", {"Commercial", "Industrial", "Institutional", "Multi-Family", "Other", "Residential", "Nonrevenue"}, {"NonConsumptive.Commercial", "NonConsumptive.Industrial", "NonConsumptive.Institutional", "NonConsumptive.Multi-Family", "NonConsumptive.Other", "NonConsumptive.Residential", "NonConsumptive.Nonrevenue"}),
  #"Expanded Consumptive" = Table.ExpandTableColumn(#"Expanded NonConsumptive", "Consumptive", {"Commercial", "Industrial", "Institutional", "Multi-Family", "Nonrevenue", "Other", "Residential"}, {"Consumptive.Commercial", "Consumptive.Industrial", "Consumptive.Institutional", "Consumptive.Multi-Family", "Consumptive.Nonrevenue", "Consumptive.Other", "Consumptive.Residential"}),
  Total = Table.TransformColumnTypes(Table.AddColumn(#"Expanded Consumptive", "Total", each [NonConsumptive.Commercial]+[NonConsumptive.Industrial]+[NonConsumptive.Institutional]+[#"NonConsumptive.Multi-Family"]+[NonConsumptive.Other]+[NonConsumptive.Residential]+[NonConsumptive.Nonrevenue]+[Consumptive.Commercial]+[Consumptive.Industrial]+[Consumptive.Institutional]+[#"Consumptive.Multi-Family"]+[Consumptive.Nonrevenue]+[Consumptive.Other]+[Consumptive.Residential]), {{"Total", type number}}),
  #"Renamed columns" = Table.RenameColumns(Total, {{"NonConsumptive.Commercial", "Commercial_NonConsumptive"}, {"NonConsumptive.Industrial", "Industrial_NonConsumptive"}, {"NonConsumptive.Institutional", "Institutional_NonConsumptive"}, {"NonConsumptive.Multi-Family", "MultiFamily_NonConsumptive"}, {"NonConsumptive.Other", "Other_NonConsumptive"}, {"NonConsumptive.Residential", "Residential_NonConsumptive"}, {"NonConsumptive.Nonrevenue", "NonRevenue_NonConsumptive"}, {"Consumptive.Commercial", "Commercial_Consumptive"}, {"Consumptive.Industrial", "Industrial_Consumptive"}, {"Consumptive.Institutional", "Institutional_Consumptive"}, {"Consumptive.Multi-Family", "MultiFamily_Consumptive"}, {"Consumptive.Nonrevenue", "NonRevenue_Consumptive"}, {"Consumptive.Other", "Other_Consumptive"}, {"Consumptive.Residential", "Residential_Consumptive"}}),
  Buffer = Table.Buffer(#"Renamed columns")
in
  Buffer;
shared AOP_GoldSim_Inputs_Distribution_Annual_History = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  Navigation = Source{[Name = "AOP_GoldSim_Inputs_Distribution_Annual"]}[Data]
in
  Navigation;
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "AOP_GoldSim_Inputs_Distribution_Annual_Merge_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "ClassID", DestinationColumnName = "ClassID"], [SourceColumnName = "Year", DestinationColumnName = "Year"], [SourceColumnName = "Value", DestinationColumnName = "Value"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared AOP_GoldSim_Inputs_Distribution_Annual_Merge = let
  Source = fxUpsert(AOP_GoldSim_Inputs_Distribution_Annual,AOP_GoldSim_Inputs_Distribution_Annual_History,{"ClassID", "Year"}),
  #"Changed column type" = Table.TransformColumnTypes(Source, {{"Year", Int64.Type}})
in
  #"Changed column type";
shared AOP_GoldSim_Inputs_Distribution_Monthly = let
  Source = Demand_Calcs_Outputs,
  #"Removed columns 1" = Table.RemoveColumns(Source, {"Total"}),
  #"Inserted month" = Table.AddColumn(#"Removed columns 1","Month",each Date.Month([LogDate]),Int64.Type),
  #"Unpivoted other columns" = Table.UnpivotOtherColumns(#"Inserted month",{"LogDate","Year","Month"},"Attribute","Value"),
  #"Year Totals" = Table.Group(#"Unpivoted other columns",{"Year","Attribute"},{{"YearTotal",each List.Sum([Value]),type number}}),
  #"Merged totals" = Table.NestedJoin(#"Unpivoted other columns",{"Year","Attribute"},#"Year Totals",{"Year","Attribute"},"Totals",JoinKind.LeftOuter),
  #"Expanded totals" = Table.ExpandTableColumn(#"Merged totals","Totals",{"YearTotal"}),
  #"Added Ratio" = Table.AddColumn(#"Expanded totals","Ratio",each if [YearTotal] = 0 then 1/12 else [Value] / [YearTotal],Percentage.Type),
  #"Choose columns" = Table.SelectColumns(#"Added Ratio",{"Year","Month","Attribute","Ratio"}),
  #"Merged queries 1" = Table.NestedJoin(#"Choose columns",{"Attribute"},AOP_GoldSim_Inputs_Distribution_Dim,{"ClassName"},"Dim",JoinKind.LeftOuter),
  #"Expanded Dim" = Table.ExpandTableColumn(#"Merged queries 1","Dim",{"ClassID"}),
  #"Removed columns" = Table.RemoveColumns(#"Expanded Dim",{"Attribute"}),
  #"Renamed columns" = Table.RenameColumns(#"Removed columns",{{"Ratio","Value"}}),
  #"Sorted rows 1" = Table.Sort(#"Renamed columns", {{"Year", Order.Ascending}, {"Month", Order.Ascending}, {"ClassID", Order.Ascending}}),
  #"3-Yr Average" = Table.Group(#"Sorted rows 1", {"Month", "ClassID"}, {{"Value", each List.Average([Value]), type nullable number}}),
  #"Changed column type" = Table.TransformColumnTypes(#"3-Yr Average", {{"Value", Percentage.Type}}),
  #"Added custom" = Table.TransformColumnTypes(Table.AddColumn(#"Changed column type", "Year", each Date.Year(Settings{0}[LogDate])), {{"Year", Int64.Type}}),
  #"Reordered columns" = Table.ReorderColumns(#"Added custom", {"ClassID", "Year", "Month", "Value"}),
  #"Sorted rows 2" = Table.Sort(#"Reordered columns", {{"Year", Order.Ascending}, {"Month", Order.Ascending}, {"ClassID", Order.Ascending}})
in
  #"Sorted rows 2";
shared AOP_GoldSim_Inputs_Distribution_Monthly_History = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  Navigation = Source{[Name = "AOP_GoldSim_Inputs_Distribution_Monthly"]}[Data]
in
  Navigation;
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "AOP_GoldSim_Inputs_Distribution_Monthly_Merge_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "ClassID", DestinationColumnName = "ClassID"], [SourceColumnName = "Year", DestinationColumnName = "Year"], [SourceColumnName = "Month", DestinationColumnName = "Month"], [SourceColumnName = "Value", DestinationColumnName = "Value"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared AOP_GoldSim_Inputs_Distribution_Monthly_Merge = let
  Source = fxUpsert(AOP_GoldSim_Inputs_Distribution_Monthly,AOP_GoldSim_Inputs_Distribution_Monthly_History,{"ClassID", "Year", "Month"}),
  #"Changed column type" = Table.TransformColumnTypes(Source, {{"Year", Int64.Type}, {"Month", Int64.Type}})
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
shared Totalizer_Timeseries_DataInputToGoldSim = let
  Source = Totalizer_Dim,
  #"Get UIDs" = Table.SelectRows(Source, each List.Contains({
//System wells per MRPT report
"ATR - ATRISCO","BUR - BURTON","CHW - CHARLES WELLS","COL - COLLEGE","COR - CORONADO",
"DUR - DURANES","EUB - EUBANK/LOVE","GON - GONZALES","GRI - GRIEGOS",
"LDR - LEYENDECKER","LEA - LEAVITT","LOM - LOMAS","MRD - MILES ROAD",
"PON - PONDEROSA","RID - RIDGECREST","SBA - SANTA BARBARA","SJE - SAN JOSE",
"THS - THOMAS","VCL - VOLCANO CLIFFS","VLA - VOLANDIA","WAW - W.A. WEBSTER",
"WKR - WALKER","WSM - WEST MESA","YAL - YALE","ZAM - ZAMORA",
//Non-system wells per MRPT report
"NWSA","MDC WELL","LOVE WELL #2","LADERA WELL","MESA DEL SOL (1)",
"CERRO COLORADO","OPEN SPACE WELL","ALTAMONT FIELD","BCIP Well #1",
"BCIP Well #2","SOIL AMENDMENT","DOUBLE EAGLE",
//DWP
"SYSTEM TOTAL DWP",
//NPP
"NPSWRP PERMIT SP 4819",
//ASR
"ASR USR-2 Recovery","ASR USR-4 Recovery",
//Return flow
"TOTAL SWRP DISCHARGE",
//Return flow from others
"INTEL","Sandia Peak Svcs","Tierra West MHP","Village of Tijeras","TOTAL, other entities",
//Recharge
"ASR USR-2 Recharge","ASR USR-4 Recharge"
},[SubType])),
  Bin = Table.TransformColumnTypes(Table.AddColumn(#"Get UIDs", "Bin", each 
if [Type] = "Well" then "Supplies - Groundwater" 
else if [SubType] = "SYSTEM TOTAL DWP" then "Supplies - DWP" 
else if [SubType] = "NPSWRP PERMIT SP 4819" then "Supplies - NPP"
else if [SubType] = "ASR USR-2 Recovery" or [SubType] = "ASR USR-4 Recovery" then "Supplies - ASR"
else if [SubType] = "TOTAL SWRP DISCHARGE" then "Demand - Total Wastewater"
else if List.Contains({"INTEL","Sandia Peak Svcs","Tierra West MHP","Village of Tijeras","TOTAL, other entities"},[SubType]) then "Demand - Wastewater Other"
else if List.Contains({"ASR USR-2 Recharge","ASR USR-4 Recharge"},[SubType]) then "Demand - ASR Inflow"
else null), {{"Bin", type text}}),
  #"Sorted rows 1" = Table.Sort(Bin, {{"Bin", Order.Ascending}, {"UID", Order.Ascending}}),
  #"Choose columns" = Table.SelectColumns(#"Sorted rows 1", {"UID", "Bin"}),
  #"Merged queries" = Table.NestedJoin(#"Choose columns", {"UID"}, Totalizer_Timeseries, {"UID"}, "Totalizer_Timeseries", JoinKind.LeftOuter),
  #"Expanded Totalizer_Timeseries" = Table.ExpandTableColumn(#"Merged queries", "Totalizer_Timeseries", {"LogDate", "Volume"}, {"LogDate", "Volume"}),
  #"Group by Bin, LogDate" = Table.Group(#"Expanded Totalizer_Timeseries", {"Bin", "LogDate"}, {{"Volume", each List.Sum([Volume]), type nullable number}}),
  #"Reordered columns" = Table.ReorderColumns(#"Group by Bin, LogDate", {"LogDate", "Volume", "Bin"}),
  Month = Table.TransformColumnTypes(Table.AddColumn(#"Reordered columns", "Month", each Date.Month([LogDate])), {{"Month", Int64.Type}}),
  Year = Table.TransformColumnTypes(Table.AddColumn(Month, "Year", each Date.Year([LogDate])), {{"Year", Int64.Type}}),
  #"Pivoted column 1" = Table.Pivot(Table.TransformColumnTypes(Year, {{"Bin", type text}}), List.Distinct(Table.TransformColumnTypes(Year, {{"Bin", type text}})[Bin]), "Bin", "Volume"),
  #"Group by Month" = Table.Group(#"Pivoted column 1", {"Month", "Year"}, {{"Supplies - ASR", each List.Sum([#"Supplies - ASR"]), type nullable number}, {"Demand - Total Wastewater", each List.Sum([#"Demand - Total Wastewater"]), type nullable number}, {"Supplies - Groundwater", each List.Sum([#"Supplies - Groundwater"]), type nullable number}, {"Supplies - NPP", each List.Sum([#"Supplies - NPP"]), type nullable number}, {"Demand - Wastewater Other", each List.Sum([#"Demand - Wastewater Other"]), type nullable number}, {"Supplies - DWP", each List.Sum([#"Supplies - DWP"]), type nullable number}, {"Demand - ASR Inflow", each List.Sum([#"Demand - ASR Inflow"]), type nullable number}}),
  LogDate = Table.TransformColumnTypes(Table.AddColumn(#"Group by Month", "LogDate", each #date(Number.RoundDown([Year]), Number.RoundDown([Month]), 15)), {{"LogDate", type date}})
in
  LogDate;
shared AOP_Demands_DataInputToGoldSim = let
  Source = AOP_Demands_Merge,
  Reuse = Table.SelectRows(Source, each [ClassID] = 8),
  #"Removed other columns" = Table.SelectColumns(Reuse, {"LogDate", "Volume"}),
  #"Renamed columns" = Table.RenameColumns(#"Removed other columns", {{"Volume", "Supplies - Reuse"}}),
  #"Sorted rows" = Table.Sort(#"Renamed columns", {{"LogDate", Order.Ascending}})
in
  #"Sorted rows";
shared AOP_FinalAccountingModel = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Table.TransformColumnTypes(Source{[Name = "AOP_FinalAccountingModel"]}[Data], {{"Date", type date}}),
  #"Pivoted column" = Table.Pivot(Table.TransformColumnTypes(#"Navigation 1", {{"Tag", type text}}), List.Distinct(Table.TransformColumnTypes(#"Navigation 1", {{"Tag", type text}})[Tag]), "Tag", "Value")
in
  #"Pivoted column";
shared AOP_FinalAccountingModel_Totals = let
  Source = AOP_FinalAccountingModel,
  Month = Table.TransformColumnTypes(Table.AddColumn(Source, "Month", each Date.Month(Date.From([Date]))), {{"Month", Int64.Type}}),
  Year = Table.TransformColumnTypes(Table.AddColumn(Month, "Year", each Date.Year(Date.From([Date]))), {{"Year", Int64.Type}}),
  #"Grouped rows" = Table.Group(Year, {"Month", "Year"}, {{"Losses - Elephant Butte", each List.Sum([#"ElephantButte^Albuquerque.Gain Loss"]), type nullable number}, {"Losses - Abiquiu", each List.Sum([#"Abiquiu^Albuquerque.Gain Loss"]), type nullable number}}),
  LogDate = Table.TransformColumnTypes(Table.AddColumn(#"Grouped rows", "LogDate", each #date(Number.RoundDown([Year]), Number.RoundDown([Month]), 15)), {{"LogDate", type date}})
in
  LogDate;
shared DataInputToGoldSim = let
  Source = Table.NestedJoin(Totalizer_Timeseries_DataInputToGoldSim, {"LogDate"}, AOP_Demands_DataInputToGoldSim, {"LogDate"}, "AOP_Demands_DataInputToGoldSim", JoinKind.LeftOuter),
  #"Expanded AOP_Demands_DataInputToGoldSim" = Table.ExpandTableColumn(Source, "AOP_Demands_DataInputToGoldSim", {"Supplies - Reuse"}, {"Supplies - Reuse"}),
  #"Wastewater Total at Plant" = Table.TransformColumnTypes(Table.AddColumn(#"Expanded AOP_Demands_DataInputToGoldSim", "Wastewater Total at Plant", each [#"Demand - Total Wastewater"] ?? 0), {{"Wastewater Total at Plant", type number}}),
  #"Wastewater Other" = Table.TransformColumnTypes(Table.AddColumn(#"Wastewater Total at Plant", "Wastewater Other", each [#"Demand - Wastewater Other"] ?? 0), {{"Wastewater Other", type number}}),
  Groundwater = Table.TransformColumnTypes(Table.AddColumn(#"Wastewater Other", "Groundwater", each [#"Supplies - Groundwater"] ?? 0), {{"Groundwater", type number}}),
  DWP = Table.TransformColumnTypes(Table.AddColumn(Groundwater, "DWP", each [#"Supplies - DWP"] ?? 0), {{"DWP", type number}}),
  #"Non-Potable Project" = Table.TransformColumnTypes(Table.AddColumn(DWP, "Non-Potable Project", each [#"Supplies - NPP"] ?? 0), {{"Non-Potable Project", type number}}),
  #"Wastewater Reuse" = Table.TransformColumnTypes(Table.AddColumn(#"Non-Potable Project", "Wastewater Reuse", each [#"Supplies - Reuse"] ?? 0), {{"Wastewater Reuse", type number}}),
  #"NRG Direct Diversion" = Table.TransformColumnTypes(Table.AddColumn(#"Wastewater Reuse", "NRG Direct Diversion", each 0), {{"NRG Direct Diversion", type number}}),
  #"Brackish Diversion" = Table.TransformColumnTypes(Table.AddColumn(#"NRG Direct Diversion", "Brackish Diversion", each 0), {{"Brackish Diversion", type number}}),
  ASR = Table.TransformColumnTypes(Table.AddColumn(#"Brackish Diversion", "ASR", each [#"Supplies - ASR"] ?? 0), {{"ASR", type number}}),
  #"Total Demand" = Table.TransformColumnTypes(Table.AddColumn(ASR, "Total Demand", each [Groundwater]+[DWP]+[#"Non-Potable Project"]+[Wastewater Reuse]+[NRG Direct Diversion]+[Brackish Diversion]+[ASR]), {{"Total Demand", type number}}),
  #"ASR Inflow" = Table.TransformColumnTypes(Table.AddColumn(#"Total Demand", "ASR Inflow", each [#"Demand - ASR Inflow"] ?? 0), {{"ASR Inflow", type number}}),
  #"Choose columns" = Table.SelectColumns(#"ASR Inflow", {"ASR Inflow", "LogDate", "Wastewater Total at Plant", "Wastewater Other", "Groundwater", "DWP", "Non-Potable Project", "Wastewater Reuse", "NRG Direct Diversion", "Brackish Diversion", "ASR", "Total Demand"}),
  #"Percent Consumptive" = Table.TransformColumnTypes(Table.AddColumn(#"Choose columns", "Percent Consumptive", each 0), {{"Percent Consumptive", type number}}),
  #"Wastewater Other NMU" = Table.TransformColumnTypes(Table.AddColumn(#"Percent Consumptive", "Wastewater Other NMU", each 0), {{"Wastewater Other NMU", type number}}),
  #"Wastewater From ABCWUA Service Area" = Table.TransformColumnTypes(Table.AddColumn(#"Wastewater Other NMU", "Wastewater From ABCWUA Service Area", each [Wastewater Total at Plant] - [Wastewater Other] - [Wastewater Other NMU]), {{"Wastewater From ABCWUA Service Area", type number}}),
  #"Wastewater Total for Offsets" = Table.TransformColumnTypes(Table.AddColumn(#"Wastewater From ABCWUA Service Area", "Wastewater Total for Offsets", each [Wastewater Total at Plant] - [Wastewater Other]), {{"Wastewater Total for Offsets", type number}}),
  StorageDate = Table.TransformColumnTypes(Table.AddColumn(#"Wastewater Total for Offsets", "StorageDate", each Date.EndOfMonth(Date.From([LogDate]))), {{"StorageDate", type date}}),
  InflowDate = Table.TransformColumnTypes(Table.AddColumn(StorageDate, "InflowDate", each Date.StartOfMonth(Date.From([LogDate]))), {{"InflowDate", type date}}),
  #"Merge Storage" = Table.NestedJoin(InflowDate, {"StorageDate"}, AOP_FinalAccountingModel, {"Date"}, "AOP_FinalAccountingModel", JoinKind.LeftOuter),
  #"Expanded AOP_FinalAccountingModel" = Table.ExpandTableColumn(#"Merge Storage", "AOP_FinalAccountingModel", {"Heron^Albuquerque.Storage","ElephantButte^Albuquerque.Storage", "Heron.Storage", "Abiquiu^Albuquerque.Storage", "ElVado^Albuquerque.Storage"}, {"Heron^Albuquerque.Storage","ElephantButte^Albuquerque.Storage", "Heron.Storage", "Abiquiu^Albuquerque.Storage", "ElVado^Albuquerque.Storage"}),
  #"Renamed columns" = Table.RenameColumns(#"Expanded AOP_FinalAccountingModel", {{"ElephantButte^Albuquerque.Storage", "Storage - Elephant Butte"}, {"Heron.Storage", "Storage - HeronTotal"}, {"Abiquiu^Albuquerque.Storage", "Storage - Abiquiu"}, {"ElVado^Albuquerque.Storage", "Storage - El Vado"}, {"Heron^Albuquerque.Storage", "Storage - Heron"}}),
  #"Merge Losses" = Table.NestedJoin(#"Renamed columns", {"LogDate"}, AOP_FinalAccountingModel_Totals, {"LogDate"}, "AOP_FinalAccountingModel_Totals", JoinKind.LeftOuter),
  #"Expanded AOP_FinalAccountingModel_Totals" = Table.ExpandTableColumn(#"Merge Losses", "AOP_FinalAccountingModel_Totals", {"Losses - Elephant Butte", "Losses - Abiquiu"}, {"Losses - Elephant Butte", "Losses - Abiquiu"}),
  #"Storage - New Reservoir" = Table.TransformColumnTypes(Table.AddColumn(#"Expanded AOP_FinalAccountingModel_Totals", "Storage - New Reservoir", each 0), {{"Storage - New Reservoir", type number}}),
  #"Storage Delta" = Table.TransformColumnTypes(Table.AddColumn(#"Storage - New Reservoir", "Storage Delta", each ([ASR Inflow] ?? 0) - ([ASR] ?? 0)), {{"Storage Delta", type number}}),
  #"Storage - ASR" = fxRunningTotal("Storage - ASR" ,#"Storage Delta", "Storage Delta"),
  #"Removed columns" = Table.RemoveColumns(#"Storage - ASR", {"Storage Delta"}),
  #"Reordered columns 2" = Table.ReorderColumns(#"Removed columns", {"LogDate", "StorageDate", "InflowDate", "Storage - Heron", "Storage - Abiquiu", "Storage - Elephant Butte", "Storage - El Vado", "Storage - ASR", "Storage - New Reservoir", "ASR Inflow", "Losses - Abiquiu", "Losses - Elephant Butte", "Storage - HeronTotal", "Groundwater", "DWP", "Non-Potable Project", "Wastewater Reuse", "NRG Direct Diversion", "Brackish Diversion", "ASR", "Total Demand", "Percent Consumptive", "Wastewater Total at Plant", "Wastewater Other", "Wastewater From ABCWUA Service Area", "Wastewater Other NMU", "Wastewater Total for Offsets"}),
  #"Filtered Dates" = Table.SelectRows(#"Reordered columns 2", each [LogDate] < #date(Date.Year(Settings{0}[LogDate]), 1, 1))
in
  #"Filtered Dates";
shared AOP_GoldSim_Inputs_DataInputToGoldSim = let
  Source = DataInputToGoldSim,
  #"Removed columns" = Table.RemoveColumns(Source, {"StorageDate", "InflowDate"}),
  #"Unpivoted other columns" = Table.UnpivotOtherColumns(#"Removed columns", {"LogDate"}, "Tag", "Value"),
  Year_AOP = Table.TransformColumnTypes(Table.AddColumn(#"Unpivoted other columns", "Year_AOP", each Date.Year(Settings{0}[LogDate])), {{"Year_AOP", Int64.Type}})
in
  Year_AOP;
shared AOP_GoldSim_Inputs_DataInputToGoldSim_History = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  Navigation = Table.TransformColumnTypes(Source{[Name = "AOP_GoldSim_Inputs_DataInputToGoldSim"]}[Data], {{"LogDate", type date}})
in
  Navigation;
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "AOP_GoldSim_Inputs_DataInputToGoldSim_Merge_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "LogDate", DestinationColumnName = "LogDate"], [SourceColumnName = "Tag", DestinationColumnName = "Tag"], [SourceColumnName = "Value", DestinationColumnName = "Value"], [SourceColumnName = "Year_AOP", DestinationColumnName = "Year_AOP"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared AOP_GoldSim_Inputs_DataInputToGoldSim_Merge = let
  Source = fxUpsert(AOP_GoldSim_Inputs_DataInputToGoldSim, AOP_GoldSim_Inputs_DataInputToGoldSim_History, {"Year_AOP","Tag","LogDate"}),
  #"Changed column type" = Table.TransformColumnTypes(Source, {{"Year_AOP", Int64.Type}})
in
  #"Changed column type";
shared ReturnFlow_1993_Annual_Static = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  Navigation = Source{[Name = "AOP_GoldSim_Outputs_Static"]}[Data],
  #"Filtered rows" = Table.SelectRows(Navigation, each ([Tag] = "ReturnFlow_1993 - Demand" or [Tag] = "ReturnFlow_1993 - WW Produced by ABCWUA")),
  #"Pivoted column" = Table.Pivot(Table.TransformColumnTypes(#"Filtered rows", {{"Tag", type text}}), List.Distinct(Table.TransformColumnTypes(#"Filtered rows", {{"Tag", type text}})[Tag]), "Tag", "Value"),
  #"Renamed columns" = Table.RenameColumns(#"Pivoted column", {{"ReturnFlow_1993 - WW Produced by ABCWUA", "WW Produced by ABCWUA"}, {"ReturnFlow_1993 - Demand", "Demand"}}),
  #"Measured Discharge" = Table.TransformColumnTypes(Table.AddColumn(#"Renamed columns", "Measured Discharge", each [WW Produced by ABCWUA]), {{"Measured Discharge", type number}})
in
  #"Measured Discharge";
shared ReturnFlow_1993_Annual = let
  Source = DataInputToGoldSim,
  Year = Table.TransformColumnTypes(Table.AddColumn(Source, "Year", each Date.Year([LogDate])), {{"Year", Int64.Type}}),
  #"Group by Year" = Table.Group(Year, {"Year"}, {{"Reuse", each List.Sum([Wastewater Reuse]), type nullable number}, {"WW From Others", each List.Sum([Wastewater Other]), type nullable number}, {"Measured Discharge", each List.Sum([Wastewater Total at Plant]), type nullable number}, {"Demand", each List.Sum([Total Demand]), type nullable number}}),
  #"WW Produced by ABCWUA" = Table.TransformColumnTypes(Table.AddColumn(#"Group by Year", "WW Produced by ABCWUA", each [Measured Discharge]-[WW From Others]+[Reuse]), {{"WW Produced by ABCWUA", type number}}),
  #"Append Static Values" = Table.Combine({#"WW Produced by ABCWUA", ReturnFlow_1993_Annual_Static}),
  #"Consumptive Use" = Table.TransformColumnTypes(Table.AddColumn(#"Append Static Values", "Consumptive Use", each [Demand] - [WW Produced by ABCWUA] + 0), {{"Consumptive Use", type number}}),
  #"Sorted rows" = Table.Sort(#"Consumptive Use", {{"Year", Order.Ascending}}),
  #"Reordered columns" = Table.ReorderColumns(#"Sorted rows", {"Year", "WW Produced by ABCWUA", "Reuse", "WW From Others", "Measured Discharge", "Demand", "Consumptive Use"})
in
  #"Reordered columns";
shared AOP_GoldSim_Outputs_ConsumptiveUse = let
  Source = ReturnFlow_1993_Annual,
  #"Choose columns" = Table.SelectColumns(Source, {"Year", "Measured Discharge", "Demand", "Consumptive Use"}),
  #"Renamed columns" = Table.RenameColumns(#"Choose columns", {{"Measured Discharge", "ReturnFlow"}, {"Consumptive Use", "ConsumptiveUse"}}),
  Year_AOP = Table.TransformColumnTypes(Table.AddColumn(#"Renamed columns", "Year_AOP", each Date.Year(Settings{0}[LogDate])), {{"Year_AOP", type number}}),
  #"Sorted rows" = Table.Sort(Year_AOP, {{"Year", Order.Ascending}})
in
  #"Sorted rows";
shared AOP_GoldSim_Outputs_ConsumptiveUse_History = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  Navigation = Source{[Name = "AOP_GoldSim_Outputs_ConsumptiveUse"]}[Data]
in
  Navigation;
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "AOP_GoldSim_Outputs_ConsumptiveUse_Merge_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "Year_AOP", DestinationColumnName = "Year_AOP"], [SourceColumnName = "Year", DestinationColumnName = "Year"], [SourceColumnName = "ReturnFlow", DestinationColumnName = "ReturnFlow"], [SourceColumnName = "Demand", DestinationColumnName = "Demand"], [SourceColumnName = "ConsumptiveUse", DestinationColumnName = "ConsumptiveUse"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared AOP_GoldSim_Outputs_ConsumptiveUse_Merge = let
  Source = fxUpsert(AOP_GoldSim_Outputs_ConsumptiveUse, AOP_GoldSim_Outputs_ConsumptiveUse_History, {"Year_AOP","Year"}),
  #"Changed column type" = Table.TransformColumnTypes(Source, {{"Year_AOP", Int64.Type}, {"Year", Int64.Type}})
in
  #"Changed column type";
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
shared SQLDatabaseID = let
  SQLDatabaseID = Variable.Value("$(/**/FabricVariables_ABCWUA/SQLDatabaseID)")
in
  SQLDatabaseID;
shared AOP_GoldSim_Inputs_Distribution_Annual_Merge_DataDestination = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "bdcf4a59-0a55-4c35-9d8b-95ec36b5b700"]}[Data],
  Navigation_2 = Navigation_1{[sqlId = "1a7bf265-227a-4269-a0c3-763ab6017e39"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  TableNavigation = Navigation_3{[Name = "AOP_GoldSim_Inputs_Distribution_Annual"]}[Data]
in
  TableNavigation;
shared AOP_GoldSim_Inputs_Distribution_Monthly_Merge_DataDestination = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "bdcf4a59-0a55-4c35-9d8b-95ec36b5b700"]}[Data],
  Navigation_2 = Navigation_1{[sqlId = "1a7bf265-227a-4269-a0c3-763ab6017e39"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  TableNavigation = Navigation_3{[Name = "AOP_GoldSim_Inputs_Distribution_Monthly"]}[Data]
in
  TableNavigation;
shared AOP_GoldSim_Outputs_ConsumptiveUse_Merge_DataDestination = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "bdcf4a59-0a55-4c35-9d8b-95ec36b5b700"]}[Data],
  Navigation_2 = Navigation_1{[sqlId = "1a7bf265-227a-4269-a0c3-763ab6017e39"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  TableNavigation = Navigation_3{[Name = "AOP_GoldSim_Outputs_ConsumptiveUse"]}[Data]
in
  TableNavigation;
shared AOP_Demands_Merge_DataDestination = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "bdcf4a59-0a55-4c35-9d8b-95ec36b5b700"]}[Data],
  Navigation_2 = Navigation_1{[sqlId = "1a7bf265-227a-4269-a0c3-763ab6017e39"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  TableNavigation = Navigation_3{[Name = "AOP_Demand_Data"]}[Data]
in
  TableNavigation;
shared AOP_GoldSim_Inputs_DataInputToGoldSim_Merge_DataDestination = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "bdcf4a59-0a55-4c35-9d8b-95ec36b5b700"]}[Data],
  Navigation_2 = Navigation_1{[sqlId = "1a7bf265-227a-4269-a0c3-763ab6017e39"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  TableNavigation = Navigation_3{[Name = "AOP_GoldSim_Inputs_DataInputToGoldSim"]}[Data]
in
  TableNavigation;
