CREATE TABLE [ABCWUA_WR_RT].[MAS_Readings_Other] (
    [UID]            BIGINT         NULL,
    [LogDate]        DATE           NULL,
    [Tag]            VARCHAR (8000) NULL,
    [CurrentReading] FLOAT (53)     NULL,
    [Unit]           VARCHAR (8000) NULL,
    [Comments]       VARCHAR (8000) NULL,
    [ImportDate]     DATE           NULL,
    [AlternateTitle] VARCHAR (1000) NULL
);


GO