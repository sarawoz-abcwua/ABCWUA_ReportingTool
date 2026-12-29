CREATE TABLE [ABCWUA_WR_RT].[Totalizer_Timeseries] (
    [UID]         BIGINT         NULL,
    [LogDate]     DATE           NULL,
    [Volume]      FLOAT (53)     NULL,
    [Comments]    VARCHAR (8000) NULL,
    [ImportDate]  DATE           NULL,
    [Source]      VARCHAR (8000) NULL,
    [HandEntered] BIT            NULL,
    [UploadedBy]  VARCHAR (8000) NULL
);


GO