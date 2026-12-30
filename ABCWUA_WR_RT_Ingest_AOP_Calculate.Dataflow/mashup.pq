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
  Navigation = Table.TransformColumnTypes(Source{[Name = "Settings"]}[Data], {{"CurrentDate", type date}, {"LogDate", type date}})
in
  Navigation;
shared WorkspaceID = let
  WorkspaceID = Variable.Value("$(/**/FabricVariables_ABCWUA/WorkspaceID)")
in
  WorkspaceID;
shared WarehouseID = let
  WarehouseID = Variable.Value("$(/**/FabricVariables_ABCWUA/WarehouseID)")
in
  WarehouseID;
shared AOP_Inputs_Scalar = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  Navigation = Source{[Name = "AOP_Inputs_Scalar"]}[Data],
  #"AOP Year" = Table.SelectRows(Navigation, each [Year_AOP] = Date.Year(Settings{0}[LogDate])),
  #"Removed columns" = Table.RemoveColumns(#"AOP Year", {"Year_AOP"}),
  #"Pivoted column" = Table.Pivot(Table.TransformColumnTypes(#"Removed columns", {{"Tag", type text}}), List.Distinct(Table.TransformColumnTypes(#"Removed columns", {{"Tag", type text}})[Tag]), "Tag", "Value")
in
  #"Pivoted column";
shared AOP_Inputs_Monthly = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  Navigation = Table.TransformColumnTypes(Source{[Name = "AOP_Inputs_Monthly"]}[Data], {{"Date", type date}}),
  #"AOP Year" = Table.SelectRows(Navigation, each [Year_AOP] = Date.Year(Settings{0}[LogDate])),
  #"Removed columns" = Table.RemoveColumns(#"AOP Year", {"Year_AOP"}),
  #"Pivoted column" = Table.Pivot(Table.TransformColumnTypes(#"Removed columns", {{"Tag", type text}}), List.Distinct(Table.TransformColumnTypes(#"Removed columns", {{"Tag", type text}})[Tag]), "Tag", "Value")
in
  #"Pivoted column";
shared AOP_Inputs_TotalAnnualDemand = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  Navigation = Source{[Name = "AOP_GoldSim_Outputs"]}[Data],
  #"AOP Year" = Table.SelectRows(Navigation, each [Year_AOP] = Date.Year(Settings{0}[LogDate])),
  #"Model Years" = Table.SelectRows(#"AOP Year", each [Year_Model] = Date.Year(Settings{0}[LogDate]) or [Year_Model] = Date.Year(Settings{0}[LogDate])+1),
  #"Total Demand" = Table.SelectRows(#"Model Years", each ([Tag] = "Total")),
  #"Removed columns" = Table.RemoveColumns(#"Total Demand", {"Year_AOP"}),
  #"Renamed columns" = Table.RenameColumns(#"Removed columns", {{"Year_Model", "Year"}})
in
  #"Renamed columns";
