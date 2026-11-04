CREATE   PROCEDURE [Conn].SP_ApplySecurityProtocolLoginCheck_Dig
    @UserId INT,
    @Today DATE
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @UserId IS NULL OR @Today IS NULL
    BEGIN
        THROW 50001, 'UserId and Today are required.', 1;
    END;

    DECLARE @ShouldDenyAccess BIT = 0;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Check whether any qualifying assessment is due today.
        IF EXISTS
        (
            SELECT 1
            FROM dbo.TBL_Security_Protocol_Users WITH (UPDLOCK, HOLDLOCK)
            WHERE UserId = @UserId
              AND VId IN (6, 8)
              AND Active = 1
              AND IsCompleted = 1
              AND DueDate >= @Today
              AND DueDate < DATEADD(DAY, 1, @Today)
        )
        BEGIN
            -- Preserve the original update scope:
            -- lock all qualifying unlocked rows for this user.
            UPDATE dbo.TBL_Security_Protocol_Users
            SET IsAppLocked = 1
            WHERE UserId = @UserId
              AND VId IN (6, 8)
              AND Active = 1
              AND IsCompleted = 1
              AND IsAppLocked = 0;

            -- Preserve the original conditional lock check.
            IF EXISTS
            (
                SELECT 1
                FROM dbo.TBL_Security_Protocol_Users WITH (UPDLOCK, HOLDLOCK)
                WHERE UserId = @UserId
                  AND VId IN (6, 8)
                  AND Active = 1
                  AND IsCompleted = 1
                  AND IsAppLocked = 1
            )
            BEGIN
                SET @ShouldDenyAccess = 1;
            END;
        END;

        COMMIT TRANSACTION;

        SELECT @ShouldDenyAccess AS ShouldDenyAccess;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;