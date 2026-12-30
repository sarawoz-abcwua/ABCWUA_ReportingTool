CREATE TABLE [ABCWUA_WR_RT].[UserSessions] (
    [AutoID]       BIGINT        IDENTITY NOT NULL,
    [UserEmail]    VARCHAR (320) NULL,
    [SessionStart] DATETIME2 (0) NULL
);


GO