CREATE TABLE [ABCWUA_WR_RT].[URGWOM_Storage_Timeseries] (
    [Reservoir]  NVARCHAR (MAX) NULL,
    [LogDate]    DATETIME2 (7)  NULL,
    [Volume]     FLOAT (53)     NULL,
    [VolumeUnit] NVARCHAR (MAX) NULL,
    [Notes]      NVARCHAR (MAX) NULL,
    [Source]     NVARCHAR (MAX) NULL,
    [ImportDate] DATETIME2 (7)  NULL,
    [UploadedBy] NVARCHAR (MAX) NULL
);


GO

