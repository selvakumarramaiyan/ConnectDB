
/*
    Created By    : Vasudevan M
    Created Date  : 2026-11-24
    Procedure     : LHub.sp_Save_TDS_Module_Dig

    Description   :
        Creates or updates Soft Skills training Modules
        under an active Process in CONNECT LearnHub.

    Functionality :
        1. Creates a Module when @VId = 0.
        2. Updates an existing active Module when @VId > 0.
        3. Validates the selected Process.
        4. Maintains Process -> Module hierarchy.
        5. Stores ProcessTraining and ParentId as Process ID.
        6. Does not depend on the legacy Path column.
        7. Prevents updating Process/Subprocess records.
        8. Returns saved Module details.

    Modified Date : 2026-12-10
    Modification  :
        Removed Path dependency from validation.
        Standardized Module classification.
        Improved transaction and error handling.

    EXEC LHub.sp_Save_TDS_Module_Dig
        @VId = 20,
        @ProcessId = 19,
        @Training = N'Eastern Time Zone';
*/

CREATE PROCEDURE LHub.sp_Save_TDS_Module_Dig
(
    @VId INT = 0,
    @ProcessId INT,
    @Training NVARCHAR(200)
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- STEP 1: Normalize inputs
    SET @Training = NULLIF(LTRIM(RTRIM(@Training)), N'');

    IF @VId IS NULL OR @VId < 0
       OR @ProcessId IS NULL OR @ProcessId <= 0
       OR @Training IS NULL
        RETURN;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- STEP 2: Validate active Process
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

        -- STEP 3: Validate existing Module for Update
        IF @VId > 0
        BEGIN
            IF NOT EXISTS
            (
                SELECT 1
                FROM LHub.TBL_TDS_MenuLists_Master
                WHERE VId = @VId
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
        END;

        -- STEP 4: Insert Module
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
                NULL,
                NULL,
                0,
                @ProcessId,
                1
            );

            SET @VId = CONVERT(INT, SCOPE_IDENTITY());
        END
        ELSE
        BEGIN
            -- STEP 5: Update Module
            UPDATE LHub.TBL_TDS_MenuLists_Master
            SET Training = @Training
            WHERE VId = @VId
              AND ProcessTraining = @ProcessId
              AND ParentId = @ProcessId
              AND VideoId IS NULL
              AND (VFlag IS NULL OR VFlag = 0)
              AND Active = 1;

            IF @@ROWCOUNT = 0
            BEGIN
                ROLLBACK TRANSACTION;
                RETURN;
            END;
        END;

        COMMIT TRANSACTION;

        -- STEP 6: Return saved Module
        SELECT
            VId,
            Training,
            ProcessTraining,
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
