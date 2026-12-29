CREATE   PROC [ABCWUA_WR_RT].[AddOrUpdateUserSession]
@UserEmail VARCHAR(320)
AS
BEGIN
    UPDATE ABCWUA_WR_RT.UserSessions
    SET SessionStart = SYSUTCDATETIME()
    WHERE UserEmail = LOWER(@UserEmail);

    IF @@ROWCOUNT = 0
        INSERT INTO ABCWUA_WR_RT.UserSessions (UserEmail, SessionStart)
        VALUES (LOWER(@UserEmail), SYSUTCDATETIME());
END

GO

