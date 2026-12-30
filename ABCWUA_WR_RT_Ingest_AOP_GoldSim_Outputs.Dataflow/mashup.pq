[StagingDefinition = [Kind = "FastCopy"]]
section Section1;
[Description = "Target SharePoint Site"]
shared Site = let
  Site = Variable.Value("$(/**/FabricVariables_ABCWUA/Site)")
in
  Site;
shared FolderPath = let
  FolderPath = Site & Root & "AOP/GoldSim Output"
in
  FolderPath;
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
shared Filename = let
  Source = "ABCWUA_ExportResults_"&Number.ToText(Date.Year(Table.FirstValue(LogDate)))&".txt",
  #"Converted to table" = #table(1, {{Source}}),
  #"Renamed columns" = Table.RenameColumns(#"Converted to table", {{"Column1", "Cond4_CentralForecast"}}),
  #"Changed column type" = Table.TransformColumnTypes(#"Renamed columns", {{"Cond4_CentralForecast", type text}})
in
    #"Changed column type";
shared GoldSimOutput = let
    // Load the filename from the Settings table
    CentralForecast_Filename = Filename,

    // Load files from SharePoint
    SourceSharePoint = SharePoint.Files(Site, [ApiVersion = 15]),

    // Filter the files in SharePoint to only include those in the specified folder
    FilterCond4Folder = Table.SelectRows(SourceSharePoint, each Text.StartsWith([Folder Path], FolderPath)),

    // Merge Settings data with SharePoint data based on the filename (want to match filenames)
    MergedQueries = Table.NestedJoin(CentralForecast_Filename, {"Cond4_CentralForecast"}, FilterCond4Folder, {"Name"}, "MatchedFiles", JoinKind.Inner),

    // Expand the matched files to get the details (Expand the matched filename)
    ExpandedFiles = Table.ExpandTableColumn(MergedQueries, "MatchedFiles", {"Name", "Folder Path", "Date modified", "Content"}),
  #"Open as CSV" = Csv.Document(ExpandedFiles{0}[Content],[Delimiter="	", Columns=3, Encoding=1252, QuoteStyle=QuoteStyle.None]),
  #"Timeseries Start" = Table.TransformColumnTypes(Table.AddColumn(#"Open as CSV", "Timeseries", each if Text.Contains([Column1],"!Result:") then [Column1] else null), {{"Timeseries", type text}}),
  Unit = Table.TransformColumnTypes(Table.AddColumn(#"Timeseries Start", "Unit", each if Text.Contains([Column1],"!Unit:") then [Column1] else null), {{"Unit", type text}}),
  #"Replaced value" = Table.ReplaceValue(Unit, "!Result: ", "", Replacer.ReplaceText, {"Timeseries"}),
  #"Replaced value 1" = Table.ReplaceValue(#"Replaced value", "!Unit: ", "", Replacer.ReplaceText, {"Unit"}),
  #"Filled down" = Table.FillDown(#"Replaced value 1", {"Timeseries", "Unit"}),
  #"Changed column type" = Table.TransformColumnTypes(#"Filled down", {{"Column1", type datetime}}),
  #"Removed errors" = Table.RemoveRowsWithErrors(#"Changed column type", {"Column1"}),
  #"Filtered rows" = Table.SelectRows(#"Removed errors", each [Column1] <> null and [Column1] <> ""),
  #"Changed column type 1" = Table.TransformColumnTypes(#"Filtered rows", {{"Column2", type number}, {"Column3", type text}}),
  #"Removed other columns" = Table.SelectColumns(#"Changed column type 1", {"Unit", "Timeseries", "Column2", "Column1"}),
  #"Renamed columns" = Table.RenameColumns(#"Removed other columns", {{"Column2", "Value"}, {"Column1", "Timestep"}}),
  #"Reordered columns" = Table.ReorderColumns(#"Renamed columns", {"Timeseries", "Timestep", "Value", "Unit"}),
  #"Changed column type 2" = Table.TransformColumnTypes(#"Reordered columns", {{"Timestep", type date}}),
  Buffer = Table.Buffer(#"Changed column type 2")
in
    Buffer;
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
shared GoldSimTimeseries = let
  Source = GoldSimOutput,
  #"Removed other columns" = Table.SelectColumns(Source, {"Timeseries", "Unit"}),
  #"Removed duplicates" = Table.Distinct(#"Removed other columns", {"Timeseries", "Unit"})
in
  #"Removed duplicates";
shared GoldSimTimesteps = let
  Source = GoldSimOutput,
  #"Removed other columns" = Table.SelectColumns(Source, {"Timestep"}),
  #"Removed duplicates" = Table.Distinct(#"Removed other columns", {"Timestep"}),
  TimestepLength_Days = Table.TransformColumnTypes(Table.AddColumn(#"Removed duplicates", "TimestepLength_Days", each if Date.Day(Date.From([Timestep])) = 1 then Date.DaysInMonth(Date.From([Timestep])) else 0), {{"TimestepLength_Days", Int64.Type}}),
  Year = Table.TransformColumnTypes(Table.AddColumn(TimestepLength_Days, "Year", each Date.Year([Timestep])), {{"Year", Int64.Type}})
in
  Year;
shared GoldSimData = let
  Source = GoldSimOutput,
  #"Removed columns" = Table.RemoveColumns(Source, {"Unit"}),
  #"Pivoted column" = Table.Pivot(Table.TransformColumnTypes(#"Removed columns", {{"Timeseries", type text}}), List.Distinct(Table.TransformColumnTypes(#"Removed columns", {{"Timeseries", type text}})[Timeseries]), "Timeseries", "Value")
in
  #"Pivoted column";
shared CurrentRun_Export = let
  Source = GoldSimData,
  #"Select Timeseries" = Table.SelectColumns(Source, {"Timestep", "Supplies_Demand[SJC]", "Supplies_Demand[GW]", "Supplies_Demand[WW]", "Supplies_Demand[NRG]", "Supplies_Demand[Brack]", "Supplies_Demand[OTH]", "Supplies_Demand[Storm]", "Supplies_Demand[ASR]", "Supplies_Demand[NewRes]", "Supplies_Demand[EB]", "Supplies_Demand[NPP]", "Supplies_Demand[NEW]", "Supplies_Demand[Placeholder1]", "Supplies_Demand[Placeholder2]", "RiverEffect_Total"}),
  SupplyResults_Total = Table.TransformColumnTypes(Table.AddColumn(#"Select Timeseries", "SupplyResults_Total", each [#"Supplies_Demand[SJC]"]+[#"Supplies_Demand[GW]"]+[#"Supplies_Demand[WW]"]+[#"Supplies_Demand[NRG]"]+[#"Supplies_Demand[Brack]"]+[#"Supplies_Demand[OTH]"]+[#"Supplies_Demand[Storm]"]+[#"Supplies_Demand[ASR]"]+[#"Supplies_Demand[NewRes]"]+[#"Supplies_Demand[EB]"]+[#"Supplies_Demand[NPP]"]+[#"Supplies_Demand[NEW]"]+[#"Supplies_Demand[Placeholder1]"]+[#"Supplies_Demand[Placeholder2]"]), {{"SupplyResults_Total", type number}}),
  #"Renamed columns" = Table.RenameColumns(SupplyResults_Total, {{"Supplies_Demand[GW]", "SupplyResults_GW"}, {"Supplies_Demand[WW]", "SupplyResults_WW"}, {"Supplies_Demand[NPP]", "SupplyResults_NPP"}, {"Supplies_Demand[SJC]", "SupplyResults_SJC"}, {"Supplies_Demand[ASR]", "SupplyResults_ASR"}})
in
  #"Renamed columns";
shared CurrentRun_Plot_Monthly = let
  Source = CurrentRun_Export,
  #"Timestep Info" = Table.NestedJoin(Source, {"Timestep"}, GoldSimTimesteps, {"Timestep"}, "GoldSimTimesteps", JoinKind.LeftOuter),
  #"Expanded GoldSimTimesteps" = Table.ExpandTableColumn(#"Timestep Info", "GoldSimTimesteps", {"TimestepLength_Days", "Year"}, {"GoldSimTimesteps.TimestepLength_Days", "GoldSimTimesteps.Year"}),
  SupplyResults_GW_afm = Table.TransformColumnTypes(Table.AddColumn(#"Expanded GoldSimTimesteps", "SupplyResults_GW_afm", each [SupplyResults_GW]*86400*[GoldSimTimesteps.TimestepLength_Days]/43560), {{"SupplyResults_GW_afm", type number}}),
  SupplyResults_WW_afm = Table.TransformColumnTypes(Table.AddColumn(SupplyResults_GW_afm, "SupplyResults_WW_afm", each [SupplyResults_WW]*86400*[GoldSimTimesteps.TimestepLength_Days]/43560), {{"SupplyResults_WW_afm", type number}}),
  SupplyResults_NPP_afm = Table.TransformColumnTypes(Table.AddColumn(SupplyResults_WW_afm, "SupplyResults_NPP_afm", each [SupplyResults_NPP]*86400*[GoldSimTimesteps.TimestepLength_Days]/43560), {{"SupplyResults_NPP_afm", type number}}),
  SupplyResults_SJC_afm = Table.TransformColumnTypes(Table.AddColumn(SupplyResults_NPP_afm, "SupplyResults_SJC_afm", each [SupplyResults_SJC]*86400*[GoldSimTimesteps.TimestepLength_Days]/43560), {{"SupplyResults_SJC_afm", type number}}),
  SupplyResults_ASR_afm = Table.TransformColumnTypes(Table.AddColumn(SupplyResults_SJC_afm, "SupplyResults_ASR_afm", each [SupplyResults_ASR]*86400*[GoldSimTimesteps.TimestepLength_Days]/43560), {{"SupplyResults_ASR_afm", type number}}),
  SupplyResults_Total_afm = Table.TransformColumnTypes(Table.AddColumn(SupplyResults_ASR_afm, "SupplyResults_Total_afm", each [SupplyResults_Total]*86400*[GoldSimTimesteps.TimestepLength_Days]/43560), {{"SupplyResults_Total_afm", type number}}),
  RiverEffect_Total_January = Table.TransformColumnTypes(Table.AddColumn(SupplyResults_Total_afm, "RiverEffect_Total_January", each if Date.Month([Timestep]) = 1 then [RiverEffect_Total] else null), {{"RiverEffect_Total_January", type number}})
in
  RiverEffect_Total_January;
shared CurrentRun_Plot_Annual = let
  Source = CurrentRun_Plot_Monthly,
  #"Group by Year" = Table.Group(Source, {"GoldSimTimesteps.Year"}, {{"SupplyResults_GW", each List.Sum([SupplyResults_GW_afm]), type nullable number}, {"SupplyResults_WW", each List.Sum([SupplyResults_WW_afm]), type nullable number}, {"SupplyResults_NPP", each List.Sum([SupplyResults_NPP_afm]), type nullable number}, {"SupplyResults_SJC", each List.Sum([SupplyResults_SJC_afm]), type nullable number}, {"SupplyResults_ASR", each List.Sum([SupplyResults_ASR_afm]), type nullable number}, {"SupplyResults_Total", each List.Sum([SupplyResults_Total_afm]), type nullable number}, {"RiverEffect", each List.Max([RiverEffect_Total_January]), type nullable number}})
in
  #"Group by Year";
shared Hist_Proj_Data = let
  Source = CurrentRun_Plot_Annual,
  #"Renamed columns" = Table.RenameColumns(Source, {{"SupplyResults_GW", "Plot GW Used"}, {"SupplyResults_SJC", "DWP"}, {"SupplyResults_ASR", "ASR Recovery"}, {"SupplyResults_Total", "Total"}, {"GoldSimTimesteps.Year", "Year"}, {"RiverEffect", "River Effect"}}),
  Nonpotable = Table.TransformColumnTypes(Table.AddColumn(#"Renamed columns", "Nonpotable", each [SupplyResults_WW] + [SupplyResults_NPP] + 0), {{"Nonpotable", type number}}),
  #"R+S+ET (City Pumping)" = Table.TransformColumnTypes(Table.AddColumn(Nonpotable, "R+S+ET (City Pumping)", each [Plot GW Used]), {{"R+S+ET (City Pumping)", type number}}),
  #"Water Removed From Storage" = Table.TransformColumnTypes(Table.AddColumn(#"R+S+ET (City Pumping)", "Water Removed From Storage", each List.Max({0,[#"R+S+ET (City Pumping)"]-[River Effect]})), {{"Water Removed From Storage", type number}}),
  #"Base of Stacked Columns" = Table.TransformColumnTypes(Table.AddColumn(#"Water Removed From Storage", "Base of Stacked Columns", each List.Min({[#"R+S+ET (City Pumping)"], [River Effect]})), {{"Base of Stacked Columns", type number}}),
  #"Water Added to Storage" = Table.TransformColumnTypes(Table.AddColumn(#"Base of Stacked Columns", "Water Added to Storage", each -1*List.Min({0,[#"R+S+ET (City Pumping)"]-[River Effect]})), {{"Water Added to Storage", type number}}),
  #"Removed columns" = Table.RemoveColumns(#"Water Added to Storage", {"SupplyResults_WW", "SupplyResults_NPP"})
in
  #"Removed columns";
shared NumberOfAccounts = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Source{[Name = "AOP_Accounts"]}[Data],
  #"Renamed columns" = Table.RenameColumns(#"Navigation 1", {{"Year", "Year_Model"}, {"TotalAccounts", "Value"}}),
  #"Added custom" = Table.TransformColumnTypes(Table.AddColumn(#"Renamed columns", "Tag", each "Number of Accounts"), {{"Tag", type text}})
in
  #"Added custom";
shared Hist_Proj_Data_Static = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Source{[Name = "AOP_GoldSim_Outputs_Static"]}[Data],
  #"Filtered rows" = Table.SelectRows(#"Navigation 1", each ([Tag] <> "ReturnFlow_1993 - Demand" and [Tag] <> "ReturnFlow_1993 - WW Produced by ABCWUA")),
  #"Pivoted column" = Table.Pivot(Table.TransformColumnTypes(#"Filtered rows", {{"Tag", type text}}), List.Distinct(Table.TransformColumnTypes(#"Filtered rows", {{"Tag", type text}})[Tag]), "Tag", "Value"),
  #"Renamed columns" = Table.RenameColumns(#"Pivoted column", {{"Hist_Proj_Data - Plot GW Used", "Plot GW Used"}, {"Hist_Proj_Data - DWP", "DWP"}, {"Hist_Proj_Data - ASR", "ASR Recovery"}, {"Hist_Proj_Data - Total", "Total"}, {"Hist_Proj_Data - Nonpotable", "Nonpotable"}, {"Hist_Proj_Data - Water Added", "Water Added to Storage"}, {"Hist_Proj_Data - Water Removed", "Water Removed From Storage"}, {"Hist_Proj_Data - Base of Columns", "Base of Stacked Columns"}, {"Hist_Proj_Data - River Effect", "River Effect"}, {"Hist_Proj_Data - City Pumping", "R+S+ET (City Pumping)"}}),
  #"Unpivoted other columns" = Table.UnpivotOtherColumns(#"Renamed columns", {"Year"}, "Tag", "Value"),
  #"Renamed columns 1" = Table.RenameColumns(#"Unpivoted other columns", {{"Year", "Year_Model"}})
in
  #"Renamed columns 1";
shared AOP_GoldSim_Outputs = let
  Source = Hist_Proj_Data,
  #"Renamed columns" = Table.RenameColumns(Source, {{"Year", "Year_Model"}}),
  #"Unpivoted other columns" = Table.UnpivotOtherColumns(#"Renamed columns", {"Year_Model"}, "Tag", "Value"),
  #"Appended query" = Table.Combine({#"Unpivoted other columns", NumberOfAccounts, Hist_Proj_Data_Static}),
  Year_AOP = Table.TransformColumnTypes(Table.AddColumn(#"Appended query", "Year_AOP", each Date.Year(Table.FirstValue(LogDate))), {{"Year_AOP", Int64.Type}})
in
  Year_AOP;
shared AOP_GoldSim_Outputs_History = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Source{[Name = "AOP_GoldSim_Outputs"]}[Data]
in
  #"Navigation 1";
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "AOP_GoldSim_Outputs_Merge_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "Year_AOP", DestinationColumnName = "Year_AOP"], [SourceColumnName = "Year_Model", DestinationColumnName = "Year_Model"], [SourceColumnName = "Tag", DestinationColumnName = "Tag"], [SourceColumnName = "Value", DestinationColumnName = "Value"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared AOP_GoldSim_Outputs_Merge = let
  Source = fxUpsert(AOP_GoldSim_Outputs, AOP_GoldSim_Outputs_History, {"Year_AOP","Year_Model","Tag"}),
  #"Changed column type" = Table.TransformColumnTypes(Source, {{"Year_AOP", Int64.Type},{"Year_Model", Int64.Type}})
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
shared AOP_GoldSim_Outputs_Merge_DataDestination = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "bdcf4a59-0a55-4c35-9d8b-95ec36b5b700"]}[Data],
  Navigation_2 = Navigation_1{[sqlId = "1a7bf265-227a-4269-a0c3-763ab6017e39"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  TableNavigation = Navigation_3{[Name = "AOP_GoldSim_Outputs"]}[Data]
in
  TableNavigation;
