/*
    Created By    : Vasudevan M
    Created Date  : 2026-11-24
    Procedure     : LHub.sp_Save_TDS_Subprocess_Dig

    Description   :
        Creates or updates Soft Skills training SubProcesses
        in LHub.TBL_TDS_MenuLists_Master for the CONNECT Learn Hub.

        Validates the selected Process and optional Module,
        manages video training details, and maintains the
        SubProcess hierarchy.

    Functionality :
        1. Creates a new SubProcess when @VId = 0.
        2. Updates an existing active SubProcess when @VId > 0.
        3. Validates that the selected Process is active.
        4. Validates that the selected Module belongs to the Process.
        5. Assigns the SubProcess to a Module or directly to a Process.
        6. Stores Video ID and VFlag for video-based training.
        7. Generates or preserves OrderId for video SubProcesses.
        8. Uses a database transaction for insert/update operations.
        9. Returns the saved SubProcess details.

    Parameters   :
        @VId       - SubProcess ID (0 = Insert, > 0 = Update).
        @ProcessId - Parent Process ID.
        @ModuleId  - Optional Module ID.
        @Training  - SubProcess name.
        @IsVideo   - Indicates whether the SubProcess contains a video.
        @VideoId   - Video ID, required when @IsVideo = 1.

    Table        : LHub.TBL_TDS_MenuLists_Master
    Module       : CONNECT - Learn Hub - Soft Skills

    Notes        :
        - Only active Processes and Modules are accepted.
        - Existing SubProcesses must be active to be updated.
        - Returns no result when validation fails.
        - The CATCH block rolls back the transaction but does
          not rethrow the SQL exception.

    Modified By   :
    Modified Date :
    Modification  :
*/

CREATE PROCEDURE LHub.sp_Save_TDS_Subprocess_Dig
(
    @VId INT = 0,
    @ProcessId INT,
    @ModuleId INT = NULL,
    @Training NVARCHAR(200),
    @IsVideo BIT,
    @VideoId NVARCHAR(200) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @Training = NULLIF(LTRIM(RTRIM(@Training)), N'');
    SET @VideoId = NULLIF(LTRIM(RTRIM(@VideoId)), N'');

    IF @ModuleId = 0
        SET @ModuleId = NULL;

    IF @VId < 0
       OR @ProcessId <= 0
       OR @Training IS NULL
       OR (@IsVideo = 1 AND @VideoId IS NULL)
        RETURN;

    -- Validate Process
    IF NOT EXISTS
    (
        SELECT 1
        FROM LHub.TBL_TDS_MenuLists_Master
        WHERE VId = @ProcessId
          AND ProcessTraining IS NULL
          AND ParentId IS NULL
          AND Active = 1
    )
        RETURN;

    -- Validate Module
    IF @ModuleId IS NOT NULL
       AND NOT EXISTS
       (
           SELECT 1
           FROM LHub.TBL_TDS_MenuLists_Master
           WHERE VId = @ModuleId
             AND ProcessTraining = @ProcessId
             AND ParentId = @ProcessId
             AND VFlag IS NULL
             AND Active = 1
       )
        RETURN;

    DECLARE @ParentId INT = ISNULL(@ModuleId, @ProcessId);
    DECLARE @OrderId INT = 0;
    DECLARE @VFlag INT = CASE WHEN @IsVideo = 1 THEN 1 ELSE 0 END;

    IF @IsVideo = 0
        SET @VideoId = NULL;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Validate Existing Subprocess
        IF @VId > 0
           AND NOT EXISTS
           (
               SELECT 1
               FROM LHub.TBL_TDS_MenuLists_Master
               WHERE VId = @VId
                 AND ProcessTraining IS NOT NULL
                 AND VFlag IS NOT NULL
                 AND Active = 1
           )
        BEGIN
            ROLLBACK TRANSACTION;
            RETURN;
        END;

        -- Video Order
        IF @IsVideo = 1
        BEGIN
            IF @VId > 0
            BEGIN
                SELECT @OrderId = ISNULL(OrderId, 0)
                FROM LHub.TBL_TDS_MenuLists_Master
                WHERE VId = @VId
                  AND VFlag = 1;
            END;

            IF @OrderId = 0
            BEGIN
                SELECT @OrderId = ISNULL(MAX(OrderId), 0) + 1
                FROM LHub.TBL_TDS_MenuLists_Master
                     WITH (TABLOCKX, HOLDLOCK);
            END;
        END;

        IF @VId = 0
        BEGIN
            -- Add Subprocess
            INSERT INTO LHub.TBL_TDS_MenuLists_Master
            (
                Training,
                ProcessTraining,
                Path,
                VideoId,
                VFlag,
                OrderId,
                ParentId,
                Active
            )
            VALUES
            (
                @Training,
                @ProcessId,
                NULL,
                @VideoId,
                @VFlag,
                @OrderId,
                @ParentId,
                1
            );

            SET @VId = CONVERT(INT, SCOPE_IDENTITY());
        END
        ELSE
        BEGIN
            -- Update Subprocess
            UPDATE LHub.TBL_TDS_MenuLists_Master
            SET Training = @Training,
                ProcessTraining = @ProcessId,
                Path = NULL,
                VideoId = @VideoId,
                VFlag = @VFlag,
                OrderId = @OrderId,
                ParentId = @ParentId
            WHERE VId = @VId
              AND Active = 1;

            IF @@ROWCOUNT = 0
            BEGIN
                ROLLBACK TRANSACTION;
                RETURN;
            END;
        END;

        COMMIT TRANSACTION;

        -- Return Single Record
        SELECT
            VId,
            Training,
            ProcessTraining,
            VideoId,
            VFlag,
            OrderId,
            ParentId,
            Active
        FROM LHub.TBL_TDS_MenuLists_Master
        WHERE VId = @VId;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
    END CATCH;
END;
