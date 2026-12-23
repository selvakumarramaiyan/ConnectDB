/*
    Created By    : Sathish Kumar
    Created Date  : 2026-12-22
    Procedure     : LHub.sp_SaveTechnicalSkillsSubmodule_Dig

    Description   :
        Creates a Technical Skills submodule or renames an active submodule
        under its existing process and module.

    Result Sets   :
        None. Read @ResultVId OUTPUT after execution.

    @VId          : 0 = create, positive = rename
    @Training     : Submodule name, up to 100 NVARCHAR characters
    @ProcessId    : Active process VId
    @ModuleVId    : Active parent module VId
    @ResultVId    : Saved submodule VId

    Notes:
        - ModuleId is generated separately from the parent module VId.
        - The insert serializes allocation using update and range locks.
        - Rename preserves assignments, hierarchy and course links.
        - The API must authorize the operation before execution.

    DECLARE @SavedId INT;
    EXEC LHub.sp_SaveTechnicalSkillsSubmodule_Dig
        @VId = 0, @Training = N'Sample submodule',
        @ProcessId = 2, @ModuleVId = 5, @ResultVId = @SavedId OUTPUT;

    EXEC LHub.sp_SaveTechnicalSkillsSubmodule_Dig
        @VId = @SavedId, @Training = N'Renamed sample submodule',
        @ProcessId = 2, @ModuleVId = 5, @ResultVId = @SavedId OUTPUT;

    Modified By    :
    Modified Date  :
    Modification   :
*/
CREATE PROCEDURE [LHub].[sp_SaveTechnicalSkillsSubmodule_Dig]
    @VId INT,
    @Training NVARCHAR(4000),
    @ProcessId INT,
    @ModuleVId INT,
    @ResultVId INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @ResultVId = NULL;
    SET @Training = TRIM(@Training);

    IF @VId IS NULL OR @VId < 0 OR ISNULL(@ProcessId,0) <= 0 OR ISNULL(@ModuleVId,0) <= 0
        THROW 51101, 'Invalid submodule or parent identifier.', 1;
    IF NULLIF(@Training,N'') IS NULL OR DATALENGTH(@Training) > 200
        THROW 51102, 'A submodule name of up to 100 characters is required.', 1;

    DECLARE @OwnTransaction BIT = CASE WHEN @@TRANCOUNT = 0 THEN 1 ELSE 0 END;
    DECLARE @NextId BIGINT;

    BEGIN TRY
        IF @OwnTransaction = 1
            BEGIN TRANSACTION;
        ELSE
            SAVE TRANSACTION SubmoduleSave;

        IF NOT EXISTS
        (
            SELECT 1 FROM dbo.TBL_LMS_MenuLists_Master WITH (HOLDLOCK)
            WHERE VId = @ProcessId AND Active <> 0 AND ProcessTraining IS NULL
              AND ParentId IS NULL AND [Path] IS NULL
        )
            THROW 51103, 'Active process not found.', 1;

        IF NOT EXISTS
        (
            SELECT 1 FROM dbo.TBL_LMS_MenuLists_Master WITH (HOLDLOCK)
            WHERE VId = @ModuleVId AND Active <> 0 AND ProcessTraining = @ProcessId
              AND ModuleId = 0 AND (VFlag IS NULL OR VFlag = 0)
              AND ([Path] IS NULL OR [Path] <> N'')
        )
            THROW 51104, 'Active module not found under the selected process.', 1;

        IF @VId = 0
        BEGIN
            SELECT @NextId = ISNULL(CONVERT(BIGINT, MAX(ModuleId)),0) + 1
            FROM dbo.TBL_LMS_MenuLists_Master WITH (UPDLOCK, HOLDLOCK)
            WHERE ModuleId > 0;

            IF @NextId > 2147483647
                THROW 51105, 'No further ModuleId values are available.', 1;

            INSERT INTO dbo.TBL_LMS_MenuLists_Master
                (Training, ProcessTraining, [Path], VideoId, VFlag, OrderId, ModuleId,
                 ParentId, GrandParentId, [Description], IsMail, Active, IsCompleted)
            VALUES
                (@Training, @ProcessId, NULL, NULL, NULL, 0, CONVERT(INT,@NextId),
                 @ModuleVId, @ProcessId, NULL, 1, 1, 0);

            SET @ResultVId = CONVERT(INT,SCOPE_IDENTITY());
        END
        ELSE
        BEGIN
            UPDATE dbo.TBL_LMS_MenuLists_Master
            SET Training = @Training
            WHERE VId = @VId AND Active <> 0 AND [Path] IS NULL
              AND OrderId = 0 AND ModuleId <> 0
              AND ProcessTraining = @ProcessId AND ParentId = @ModuleVId;

            IF @@ROWCOUNT = 0
                THROW 51106, 'Active submodule not found under the selected parents.', 1;

            SET @ResultVId = @VId;
        END;

        IF @OwnTransaction = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @OwnTransaction = 1 AND XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        ELSE IF @OwnTransaction = 0 AND XACT_STATE() = 1 ROLLBACK TRANSACTION SubmoduleSave;
        SET @ResultVId = NULL;
        THROW;
    END CATCH;
END;
