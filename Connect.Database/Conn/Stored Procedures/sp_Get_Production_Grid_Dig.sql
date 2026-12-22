
/*
    Created By   : Pragadeesh
    Created Date : 2026-12-03
    Modified Date: 2026-12-21

    Procedure    : Conn.sp_Get_Production_Grid_Dig

    Description  :
        Retrieves paginated Production records with role-based
        access restrictions, dynamic grid configuration, and
        client-specific search filters.

    Changes:
        1. Implemented role-based record visibility for Admin,
           Manager, Team Leader, Auditor, and User.
        2. Added Production search, date, process, subprocess,
           status, and QC filters.
        3. Added SPLI-specific Task Type, BDM, Agency, and
           Estimated Payroll fields.
        4. Implemented server-side pagination and total count.
        5. Added dynamic grid columns, actions, and filters.
        6. Implemented role-based Edit, Delete, Audit, Assign,
           and Resume action permissions.
        7. Optimized performance using the
           IX_TBL_PRODUCTION_Grid_ClientDate_Dig index.
        8. Added OPTION (RECOMPILE) to improve query performance.
        9. Preserved the existing API response structure.

   EXEC Conn.sp_Get_Production_Grid_Dig
    @ClientId = 75,
    @ActorUserId = 626,
    @RoleId = '501',
    @FromDate = '2026-09-01',
    @ToDate = '2026-09-10',
    @Page = 1,
    @PageSize = 50;

    -- Search: both dates required
    EXEC Conn.sp_Get_Production_Grid_Dig
        @ClientId = 75, @ActorUserId = 626, @RoleId = '501',
        @FromDate = '2026-12-01', @ToDate = '2026-12-21',
        @IsSearch = 1;
*/

