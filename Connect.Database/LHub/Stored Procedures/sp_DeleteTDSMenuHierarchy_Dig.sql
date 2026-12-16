
/*
===============================================================================
Procedure Name : [LHub].[sp_DeleteTDSMenuHierarchy_Dig]

Description    : Soft deletes Process, Module, or Subprocess along with
                 their dependent records.

Table Used     : [LHub].[TBL_TDS_MenuLists_Master]

Parameters     :
                 @DeleteType : PROCESS / MODULE / SUBPROCESS
                 @Id         : VId of the selected record

Delete Logic   :
                 PROCESS     : Deletes Process, Modules and Subprocesses.
                 MODULE      : Deletes Module and related Subprocesses.
                 SUBPROCESS  : Deletes only the selected Subprocess.

Created By     : Karthikeyan
Created Date   : 2026-12-15
===============================================================================
*/

CREATE   PROCEDURE [LHub].[sp_DeleteTDSMenuHierarchy_Dig]
(
    @DeleteType VARCHAR(20),
    @Id INT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY

        DECLARE @ProcessTraining INT;
        DECLARE @ModuleId INT;

        BEGIN TRANSACTION;

        /* =====================================================
           1. PROCESS SOFT DELETE
        ===================================================== */
        IF UPPER(@DeleteType) = 'PROCESS'
        BEGIN

            IF NOT EXISTS
            (
                SELECT 1
                FROM [LHub].[TBL_TDS_MenuLists_Master]
                WHERE VId = @Id
                  AND ProcessTraining IS NULL
                  AND ParentId IS NULL
                  AND Active = 1
            )
                THROW 50001, 'Process not found or already deleted.', 1;

            -- Delete all related Modules and Subprocesses
            UPDATE [LHub].[TBL_TDS_MenuLists_Master]
            SET Active = 0
            WHERE ProcessTraining = @Id
              AND Active = 1;

            -- Delete Process
            UPDATE [LHub].[TBL_TDS_MenuLists_Master]
            SET Active = 0
            WHERE VId = @Id
              AND Active = 1;

        END

        /* =====================================================
           2. MODULE SOFT DELETE
        ===================================================== */
        ELSE IF UPPER(@DeleteType) = 'MODULE'
        BEGIN

            SELECT @ProcessTraining = ProcessTraining
            FROM [LHub].[TBL_TDS_MenuLists_Master]
            WHERE VId = @Id
              AND ProcessTraining IS NOT NULL
              AND ParentId = ProcessTraining
              AND (VFlag IS NULL OR VFlag = 0)
              AND Active = 1;

            IF @ProcessTraining IS NULL
                THROW 50002, 'Module not found or already deleted.', 1;

            SET @ModuleId = @Id;

            -- Delete related Subprocesses
            UPDATE [LHub].[TBL_TDS_MenuLists_Master]
            SET Active = 0
            WHERE ProcessTraining = @ProcessTraining
              AND Active = 1
              AND
              (
                    ParentId = @ModuleId
                    OR ModuleId = @ModuleId
              );

            -- Delete Module
            UPDATE [LHub].[TBL_TDS_MenuLists_Master]
            SET Active = 0
            WHERE VId = @ModuleId
              AND Active = 1;

        END

        /* =====================================================
           3. SUBPROCESS SOFT DELETE
        ===================================================== */
        ELSE IF UPPER(@DeleteType) = 'SUBPROCESS'
        BEGIN

            IF NOT EXISTS
            (
                SELECT 1
                FROM [LHub].[TBL_TDS_MenuLists_Master]
                WHERE VId = @Id
                  AND ProcessTraining IS NOT NULL
                  AND ParentId IS NOT NULL
                  AND ParentId <> ProcessTraining
                  AND Active = 1
            )
                THROW 50003, 'Subprocess not found or already deleted.', 1;

            -- Delete Subprocess
            UPDATE [LHub].[TBL_TDS_MenuLists_Master]
            SET Active = 0
            WHERE VId = @Id
              AND Active = 1;

        END

        /* =====================================================
           4. INVALID DELETE TYPE
        ===================================================== */
        ELSE
        BEGIN

            THROW 50004,
                  'Invalid DeleteType. Use PROCESS, MODULE or SUBPROCESS.',
                  1;

        END;

        COMMIT TRANSACTION;

        SELECT
            CAST(1 AS BIT) AS Success,
            'Record and related records deactivated successfully.' AS Message,
            @DeleteType AS DeleteType,
            @Id AS VId;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH;

END;