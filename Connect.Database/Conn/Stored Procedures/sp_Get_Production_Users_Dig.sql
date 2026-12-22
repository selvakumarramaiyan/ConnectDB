/*
    Created By    : Pragadeesh
    Created Date  : 2026-12-21
    Procedure     : Conn.sp_Get_Production_Users_Dig

    Description:
        Retrieves role-based employee dropdown values for the
        Processed By and QC Processed By search filters in
        the Production Grid.

    Parameters:
        @ClientId      - Selected Client ID (required).
        @ActorUserId   - Logged-in User ID.
        @RoleId        - Logged-in User Role ID.
        @DropdownType  - ProcessedBy / QCProcessedBy.

    Role-Based Access:
        500 - Super Admin:
              All active employees for both dropdowns.

        501 - Auditor:
              Processed By:
              - Logged-in auditor.
              - Employees with Pending for QC or Rework records.
              - Employees whose records were audited by the
                logged-in auditor (QC_Createdby).

              QC Processed By:
              - Logged-in auditor only.

        502 - User:
              Logged-in user only for both dropdowns.

        504 - Team Lead:
              Direct reportees for both dropdowns.

        505 - Manager:
              Direct and indirect reportees for both dropdowns.

        507 - LMS Admin:
              Logged-in user only for both dropdowns.

        508 - Bot:
              Logged-in user only for both dropdowns.

    Features:
        1. Validates Client ID, User ID and Dropdown Type.
        2. Implements role-based employee visibility.
        3. Uses recursive CTE for reporting hierarchy.
        4. Restricts Auditor record-based results to the
           selected client.
        5. Removes duplicate employees.
        6. Returns active employees ordered by name.
        7. Reuses existing DropdownItemDto (Id, Item).
        8. Supports both dropdown APIs using one SP.

    Result:
        Id   - Employee User ID.
        Item - Employee Full Name.

    API Endpoints:
        GET /api/Production/processed-by-users?clientId=6
        GET /api/Production/qc-processed-by-users?clientId=6

    Example Execution:

        -- Processed By
        EXEC Conn.sp_Get_Production_Users_Dig
            @ClientId = 6,
            @ActorUserId = 626,
            @RoleId = '501',
            @DropdownType = 'ProcessedBy';

        -- QC Processed By
        EXEC Conn.sp_Get_Production_Users_Dig
            @ClientId = 6,
            @ActorUserId = 626,
            @RoleId = '501',
            @DropdownType = 'QCProcessedBy';
*/


CREATE PROCEDURE [Conn].[sp_Get_Production_Users_Dig]
(
    @ClientId INT,
    @ActorUserId INT,
    @RoleId VARCHAR(20),
    @DropdownType VARCHAR(20)
)
AS
BEGIN
    SET NOCOUNT ON;

    -- STEP 1: Validation
    IF ISNULL(@ClientId, 0) <= 0
        THROW 50001, 'Invalid Client ID.', 1;

    IF ISNULL(@ActorUserId, 0) <= 0
        THROW 50002, 'Invalid User ID.', 1;

    IF @DropdownType IS NULL
       OR @DropdownType NOT IN ('ProcessedBy', 'QCProcessedBy')
        THROW 50003, 'Invalid dropdown type.', 1;

    -- STEP 2: Collect eligible employee IDs
    CREATE TABLE #EligibleUsers
    (
        UserId INT NOT NULL PRIMARY KEY
    );

    -- Admin: All active employees
    IF @RoleId = '500'
    BEGIN
        INSERT INTO #EligibleUsers (UserId)
        SELECT U.User_ID
        FROM Conn.TBL_USERS_MASTERS U
        WHERE U.Active = 1;
    END

    -- Auditor
    ELSE IF @RoleId = '501'
    BEGIN
        -- QC dropdown: Auditor only
        IF @DropdownType = 'QCProcessedBy'
        BEGIN
            INSERT INTO #EligibleUsers (UserId)
            VALUES (@ActorUserId);
        END
        ELSE
        BEGIN
            -- Processed By: Self + qualifying record processors
            INSERT INTO #EligibleUsers (UserId)
            SELECT UserId
            FROM
            (
                SELECT @ActorUserId AS UserId

                UNION

                SELECT TRY_CONVERT(INT, P.Processed_By)
                FROM Conn.TBL_PRODUCTION P
                WHERE P.Client_ID = @ClientId
                  AND P.Active = 1
                  AND
                  (
                      P.Status IN ('Pending for QC', 'Rework')
                      OR TRY_CONVERT(INT, P.QC_Createdby)
                         = @ActorUserId
                  )
            ) X
            WHERE X.UserId IS NOT NULL;
        END;
    END

    -- Team Lead / Manager: Reporting hierarchy
    ELSE IF @RoleId IN ('504', '505')
    BEGIN
        ;WITH ReportingHierarchy AS
        (
            -- Direct reportees
            SELECT U.User_ID
            FROM Conn.TBL_USERS_MASTERS U
            WHERE U.Reporting_manager = @ActorUserId
              AND U.Active = 1

            UNION ALL

            -- Indirect reportees: Manager only
            SELECT U.User_ID
            FROM Conn.TBL_USERS_MASTERS U
            INNER JOIN ReportingHierarchy H
                ON U.Reporting_manager = H.User_ID
            WHERE @RoleId = '505'
              AND U.Active = 1
        )
        INSERT INTO #EligibleUsers (UserId)
        SELECT DISTINCT User_ID
        FROM ReportingHierarchy
        OPTION (MAXRECURSION 32767);
    END

    -- User, LMS Admin, Bot and other roles:
    -- Logged-in user only
    ELSE
    BEGIN
        INSERT INTO #EligibleUsers (UserId)
        VALUES (@ActorUserId);
    END;

    -- STEP 3: Return dropdown values
    SELECT
        U.User_ID AS Id,
        COALESCE(
            NULLIF(
                LTRIM(RTRIM(CONCAT(
                    U.First_Name, ' ', U.Last_Name
                ))), ''
            ),
            NULLIF(LTRIM(RTRIM(U.Username)), ''),
            CONVERT(VARCHAR(20), U.User_ID)
        ) AS Item
    FROM #EligibleUsers EU
    INNER JOIN Conn.TBL_USERS_MASTERS U
        ON U.User_ID = EU.UserId
    WHERE U.Active = 1
    ORDER BY Item;
END;