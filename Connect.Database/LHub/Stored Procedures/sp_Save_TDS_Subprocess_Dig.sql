
/*
    Created By    : Vasudevan M
    Created Date  : 2026-11-24
    Procedure     : LHub.sp_Save_TDS_Subprocess_Dig

    Description   :
        Creates or updates Soft Skills training SubProcesses
        for CONNECT LearnHub.

    Modified Date : 2026-12-10

    Modifications :
        1. Removed Path dependency.
        2. Fixed Module validation for VFlag NULL or 0.
        3. Enforced Process -> Module -> Subprocess hierarchy.
        4. Prevented updating Process/Module as Subprocess.
        5. Validated numeric Vimeo Video ID.
        6. Preserved video ordering.
        7. Improved transaction and exception handling.

    EXEC LHub.sp_Save_TDS_Subprocess_Dig
        @VId = 0,
        @ProcessId = 19,
        @ModuleId = 20,
        @Training = N'Test Training Video',
        @IsVideo = 1,
        @VideoId = N'1182986003';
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

    -- Normalize inputs
    SET @Training = NULLIF(LTRIM(RTRIM(@Training)), N'');
    SET @VideoId = NULLIF(LTRIM(RTRIM(@VideoId)), N'');

    IF @ModuleId = 0
        SET @ModuleId = NULL;

    -- Basic validation
    IF @VId IS NULL OR @VId < 0
       OR @ProcessId IS NULL OR @ProcessId <= 0
       OR @ModuleId IS NULL OR @ModuleId <= 0
       OR @Training IS NULL
       OR @IsVideo IS NULL
        RETURN;

    -- Validate Vimeo Video ID
    IF @IsVideo = 1
    BEGIN
        IF @VideoId IS NULL
           OR @VideoId LIKE N'%[^0-9]%'
           OR @VideoId NOT LIKE N'%[1-9]%'
            RETURN;
    END
    ELSE
    BEGIN
        SET @VideoId = NULL;
    END;

    DECLARE @ParentId INT = @ModuleId;
    DECLARE @OrderId INT = 0;
    DECLARE @VFlag INT = CASE WHEN @IsVideo = 1 THEN 1 ELSE 0 END;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- STEP 1: Validate active Process
        IF NOT EXISTS
        (
            SELECT 1
            FROM LHub.TBL_TDS_MenuLists_Master
            WHERE VId = @ProcessId
              AND ProcessTraining IS NULL
              AND ParentId IS NULL
              AND Active = 1
        )
        BEGIN
            ROLLBACK TRANSACTION;
            RETURN;
        END;

        -- STEP 2: Validate active Module
        IF NOT EXISTS
        (
            SELECT 1
            FROM LHub.TBL_TDS_MenuLists_Master
            WHERE VId = @ModuleId
              AND ProcessTraining = @ProcessId
              AND ParentId = @ProcessId
              AND VideoId IS NULL
              AND (VFlag IS NULL OR VFlag = 0)
              AND Active = 1
        )
        BEGIN
            ROLLBACK TRANSACTION;
            RETURN;
        END;

        -- STEP 3: Validate existing Subprocess
        IF @VId > 0
        BEGIN
            IF NOT EXISTS
            (
                SELECT 1
                FROM LHub.TBL_TDS_MenuLists_Master
                WHERE VId = @VId
                  AND ProcessTraining IS NOT NULL
                  AND ParentId IS NOT NULL
                  AND ParentId <> ProcessTraining
                  AND Active = 1
            )
            BEGIN
                ROLLBACK TRANSACTION;
                RETURN;
            END;
        END;

        -- STEP 4: Maintain Video Order
        IF @IsVideo = 1
        BEGIN
            -- Preserve order for existing video
            IF @VId > 0
            BEGIN
                SELECT @OrderId = ISNULL(OrderId, 0)
                FROM LHub.TBL_TDS_MenuLists_Master
                WHERE VId = @VId
                  AND VFlag = 1;
            END;

            -- Assign order for a new video
            IF @OrderId <= 0
            BEGIN
                SELECT @OrderId = ISNULL(MAX(OrderId), 0) + 1
                FROM LHub.TBL_TDS_MenuLists_Master
                    WITH (TABLOCKX, HOLDLOCK);
            END;
        END;

        -- STEP 5: Insert Subprocess
        IF @VId = 0
        BEGIN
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
            -- STEP 6: Update Subprocess
            UPDATE LHub.TBL_TDS_MenuLists_Master
            SET Training = @Training,
                ProcessTraining = @ProcessId,
                Path = NULL,
                VideoId = @VideoId,
                VFlag = @VFlag,
                OrderId = @OrderId,
                ParentId = @ParentId
            WHERE VId = @VId
              AND ProcessTraining IS NOT NULL
              AND ParentId IS NOT NULL
              AND ParentId <> ProcessTraining
              AND Active = 1;

            IF @@ROWCOUNT = 0
            BEGIN
                ROLLBACK TRANSACTION;
                RETURN;
            END;
        END;

        COMMIT TRANSACTION;

        -- STEP 7: Return saved Subprocess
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

        THROW;
    END CATCH;
END;