CREATE PROCEDURE [Conn].[sp_Get_Production_Grid_Dig]
(
    @ClientId INT,
    @ActorUserId INT,
    @RoleId VARCHAR(20),
    @FromDate DATE = NULL,
    @ToDate DATE = NULL,
    @Process VARCHAR(250) = NULL,
    @SubProcess VARCHAR(250) = NULL,
    @Status VARCHAR(100) = NULL,
    @Search VARCHAR(300) = NULL,
    @Page INT = 1,
    @PageSize INT = 50,

    -- Additional legacy search filters
    @ReferenceId INT = NULL,
    @ProcessedBy VARCHAR(50) = NULL,
    @QcDate DATE = NULL,
    @QcProcessedBy VARCHAR(50) = NULL,
    @Bdm NVARCHAR(300) = NULL,
    @AgencyId INT = NULL,
    @IsSearch BIT = 0
)
AS
BEGIN
    SET NOCOUNT ON;

    -- STEP 1: Parameter validation
    IF @ClientId IS NULL OR @ClientId <= 0
        THROW 50001, 'Invalid Client ID.', 1;

    IF @ActorUserId IS NULL OR @ActorUserId <= 0
        THROW 50002, 'Invalid User ID.', 1;


    IF @FromDate IS NOT NULL AND @ToDate IS NOT NULL AND @FromDate > @ToDate
        THROW 50004, 'From Date cannot be greater than To Date.', 1;

    -- Additional validation: require both dates only for Search requests.
    -- Initial load (@IsSearch = 0) retains all existing default-date logic.
    IF @IsSearch = 1 AND (@FromDate IS NULL OR @ToDate IS NULL)
        THROW 50005, 'From Date and To Date are required for search.', 1;

    -- Initial page load: Current date
    -- STEP 1: Handle From Date and To Date

    IF @FromDate IS NULL AND @ToDate IS NULL
    BEGIN
        -- Both dates missing: Use current date
        SET @FromDate = CONVERT(DATE, GETDATE());
        SET @ToDate = @FromDate;
    END
    ELSE IF @FromDate IS NOT NULL AND @ToDate IS NULL
    BEGIN
        -- Only From Date provided: Use same date for To Date
        SET @ToDate = @FromDate;
    END
    ELSE IF @FromDate IS NULL AND @ToDate IS NOT NULL
    BEGIN
        -- Only To Date provided: Use same date for From Date
        SET @FromDate = @ToDate;
    END;

    -- Pagination validation
    SET @Page = CASE
                    WHEN ISNULL(@Page, 0) < 1 THEN 1
                    ELSE @Page
                END;

    SET @PageSize = CASE
                        WHEN ISNULL(@PageSize, 0) < 1 THEN 50
                        WHEN @PageSize > 200 THEN 200
                        ELSE @PageSize
                    END;

    DECLARE @CurrentUser VARCHAR(50) = CONVERT(VARCHAR(50), @ActorUserId);
    DECLARE @Offset BIGINT = (CONVERT(BIGINT, @Page) - 1) * @PageSize;
    DECLARE @Today DATE = CONVERT(DATE, GETDATE());

    SET @Process = NULLIF(LTRIM(RTRIM(@Process)), '');
    SET @SubProcess = NULLIF(LTRIM(RTRIM(@SubProcess)), '');
    SET @Status = NULLIF(LTRIM(RTRIM(@Status)), '');
    SET @Search = NULLIF(LTRIM(RTRIM(@Search)), '');
    SET @ProcessedBy = NULLIF(LTRIM(RTRIM(@ProcessedBy)), '');
    SET @QcProcessedBy = NULLIF(LTRIM(RTRIM(@QcProcessedBy)), '');
    SET @Bdm = NULLIF(LTRIM(RTRIM(@Bdm)), '');

    -- STEP 2: Assigned processes
    DECLARE @AssignedProcesses TABLE
    (
        CompiledID INT PRIMARY KEY
    );

    IF @RoleId IN ('501', '504', '505')
    BEGIN
        INSERT INTO @AssignedProcesses (CompiledID)
        SELECT DISTINCT CC.CompiledID
        FROM Conn.tbl_ClientProcessManager_Dig CPM
        INNER JOIN Conn.TBL_CLIENT_COMPILED CC
            ON CC.CompiledID = CPM.ProcessId
            AND CC.ClientID = @ClientId
            AND CC.ParentID IS NULL
            AND CC.PSID IS NOT NULL
            AND (CC.Active = 1 OR CC.Active IS NULL)
        WHERE CPM.ClientId = @ClientId
          AND CPM.UserId = @ActorUserId
          AND CPM.Active = 1;
    END;

    -- STEP 2A: Reporting hierarchy for Manager and Team Lead
    DECLARE @AuthorizedUsers TABLE
    (
        UserId INT PRIMARY KEY
    );

    IF @RoleId = '505'
    BEGIN
        -- Manager: Own + all direct and indirect reportees
        ;WITH UserHierarchy AS
        (
            -- Direct reportees
            SELECT U.User_ID
            FROM Conn.TBL_USERS_MASTERS U
            WHERE U.Reporting_manager = @ActorUserId
              AND U.Active = 1

            UNION ALL

            -- Indirect reportees
            SELECT U.User_ID
            FROM Conn.TBL_USERS_MASTERS U
            INNER JOIN UserHierarchy H
                ON U.Reporting_manager = H.User_ID
            WHERE U.Active = 1
        )
        INSERT INTO @AuthorizedUsers (UserId)
        SELECT DISTINCT User_ID
        FROM UserHierarchy
        OPTION (MAXRECURSION 32767);
    END
    ELSE IF @RoleId = '504'
    BEGIN
        -- Team Lead: Direct reportees only
        INSERT INTO @AuthorizedUsers (UserId)
        SELECT DISTINCT U.User_ID
        FROM Conn.TBL_USERS_MASTERS U
        WHERE U.Reporting_manager = @ActorUserId
          AND U.Active = 1;
    END;

    -- STEP 3: Filter authorized Production records
    SELECT P.ProductionID
    INTO #FilteredProduction
    FROM Conn.TBL_PRODUCTION P
    WHERE P.Client_ID = @ClientId
      AND P.Active = 1

      -- Existing role-based record visibility
      AND
      (
          @RoleId = '500'

          OR P.Processed_By = @CurrentUser

          -- Manager and Team Lead: Reporting hierarchy visibility
            OR
            (
                @RoleId IN ('504', '505')
                AND EXISTS
                (
                    SELECT 1
                    FROM @AuthorizedUsers AU
                    WHERE P.Processed_By = CONVERT(VARCHAR(50), AU.UserId)
                )
            )

          OR (@RoleId = '501' AND P.QC_Createdby = @CurrentUser)

          OR
          (
              @RoleId IN ('501', '504', '505')
              AND
              (
                  @RoleId IN ('504', '505')
                  OR
                  (
                      @RoleId = '501'
                      AND P.Status IN ('Pending for QC', 'Rework')
                  )
              )
              AND EXISTS
              (
                  SELECT 1
                  FROM @AssignedProcesses AP
                  WHERE P.Process = CONVERT(VARCHAR(20), AP.CompiledID)
              )
          )
      )

      -- Processed date
      AND (@FromDate IS NULL OR P.Processed_date >= @FromDate)
      AND (@ToDate IS NULL OR P.Processed_date < DATEADD(DAY, 1, CONVERT(DATETIME2, @ToDate)))

      -- Reference ID
      AND (@ReferenceId IS NULL OR P.ProductionID = @ReferenceId)

      -- Process
      AND (@Process IS NULL OR P.Process = @Process)

      -- Subprocess / SPLI Task Type
      AND
      (
          @SubProcess IS NULL
          OR P.SubProcess = @SubProcess
          OR
          (
              @ClientId = 6
              AND
              (
                  P.Task_Type = @SubProcess
                  OR EXISTS
                  (
                      SELECT 1
                      FROM Conn.TBL_CLIENT_COMPILED CC
                      WHERE CC.ClientID = @ClientId
                        AND CC.CompiledID = TRY_CONVERT(INT, @SubProcess)
                        AND CC.Sub_Process = P.Task_Type
                  )
              )
          )
      )

      -- Status and pause comments
      AND
      (
          @Status IS NULL
          OR
          (
              @Status IN ('Tea Break', 'Lunch', 'Others - Internal', 'Others - External')
              AND P.Comments = @Status
          )
          OR
          (
              @Status NOT IN ('Tea Break', 'Lunch', 'Others - Internal', 'Others - External')
              AND P.Status = @Status
          )
      )

      -- Processed By
      AND (@ProcessedBy IS NULL OR P.Processed_By = @ProcessedBy)

      -- QC Date
      AND
      (
          @QcDate IS NULL
          OR
          (
              P.QC_Createddate >= @QcDate
              AND P.QC_Createddate < DATEADD(DAY, 1, CONVERT(DATETIME2, @QcDate))
          )
      )

      -- QC Processed By
      AND (@QcProcessedBy IS NULL OR P.QC_Createdby = @QcProcessedBy)

      -- SPLI BDM: Current free-text or historical numeric BDM ID
      AND
      (
          @Bdm IS NULL
          OR
          (
              @ClientId = 6
              AND
              (
                  P.BDM = @Bdm
                  OR EXISTS
                  (
                      SELECT 1
                      FROM Conn.tbl_PRS_BDM BM
                      WHERE BM.BDM_ID = TRY_CONVERT(INT, P.BDM)
                        AND
                        (
                            CONVERT(NVARCHAR(50), BM.BDM_ID) = @Bdm
                            OR BM.BDM_Name = @Bdm
                        )
                  )
              )
          )
      )

      -- SPLI Agency
      AND (@AgencyId IS NULL OR (@ClientId = 6 AND P.Agency = @AgencyId))

      -- Global search
      AND
      (
          @Search IS NULL
          OR P.ProductionID = TRY_CONVERT(INT, @Search)
          OR P.EE_Name LIKE '%' + @Search + '%'
          OR P.Client_Name_Email_Subject LIKE '%' + @Search + '%'
          OR P.Task_Type LIKE '%' + @Search + '%'
          OR P.BDM LIKE '%' + @Search + '%'
      )
      OPTION (RECOMPILE);


    CREATE UNIQUE CLUSTERED INDEX IX_FilteredProduction_ID
        ON #FilteredProduction (ProductionID DESC);

    -- STEP 4: Result 1 - Paginated records
    ;WITH PageIds AS
    (
        SELECT ProductionID
        FROM #FilteredProduction
        ORDER BY ProductionID DESC
        OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY
    )
    SELECT
        P.ProductionID AS ProductionId,
        P.Client_ID AS ClientId,
        CM.ClientName AS ClientMasterName,
        P.User_ID AS UserId,

        P.Received_date AS ReceivedDate,
        P.Processed_date AS ProcessedDate,
        P.Process,
        PC.Process AS ProcessName,
        P.SubProcess,
        SC.Sub_Process AS SubProcessName,
        P.Activity_ID AS ActivityId,
        AC.ActivityName,
        P.EE_Name AS ClientName,
        P.Client_Name_Email_Subject AS Reference,
        P.[Count],
        P.Process_time AS ProcessTime,
        P.Processed_By AS ProcessedBy,

        COALESCE(
            NULLIF(LTRIM(RTRIM(CONCAT(PU.First_Name, ' ', PU.Last_Name))), ''),
            NULLIF(LTRIM(RTRIM(PU.Username)), ''),
            NULLIF(LTRIM(RTRIM(P.Processed_By)), '')
        ) AS ProcessedByName,

        P.Status,
        P.Comments AS PauseComments,

        -- SPLI
        COALESCE(NULLIF(P.Task_Type, ''), SC.Sub_Process) AS TaskType,
        P.BDM AS Bdm,

        COALESCE(
            NULLIF(LTRIM(RTRIM(BM.BDM_Name)), ''),
            NULLIF(LTRIM(RTRIM(P.BDM)), '')
        ) AS BdmName,

        P.Estimated_Payroll AS EstimatedPayroll,
        P.Agency AS AgencyId,
        AG.AgencyName,

        -- Audit
        P.QC_Createddate AS AuditDate,
        P.QC_Time AS AuditTime,
        P.QC_Createdby AS AuditBy,

        COALESCE(
            NULLIF(LTRIM(RTRIM(CONCAT(AU.First_Name, ' ', AU.Last_Name))), ''),
            NULLIF(LTRIM(RTRIM(AU.Username)), ''),
            NULLIF(LTRIM(RTRIM(P.QC_Createdby)), '')
        ) AS AuditByName,

        P.Audit_Status AS AuditStatus,
        P.Audit_Pause_Comments AS AuditPauseComments,

        -- Edit: Admin any month; Manager/TL current processed month
        CAST
        (
            CASE
                WHEN @RoleId = '500' THEN 1
                WHEN @RoleId IN ('504', '505')
                     AND YEAR(P.Processed_date) = YEAR(@Today)
                     AND MONTH(P.Processed_date) = MONTH(@Today)
                     THEN 1
                ELSE 0
            END AS BIT
        ) AS CanEdit,

        -- Delete: Admin any month; Manager current processed month
        CAST
        (
            CASE
                WHEN @RoleId = '500' THEN 1
                WHEN @RoleId = '505'
                     AND YEAR(P.Processed_date) = YEAR(@Today)
                     AND MONTH(P.Processed_date) = MONTH(@Today)
                     THEN 1
                ELSE 0
            END AS BIT
        ) AS CanDelete,

        -- Audit: Admin and Auditor only, following legacy status rules
        CAST
        (
            CASE
                WHEN @RoleId NOT IN ('500', '501') THEN 0
                WHEN P.Audit_Status = 'Superseded' THEN 0
                WHEN
                (
                    P.Status IN ('Completed', 'Pending for QC')
                    OR P.Audit_Status = 'Rework'
                )
                AND
                (
                    NULLIF(LTRIM(RTRIM(P.Audit_Pause_Comments)), '') IS NULL
                    OR P.QC_Createddate IS NULL
                    OR CONVERT(DATE, P.QC_Createddate) = @Today
                )
                THEN 1
                ELSE 0
            END AS BIT
        ) AS CanAudit,

        
        -- Assign: Role permissions and legacy audit-pause conditions
        CAST
        (
            CASE
                -- Only approved roles can assign
                WHEN @RoleId NOT IN ('500', '501', '502', '504', '505')
                    THEN 0

                -- Superseded records cannot be assigned
                WHEN P.Audit_Status = 'Superseded'
                    THEN 0

                -- Audit paused today: Do not assign
                WHEN P.QC_Createddate IS NOT NULL
                     AND NULLIF(
                         LTRIM(RTRIM(P.Audit_Pause_Comments)), ''
                     ) IS NOT NULL
                     AND CONVERT(DATE, P.QC_Createddate) = @Today
                    THEN 0

                -- Audit paused on a previous day: Allow assignment
                WHEN P.QC_Createddate IS NOT NULL
                     AND NULLIF(
                         LTRIM(RTRIM(P.Audit_Pause_Comments)), ''
                     ) IS NOT NULL
                     AND CONVERT(DATE, P.QC_Createddate) < @Today
                    THEN 1

                -- Admin, Manager and TL
                WHEN @RoleId IN ('500', '504', '505')
                    THEN 1

                -- User and Auditor: Legacy status condition
                WHEN @RoleId IN ('501', '502')
                     AND P.Status = 'Awaiting Client Response'
                    THEN 1

                ELSE 0
            END AS BIT
        ) AS CanAssign,


        -- Production Resume: Paused production, excluding terminal states
        CAST
        (
            CASE
                WHEN P.Status IN ('Completed', 'Pending for QC', 'Superseded') THEN 0
                WHEN NULLIF(LTRIM(RTRIM(P.Comments)), '') IS NOT NULL THEN 1
                ELSE 0
            END AS BIT
        ) AS CanResume

    FROM PageIds PG
    INNER JOIN Conn.TBL_PRODUCTION P
        ON P.ProductionID = PG.ProductionID

    LEFT JOIN Conn.TBL_CLIENT_DETAILS_LIST CM
        ON CM.ClientId = P.Client_ID

    LEFT JOIN Conn.TBL_CLIENT_COMPILED PC
        ON PC.CompiledID = TRY_CONVERT(INT, P.Process)
        AND PC.ClientID = @ClientId

    LEFT JOIN Conn.TBL_CLIENT_COMPILED SC
        ON SC.CompiledID = TRY_CONVERT(INT, P.SubProcess)
        AND SC.ClientID = @ClientId

    OUTER APPLY
    (
        SELECT TOP (1) A.ActivityName
        FROM Conn.TBL_Activity_Master A
        WHERE A.CID = P.Client_ID
          AND A.ActivityId = TRY_CONVERT(INT, P.Activity_ID)
        ORDER BY CASE WHEN A.Active = 1 THEN 0 ELSE 1 END, A.AId DESC
    ) AC

    LEFT JOIN Conn.TBL_USERS_MASTERS PU
        ON PU.User_ID = TRY_CONVERT(INT, P.Processed_By)

    LEFT JOIN Conn.TBL_USERS_MASTERS AU
        ON AU.User_ID = TRY_CONVERT(INT, P.QC_Createdby)

    LEFT JOIN Conn.tbl_PRS_BDM BM
        ON BM.BDM_ID = TRY_CONVERT(INT, P.BDM)

    LEFT JOIN Conn.tbl_PRS_Agency AG
        ON AG.AgencyID = P.Agency

    ORDER BY P.ProductionID DESC;

    -- STEP 5: Result 2 - Total count
    SELECT COUNT(1) AS TotalCount
    FROM #FilteredProduction;

    -- STEP 6: Result 3 - Grid columns
    -- Direct mapping to existing GridColumnDto
    -- BadgeMapJson removed
    SELECT
        C.Field,
        C.Header,
        C.Type,
        CAST(0 AS BIT) AS Sortable,
        CAST(NULL AS VARCHAR(50)) AS SortKey,
        C.Width,
        C.DateFormat
    FROM
    (
        VALUES
        (1, 0, 'productionId', 'Reference ID', 'text', '115px', NULL),
        (2, 0, 'receivedDate', 'Received Date', 'date', '130px', 'dd/MM/yyyy'),
        (3, 0, 'processedDate', 'Processed Date', 'date', '130px', 'dd/MM/yyyy'),

        -- Common Production columns
        (4, -1, 'processName', 'Process', 'text', '175px', NULL),
        (5, -1, 'subProcessName', 'Subprocess', 'text', '175px', NULL),
        (6, -1, 'activityName', 'Activity', 'text', '190px', NULL),

        -- SPLI Production columns
        (4, 6, 'taskType', 'Task Type', 'text', '175px', NULL),
        (5, 6, 'bdmName', 'BDM', 'text', '175px', NULL),
        (6, 6, 'agencyName', 'Agency', 'text', '160px', NULL),
        (7, 6, 'estimatedPayroll', 'Estimated Payroll', 'number', '155px', NULL),

        -- Shared columns
        (8, 0, 'clientName', 'Client Name', 'text', '175px', NULL),
        (9, -1, 'reference', 'Reference', 'text', '210px', NULL),
        (10, -1, 'count', 'Production Count', 'number', '135px', NULL),
        (11, 0, 'processTime', 'Process Time', 'text', '125px', NULL),
        (12, 0, 'processedByName', 'Processed By', 'text', '175px', NULL),
        (13, 0, 'status', 'Status', 'text', '145px', NULL),
        (14, 0, 'pauseComments', 'Pause Comments', 'text', '190px', NULL),
        (15, 0, 'auditDate', 'Audit Date', 'date', '130px', 'dd/MM/yyyy'),
        (16, 0, 'auditTime', 'Audit Time', 'text', '125px', NULL),
        (17, 0, 'auditByName', 'Audit By', 'text', '175px', NULL),
        (18, 0, 'auditStatus', 'Audit Status', 'text', '145px', NULL),
        (19, 0, 'auditPauseComments', 'Audit Pause Comments', 'text', '190px', NULL)
    ) C
    (
        SortOrder,
        ClientScope,
        Field,
        Header,
        Type,
        Width,
        DateFormat
    )
    WHERE C.ClientScope = 0
       OR (C.ClientScope = -1 AND @ClientId <> 6)
       OR (C.ClientScope = 6 AND @ClientId = 6)
    ORDER BY C.SortOrder;


    -- STEP 7: Result 4 - Grid actions
        SELECT
            FieldName,
            Label,
            Type,
            Method,
            Variant,
            HideWhenField,
            HideWhenEquals,
            Icon,
            CssClass,
            Width,
            DateFormat
        FROM (VALUES

            -- Edit
            ('actions', 'Actions', 'button', 'editProduction',
                'default', 'AllowedRole', '500', 'pi pi-pencil',
                'text-center', NULL, NULL),
            ('actions', 'Actions', 'button', 'editProduction',
                'default', 'AllowedRole', '505', 'pi pi-pencil',
                'text-center', NULL, NULL),
            ('actions', 'Actions', 'button', 'editProduction',
                'default', 'AllowedRole', '504', 'pi pi-pencil',
                'text-center', NULL, NULL),

            -- Delete
            ('actions', 'Delete', 'button', 'deleteProduction',
                'danger', 'AllowedRole', '500', 'pi pi-trash',
                'text-center', NULL, NULL),
            ('actions', 'Delete', 'button', 'deleteProduction',
                'danger', 'AllowedRole', '505', 'pi pi-trash',
                'text-center', NULL, NULL),

            -- Audit
            ('Audit', 'Audit', 'button', 'auditProduction',
                'default', 'AllowedRole', '500', 'pi pi-check-square',
                'text-center', NULL, NULL),
            ('Audit', 'Audit', 'button', 'auditProduction',
                'default', 'AllowedRole', '501', 'pi pi-check-square',
                'text-center', NULL, NULL),

            -- Assign
            ('Assign', 'Assign', 'button', 'assignProduction',
                'default', NULL, NULL, 'pi pi-user-plus',
                'text-center', NULL, NULL),

            -- Resume
            ('Assign', 'Resume', 'button', 'resumeProduction',
                'default', NULL, NULL, 'pi pi-play',
                'text-center', NULL, NULL)

        ) A(
            FieldName,
            Label,
            Type,
            Method,
            Variant,
            HideWhenField,
            HideWhenEquals,
            Icon,
            CssClass,
            Width,
            DateFormat
        );

    -- STEP 8: Result 5 - Grid filters
    SELECT
        F.Field,
        F.Label,
        F.InputType,
        F.Format,
        F.DropdownFunction,
        F.IsRequired,
        F.DefaultValue
    FROM
    (
        VALUES
        (1, 0, 'clientId', 'Client', 'hidden',
            CAST(NULL AS VARCHAR(20)), CAST(NULL AS VARCHAR(100)),
            CAST(1 AS BIT), CONVERT(NVARCHAR(300), @ClientId)),

        (2, 0, 'referenceId', 'Reference ID', 'number',
            NULL, NULL, CAST(0 AS BIT), CONVERT(NVARCHAR(300), @ReferenceId)),

        (3, 0, 'fromDate', 'From Processed Date', 'date',
            'yyyy-MM-dd', NULL, CAST(1 AS BIT), CONVERT(NVARCHAR(300), @FromDate, 23)),

        (4, 0, 'toDate', 'To Processed Date', 'date',
            'yyyy-MM-dd', NULL, CAST(1 AS BIT), CONVERT(NVARCHAR(300), @ToDate, 23)),

        -- Common Production filters
        (5, -1, 'process', 'Process', 'dropdown',
            NULL, 'getProductionProcesses', CAST(0 AS BIT), CONVERT(NVARCHAR(300), @Process)),

        (6, -1, 'subProcess', 'Subprocess', 'dropdown',
            NULL, 'getProductionSubProcesses', CAST(0 AS BIT), CONVERT(NVARCHAR(300), @SubProcess)),

        -- SPLI filters
        (7, 6, 'bdm', 'BDM', 'dropdown',
            NULL, 'getProductionBDM', CAST(0 AS BIT), CONVERT(NVARCHAR(300), @Bdm)),

        (8, 6, 'agencyId', 'Agency', 'dropdown',
            NULL, 'getProductionAgencies', CAST(0 AS BIT), CONVERT(NVARCHAR(300), @AgencyId)),

        -- Shared filters
        (9, 0, 'status', 'Status', 'dropdown',
            NULL, 'getProductionStatuses', CAST(0 AS BIT), CONVERT(NVARCHAR(300), @Status)),

        (10, 0, 'processedBy', 'Processed By', 'dropdown',
            NULL, 'getProductionUsers', CAST(0 AS BIT), CONVERT(NVARCHAR(300), @ProcessedBy)),

        (11, 0, 'qcDate', 'QC Date', 'date',
            'yyyy-MM-dd', NULL, CAST(0 AS BIT), CONVERT(NVARCHAR(300), @QcDate, 23)),

        (12, 0, 'qcProcessedBy', 'QC Processed By', 'dropdown',
            NULL, 'getProductionUsers', CAST(0 AS BIT), CONVERT(NVARCHAR(300), @QcProcessedBy))
    ) F
    (
        SortOrder,
        ClientScope,
        Field,
        Label,
        InputType,
        Format,
        DropdownFunction,
        IsRequired,
        DefaultValue
    )
    WHERE F.ClientScope = 0
       OR (F.ClientScope = -1 AND @ClientId <> 6)
       OR (F.ClientScope = 6 AND @ClientId = 6)
    ORDER BY F.SortOrder;
END;