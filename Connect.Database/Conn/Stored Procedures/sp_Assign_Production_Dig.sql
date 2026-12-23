/*
====================================================================
Stored Procedure : [Conn].[sp_Assign_Production_Dig]
Module           : Connect API - Production Management

Purpose:
    Assigns an existing Production or Audit record to an eligible
    employee by creating a new child Production record.

Parameters:
    @OriginalProductionId - Existing Production record ID.
    @ClientId             - Selected Client ID.
    @AssignedToUserId     - Employee receiving the assignment.
    @ActorUserId          - Logged-in User ID.
    @RoleId               - Logged-in User Role ID.

Business Rules:
    1. Validates record eligibility and role-based access.
    2. Supports all clients, including SPLI (Client ID = 6).
    3. Production Assign:
       - Creates a child record linked using PrevProdID.
       - Original Production status remains unchanged.
    4. Audit Assign:
       - Creates a child record linked using AuditPrevProdID.
       - Updates original Audit_Status to 'Superseded'.
       - Clears original Audit_Pause_Comments.
    5. Uses a database transaction to ensure data integrity.

Output:
    OriginalProductionId - Original Production ID.
    NewProductionId      - Newly created Production ID.
    AssignmentType       - Production or Audit.

API Endpoint:
    POST /api/Production/{productionId}/assign

Sample Execution:
    EXEC [Conn].[sp_Assign_Production_Dig]
        @OriginalProductionId = 5307773,
        @ClientId = 75,
        @AssignedToUserId = 1199,
        @ActorUserId = 647,
        @RoleId = '505';
====================================================================
*/

