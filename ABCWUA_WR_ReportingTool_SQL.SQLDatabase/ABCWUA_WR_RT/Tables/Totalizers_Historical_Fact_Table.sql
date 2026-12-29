CREATE TABLE [ABCWUA_WR_RT].[Totalizers_Historical_Fact_Table] (
    [UID]         BIGINT         NULL,
    [LogDate]     DATETIME2 (7)  NULL,
    [Volume]      FLOAT (53)     NULL,
    [Comments]    NVARCHAR (MAX) NULL,
    [ImportDate]  DATETIME2 (7)  NULL,
    [Source]      NVARCHAR (MAX) NULL,
    [HandEntered] BIT            NULL,
    [UploadedBy]  NVARCHAR (MAX) NULL
);


GO

