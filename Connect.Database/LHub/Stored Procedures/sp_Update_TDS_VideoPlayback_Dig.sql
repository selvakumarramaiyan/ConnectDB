
/*
    Created By   : Vasudevan M
    Created Date : 2026-11-24
    Procedure    : LHub.sp_Update_TDS_VideoPlayback_Dig

    Purpose:
        Validates playback progression using server time.

    Changes:
        1. Removed the inconsistent >12 second rule.
        2. Validates forward movement against elapsed time.
        3. Allows backward seeking.
        4. Prevents invalid duration or position values.
        5. Preserves atomic session updates.

    Note:
        Long heartbeat gaps require a separate pause/resume
        protocol for stronger anti-skipping guarantees.
*/

CREATE PROCEDURE LHub.sp_Update_TDS_VideoPlayback_Dig
(
    @PlaybackId UNIQUEIDENTIFIER,
    @UserId INT,
    @VId INT,
    @CurrentTime FLOAT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @Duration FLOAT,
        @LastPosition FLOAT,
        @MaxPosition FLOAT,
        @LastHeartbeatUtc DATETIME2(3),
        @ElapsedSeconds FLOAT,
        @PositionDifference FLOAT,
        @Now DATETIME2(3);

    BEGIN TRY
        BEGIN TRANSACTION;

        SET @Now = SYSUTCDATETIME();

        -- Fetch and lock the active playback session.
        SELECT
            @Duration = DurationSeconds,
            @LastPosition = LastPosition,
            @MaxPosition = MaxValidatedPosition,
            @LastHeartbeatUtc = LastHeartbeatUtc
        FROM LHub.TBL_TDS_Video_Playback_Dig
            WITH (UPDLOCK, HOLDLOCK)
        WHERE PlaybackId = @PlaybackId
          AND UserId = @UserId
          AND VId = @VId
          AND IsValid = 1
          AND IsCompleted = 0;

        -- Session must exist and remain valid.
        IF @LastHeartbeatUtc IS NULL
        BEGIN
            COMMIT TRANSACTION;

            SELECT
                CAST(0 AS BIT) AS IsValid,
                N'Playback session not found or inactive.'
                    AS Message;

            RETURN;
        END;

        -- Validate position and duration.
        IF @CurrentTime IS NULL
           OR @Duration IS NULL
           OR @Duration <= 0
           OR @CurrentTime < 0
           OR @CurrentTime > @Duration + 2
        BEGIN
            UPDATE LHub.TBL_TDS_Video_Playback_Dig
            SET IsValid = 0
            WHERE PlaybackId = @PlaybackId;

            COMMIT TRANSACTION;

            SELECT
                CAST(0 AS BIT) AS IsValid,
                N'Invalid video position or duration.'
                    AS Message;

            RETURN;
        END;

        -- Calculate time elapsed since the previous heartbeat.
        SET @ElapsedSeconds =
            DATEDIFF_BIG(
                MILLISECOND,
                @LastHeartbeatUtc,
                @Now
            ) / 1000.0;

        SET @PositionDifference =
            @CurrentTime - @LastPosition;

        -- Reject impossible forward movement.
        -- Two seconds of tolerance allows minor player/API delays.
        IF @ElapsedSeconds < 0
           OR @PositionDifference > @ElapsedSeconds + 2.0
        BEGIN
            UPDATE LHub.TBL_TDS_Video_Playback_Dig
            SET IsValid = 0
            WHERE PlaybackId = @PlaybackId;

            COMMIT TRANSACTION;

            SELECT
                CAST(0 AS BIT) AS IsValid,
                N'Invalid playback progression.'
                    AS Message;

            RETURN;
        END;

        -- Update accepted playback progress.
        UPDATE LHub.TBL_TDS_Video_Playback_Dig
        SET
            LastPosition = @CurrentTime,

            MaxValidatedPosition =
                CASE
                    WHEN @CurrentTime > @MaxPosition
                     AND ABS(
                         @LastPosition - @MaxPosition
                     ) <= 2
                    THEN @CurrentTime

                    ELSE @MaxPosition
                END,

            LastHeartbeatUtc = @Now
        WHERE PlaybackId = @PlaybackId
          AND UserId = @UserId
          AND VId = @VId
          AND IsValid = 1
          AND IsCompleted = 0;

        COMMIT TRANSACTION;

        SELECT
            CAST(1 AS BIT) AS IsValid,
            N'Playback validated successfully.'
                AS Message;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH;
END;
GO
