/*
====================================================================
Stored Procedure : [Conn].[sp_Delete_Production_Dig]
Module           : Connect API - Production Management
Created By       : Pragadeesh
Created Date     : 2026-12-23
Modified Date    : 2026-12-24

Purpose:
    Performs a soft delete of an existing Production record
    and stores its deletion details in the history table.

Parameters:
    @ProductionId - Production record to delete.
    @ClientId     - Selected Client ID.
    @ActorUserId  - Logged-in User ID.
    @RoleId       - Logged-in User Role ID.

Business Rules:
    1. Admin (500) can delete records from any month.
    2. Manager (505) can delete current-month records only.
    3. Other roles cannot delete Production records.
    4. Inserts deletion history into
       Conn.Tbl_Deleted_Production.
    5. Updates Conn.TBL_PRODUCTION.Active to 0.
    6. Uses a transaction to maintain data integrity.
    7. Supports all clients, including SPLI (Client ID 6).
    8. Does not modify associated child Production records.

Output:
    ProductionId - Deleted Production record ID.

API Endpoint:
    DELETE /api/Production/{productionId}?clientId={clientId}

Sample Execution:
    EXEC [Conn].[sp_Delete_Production_Dig]
        @ProductionId = 5307773,
        @ClientId = 75,
        @ActorUserId = 647,
        @RoleId = '505';
====================================================================
*/

CREATE PROCEDURE [Conn].[sp_Delete_Production_Dig]
    @ProductionId INT,
    @ClientId INT,
    @ActorUserId INT,
    @RoleId VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY

        -- STEP 1: Validate delete permission
        IF @RoleId NOT IN ('500', '505') OR @RoleId IS NULL
        BEGIN
            THROW 51001,
                'You do not have permission to delete Production.',
                1;
        END;

        BEGIN TRANSACTION;

        -- STEP 2: Retrieve and lock selected Production
        DECLARE
            @ProcessedDate DATETIME2,
            @Process VARCHAR(50),
            @SubProcess VARCHAR(50),
            @EmailSubject NVARCHAR(500),
            @ProcessedBy VARCHAR(50),
            @Active BIT;

        SELECT
            @ProcessedDate = P.Processed_date,
            @Process = P.Process,
            @SubProcess = P.SubProcess,
            @EmailSubject = P.Client_Name_Email_Subject,
            @ProcessedBy = P.Processed_By,
            @Active = P.Active
        FROM Conn.TBL_PRODUCTION P WITH (UPDLOCK, HOLDLOCK)
        WHERE P.ProductionID = @ProductionId
          AND P.Client_ID = @ClientId;

        IF @@ROWCOUNT = 0
        BEGIN
            THROW 51002,
                'Production record not found.',
                1;
        END;

        -- STEP 3: Prevent repeated deletion
        IF ISNULL(@Active, 0) <> 1
        BEGIN
            ROLLBACK TRANSACTION;

            SELECT
                @ProductionId AS ProductionId,
                CAST(0 AS BIT) AS CanDelete,
                'Production record is already deleted.' AS Message;

            RETURN;
        END;

        -- STEP 4: Manager current-month restriction
        IF @RoleId = '505'
           AND
           (
               @ProcessedDate IS NULL
               OR @ProcessedDate < DATEFROMPARTS(
                   YEAR(GETDATE()), MONTH(GETDATE()), 1)
               OR @ProcessedDate >= DATEADD(
                   MONTH, 1,
                   DATEFROMPARTS(
                       YEAR(GETDATE()), MONTH(GETDATE()), 1))
           )
        BEGIN
            ROLLBACK TRANSACTION;

            SELECT
                @ProductionId AS ProductionId,
                CAST(0 AS BIT) AS CanDelete,
                'Managers can delete only current-month records.' AS Message;

            RETURN;
        END;

        -- STEP 5: Retrieve Client Name
        DECLARE @ClientName NVARCHAR(500);

        SELECT @ClientName = C.ClientName
        FROM Conn.TBL_CLIENT_DETAILS_LIST C
        WHERE C.ClientId = @ClientId;

        SET @ClientName = ISNULL(
            @ClientName, CONVERT(NVARCHAR(500), @ClientId));

        -- STEP 6: Retrieve logged-in Username
        DECLARE @DeletedBy NVARCHAR(50);

        SELECT @DeletedBy = U.Username
        FROM Conn.TBL_USERS_MASTERS U
        WHERE U.User_ID = @ActorUserId
          AND U.Active = 1;

        IF NULLIF(LTRIM(RTRIM(@DeletedBy)), '') IS NULL
        BEGIN
            THROW 51005,
                'Authenticated user not found.',
                1;
        END;

        -- STEP 7: Retrieve Processed By employee name
        DECLARE @ProcessedByName NVARCHAR(50);

        SELECT @ProcessedByName =
            CONCAT(U.First_Name, ' ', U.Last_Name)
        FROM Conn.TBL_USERS_MASTERS U
        WHERE U.User_ID = TRY_CONVERT(INT, @ProcessedBy)
          AND U.Active = 1;

        SET @ProcessedByName = ISNULL(
            @ProcessedByName, @ProcessedBy);

        -- STEP 8: Insert deletion history
        INSERT INTO Conn.Tbl_Deleted_Production
        (
            ProdID,
            ClientId,
            Process,
            Subprocess,
            EmailSubject,
            ProcessedBy,
            Deleteby,
            DeleteDate,
            Active
        )
        VALUES
        (
            @ProductionId,
            @ClientName,
            @Process,
            @SubProcess,
            @EmailSubject,
            @ProcessedByName,
            @DeletedBy,
            CONVERT(VARCHAR(30), GETDATE(), 101)
                + ' '
                + LTRIM(RIGHT(CONVERT(VARCHAR(30),
                    GETDATE(), 100), 14)),
            1
        );

        -- STEP 9: Soft delete Production
        UPDATE Conn.TBL_PRODUCTION
        SET Active = 0
        WHERE ProductionID = @ProductionId
          AND Client_ID = @ClientId
          AND Active = 1;

        IF @@ROWCOUNT <> 1
        BEGIN
            THROW 51006,
                'Production could not be deleted.',
                1;
        END;

        COMMIT TRANSACTION;

        -- STEP 10: Return result
        SELECT
    @ProductionId AS ProductionId,
    CAST(1 AS BIT) AS CanDelete,
    CAST(NULL AS NVARCHAR(250)) AS Message;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH;
END;