shared AOP_MainInput_MonthlyFactors = let
  Source = AOP_Inputs_Monthly,
  #"Choose columns" = Table.SelectColumns(Source, {"Date", "Supplies - NPP", "Supplies - Reuse"}),
  #"Sorted rows" = Table.Sort(#"Choose columns", {{"Date", Order.Ascending}}),
  Month = Table.TransformColumnTypes(Table.AddColumn(#"Sorted rows", "Month", each Date.Month([Date])), {{"Month", Int64.Type}}),
  #"Group by Month" = Table.Group(Month, {"Month"}, {{"ThreeYearMonthTotal_Reuse", each List.Sum([#"Supplies - Reuse"]), type nullable number}, {"ThreeYearMonthTotal_NPP", each List.Sum([#"Supplies - NPP"]), type nullable number}}),
  Relative_Reuse = Table.TransformColumnTypes(Table.AddColumn(#"Group by Month", "Relative_Reuse", each [ThreeYearMonthTotal_Reuse]/List.Sum(#"Group by Month"[ThreeYearMonthTotal_Reuse])), {{"Relative_Reuse", type number}}),
  Relative_NPP = Table.TransformColumnTypes(Table.AddColumn(Relative_Reuse, "Relative_NPP", each [ThreeYearMonthTotal_NPP]/List.Sum(#"Group by Month"[ThreeYearMonthTotal_NPP])), {{"Relative_NPP", type number}}),
  #"Choose columns 1" = Table.SelectColumns(Relative_NPP, {"Month", "Relative_Reuse", "Relative_NPP"})
in
  #"Choose columns 1";
shared AOP_MainInput_IntermediateCalcs = let
    Source = AOP_Inputs_Monthly,
    #"Choose columns" = Table.SelectColumns(Source, {"Date", "Relative Total Demand", "Heron to Central Loss Rate", "DWP Use"}),
    #"Filtered rows" = Table.SelectRows(#"Choose columns", each ([DWP Use] <> null)),
    #"Sorted rows" = Table.Sort(#"Filtered rows", {{"Date", Order.Ascending}}),

    Days = Table.TransformColumnTypes(
        Table.AddColumn(#"Sorted rows", "Days", each Date.DaysInMonth(Date.From([Date]))),
        {{"Days", Int64.Type}}
    ),

    #"Min GW - Priority 1" = Table.TransformColumnTypes(
        Table.AddColumn(Days, "Min GW - Priority 1", each AOP_Inputs_Scalar{0}[Minimum Groundwater] * 1000000 / 7.48052 / 43560 * [Days]),
        {{"Min GW - Priority 1", type number}}
    ),

    Year = Table.TransformColumnTypes(Table.AddColumn(#"Min GW - Priority 1", "Year", each Date.Year([Date])), {{"Year", Int64.Type}}),
    Month = Table.TransformColumnTypes(Table.AddColumn(Year, "Month", each Date.Month([Date])), {{"Month", Int64.Type}}),

    #"Merged queries" = Table.NestedJoin(Month, {"Year"}, AOP_Inputs_TotalAnnualDemand, {"Year"}, "AOP_Inputs_TotalAnnualDemand", JoinKind.LeftOuter),
    #"Total Annual Demand" = Table.ExpandTableColumn(#"Merged queries", "AOP_Inputs_TotalAnnualDemand", {"Value"}, {"Total Annual Demand"}),

    #"Merged queries 1" = Table.NestedJoin(#"Total Annual Demand", {"Month"}, AOP_MainInput_MonthlyFactors, {"Month"}, "AOP_MainInput_MonthlyFactors", JoinKind.LeftOuter),
    #"Relative Factors" = Table.ExpandTableColumn(#"Merged queries 1", "AOP_MainInput_MonthlyFactors", {"Relative_Reuse", "Relative_NPP"}, {"Relative_Reuse", "Relative_NPP"}),

    #"Total Demand" = Table.TransformColumnTypes(
        Table.AddColumn(#"Relative Factors", "Total Demand", each [Total Annual Demand] * [Relative Total Demand] + 0),
        {{"Total Demand", type number}}
    ),

    #"Reuse - Priority 2" = Table.TransformColumnTypes(
        Table.AddColumn(#"Total Demand", "Reuse - Priority 2",
            each List.Min({
                AOP_Inputs_Scalar{0}[Reuse Total] * [Relative_Reuse],
                [Total Demand] - [#"Min GW - Priority 1"]
            })
        ),
        {{"Reuse - Priority 2", type number}}
    ),

    #"Non-Potable - Priority 3" = Table.TransformColumnTypes(
        Table.AddColumn(#"Reuse - Priority 2", "Non-Potable - Priority 3",
            each List.Min({
                AOP_Inputs_Scalar{0}[#"Non-Potable Project Total"] * [Relative_NPP],
                [Total Demand] - [#"Min GW - Priority 1"] - [#"Reuse - Priority 2"]
            })
        ),
        {{"Non-Potable - Priority 3", type number}}
    ),

    #"DWP - Priority 4" = Table.TransformColumnTypes(
        Table.AddColumn(#"Non-Potable - Priority 3", "DWP - Priority 4",
            each List.Min({
                AOP_Inputs_Scalar{0}[#"Diversion at Maximum Flow"] * 86400 / 43560 * [Days] * [DWP Use],
                [Total Demand] - [#"Min GW - Priority 1"] - [#"Reuse - Priority 2"] - [#"Non-Potable - Priority 3"]
            })
        ),
        {{"DWP - Priority 4", type number}}
    ),

    // ------------------------------------------------------------
    // Stateful pass (robust): generate one output row per iteration
    // ------------------------------------------------------------
    Buffered = Table.Buffer(#"DWP - Priority 4"),
    Indexed = Table.AddIndexColumn(Buffered, "Ix", 0, 1, Int64.Type),
    Rows = Table.ToRecords(Indexed),
    RowCount = List.Count(Rows),

    GeneratedRows =
        List.Generate(
            () => [ i = 0, cum = 0 ],
            each [i] < RowCount,
            each
                let
                    r = Rows{[i]},
                    CumPrior = [cum],

                    RemainingASR =
                        List.Max({
                            0,
                            AOP_Inputs_Scalar{0}[Maximum ASR Recovery] - CumPrior
                        }),

                    RemainingDemand =
                        List.Max({
                            0,
                            r[#"Total Annual Demand"]
                                - r[#"Min GW - Priority 1"]
                                - r[#"Reuse - Priority 2"]
                                - r[#"Non-Potable - Priority 3"]
                                - r[#"DWP - Priority 4"]
                        }),

                    ASRRecovery =
                        if r[#"DWP Use"] >= 0.5
                        then 0
                        else List.Min({ RemainingASR, RemainingDemand })
                in
                    [ i = [i] + 1, cum = CumPrior + ASRRecovery ],

            // Selector: return the computed row for the CURRENT iteration
            each
                let
                    r = Rows{[i]},
                    CumPrior = [cum],

                    RemainingASR =
                        List.Max({
                            0,
                            AOP_Inputs_Scalar{0}[Maximum ASR Recovery] - CumPrior
                        }),

                    RemainingDemand =
                        List.Max({
                            0,
                            r[#"Total Annual Demand"]
                                - r[#"Min GW - Priority 1"]
                                - r[#"Reuse - Priority 2"]
                                - r[#"Non-Potable - Priority 3"]
                                - r[#"DWP - Priority 4"]
                        }),

                    ASRRecovery =
                        if r[#"DWP Use"] >= 0.5
                        then 0
                        else List.Min({ RemainingASR, RemainingDemand }),

                    NewRow =
                        Record.AddField(
                            Record.AddField(r, "ASR Recovery Cumulative Thru Prior Month", CumPrior),
                            "ASR Recovery", ASRRecovery
                        )
                in
                    NewRow
        ),

    WithASR = Table.FromRecords(GeneratedRows),
    Clean = Table.RemoveColumns(WithASR, {"Ix"}),

  #"Changed column type" = Table.TransformColumnTypes(Clean, {{"Date", type date}, {"Relative Total Demand", type number}, {"Heron to Central Loss Rate", type number}, {"DWP Use", type number}, {"Days", type number}, {"Min GW - Priority 1", type number}, {"Year", Int64.Type}, {"Month", Int64.Type}, {"Total Annual Demand", type number}, {"Relative_Reuse", type number}, {"Relative_NPP", type number}, {"Total Demand", type number}, {"Reuse - Priority 2", type number}, {"Non-Potable - Priority 3", type number}, {"DWP - Priority 4", type number}, {"ASR Recovery Cumulative Thru Prior Month", type number}, {"ASR Recovery", type number}}),

    #"GW - Priority 5" = Table.TransformColumnTypes(
        Table.AddColumn(#"Changed column type", "GW - Priority 5",
            each [#"Total Demand"]
                - [#"Min GW - Priority 1"]
                - [#"Reuse - Priority 2"]
                - [#"Non-Potable - Priority 3"]
                - [#"DWP - Priority 4"]
                - [#"ASR Recovery"]
        ),
        {{"GW - Priority 5", type number}}
    ),
  #"Abiquiu to Central Loss Rate" = Table.TransformColumnTypes(Table.AddColumn(#"GW - Priority 5", "Abiquiu to Central Loss Rate", each ([Heron to Central Loss Rate]-0.011)/0.989), {{"Abiquiu to Central Loss Rate", type number}})
in
    #"Abiquiu to Central Loss Rate";
shared AOP_MainInput_Results = let
  Source = AOP_MainInput_IntermediateCalcs,
  #"DWP Diversion" = Table.TransformColumnTypes(Table.AddColumn(Source, "DWP Diversion", each [#"DWP - Priority 4"]), {{"DWP Diversion", type number}}),
  #"SJC Release" = Table.TransformColumnTypes(Table.AddColumn(#"DWP Diversion", "SJC Release", each [DWP Diversion]/2/(1-[Abiquiu to Central Loss Rate])), {{"SJC Release", type number}}),
  #"Non-Potable Project Diversion" = Table.TransformColumnTypes(Table.AddColumn(#"SJC Release", "Non-Potable Project Diversion", each [#"Non-Potable - Priority 3"]), {{"Non-Potable Project Diversion", type number}}),
  #"Wastewater Reuse" = Table.TransformColumnTypes(Table.AddColumn(#"Non-Potable Project Diversion", "Wastewater Reuse", each [#"Reuse - Priority 2"]), {{"Wastewater Reuse", type number}}),
  #"Groundwater Diversion" = Table.TransformColumnTypes(Table.AddColumn(#"Wastewater Reuse", "Groundwater Diversion", each [#"Min GW - Priority 1"] + [#"GW - Priority 5"]), {{"Groundwater Diversion", type number}}),
  #"Choose columns" = Table.SelectColumns(#"Groundwater Diversion", {"Date", "Days", "Total Demand", "ASR Recovery", "DWP Diversion", "SJC Release", "Non-Potable Project Diversion", "Wastewater Reuse", "Groundwater Diversion"})
in
  #"Choose columns";
shared AOP_Tables = let
  Source = AOP_MainInput_Results,
  #"T1 - Total Diversion (cfs)" = Table.TransformColumnTypes(Table.AddColumn(Source, "T1 - Total Diversion (cfs)", each [#"DWP Diversion"] * 43560/[Days]/86400), {{"T1 - Total Diversion (cfs)", type number}}),
  #"T1 - AVG Daily SJC Release (cfs)" = Table.TransformColumnTypes(Table.AddColumn(#"T1 - Total Diversion (cfs)", "T1 - AVG Daily SJC Release (cfs)", each [SJC Release]*43560/[Days]/86400), {{"T1 - AVG Daily SJC Release (cfs)", type number}})
in
  #"T1 - AVG Daily SJC Release (cfs)";
shared AOP_Values_Raw = let
  Source = AOP_Tables,
  #"Unpivoted other columns" = Table.UnpivotOtherColumns(Source, {"Date"}, "Tag", "Value"),
  Year_AOP = Table.TransformColumnTypes(Table.AddColumn(#"Unpivoted other columns", "Year_AOP", each Date.Year(Settings{0}[LogDate])), {{"Year_AOP", Int64.Type}})
in
  Year_AOP;
shared AOP_Values_Raw_History = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  Navigation = Table.TransformColumnTypes(Source{[Name = "AOP_Values"]}[Data], {{"Date", type date}}),
  #"Changed column type" = Table.TransformColumnTypes(Navigation, {{"Year_AOP", Int64.Type}})
in
  #"Changed column type";
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "AOP_Values_Raw_Merge_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "Year_AOP", DestinationColumnName = "Year_AOP"], [SourceColumnName = "Date", DestinationColumnName = "Date"], [SourceColumnName = "Tag", DestinationColumnName = "Tag"], [SourceColumnName = "Value", DestinationColumnName = "Value"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared AOP_Values_Raw_Merge = let
  Source = fxUpsert(AOP_Values_Raw, AOP_Values_Raw_History, {"Year_AOP","Date","Tag"})
in
  Source;
shared SQLDatabaseID = let
  SQLDatabaseID = Variable.Value("$(/**/FabricVariables_ABCWUA/SQLDatabaseID)")
in
  SQLDatabaseID;
shared AOP_Values_Raw_Merge_DataDestination = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "bdcf4a59-0a55-4c35-9d8b-95ec36b5b700"]}[Data],
  Navigation_2 = Navigation_1{[sqlId = "1a7bf265-227a-4269-a0c3-763ab6017e39"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  TableNavigation = Navigation_3{[Name = "AOP_Values_Raw"]}[Data]
in
  TableNavigation;
