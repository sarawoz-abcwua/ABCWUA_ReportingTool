CREATE TABLE [ABCWUA_WR_RT].[AOP_Demand_Data] (
    [ClassID]    BIGINT         NULL,
    [LogDate]    DATETIME2 (7)  NULL,
    [Volume]     FLOAT (53)     NULL,
    [Comments]   NVARCHAR (MAX) NULL,
    [ImportDate] DATETIME2 (7)  NULL,
    [Source]     NVARCHAR (MAX) NULL,
    [UploadedBy] NVARCHAR (MAX) NULL
);


GO

