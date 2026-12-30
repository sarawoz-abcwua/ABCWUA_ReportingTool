CREATE TABLE [ABCWUA_WR_RT].[MAS_Readings] (
    [UID]            BIGINT         NULL,
    [LogDate]        DATE           NULL,
    [CurrentReading] FLOAT (53)     NULL,
    [Comments]       NVARCHAR (MAX) NULL,
    [ImportDate]     DATE           NULL,
    [Source]         NVARCHAR (MAX) NULL,
    [HandEntered]    BIT            NULL,
    [UploadedBy]     NVARCHAR (MAX) NULL
);


GO

