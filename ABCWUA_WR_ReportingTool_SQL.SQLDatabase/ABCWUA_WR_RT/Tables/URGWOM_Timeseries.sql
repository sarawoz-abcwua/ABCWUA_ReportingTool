CREATE TABLE [ABCWUA_WR_RT].[URGWOM_Timeseries] (
    [ResTransIndex] BIGINT         NULL,
    [LogDate]       DATETIME2 (7)  NULL,
    [Volume]        FLOAT (53)     NULL,
    [Agreement]     NVARCHAR (MAX) NULL,
    [Notes]         NVARCHAR (MAX) NULL,
    [OLD_Type]      NVARCHAR (MAX) NULL,
    [Source]        NVARCHAR (MAX) NULL,
    [ImportDate]    DATETIME2 (7)  NULL,
    [UploadedBy]    NVARCHAR (MAX) NULL
);


GO

