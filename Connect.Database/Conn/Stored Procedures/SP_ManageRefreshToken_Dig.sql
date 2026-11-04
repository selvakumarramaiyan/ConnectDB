
CREATE   PROCEDURE [Conn].[SP_ManageRefreshToken_Dig]
    @Action        VARCHAR(10),          -- 'SAVE' | 'ROTATE' | 'LOGOUT'
    @UserId        INT,
    @TokenHash     CHAR(64),             -- SAVE: new token | ROTATE: old token | LOGOUT: token to revoke
    @NewTokenHash  CHAR(64)  = NULL,     -- ROTATE only
    @ExpiresAt     DATETIME  = NULL      -- SAVE / ROTATE
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @Action = UPPER(LTRIM(RTRIM(@Action)));

    -- Common validation
    IF @Action NOT IN ('SAVE', 'ROTATE', 'LOGOUT')
        THROW 50000, 'Invalid action. Use SAVE, ROTATE or LOGOUT.', 1;

    IF @UserId IS NULL OR @UserId <= 0
        THROW 50001, 'Valid UserId is required.', 1;

    IF NULLIF(LTRIM(RTRIM(@TokenHash)), '') IS NULL
        THROW 50002, 'TokenHash is required.', 1;

    BEGIN TRY

        ---------------------------------------------------------------
        -- SAVE : store a new refresh token (login)
        ---------------------------------------------------------------
        IF @Action = 'SAVE'
        BEGIN
            IF @ExpiresAt IS NULL OR @ExpiresAt <= GETDATE()
                THROW 50003, 'Refresh token expiry must be in the future.', 1;

            INSERT INTO Conn.Tbl_RefreshToken_Dig (UserId, TokenHash, ExpiresAt)
            VALUES (@UserId, @TokenHash, @ExpiresAt);

            SELECT CAST(1 AS BIT) AS Success;
            RETURN;
        END;

        ---------------------------------------------------------------
        -- ROTATE : revoke old token and issue a new one
        ---------------------------------------------------------------
        IF @Action = 'ROTATE'
        BEGIN
            IF NULLIF(LTRIM(RTRIM(@NewTokenHash)), '') IS NULL
                THROW 50004, 'NewTokenHash is required for rotation.', 1;

            IF @ExpiresAt IS NULL OR @ExpiresAt <= GETDATE()
                THROW 50003, 'Refresh token expiry must be in the future.', 1;

            BEGIN TRANSACTION;

            UPDATE Conn.Tbl_RefreshToken_Dig
            SET RevokedAt           = GETDATE(),
                LastActivityAt      = GETDATE(),
                ReplacedByTokenHash = @NewTokenHash
            WHERE TokenHash = @TokenHash
              AND UserId    = @UserId
              AND RevokedAt IS NULL
              AND ExpiresAt > GETDATE();

            IF @@ROWCOUNT = 0
            BEGIN
                ROLLBACK TRANSACTION;
                SELECT CAST(0 AS BIT) AS Success;
                RETURN;
            END;

            INSERT INTO Conn.Tbl_RefreshToken_Dig (UserId, TokenHash, ExpiresAt)
            VALUES (@UserId, @NewTokenHash, @ExpiresAt);

            COMMIT TRANSACTION;

            SELECT CAST(1 AS BIT) AS Success;
            RETURN;
        END;

        ---------------------------------------------------------------
        -- LOGOUT : make the refresh token inactive
        ---------------------------------------------------------------
        IF @Action = 'LOGOUT'
        BEGIN
            UPDATE Conn.Tbl_RefreshToken_Dig
            SET RevokedAt      = GETDATE(),
                LastActivityAt = GETDATE()
            WHERE TokenHash = @TokenHash
              AND UserId    = @UserId
              AND RevokedAt IS NULL;

            -- 1 = token revoked, 0 = not found / already revoked
            SELECT CAST(IIF(@@ROWCOUNT > 0, 1, 0) AS BIT) AS Success;
            RETURN;
        END;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;