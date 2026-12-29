CREATE TABLE [ABCWUA_WR_RT].[MAS_Readings_Other] (
    [UID]            BIGINT          NULL,
    [LogDate]        DATETIME2 (7)   NULL,
    [Tag]            NVARCHAR (MAX)  NULL,
    [CurrentReading] FLOAT (53)      NULL,
    [Unit]           NVARCHAR (MAX)  NULL,
    [Comments]       NVARCHAR (MAX)  NULL,
    [ImportDate]     DATETIME2 (7)   NULL,
    [AlternateTitle] NVARCHAR (1000) NULL
);


GO

