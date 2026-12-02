
/*
    Created By   : Vasudevan M
    Created Date : 2026-11-24
    Modified Date: 2026-11-25

    Procedure    : LHub.sp_Complete_TDS_VideoPlayback_Dig

    Description  :
        Atomically validates completed playback and records
        employee video completion without duplicate active
        completion rows.

    Changes:
        1. Removed session-level SERIALIZABLE isolation.
        2. Added duration and position validation.
        3. Added heartbeat timestamp validation.
        4. Retained transaction-level locking.
        5. Prevents duplicate active completion records.
        6. Preserved existing API response structure.
*/

CREATE PROCEDURE LHub.sp_Complete_TDS_VideoPlayback_Dig
(
    @PlaybackId UNIQUEIDENTIFIER,
    @UserId INT,
    @VId INT,
    @TrackedProcessId INT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @Duration FLOAT,
        @MaxPosition FLOAT,
        @LastHeartbeatUtc DATETIME2(3),
        @Now DATETIME2(3);

    BEGIN TRY

        BEGIN TRANSACTION;

        SET @Now = SYSUTCDATETIME();

        -- STEP 1: Lock and retrieve the active playback session.
        SELECT
            @Duration = DurationSeconds,
            @MaxPosition = MaxValidatedPosition,
            @LastHeartbeatUtc = LastHeartbeatUtc
        FROM LHub.TBL_TDS_Video_Playback_Dig
            WITH (UPDLOCK, HOLDLOCK)
        WHERE PlaybackId = @PlaybackId
          AND UserId = @UserId
          AND VId = @VId
          AND IsValid = 1
          AND IsCompleted = 0;

        -- STEP 2: Validate playback duration, progress,
        -- and the most recent heartbeat.
        IF @LastHeartbeatUtc IS NULL
           OR @Duration IS NULL
           OR @Duration <= 0
           OR @MaxPosition IS NULL
           OR @MaxPosition < 0
           OR @MaxPosition < @Duration - 1
           OR DATEDIFF_BIG(
               MILLISECOND,
               @LastHeartbeatUtc,
               @Now
           ) NOT BETWEEN 0 AND 10000
        BEGIN

            ROLLBACK TRANSACTION;

            SELECT
                CAST(0 AS BIT) AS IsCompleted,
                N'Video playback validation is incomplete.'
                    AS Message;

            RETURN;
        END;

        -- STEP 3: Validate that the video belongs to
        -- the configured tracked training process.
        IF NOT EXISTS
        (
            SELECT 1
            FROM LHub.TBL_TDS_MenuLists_Master
            WHERE VId = @VId
              AND ProcessTraining = @TrackedProcessId
              AND VFlag = 1
              AND Active = 1
              AND NULLIF(
                    LTRIM(RTRIM(VideoId)), ''
                  ) IS NOT NULL
        )
        BEGIN

            ROLLBACK TRANSACTION;

            SELECT
                CAST(0 AS BIT) AS IsCompleted,
                N'Tracked video not found.'
                    AS Message;

            RETURN;
        END;

        -- STEP 4: Prevent duplicate active completion.
        -- UPDLOCK + HOLDLOCK protects the existence check
        -- within this transaction.
        IF NOT EXISTS
        (
            SELECT 1
            FROM LHub.TBL_TDS_Video_Completion
                WITH (UPDLOCK, HOLDLOCK)
            WHERE UserId = @UserId
              AND VId = @VId
              AND Active = 1
        )
        BEGIN

            INSERT INTO LHub.TBL_TDS_Video_Completion
            (
                UserId,
                VId,
                CompletedOn,
                Active
            )
            VALUES
            (
                @UserId,
                @VId,
                GETDATE(),
                1
            );

        END;

        -- STEP 5: Mark playback session as completed.
        UPDATE LHub.TBL_TDS_Video_Playback_Dig
        SET
            IsCompleted = 1
        WHERE PlaybackId = @PlaybackId
          AND UserId = @UserId
          AND VId = @VId
          AND IsValid = 1
          AND IsCompleted = 0;

        -- STEP 6: Commit playback completion.
        COMMIT TRANSACTION;

        SELECT
            CAST(1 AS BIT) AS IsCompleted,
            N'Video completed successfully.'
                AS Message;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH;
END;
GO
