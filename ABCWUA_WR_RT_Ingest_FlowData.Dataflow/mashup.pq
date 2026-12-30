[StagingDefinition = [Kind = "FastCopy"]]
section Section1;
shared Site1 = let
  Site1 = "08329918" meta [IsParameterQuery = true, IsParameterQueryRequired = true, Type = type text]
in
  Site1;
shared Site2 = let
  Site2 = "08330000" meta [IsParameterQuery = true, IsParameterQueryRequired = true, Type = type text]
in
  Site2;
shared Site3 = let
  Site3 = "08330875" meta [IsParameterQuery = true, IsParameterQueryRequired = true, Type = type text]
in
  Site3;
shared Sites = let
  Sites = "08330000,08329918,08330875" meta [IsParameterQuery = true, IsParameterQueryRequired = true, Type = type text]
in
  Sites;
shared StartDate = let
  StartDate = "2000-01-01" meta [IsParameterQuery = true, IsParameterQueryRequired = true, Type = type text]
in
  StartDate;
shared EndDate = let
  EndDate = "2024-09-25" meta [IsParameterQuery = true, IsParameterQueryRequired = true, Type = type text]
in
  EndDate;
shared WorkspaceID = let
  WorkspaceID = Variable.Value("$(/**/FabricVariables_ABCWUA/WorkspaceID)")
in
  WorkspaceID;
shared SQLDatabaseID = let
  SQLDatabaseID = Variable.Value("$(/**/FabricVariables_ABCWUA/SQLDatabaseID)")
in
  SQLDatabaseID;
shared Settings = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Table.TransformColumnTypes(Source{[Name = "Settings"]}[Data], {{"CurrentDate", type date}, {"LogDate", type date}})
in
  #"Navigation 1";
[Description = "Q1 - January through end of March#(cr)#(lf)Q2 - April through end of June#(cr)#(lf)Q3 - July through end of September#(cr)#(lf)Q4 - October through end of December"]
shared LogDate = let
  Source = Settings,
  #"Choose columns" = Table.SelectColumns(Source, {"LogDate"})
in
  #"Choose columns";
shared USGS_Streamflow_Data_Historical = let
  Source = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]){[workspaceId = WorkspaceID]}[Data]{[sqlId = SQLDatabaseID]}[Data]{[Schema = "ABCWUA_WR_RT"]}[Data],
  #"Navigation 1" = Table.TransformColumnTypes(Source{[Name = "USGS_Streamflow_Timeseries"]}[Data], {{"Date", type date}})
in
  #"Navigation 1";
shared Get_USGS_Data = let
    // Parameters for gage sites and date range
    Site1 = Site1,
    Site2 = Site2,
    Site3 = Site3,
    StartDate = StartDate,
  SiteList = Sites,
    //EndDate = EndDate,

    // Combine site numbers into a single string
    SiteNumbers = Text.Combine({Site1, Site2, Site3}, ","),
    
    //url = "https://waterservices.usgs.gov/nwis/iv/?sites=08330000&parameterCd=00060&startDT=2024-09-01&siteStatus=all&format=json",
  Create_URL = "https://waterservices.usgs.gov/nwis/dv/?format=json&sites=" & SiteList &
                "&startDT=" & StartDate & "&parameterCd=00060&siteStatus=all",
    //Fetch and extract data
    Source = Json.Document(Web.Contents( Create_URL )),
    Data = Source[value],
    TimeSeries = Data[timeSeries],
    Convert = Table.FromList(TimeSeries, Splitter.SplitByNothing(), null, null, ExtraValues.Error),
    Expand1 = Table.ExpandRecordColumn(Convert, "Column1", {"values", "name"}, {"values", "name"}),
    Expand2 = Table.ExpandListColumn(Expand1, "values"),
    Expand3 = Table.ExpandRecordColumn(Expand2, "values", {"value"}, {"value"}),
    Expand4 = Table.ExpandListColumn(Expand3, "value"),
    Expand5 = Table.ExpandRecordColumn(Expand4, "value", {"value", "dateTime"}, {"Value", "Date"}),
    TextAfterDelimiter = Table.TransformColumns(Expand5, {{"name", each Text.AfterDelimiter(_, "USGS:"), type text}}),
    FormatDate = Table.TransformColumns(TextAfterDelimiter, {{"Date", each Text.BeforeDelimiter(_, "T", {0, RelativePosition.FromEnd}), type text}}),
    ExtractTextBeforeDelim = Table.TransformColumns(FormatDate, {{"name", each Text.BeforeDelimiter(_, ":"), type text}}),
  RenameCols = Table.RenameColumns(ExtractTextBeforeDelim, {{"name", "GageID"}}),
    Units = Table.AddColumn(RenameCols, "Units", each "CFS", type text),
  ReorderCols = Table.ReorderColumns(Units, {"Date", "GageID", "Value", "Units"}),
  ChangeType = Table.TransformColumnTypes(ReorderCols, {{"Date", type date}, {"Value", type number}})
    //RollUpToDaily = Table.Group(#"Changed column type", {"Date", "Units", "SiteID"}, {{"Value", each List.Average([Value]), type nullable number}}),
    //RoundValues = Table.TransformColumns(RollUpToDaily,{{"Value", each Number.Round(_, 2), type number}})
  ,
  #"Removed columns" = Table.RemoveColumns(ChangeType, {"Units"})
  ,
  #"Sorted rows" = Table.Sort(#"Removed columns", {{"Date", Order.Descending}})
in
    #"Sorted rows";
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
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "USGS_Merge_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "Date", DestinationColumnName = "Date"], [SourceColumnName = "GageID", DestinationColumnName = "GageID"], [SourceColumnName = "Value", DestinationColumnName = "Value"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared USGS_Merge = let
  Source = fxUpsert(Get_USGS_Data, USGS_Streamflow_Data_Historical, {"GageID", "Date"})
in
  Source;
shared USGS_Merge_DataDestination = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "bdcf4a59-0a55-4c35-9d8b-95ec36b5b700"]}[Data],
  Navigation_2 = Navigation_1{[sqlId = "1a7bf265-227a-4269-a0c3-763ab6017e39"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  TableNavigation = Navigation_3{[Name = "USGS_Streamflow_Timeseries"]}[Data]
in
  TableNavigation;
