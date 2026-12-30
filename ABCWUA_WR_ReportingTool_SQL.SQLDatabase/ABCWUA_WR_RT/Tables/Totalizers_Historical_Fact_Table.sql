CREATE TABLE [ABCWUA_WR_RT].[Totalizers_Historical_Fact_Table] (
    [UID]         BIGINT         NULL,
    [LogDate]     DATE           NULL,
    [Volume]      FLOAT (53)     NULL,
    [Comments]    NVARCHAR (MAX) NULL,
    [ImportDate]  DATE           NULL,
    [Source]      NVARCHAR (MAX) NULL,
    [HandEntered] BIT            NULL,
    [UploadedBy]  NVARCHAR (MAX) NULL
);


GO

