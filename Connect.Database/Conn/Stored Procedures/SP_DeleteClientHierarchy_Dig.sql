
/*
    ===============================================================================
    Procedure Name : [Conn].[SP_DeleteClientHierarchy_Dig]

    Description    : Soft deletes Process, Sub-Process, or Activity along with
                     their dependent records.
                     Supports custom TermDate. If TermDate is not provided,
                     GETDATE() will be used.
                     Updates audit columns using the supplied UserId.

    Tables Used    :
                     [Conn].[TBL_CLIENT_COMPILED]
                     [Conn].[TBL_ACTIVITY_MASTER]
                     [Conn].[TBL_SOW]
                     [Conn].[TBL_SOP]

    Parameters     :
                    @DeleteType : CLIENT / PROCESS / SUBPROCESS / ACTIVITY
                    @Id         : ClientId for CLIENT,
                                  CompiledID for PROCESS/SUBPROCESS,
                                  AId for ACTIVITY
                     @UserId     : User ID performing the deletion
                     @TermDate   : Optional termination date.
                                   Defaults to GETDATE().

    Sample Execution :
                     EXEC [Conn].[SP_DeleteClientHierarchy_Dig]
                          @DeleteType = 'PROCESS',
                          @Id = 100,
                          @UserId = 101;

                     EXEC [Conn].[SP_DeleteClientHierarchy_Dig]
                          @DeleteType = 'SUBPROCESS',
                          @Id = 7348,
                          @UserId = 101,
                          @TermDate = '2026-12-31';

                     EXEC [Conn].[SP_DeleteClientHierarchy_Dig]
                          @DeleteType = 'ACTIVITY',
                          @Id = 300,
                          @UserId = 101;

                    EXEC [Conn].[SP_DeleteClientHierarchy_Dig]
                         @DeleteType = 'CLIENT',
                         @Id = 75,
                         @UserId = 101;

                    EXEC [Conn].[SP_DeleteClientHierarchy_Dig]
                         @DeleteType = 'CLIENT',
                         @Id = 75,
                         @UserId = 101,
                         @TermDate = '2026-12-31';

    Created By     :Karthikeyan
    Created Date   : 2026-12-10

    Modified By    :
    Modified Date  : 2026-12-10
    Changes Made   : Added UserId audit tracking and TermDate support.
    ===============================================================================
*/

