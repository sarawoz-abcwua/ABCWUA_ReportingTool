CREATE TABLE [ABCWUA_WR_RT].[URGWOM_Reservoir_Timeseries] (
    [ResTransInd]   BIGINT         NULL,
    [Reservoir]     VARCHAR (8000) NULL,
    [LogDate]       DATE           NULL,
    [Volume]        FLOAT (53)     NULL,
    [VolumeUnit]    VARCHAR (8000) NULL,
    [VolumeChange]  VARCHAR (8000) NULL,
    [ActionType]    VARCHAR (8000) NULL,
    [ActionSubType] VARCHAR (8000) NULL,
    [Agreement]     VARCHAR (8000) NULL,
    [Notes]         VARCHAR (8000) NULL,
    [OLD_Type]      VARCHAR (8000) NULL,
    [Source]        VARCHAR (8000) NULL,
    [ImportDate]    DATE           NULL
);


GO