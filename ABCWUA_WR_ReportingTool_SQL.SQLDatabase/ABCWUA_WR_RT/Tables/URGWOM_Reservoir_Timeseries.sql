CREATE TABLE [ABCWUA_WR_RT].[URGWOM_Reservoir_Timeseries] (
    [ResTransInd]   BIGINT         NULL,
    [Reservoir]     NVARCHAR (MAX) NULL,
    [LogDate]       DATETIME2 (7)  NULL,
    [Volume]        FLOAT (53)     NULL,
    [VolumeUnit]    NVARCHAR (MAX) NULL,
    [VolumeChange]  NVARCHAR (MAX) NULL,
    [ActionType]    NVARCHAR (MAX) NULL,
    [ActionSubType] NVARCHAR (MAX) NULL,
    [Agreement]     NVARCHAR (MAX) NULL,
    [Notes]         NVARCHAR (MAX) NULL,
    [OLD_Type]      NVARCHAR (MAX) NULL,
    [Source]        NVARCHAR (MAX) NULL,
    [ImportDate]    DATETIME2 (7)  NULL
);


GO