CREATE PROCEDURE [Conn].[SP_DeleteClientHierarchy_Dig]
(
    @DeleteType VARCHAR(20),
    @Id INT,
    @UserId INT,
    @TermDate DATETIME = NULL
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY

        DECLARE @EffectiveTermDate DATETIME =
            ISNULL(@TermDate, GETDATE());

        DECLARE @UpdatedDate DATETIME = GETDATE();

        DECLARE @ProcessPSID INT;
        DECLARE @ProcessID INT;
        DECLARE @SubProcessID INT;
        DECLARE @ClientID INT;
        DECLARE @ActivityID INT;

        BEGIN TRANSACTION;

        /* =====================================================
           0. CLIENT SOFT DELETE
        ===================================================== */
        IF UPPER(@DeleteType) = 'CLIENT'
        BEGIN

            SET @ClientID = @Id;

            -- Validate Client
            IF NOT EXISTS
            (
                SELECT 1
                FROM Conn.TBL_CLIENT_DETAILS_LIST
                WHERE ClientId = @ClientID
                  AND Active = 1
            )
                THROW 50000, 'Client not found or already deleted.', 1;


            -- 1. Delete SOP records
            UPDATE Conn.TBL_SOP
            SET Active = 0,
                TermDate = @EffectiveTermDate,
                UpdatedByID = @UserId,
                UpdatedDate = @UpdatedDate
            WHERE CID = @ClientID
              AND Active = 1;


            -- 2. Delete SOW records
            UPDATE Conn.TBL_SOW
            SET Active = 0,
                TermDate = @EffectiveTermDate,
                UpdatedByID = @UserId,
                UpdatedDate = @UpdatedDate
            WHERE CID = @ClientID
              AND Active = 1;


            -- 3. Delete Activities
            UPDATE Conn.TBL_ACTIVITY_MASTER
            SET Active = 0,
                TermDate = @EffectiveTermDate,
                UpdatedById = @UserId,
                UpdatedDate = @UpdatedDate
            WHERE CID = @ClientID
              AND Active = 1;


            -- 4. Delete Sub-Processes
            UPDATE Conn.TBL_CLIENT_COMPILED
            SET Active = 0,
                TermDate = @EffectiveTermDate,
                Subprocess_Updatedby = @UserId,
                Subprocess_Updateddate = @UpdatedDate
            WHERE ClientID = @ClientID
              AND ParentID IS NOT NULL
              AND Active = 1;


            -- 5. Delete Processes
            UPDATE Conn.TBL_CLIENT_COMPILED
            SET Active = 0,
                TermDate = @EffectiveTermDate,
                Process_Updatedby = @UserId,
                Process_updateddate = @UpdatedDate
            WHERE ClientID = @ClientID
              AND ParentID IS NULL
              AND Active = 1;


            -- 6. Delete Client Contacts
            UPDATE Conn.TBL_Client_Contact
            SET Active = 0,
                UpdatedByID = @UserId,
                UpdatedDate = @UpdatedDate
            WHERE ClientID = @ClientID
              AND Active = 1;


            -- 7. Delete MSA Documents
            UPDATE Conn.TBL_MSA
            SET Active = 0,
                TermDate = @EffectiveTermDate,
                UpdatedByID = @UserId,
                UpdatedDate = @UpdatedDate
            WHERE CID = @ClientID
              AND Active = 1;


            -- 8. Delete Other Documents
            UPDATE Conn.TBL_Connect_OtherDocs
            SET Active = 0,
                TermDate = @EffectiveTermDate,
                UpdatedByID = @UserId,
                UpdatedDate = @UpdatedDate
            WHERE CID = @ClientID
              AND Active = 1;

             --9. Deactivate Client Process Manager Assignments
            UPDATE Conn.tbl_ClientProcessManager_Dig
            SET Active = 0,
                ModifiedById = @UserId,
                ModifiedOn = @UpdatedDate
            WHERE ClientId = @ClientID
                AND Active = 1;

            -- 10. Delete Client Details (Parent)
            UPDATE Conn.TBL_CLIENT_DETAILS_LIST
            SET Active = 0,
                EndDate = @EffectiveTermDate,
                Updatedby = @UserId,
                Updateddate = @UpdatedDate
            WHERE ClientId = @ClientID
              AND Active = 1;

        END

        /* =====================================================
           1. PROCESS SOFT DELETE
        ===================================================== */
        ELSE IF UPPER(@DeleteType) = 'PROCESS'
        BEGIN

            SELECT
                @ProcessPSID = PSID,
                @ProcessID = CompiledID,
                @ClientID = ClientID
            FROM Conn.TBL_CLIENT_COMPILED
            WHERE CompiledID = @Id
              AND ParentID IS NULL
              AND Active = 1;

            IF @ProcessID IS NULL
                THROW 50001, 'Process not found or already deleted.', 1;

            -- Delete SOP records (Process and Sub-Process)
            UPDATE Conn.TBL_SOP
            SET Active = 0,
                TermDate = @EffectiveTermDate,
                UpdatedByID = @UserId,
                UpdatedDate = @UpdatedDate
            WHERE CID = @ClientID
              AND Active = 1
              AND (
                    PSID = @ProcessPSID
                    OR SPID IN
                    (
                        SELECT CompiledID
                        FROM Conn.TBL_CLIENT_COMPILED
                        WHERE ParentID = @ProcessPSID
                          AND ClientID = @ClientID
                    )
                  );

            -- Delete SOW records
            UPDATE Conn.TBL_SOW
            SET Active = 0,
                TermDate = @EffectiveTermDate,
                UpdatedByID = @UserId,
                UpdatedDate = @UpdatedDate
            WHERE CID = @ClientID
              AND PID = @ProcessID
              AND Active = 1;

            -- Delete Activities (Process and Sub-Process)
            UPDATE Conn.TBL_ACTIVITY_MASTER
            SET Active = 0,
                TermDate = @EffectiveTermDate,
                UpdatedById = @UserId,
                UpdatedDate = @UpdatedDate
            WHERE CID = @ClientID
              AND Active = 1
              AND (
                    PID = @ProcessID
                    OR SPID IN
                    (
                        SELECT CompiledID
                        FROM Conn.TBL_CLIENT_COMPILED
                        WHERE ParentID = @ProcessPSID
                          AND ClientID = @ClientID
                    )
                  );
            -- Delete Sub-Processes
            UPDATE Conn.TBL_CLIENT_COMPILED
            SET Active = 0,
                TermDate = @EffectiveTermDate,
                Subprocess_Updatedby = @UserId,
                Subprocess_Updateddate = @UpdatedDate
            WHERE ClientID = @ClientID
              AND ParentID = @ProcessPSID
              AND Active = 1;
            -- Deactivate Process Manager Assignments
            UPDATE Conn.tbl_ClientProcessManager_Dig
            SET Active = 0,
                ModifiedById = @UserId,
                ModifiedOn = @UpdatedDate
            WHERE ClientId = @ClientID
              AND ProcessId = @ProcessID
              AND Active = 1;

            -- Delete Process
            UPDATE Conn.TBL_CLIENT_COMPILED
            SET Active = 0,
                TermDate = @EffectiveTermDate,
                Process_Updatedby = @UserId,
                Process_updateddate = @UpdatedDate
            WHERE CompiledID = @ProcessID
              AND Active = 1;

        END

        /* =====================================================
           2. SUB-PROCESS SOFT DELETE
        ===================================================== */
        ELSE IF UPPER(@DeleteType) = 'SUBPROCESS'
        BEGIN

            SELECT
                @SubProcessID = CompiledID,
                @ClientID = ClientID
            FROM Conn.TBL_CLIENT_COMPILED
            WHERE CompiledID = @Id
              AND ParentID IS NOT NULL
              AND Active = 1;

            IF @SubProcessID IS NULL
                THROW 50002, 'Sub-Process not found or already deleted.', 1;

            -- Delete SOP records
            UPDATE Conn.TBL_SOP
            SET Active = 0,
                TermDate = @EffectiveTermDate,
                UpdatedByID = @UserId,
                UpdatedDate = @UpdatedDate
            WHERE CID = @ClientID
              AND SPID = @SubProcessID
              AND Active = 1;

            -- Delete Activities
            UPDATE Conn.TBL_ACTIVITY_MASTER
            SET Active = 0,
                TermDate = @EffectiveTermDate,
                UpdatedById = @UserId,
                UpdatedDate = @UpdatedDate
            WHERE CID = @ClientID
              AND SPID = @SubProcessID
              AND Active = 1;

            -- Delete Sub-Process
            UPDATE Conn.TBL_CLIENT_COMPILED
            SET Active = 0,
                TermDate = @EffectiveTermDate,
                Subprocess_Updatedby = @UserId,
                Subprocess_Updateddate = @UpdatedDate
            WHERE CompiledID = @SubProcessID
              AND Active = 1;

        END

        /* =====================================================
           3. ACTIVITY SOFT DELETE
        ===================================================== */
        ELSE IF UPPER(@DeleteType) = 'ACTIVITY'
        BEGIN

            SELECT
                @ActivityID = ActivityId,
                @ClientID = CID
            FROM Conn.TBL_ACTIVITY_MASTER
            WHERE AId = @Id
              AND Active = 1;

            IF @ActivityID IS NULL
                THROW 50003, 'Activity not found or already deleted.', 1;

            -- Delete SOP records linked to Activity
            UPDATE Conn.TBL_SOP
            SET Active = 0,
                TermDate = @EffectiveTermDate,
                UpdatedByID = @UserId,
                UpdatedDate = @UpdatedDate
            WHERE CID = @ClientID
              AND ActivityId = @ActivityID
              AND Active = 1;

            -- Delete Activity
            UPDATE Conn.TBL_ACTIVITY_MASTER
            SET Active = 0,
                TermDate = @EffectiveTermDate,
                UpdatedById = @UserId,
                UpdatedDate = @UpdatedDate
            WHERE AId = @Id
              AND Active = 1;

        END

        /* =====================================================
           INVALID DELETE TYPE
        ===================================================== */
        ELSE
        BEGIN
            THROW 50004,
                  'Invalid DeleteType. Use PROCESS, SUBPROCESS or ACTIVITY.',
                  1;
        END;

        COMMIT TRANSACTION;

        SELECT
            CAST(1 AS BIT) AS Success,
            'Record and related records deactivated successfully.' AS Message,
            @EffectiveTermDate AS TermDate,
            @UserId AS UpdatedBy;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH;
END;