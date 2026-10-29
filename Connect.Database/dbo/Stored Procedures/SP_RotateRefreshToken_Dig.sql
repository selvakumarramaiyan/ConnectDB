CREATE   PROCEDURE dbo.SP_RotateRefreshToken_Dig
    @OldTokenHash CHAR(64),
    @NewTokenHash CHAR(64),
    @UserId INT,
    @ExpiresAt DATETIME
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE dbo.TBL_RefreshToken
        SET
            RevokedAt = GETUTCDATE(),
            LastActivityAt = GETUTCDATE(),
            ReplacedByTokenHash = @NewTokenHash
        WHERE TokenHash = @OldTokenHash
          AND UserId = @UserId
          AND RevokedAt IS NULL
          AND ExpiresAt > GETUTCDATE();

        IF @@ROWCOUNT = 0
        BEGIN
            ROLLBACK TRANSACTION;
            SELECT CAST(0 AS BIT) AS Success;
            RETURN;
        END;

        INSERT INTO dbo.TBL_RefreshToken
        (
            UserId,
            TokenHash,
            ExpiresAt
        )
        VALUES
        (
            @UserId,
            @NewTokenHash,
            @ExpiresAt
        );

        COMMIT TRANSACTION;

        SELECT CAST(1 AS BIT) AS Success;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;