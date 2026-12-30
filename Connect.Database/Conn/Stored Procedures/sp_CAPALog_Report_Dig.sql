
/****************************************************************************************
    Stored Procedure : [Conn].[sp_CAPALog_Report_Dig]

    Database         : Connect_47
    Schema           : Conn

    Purpose          : CAPA Log Report with date range, client, processor,
                       issue type, status and role-based authorization filters.

    Source Procedure : [dbo].[usp_CAPALog_Report]

    Parameters       :
        @LoggedInUserId INT       - Logged-in User ID
        @RoleId         VARCHAR(10) - Logged-in User Role
        @FromDate       DATE      - Report Start Date
        @ToDate         DATE      - Report End Date
        @ClientIds      VARCHAR(MAX) - Mandatory Client IDs (CSV)
        @ProcessorIds   VARCHAR(MAX) - Optional Processor IDs (CSV)
        @IssueTypes     VARCHAR(MAX) - Optional Issue Types (CSV)
        @Statuses       VARCHAR(MAX) - Optional Statuses (CSV)

    Role Authorization:
        500 - Admin
        505 - Management
        504 - Team Lead

    Business Logic    :
        1. Retrieves active CAPA records within the selected Created Date range.
        2. Supports mandatory multi-client filtering.
        3. Supports optional multi-processor filtering.
        4. Supports optional Issue Type filtering (Internal / External).
        5. Supports optional Status filtering.
        6. Management can access records created by themselves and records
           processed by their recursive reportees.
        7. Team Lead can access their own processing records, records created
           by their reporting manager, and records processed by direct reportees.
        8. Admin can access all matching active CAPA records.
        9. Results are sorted by CreatedDate DESC and CAPAID DESC.

    Performance       :
        1. CSV values are split once into temporary filter tables.
        2. Temporary tables use primary keys for efficient lookups.
        3. Date filtering uses an exclusive upper date boundary.
        4. Recursive reportees are calculated only for Management.

    Created By        : Superadmin
    Modified By       : Karthikeyan
    Modified Date     : 30-Dec-2026

    Sample Executions :

    -- 1. Admin - All Processors, Issue Types and Statuses

    EXEC [Conn].[sp_CAPALog_Report_Dig]
        @LoggedInUserId = 1,
        @RoleId = '500',
        @FromDate = '2026-01-01',
        @ToDate = '2026-12-30',
        @ClientIds = '12,15',
        @ProcessorIds = NULL,
        @IssueTypes = NULL,
        @Statuses = NULL;

    -- 2. Admin - Specific Filters

    EXEC [Conn].[sp_CAPALog_Report_Dig]
        @LoggedInUserId = 1,
        @RoleId = '500',
        @FromDate = '2026-01-01',
        @ToDate = '2026-12-30',
        @ClientIds = '12',
        @ProcessorIds = '10,20',
        @IssueTypes = 'Internal,External',
        @Statuses = 'Open,Closed';

    -- 3. Management

    EXEC [Conn].[sp_CAPALog_Report_Dig]
        @LoggedInUserId = 100,
        @RoleId = '505',
        @FromDate = '2026-01-01',
        @ToDate = '2026-12-30',
        @ClientIds = '12',
        @ProcessorIds = NULL,
        @IssueTypes = NULL,
        @Statuses = NULL;

    -- 4. Team Lead

    EXEC [Conn].[sp_CAPALog_Report_Dig]
        @LoggedInUserId = 101,
        @RoleId = '504',
        @FromDate = '2026-01-01',
        @ToDate = '2026-12-30',
        @ClientIds = '12',
        @ProcessorIds = NULL,
        @IssueTypes = NULL,
        @Statuses = NULL;

****************************************************************************************/
CREATE PROCEDURE [Conn].[sp_CAPALog_Report_Dig]
(
    @LoggedInUserId INT,
    @RoleId VARCHAR(10),
    @FromDate DATE,
    @ToDate DATE,
    @ClientIds VARCHAR(MAX),
    @ProcessorIds VARCHAR(MAX) = NULL,
    @IssueTypes VARCHAR(MAX) = NULL,
    @Statuses VARCHAR(MAX) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    /* =========================================================
       STEP 1: VALIDATE INPUT
    ========================================================= */

    IF @LoggedInUserId IS NULL
       OR @RoleId IS NULL
       OR @FromDate IS NULL
       OR @ToDate IS NULL
       OR @FromDate > @ToDate
       OR NULLIF(LTRIM(RTRIM(@ClientIds)), '') IS NULL
    BEGIN
        THROW 50001, 'Invalid CAPA report parameters.', 1;
    END;

    DECLARE @ToDateExclusive DATE = DATEADD(DAY, 1, @ToDate);
    DECLARE @TLReportingManagerId INT = NULL;

    SET @ProcessorIds = NULLIF(LTRIM(RTRIM(@ProcessorIds)), '');
    SET @IssueTypes = NULLIF(LTRIM(RTRIM(@IssueTypes)), '');
    SET @Statuses = NULLIF(LTRIM(RTRIM(@Statuses)), '');

    /* =========================================================
       STEP 2: TEAM LEAD REPORTING MANAGER
    ========================================================= */

    IF @RoleId = '504'
    BEGIN
        SELECT
            @TLReportingManagerId = Reporting_manager
        FROM Conn.TBL_USERS_MASTERS
        WHERE User_ID = @LoggedInUserId
          AND Active = 1;
    END;

    /* =========================================================
       STEP 3: PREPARE FILTER TABLES
    ========================================================= */

    CREATE TABLE #ClientIds
    (
        ClientId INT NOT NULL PRIMARY KEY
    );

    INSERT INTO #ClientIds (ClientId)
    SELECT DISTINCT TRY_CAST(LTRIM(RTRIM(S.value)) AS INT)
    FROM Conn.SplitString_New(@ClientIds, ',') S
    WHERE TRY_CAST(LTRIM(RTRIM(S.value)) AS INT) IS NOT NULL;

    CREATE TABLE #ProcessorIds
    (
        ProcessorId INT NOT NULL PRIMARY KEY
    );

    IF @ProcessorIds IS NOT NULL
    BEGIN
        INSERT INTO #ProcessorIds (ProcessorId)
        SELECT DISTINCT TRY_CAST(LTRIM(RTRIM(S.value)) AS INT)
        FROM Conn.SplitString_New(@ProcessorIds, ',') S
        WHERE TRY_CAST(LTRIM(RTRIM(S.value)) AS INT) IS NOT NULL;
    END;

    CREATE TABLE #IssueTypes
    (
        IssueType NVARCHAR(250) NOT NULL PRIMARY KEY
    );

    IF @IssueTypes IS NOT NULL
    BEGIN
        INSERT INTO #IssueTypes (IssueType)
        SELECT DISTINCT UPPER(LTRIM(RTRIM(S.value)))
        FROM Conn.SplitString_New(@IssueTypes, ',') S
        WHERE NULLIF(LTRIM(RTRIM(S.value)), '') IS NOT NULL;
    END;

    CREATE TABLE #Statuses
    (
        Status NVARCHAR(250) NOT NULL PRIMARY KEY
    );

    IF @Statuses IS NOT NULL
    BEGIN
        INSERT INTO #Statuses (Status)
        SELECT DISTINCT UPPER(LTRIM(RTRIM(S.value)))
        FROM Conn.SplitString_New(@Statuses, ',') S
        WHERE NULLIF(LTRIM(RTRIM(S.value)), '') IS NOT NULL;
    END;

    /* =========================================================
       STEP 4: MANAGEMENT REPORTING HIERARCHY
    ========================================================= */

    CREATE TABLE #Reportees
    (
        User_ID INT NOT NULL PRIMARY KEY
    );

    IF @RoleId = '505'
    BEGIN
        ;WITH Reportees AS
        (
            SELECT U.User_ID
            FROM Conn.TBL_USERS_MASTERS U
            WHERE U.Reporting_manager = @LoggedInUserId
              AND U.Active = 1

            UNION ALL

            SELECT U.User_ID
            FROM Conn.TBL_USERS_MASTERS U
            INNER JOIN Reportees R
                ON U.Reporting_manager = R.User_ID
            WHERE U.Active = 1
        )
        INSERT INTO #Reportees (User_ID)
        SELECT DISTINCT User_ID
        FROM Reportees
        OPTION (MAXRECURSION 100);
    END;

    /* =========================================================
       STEP 5: CAPA REPORT
    ========================================================= */

    SELECT
        C.CAPAID,
        C.ReferenceID,
        C.IssueType,
        C.ErrorCategory,
        C.ErrorSubCategory,
        C.NoOfErrors,
        C.ClientId,
        C.ClientName,
        C.ProcessId,
        C.ProcessName,
        C.SubProcessId,
        C.SubProcessName,
        C.ActivityId,
        C.ActivityName,
        C.TaskType,
        C.IssueDate,
        C.IssueDescription,
        C.RootCause,
        C.CorrectiveAction,
        C.PreventiveAction,
        C.Comments,
        C.Criticality,
        C.FrequencyOfIssue,
        C.ReportedBy,
        C.ProcessorId,
        C.ProcessorName,
        C.IssueCorrectedDate,
        C.EmployeesAffected,
        C.Status,
        C.CreatedBy,
        C.CreatedByName,
        C.CreatedDate,
        C.ModifiedBy,
        C.ModifiedByName,
        C.ModifiedDate

    FROM Conn.TBL_CAPA_LOG C

    WHERE
        C.Active = 1

        AND C.CreatedDate >= @FromDate
        AND C.CreatedDate < @ToDateExclusive

        AND EXISTS
        (
            SELECT 1
            FROM #ClientIds F
            WHERE F.ClientId = C.ClientId
        )

        AND
        (
            @ProcessorIds IS NULL
            OR EXISTS
            (
                SELECT 1
                FROM #ProcessorIds F
                WHERE F.ProcessorId = C.ProcessorId
            )
        )

        AND
        (
            @IssueTypes IS NULL
            OR EXISTS
            (
                SELECT 1
                FROM #IssueTypes F
                WHERE F.IssueType =
                    UPPER(LTRIM(RTRIM(ISNULL(C.IssueType, ''))))
            )
        )

        AND
        (
            @Statuses IS NULL
            OR EXISTS
            (
                SELECT 1
                FROM #Statuses F
                WHERE F.Status =
                    UPPER(LTRIM(RTRIM(ISNULL(C.Status, ''))))
            )
        )

        AND
        (
            /* ADMIN */
            @RoleId = '500'

            /* MANAGEMENT */
            OR
            (
                @RoleId = '505'
                AND
                (
                    C.CreatedBy = @LoggedInUserId

                    OR EXISTS
                    (
                        SELECT 1
                        FROM #Reportees R
                        WHERE R.User_ID = C.ProcessorId
                    )
                )
            )

            /* TEAM LEAD */
            OR
            (
                @RoleId = '504'
                AND
                (
                    C.ProcessorId = @LoggedInUserId

                    OR C.CreatedBy = @TLReportingManagerId

                    OR EXISTS
                    (
                        SELECT 1
                        FROM Conn.TBL_USERS_MASTERS U
                        WHERE U.User_ID = C.ProcessorId
                          AND U.Reporting_manager = @LoggedInUserId
                          AND U.Active = 1
                    )
                )
            )
        )

    ORDER BY
        C.CreatedDate DESC,
        C.CAPAID DESC;

END;