CREATE PROCEDURE [Conn].[sp_Assign_Production_Dig]
    @ClientId INT,
    @OriginalProductionId INT,
    @AssignedToUserId INT,
    @ActorUserId INT,
    @RoleId VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF ISNULL(@ClientId, 0) <= 0 THROW 50001, 'Client ID is required.', 1;
    IF ISNULL(@OriginalProductionId, 0) <= 0 THROW 50002, 'Production ID is required.', 1;
    IF ISNULL(@AssignedToUserId, 0) <= 0 THROW 50003, 'Assign employee is required.', 1;
    IF ISNULL(@ActorUserId, 0) <= 0 THROW 50004, 'Invalid authenticated user.', 1;
    IF ISNULL(@RoleId, '') NOT IN ('500','501','502','504','505')
        THROW 50005, 'Access denied.', 1;

    DECLARE @NewProductionId INT;
    DECLARE @AssignmentType VARCHAR(20);
    DECLARE @Status VARCHAR(MAX), @AuditStatus VARCHAR(50), @AuditPauseComments VARCHAR(MAX);
    DECLARE @QcCreatedDate DATETIME;
    DECLARE @CurrentUser VARCHAR(50) = CONVERT(VARCHAR(50), @ActorUserId);
    DECLARE @AllowedAssignees TABLE (Id INT PRIMARY KEY, Item NVARCHAR(500));

    -- Same eligibility as the standalone Assign popup GET API.
    INSERT INTO @AllowedAssignees (Id, Item)
    EXEC Conn.sp_Get_Production_Assignable_Users_Dig
        @ActorUserId = @ActorUserId, @RoleId = @RoleId;

    IF NOT EXISTS (SELECT 1 FROM @AllowedAssignees WHERE Id = @AssignedToUserId)
        THROW 50006, 'Selected employee is not eligible for assignment.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @Status = P.Status,
               @AuditStatus = P.Audit_Status,
               @AuditPauseComments = P.Audit_Pause_Comments,
               @QcCreatedDate = P.QC_Createddate
        FROM Conn.TBL_PRODUCTION P WITH (UPDLOCK, HOLDLOCK)
        WHERE P.ProductionID = @OriginalProductionId AND P.Client_ID = @ClientId AND P.Active = 1;

        IF @@ROWCOUNT = 0 THROW 50007, 'Production record not found for the selected client.', 1;

        -- Match grid CanAssign conditions: no Superseded, no same-day paused audit.
        IF @AuditStatus = 'Superseded'
            THROW 50008, 'Superseded Audit records cannot be assigned.', 1;
        IF @QcCreatedDate IS NOT NULL
           AND NULLIF(LTRIM(RTRIM(@AuditPauseComments)), '') IS NOT NULL
           AND CONVERT(DATE, @QcCreatedDate) = CONVERT(DATE, GETDATE())
            THROW 50009, 'Audit paused today cannot be assigned.', 1;
        IF @RoleId IN ('501','502') AND ISNULL(@Status, '') <> 'Awaiting Client Response'
           AND NOT (@QcCreatedDate IS NOT NULL
               AND NULLIF(LTRIM(RTRIM(@AuditPauseComments)), '') IS NOT NULL
               AND CONVERT(DATE, @QcCreatedDate) < CONVERT(DATE, GETDATE()))
            THROW 50010, 'Assignment is not allowed for this status and role.', 1;

        -- Preserve existing Production Grid's row visibility checks for non-admin actors.
        IF @RoleId <> '500'
        BEGIN
            DECLARE @CanAccess BIT = 0;
            IF EXISTS
            (
                SELECT 1 FROM Conn.TBL_PRODUCTION P
                WHERE P.ProductionID = @OriginalProductionId
                  AND (P.Processed_By = @CurrentUser OR
                       (@RoleId = '501' AND P.QC_Createdby = @CurrentUser))
            ) SET @CanAccess = 1;

            IF @CanAccess = 0 AND @RoleId IN ('504','505')
            BEGIN
                ;WITH Reportees AS
                (
                    SELECT U.User_ID FROM Conn.TBL_USERS_MASTERS U
                    WHERE U.Reporting_manager = @ActorUserId AND U.Active = 1
                    UNION ALL
                    SELECT U.User_ID FROM Conn.TBL_USERS_MASTERS U
                    JOIN Reportees R ON U.Reporting_manager = R.User_ID
                    WHERE @RoleId = '505' AND U.Active = 1
                )
                SELECT @CanAccess = 1
                FROM Conn.TBL_PRODUCTION P
                JOIN Reportees R ON R.User_ID = TRY_CONVERT(INT, P.Processed_By)
                WHERE P.ProductionID = @OriginalProductionId
                OPTION (MAXRECURSION 32767);
            END;

            IF @CanAccess = 0 AND @RoleId IN ('501','504','505')
            BEGIN
                IF EXISTS
                (
                    SELECT 1
                    FROM Conn.TBL_PRODUCTION P
                    JOIN Conn.tbl_ClientProcessManager_Dig CPM
                      ON CPM.ClientId = @ClientId
                     AND CPM.UserId = @ActorUserId
                     AND CPM.Active = 1
                    JOIN Conn.TBL_CLIENT_COMPILED CC
                      ON CC.CompiledID = CPM.ProcessId
                     AND CC.ClientID = @ClientId AND CC.ParentID IS NULL
                     AND CC.PSID IS NOT NULL AND (CC.Active = 1 OR CC.Active IS NULL)
                    WHERE P.ProductionID = @OriginalProductionId
                      AND P.Process = CONVERT(VARCHAR(20), CC.CompiledID)
                      AND (@RoleId IN ('504','505') OR P.Status IN ('Pending for QC','Rework'))
                ) SET @CanAccess = 1;
            END;
            IF @CanAccess = 0 THROW 50011, 'You do not have access to this Production record.', 1;
        END;

        -- Legacy selects Audit branch only with audit status/comments and non-ACR status.
        SET @AssignmentType = CASE
            WHEN NULLIF(LTRIM(RTRIM(@AuditStatus)), '') IS NOT NULL
             AND NULLIF(LTRIM(RTRIM(@AuditPauseComments)), '') IS NOT NULL
             AND ISNULL(@Status, '') <> 'Awaiting Client Response'
            THEN 'Audit' ELSE 'Production' END;

        IF @AssignmentType = 'Production'
        BEGIN
            INSERT INTO Conn.TBL_PRODUCTION
            (
                Client_ID, User_ID, PrevProdID, Processed_date, Received_date,
                Process, SubProcess, Client_Name_Email_Subject, [Count], [Status],
                Processed_By, Process_Comments, Createdby, Active, EE_Name, Activity_ID,
                Task_Type, BDM, Agency, Estimated_Payroll
            )
            SELECT P.Client_ID, P.User_ID, P.ProductionID, GETDATE(), P.Received_date,
                   P.Process, P.SubProcess, P.Client_Name_Email_Subject,
                   CASE WHEN @ClientId = 6 THEN 1 ELSE 0 END,
                   CASE WHEN P.Status = 'Awaiting Client Response' THEN 'Awaiting Client Response'
                        WHEN P.Audit_Status = 'Rework' THEN 'Rework'
                        ELSE 'In Progress' END,
                   CONVERT(VARCHAR(50), @AssignedToUserId), P.Process_Comments,
                   CONVERT(NVARCHAR(200), @AssignedToUserId), 1, P.EE_Name, P.Activity_ID,
                   P.Task_Type, P.BDM, P.Agency, P.Estimated_Payroll
            FROM Conn.TBL_PRODUCTION P WHERE P.ProductionID = @OriginalProductionId;
        END
        ELSE
        BEGIN
            INSERT INTO Conn.TBL_PRODUCTION
            (
                Client_ID, User_ID, AuditPrevProdID, Received_date, Processed_date,
                Process, SubProcess, Client_Name_Email_Subject, [Count], [Status],
                Process_time, Processed_By, Process_Comments, Createdby, Active,
                EE_Name, Activity_ID, Task_Type, BDM, Agency, Estimated_Payroll
            )
            SELECT P.Client_ID, P.User_ID, P.ProductionID, P.Received_date, P.Processed_date,
                   P.Process, P.SubProcess, P.Client_Name_Email_Subject,
                   CASE WHEN @ClientId = 6 THEN 1 ELSE 0 END,
                   P.Status, '00:00:00', P.Processed_By, P.Process_Comments,
                   CONVERT(NVARCHAR(200), @AssignedToUserId), 1,
                   P.EE_Name, P.Activity_ID, P.Task_Type, P.BDM, P.Agency, P.Estimated_Payroll
            FROM Conn.TBL_PRODUCTION P WHERE P.ProductionID = @OriginalProductionId;
        END;

        SET @NewProductionId = CONVERT(INT, SCOPE_IDENTITY());
        IF ISNULL(@NewProductionId, 0) = 0 THROW 50012, 'Assignment child record could not be created.', 1;

        IF @AssignmentType = 'Audit'
        BEGIN
            UPDATE Conn.TBL_PRODUCTION
               SET Audit_Status = 'Superseded', Audit_Pause_Comments = NULL
             WHERE ProductionID = @OriginalProductionId AND Client_ID = @ClientId AND Active = 1;
            IF @@ROWCOUNT <> 1 THROW 50013, 'Unable to supersede original Audit record.', 1;
        END;

        COMMIT TRANSACTION;
        SELECT @OriginalProductionId AS OriginalProductionId,
               @NewProductionId AS NewProductionId,
               @AssignmentType AS AssignmentType;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;