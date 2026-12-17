/*
===============================================================================
Procedure Name : [Conn].[SP_ApplySecurityProtocolLoginCheck_Dig]

Description    : Checks whether the user should be denied application access
                 based on completed Security Protocol assessments due today.

                 If a qualifying assessment (VId 6 or 8) is active,
                 completed, and has a DueDate matching the supplied date,
                 the procedure locks the user's application access by
                 setting IsAppLocked = 1.

                 Returns whether application access should be denied.

Table Used     :
                 [Conn].[TBL_Security_Protocol_Users]

Parameters     :
                 @UserId INT
                 @Today  DATE

Business Rules :
                 1. UserId and Today are mandatory.
                 2. Only VId 6 and 8 are considered.
                 3. Only Active and Completed assessments are considered.
                 4. DueDate must match the supplied date.
                 5. Qualifying unlocked records are updated with
                    IsAppLocked = 1.
                 6. Returns ShouldDenyAccess = 1 when access must be denied.
                 7. Uses transaction handling and locking hints to
                    maintain data consistency.

Result Set     :
                 1. ShouldDenyAccess (BIT)
                    0 - Access allowed.
                    1 - Access denied.

-- Test execution
DECLARE @Today DATE = CAST(GETDATE() AS DATE);

EXEC [Conn].[SP_ApplySecurityProtocolLoginCheck_Dig]
    @UserId = 1,
    @Today = @Today;
GO

Created By     : Karthikeyan
Created Date   : 2026-12-16
===============================================================================
*/
CREATE   PROCEDURE [Conn].[SP_ApplySecurityProtocolLoginCheck_Dig]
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
            FROM Conn.TBL_Security_Protocol_Users WITH (UPDLOCK, HOLDLOCK)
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
            UPDATE Conn.TBL_Security_Protocol_Users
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
                FROM Conn.TBL_Security_Protocol_Users WITH (UPDLOCK, HOLDLOCK)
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