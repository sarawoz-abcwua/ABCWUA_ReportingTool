[StagingDefinition = [Kind = "FastCopy"]]
section Section1;
[Description = "Here is the page this link comes from:#(cr)#(lf)https://droughtmonitor.unl.edu/Maps/MapArchive.aspxhttps://droughtmonitor.unl.edu/Maps/MapArchive.aspx"]
shared GetLatestDroughtImage = let
    // Load the image from the URL as binary data
    ImageURL = "https://droughtmonitor.unl.edu/data/png/current/current_nm_trd.png",
    ImageBinary = Web.Contents(ImageURL),
    
    // Convert binary to base64-encoded string
    ImageBase64 = Binary.ToText(ImageBinary, BinaryEncoding.Base64),
    
    // Create a data URL that Power BI can use to display the image
    ImageDataURL = "data:image/png;base64," & ImageBase64,
  #"From Value" = Table.FromValue(ImageDataURL)
in
    #"From Value";
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "DroughtMonitorImageQuery_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "ID", DestinationColumnName = "ID"], [SourceColumnName = "ImageURL", DestinationColumnName = "ImageURL"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared DroughtMonitorImageQuery = let
    // Load the image from the URL as binary data
    ImageURL = "https://droughtmonitor.unl.edu/data/png/current/current_nm_trd.png",
    ImageBinary = Web.Contents(ImageURL),
    
    // Convert binary to base64-encoded string
    ImageBase64 = Binary.ToText(ImageBinary, BinaryEncoding.Base64),
    
    // Create a data URL that Power BI can use to display the image
    ImageDataURL = "data:image/png;base64," & ImageBase64,
    
    // Create a table with the desired structure
    ResultTable = #table(
        {"ID", "ImageURL"},
        {
            {1, ImageDataURL}
        }
    ),
  #"Changed column type" = Table.TransformColumnTypes(ResultTable, {{"ID", Int64.Type}, {"ImageURL", type text}}),
  Split_Col_by_Position = Table.ExpandListColumn(Table.TransformColumns(#"Changed column type", {{"ImageURL", Splitter.SplitTextByRepeatedLengths(8000), let itemType = (type nullable text) meta [Serialized.Text = true] in type {itemType}}}), "ImageURL"),
  Add_Index_Col = Table.AddIndexColumn(Split_Col_by_Position, "Index", 0, 1, Int64.Type),
  Reorder_Cols = Table.ReorderColumns(Add_Index_Col, {"Index", "ID", "ImageURL"}),
  Remove_Cols = Table.RemoveColumns(Reorder_Cols, {"ID"}),
  Rename_Cols = Table.RenameColumns(Remove_Cols, {{"Index", "ID"}})
in
    Rename_Cols;
shared WorkspaceID = let
  WorkspaceID = Variable.Value("$(/**/FabricVariables_ABCWUA/WorkspaceID)")
in
  WorkspaceID;
shared SQLDatabaseID = let
  SQLDatabaseID = Variable.Value("$(/**/FabricVariables_ABCWUA/SQLDatabaseID)")
in
  SQLDatabaseID;
shared DroughtMonitorImageQuery_DataDestination = let
  Pattern = FabricSql.Contents([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "bdcf4a59-0a55-4c35-9d8b-95ec36b5b700"]}[Data],
  Navigation_2 = Navigation_1{[sqlId = "1a7bf265-227a-4269-a0c3-763ab6017e39"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "ABCWUA_WR_RT"]}[Data],
  TableNavigation = Navigation_3{[Name = "DroughtMonitor"]}[Data]
in
  TableNavigation;
