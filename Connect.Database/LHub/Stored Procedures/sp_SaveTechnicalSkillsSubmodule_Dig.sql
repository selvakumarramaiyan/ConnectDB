/*
    Created By    : Sathish Kumar
    Created Date  : 2026-12-22
    Procedure     : LHub.sp_SaveTechnicalSkillsSubmodule_Dig

    Description   :
        Creates a Technical Skills submodule or renames an active submodule
        under its existing process and module.

    Modified Date : 2026-12-24
    Modification  :
        Return the saved row and keep the optional output ID for existing callers.
        Use integer arithmetic for ModuleId allocation.

    EXEC LHub.sp_SaveTechnicalSkillsSubmodule_Dig
        @VId = 0,
        @ProcessId = 2,
        @ModuleVId = 5,
        @Training = N'Sample submodule';
*/
CREATE PROCEDURE [LHub].[sp_SaveTechnicalSkillsSubmodule_Dig]
    @VId INT,
    @Training NVARCHAR(4000),
    @ProcessId INT,
    @ModuleVId INT,
    @ResultVId INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @ResultVId = NULL;
    SET @Training = TRIM(@Training);

    -- STEP 1: Validate the request
    IF @VId IS NULL OR @VId < 0 OR ISNULL(@ProcessId,0) <= 0 OR ISNULL(@ModuleVId,0) <= 0
        RETURN;
    IF NULLIF(@Training,N'') IS NULL OR DATALENGTH(@Training) > 200
        RETURN;

    DECLARE @OwnTransaction BIT = CASE WHEN @@TRANCOUNT = 0 THEN 1 ELSE 0 END;
    DECLARE @NextId INT;

        IF @OwnTransaction = 1
            BEGIN TRANSACTION;
        ELSE
            SAVE TRANSACTION SubmoduleSave;

        -- STEP 2: Check the active hierarchy
        IF NOT EXISTS
        (
            SELECT 1 FROM dbo.TBL_LMS_MenuLists_Master WITH (HOLDLOCK)
            WHERE VId = @ProcessId AND Active <> 0 AND ProcessTraining IS NULL
              AND ParentId IS NULL AND [Path] IS NULL
        )
            BEGIN
                IF @OwnTransaction = 1
                    ROLLBACK TRANSACTION;
                ELSE
                    ROLLBACK TRANSACTION SubmoduleSave;

                RETURN;
            END;

        IF NOT EXISTS
        (
            SELECT 1 FROM dbo.TBL_LMS_MenuLists_Master WITH (HOLDLOCK)
            WHERE VId = @ModuleVId AND Active <> 0 AND ProcessTraining = @ProcessId
              AND ModuleId = 0 AND (VFlag IS NULL OR VFlag = 0)
              AND ([Path] IS NULL OR [Path] <> N'')
        )
            BEGIN
                IF @OwnTransaction = 1
                    ROLLBACK TRANSACTION;
                ELSE
                    ROLLBACK TRANSACTION SubmoduleSave;

                RETURN;
            END;

        -- STEP 3: Create or rename the submodule
        IF @VId = 0
        BEGIN
            SELECT @NextId = ISNULL(MAX(ModuleId), 0) + 1
            FROM dbo.TBL_LMS_MenuLists_Master WITH (UPDLOCK, HOLDLOCK)
            WHERE ModuleId > 0;

            INSERT INTO dbo.TBL_LMS_MenuLists_Master
                (Training, ProcessTraining, [Path], VideoId, VFlag, OrderId, ModuleId,
                 ParentId, GrandParentId, [Description], IsMail, Active, IsCompleted)
            VALUES
                (@Training, @ProcessId, NULL, NULL, NULL, 0, @NextId,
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
                BEGIN
                    IF @OwnTransaction = 1
                        ROLLBACK TRANSACTION;
                    ELSE
                        ROLLBACK TRANSACTION SubmoduleSave;

                    RETURN;
                END;

            SET @ResultVId = @VId;
        END;

        IF @OwnTransaction = 1 COMMIT TRANSACTION;

        -- STEP 4: Return the saved submodule
        SELECT
            s.VId,
            s.Training AS SubmoduleName,
            s.ProcessTraining AS ProcessId,
            p.Training AS ProcessName,
            s.ParentId AS ModuleVId,
            m.Training AS ModuleName,
            s.ModuleId,
            CASE WHEN s.Active = 0 THEN 0 ELSE 1 END AS Active
        FROM dbo.TBL_LMS_MenuLists_Master AS s
        INNER JOIN dbo.TBL_LMS_MenuLists_Master AS p ON p.VId = s.ProcessTraining
        INNER JOIN dbo.TBL_LMS_MenuLists_Master AS m ON m.VId = s.ParentId
        WHERE s.VId = @ResultVId;
    
END;
