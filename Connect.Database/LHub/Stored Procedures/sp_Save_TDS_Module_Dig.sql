/*
    Created By    : Vasudevan M
    Created Date  : 2026-11-24
    Procedure     : LHub.sp_Save_TDS_Module_Dig

    Description   :
        Creates or updates Soft Skills training Modules
        under an existing Process in the CONNECT Learn Hub.

        Validates the selected Process, maintains the
        Process-Module hierarchy, and stores Module details
        in LHub.TBL_TDS_MenuLists_Master.

    Functionality :
        1. Creates a new Module when @VId = 0.
        2. Updates an existing active Module when @VId > 0.
        3. Validates that the selected Process exists and is active.
        4. Associates the Module with the selected Process.
        5. Sets ProcessTraining and ParentId to the Process ID.
        6. Initializes newly created Modules with Active = 1.
        7. Uses a database transaction for insert/update operations.
        8. Returns the saved Module details.

    Parameters   :
        @VId       - Module ID (0 = Insert, > 0 = Update).
        @ProcessId - Parent Process ID.
        @Training  - Module name.

    Table        : LHub.TBL_TDS_MenuLists_Master
    Module       : CONNECT - Learn Hub - Soft Skills

    Notes        :
        - Only active Processes are accepted.
        - Existing Modules must be active to be updated.
        - Module records have Path, VideoId, and VFlag as NULL.
        - Returns no result when validation fails.
        - The CATCH block rolls back the transaction but does
          not rethrow the SQL exception.

    Modified By   :
    Modified Date :
    Modification  :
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

    SET @Training = NULLIF(LTRIM(RTRIM(@Training)), N'');

    IF @VId < 0 OR @ProcessId <= 0 OR @Training IS NULL
        RETURN;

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

    BEGIN TRY
        BEGIN TRANSACTION;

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
            UPDATE LHub.TBL_TDS_MenuLists_Master
            SET Training = @Training
            WHERE VId = @VId
              AND ProcessTraining = @ProcessId
              AND ParentId = @ProcessId
              AND Path IS NULL
              AND VideoId IS NULL
              AND Active = 1;

            IF @@ROWCOUNT = 0
            BEGIN
                ROLLBACK TRANSACTION;
                RETURN;
            END;
        END;

        COMMIT TRANSACTION;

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
    END CATCH;
END;