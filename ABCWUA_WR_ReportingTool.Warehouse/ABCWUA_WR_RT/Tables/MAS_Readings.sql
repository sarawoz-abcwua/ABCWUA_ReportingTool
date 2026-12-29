CREATE TABLE [ABCWUA_WR_RT].[MAS_Readings] (
    [UID]            BIGINT         NULL,
    [LogDate]        DATE           NULL,
    [CurrentReading] FLOAT (53)     NULL,
    [Comments]       VARCHAR (8000) NULL,
    [ImportDate]     DATE           NULL,
    [Source]         VARCHAR (8000) NULL,
    [HandEntered]    BIT            NULL,
    [UploadedBy]     VARCHAR (8000) NULL
);


GO