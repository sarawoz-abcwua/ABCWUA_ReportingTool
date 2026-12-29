CREATE TABLE [ABCWUA_WR_RT].[MAS_Readings] (
    [UID]            BIGINT         NULL,
    [LogDate]        DATETIME2 (7)  NULL,
    [CurrentReading] FLOAT (53)     NULL,
    [Comments]       NVARCHAR (MAX) NULL,
    [ImportDate]     DATETIME2 (7)  NULL,
    [Source]         NVARCHAR (MAX) NULL,
    [HandEntered]    BIT            NULL,
    [UploadedBy]     NVARCHAR (MAX) NULL
);


GO

