
CREATE   PROCEDURE [Conn].[SP_GetCAPALogGrid_Dig]
(
    @LoggedInUserId INT,
    @RoleId VARCHAR(10),
    @Month INT,
    @Year INT,
    @Page INT = 1,
    @PageSize INT = 10,
    @Search NVARCHAR(250) = NULL,
    @SortBy NVARCHAR(50) = 'CAPAID',
    @SortDirection NVARCHAR(4) = 'DESC',
    @CAPAID BIGINT = NULL,
    @ReferenceID BIGINT = NULL,
    @Status VARCHAR(30) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    -- Pagination validation
    SET @Page = CASE WHEN @Page < 1 THEN 1 ELSE @Page END;

    SET @PageSize = CASE
                        WHEN @PageSize < 1 THEN 10
                        WHEN @PageSize > 100 THEN 100
                        ELSE @PageSize
                    END;

    -- Search validation
    SET @Search = NULLIF(LTRIM(RTRIM(@Search)), '');
    SET @Status = NULLIF(LTRIM(RTRIM(@Status)), '');

    SET @SortDirection = CASE
                            WHEN UPPER(@SortDirection) = 'ASC' THEN 'ASC'
                            ELSE 'DESC'
                         END;

    -- Date range
    DECLARE @FromDate DATE = DATEFROMPARTS(@Year, @Month, 1);
    DECLARE @ToDate DATE = DATEADD(MONTH, 1, @FromDate);

    DECLARE @TLReportingManagerId INT = NULL;




    -- Get TL Reporting Manager
    IF @RoleId = '504'
    BEGIN
        SELECT @TLReportingManagerId = Reporting_manager
        FROM [Conn].[TBL_USERS_MASTERS]
        WHERE User_ID = @LoggedInUserId
          AND Active = 1;
    END;

    -- Validate sorting columns
    IF @SortBy NOT IN
    (
        'CAPAID', 'ReferenceID', 'IssueType',
        'ErrorCategory', 'ErrorSubCategory', 'NoOfErrors',
        'ClientName', 'ProcessName', 'SubProcessName',
        'ActivityName', 'TaskType', 'IssueDate',
        'Criticality', 'FrequencyOfIssue', 'ReportedBy',
        'ProcessorName', 'IssueCorrectedDate',
        'EmployeesAffected', 'Status',
        'CreatedByName', 'CreatedDate',
        'ModifiedByName', 'ModifiedDate'
    )
        SET @SortBy = 'CAPAID';

    DECLARE @SQL NVARCHAR(MAX);
       

    SET @SQL = N'
    ;WITH ManagerReportees AS
    (
        SELECT User_ID
        FROM [Conn].[TBL_USERS_MASTERS]
        WHERE Reporting_manager = @LoggedInUserId
          AND Active = 1

        UNION ALL

        SELECT U.User_ID
        FROM [Conn].[TBL_USERS_MASTERS] U
        INNER JOIN ManagerReportees R
            ON U.Reporting_manager = R.User_ID
        WHERE U.Active = 1
    ),
    FilteredCAPA AS
    (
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
            C.[Status],
            C.CreatedBy,
            C.CreatedByName,
            C.CreatedDate,
            C.ModifiedBy,
            C.ModifiedByName,
            C.ModifiedDate
        FROM [Conn].[TBL_CAPA_LOG] C
        WHERE C.Active = 1
          AND C.CreatedDate >= @FromDate
          AND C.CreatedDate < @ToDate

          AND (@CAPAID IS NULL OR C.CAPAID = @CAPAID)

          AND (@ReferenceID IS NULL OR C.ReferenceID = @ReferenceID)

          AND (@Status IS NULL OR C.[Status] = @Status)

          AND
          (
              @Search IS NULL
              OR C.IssueType LIKE ''%'' + @Search + ''%''
              OR C.ErrorCategory LIKE ''%'' + @Search + ''%''
              OR C.ErrorSubCategory LIKE ''%'' + @Search + ''%''
              OR C.ClientName LIKE ''%'' + @Search + ''%''
              OR C.ProcessName LIKE ''%'' + @Search + ''%''
              OR C.SubProcessName LIKE ''%'' + @Search + ''%''
              OR C.ActivityName LIKE ''%'' + @Search + ''%''
              OR C.TaskType LIKE ''%'' + @Search + ''%''
              OR C.IssueDescription LIKE ''%'' + @Search + ''%''
              OR C.RootCause LIKE ''%'' + @Search + ''%''
              OR C.CorrectiveAction LIKE ''%'' + @Search + ''%''
              OR C.PreventiveAction LIKE ''%'' + @Search + ''%''
              OR C.Comments LIKE ''%'' + @Search + ''%''
              OR C.Criticality LIKE ''%'' + @Search + ''%''
              OR C.FrequencyOfIssue LIKE ''%'' + @Search + ''%''
              OR C.ReportedBy LIKE ''%'' + @Search + ''%''
              OR C.ProcessorName LIKE ''%'' + @Search + ''%''
              OR C.CreatedByName LIKE ''%'' + @Search + ''%''
              OR C.ModifiedByName LIKE ''%'' + @Search + ''%''
          )

          -- Role-based authorization
          AND
          (
              @RoleId = ''500''

              OR
              (
                  @RoleId = ''505''
                  AND
                  (
                      C.CreatedBy = @LoggedInUserId
                      OR C.ProcessorId IN
                      (
                          SELECT User_ID FROM ManagerReportees
                      )
                  )
              )

              OR
              (
                  @RoleId = ''504''
                  AND
                  (
                      C.ProcessorId = @LoggedInUserId
                      OR C.CreatedBy = @TLReportingManagerId
                      OR C.ProcessorId IN
                      (
                          SELECT User_ID
                          FROM [Conn].[TBL_USERS_MASTERS]
                          WHERE Reporting_manager = @LoggedInUserId
                            AND Active = 1
                      )
                  )
              )

              OR
              (
                  @RoleId NOT IN (''500'', ''505'', ''504'')
                  AND C.ProcessorId = @LoggedInUserId
              )
          )
    )
    SELECT *
    FROM FilteredCAPA
    ORDER BY ' + QUOTENAME(@SortBy) + N' ' + @SortDirection + N'
    OFFSET (@Page - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY
    OPTION (MAXRECURSION 100);

    -- Total count
    ;WITH ManagerReportees AS
    (
        SELECT User_ID
        FROM [Conn].[TBL_USERS_MASTERS]
        WHERE Reporting_manager = @LoggedInUserId
          AND Active = 1

        UNION ALL

        SELECT U.User_ID
        FROM [Conn].[TBL_USERS_MASTERS] U
        INNER JOIN ManagerReportees R
            ON U.Reporting_manager = R.User_ID
        WHERE U.Active = 1
    )
    SELECT COUNT(1) AS TotalCount
    FROM [Conn].[TBL_CAPA_LOG] C
    WHERE C.Active = 1
      AND C.CreatedDate >= @FromDate
      AND C.CreatedDate < @ToDate
      AND (@CAPAID IS NULL OR C.CAPAID = @CAPAID)
      AND (@ReferenceID IS NULL OR C.ReferenceID = @ReferenceID)
      AND (@Status IS NULL OR C.[Status] = @Status)

      AND
      (
          @Search IS NULL
          OR C.IssueType LIKE ''%'' + @Search + ''%''
          OR C.ErrorCategory LIKE ''%'' + @Search + ''%''
          OR C.ErrorSubCategory LIKE ''%'' + @Search + ''%''
          OR C.ClientName LIKE ''%'' + @Search + ''%''
          OR C.ProcessName LIKE ''%'' + @Search + ''%''
          OR C.SubProcessName LIKE ''%'' + @Search + ''%''
          OR C.ActivityName LIKE ''%'' + @Search + ''%''
          OR C.TaskType LIKE ''%'' + @Search + ''%''
          OR C.IssueDescription LIKE ''%'' + @Search + ''%''
          OR C.RootCause LIKE ''%'' + @Search + ''%''
          OR C.CorrectiveAction LIKE ''%'' + @Search + ''%''
          OR C.PreventiveAction LIKE ''%'' + @Search + ''%''
          OR C.Comments LIKE ''%'' + @Search + ''%''
          OR C.Criticality LIKE ''%'' + @Search + ''%''
          OR C.FrequencyOfIssue LIKE ''%'' + @Search + ''%''
          OR C.ReportedBy LIKE ''%'' + @Search + ''%''
          OR C.ProcessorName LIKE ''%'' + @Search + ''%''
          OR C.CreatedByName LIKE ''%'' + @Search + ''%''
          OR C.ModifiedByName LIKE ''%'' + @Search + ''%''
      )

      AND
      (
          @RoleId = ''500''

          OR
          (
              @RoleId = ''505''
              AND
              (
                  C.CreatedBy = @LoggedInUserId
                  OR C.ProcessorId IN
                  (
                      SELECT User_ID FROM ManagerReportees
                  )
              )
          )

          OR
          (
              @RoleId = ''504''
              AND
              (
                  C.ProcessorId = @LoggedInUserId
                  OR C.CreatedBy = @TLReportingManagerId
                  OR C.ProcessorId IN
                  (
                      SELECT User_ID
                      FROM [Conn].[TBL_USERS_MASTERS]
                      WHERE Reporting_manager = @LoggedInUserId
                        AND Active = 1
                  )
              )
          )

          OR
          (
              @RoleId NOT IN (''500'', ''505'', ''504'')
              AND C.ProcessorId = @LoggedInUserId
          )
      )
    OPTION (MAXRECURSION 100);
    ';

    EXEC sp_executesql
        @SQL,
        N'@LoggedInUserId INT,
          @RoleId VARCHAR(10),
          @Month INT,
          @Year INT,
          @FromDate DATE,
          @ToDate DATE,
          @CAPAID BIGINT,
          @ReferenceID BIGINT,
          @Search NVARCHAR(250),
          @Status VARCHAR(30),
          @Page INT,
          @PageSize INT,
          @TLReportingManagerId INT',
        @LoggedInUserId,
        @RoleId,
        @Month,
        @Year,
        @FromDate,
        @ToDate,
        @CAPAID,
        @ReferenceID,
        @Search,
        @Status,
        @Page,
        @PageSize,
        @TLReportingManagerId;

    -- Grid columns
    SELECT Field, Header, Type, Sortable, SortKey
    FROM (VALUES
        ('capaId', 'CAPA ID', 'number', 1, 'CAPAID'),
        ('referenceId', 'Reference ID', 'number', 1, 'ReferenceID'),
        ('issueType', 'Issue Type', 'text', 1, 'IssueType'),
        ('errorCategory', 'Error Category', 'text', 1, 'ErrorCategory'),
        ('errorSubCategory', 'Error Sub Category', 'text', 1, 'ErrorSubCategory'),
        ('clientName', 'Client Name', 'text', 1, 'ClientName'),
        ('processName', 'Process Name', 'text', 1, 'ProcessName'),
        ('subProcessName', 'Sub Process', 'text', 1, 'SubProcessName'),
        ('activityName', 'Activity', 'text', 1, 'ActivityName'),
        ('taskType', 'Task Type', 'text', 1, 'TaskType'),
        ('issueDate', 'Issue Date', 'date', 1, 'IssueDate'),
        ('criticality', 'Criticality', 'text', 1, 'Criticality'),
        ('frequencyOfIssue', 'Frequency', 'text', 1, 'FrequencyOfIssue'),
        ('reportedBy', 'Reported By', 'text', 1, 'ReportedBy'),
        ('processorName', 'Processor', 'text', 1, 'ProcessorName'),
        ('issueCorrectedDate', 'Corrected Date', 'date', 1, 'IssueCorrectedDate'),
        ('employeesAffected', 'Employees Affected', 'number', 1, 'EmployeesAffected'),
        ('status', 'Status', 'text', 1, 'Status'),
        ('createdByName', 'Created By', 'text', 1, 'CreatedByName'),
        ('createdDate', 'Created Date', 'date', 1, 'CreatedDate'),
        ('modifiedByName', 'Modified By', 'text', 1, 'ModifiedByName'),
        ('modifiedDate', 'Modified Date', 'date', 1, 'ModifiedDate')
    ) C(Field, Header, Type, Sortable, SortKey);

    -- Grid actions
    SELECT *
    FROM (VALUES
        ('View', 'link', 'viewCAPA', NULL, NULL, NULL),
        ('Edit', 'button', 'editCAPA', NULL, NULL, NULL)
    ) A(Label, Type, Method, Variant, HideWhenField, HideWhenEquals);

END;