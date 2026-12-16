/*
===============================================================================
Procedure Name : [Conn].[SP_GetCAPALogGrid_Dig]

Description    : Retrieves CAPA Log records for the Global Grid.
                 Supports pagination (maximum 500 records), searching,
                 dynamic sorting, month/year filtering, CAPA ID filtering,
                 Reference ID filtering, status filtering, and role-based
                 data authorization.

Table Used     :
                 [Conn].[TBL_CAPA_LOG]
                 [Conn].[TBL_USERS_MASTERS]

Parameters     :
                 @LoggedInUserId, @RoleId, @Month, @Year,
                 @Page, @PageSize, @Search, @SortBy,
                 @SortDirection, @CAPAID, @ReferenceID, @Status

Result Sets    :
                 1. Paginated CAPA Log records.
                 2. Total record count.
                 3. Grid column configuration.
                 4. Grid action configuration.
                 5. Grid filter configuration.

-- Test execution
EXEC [Conn].[SP_GetCAPALogGrid_Dig]
    @LoggedInUserId = 1,
    @RoleId = '500',
    @Month = 12,
    @Year = 2026,
    @Page = 1,
    @PageSize = 500,
    @Search = NULL,
    @SortBy = 'CAPAID',
    @SortDirection = 'DESC',
    @CAPAID = NULL,
    @ReferenceID = NULL,
    @Status = NULL;
GO

Created By     : Karthikeyan
Created Date   : 2026-12-16
===============================================================================
*/

    CREATE PROCEDURE [Conn].[SP_GetCAPALogGrid_Dig]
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
                            WHEN @PageSize > 200 THEN 200
                            ELSE @PageSize
                        END;

        -- Search / status validation
        SET @Search = NULLIF(LTRIM(RTRIM(@Search)), '');
        SET @Status = NULLIF(LTRIM(RTRIM(@Status)), '');

        SET @SortDirection = CASE
                                WHEN UPPER(@SortDirection) = 'ASC' THEN 'ASC'
                                ELSE 'DESC'
                             END;


        -- Month / Year validation (fall back to current month/year)
        IF @Month IS NULL OR @Month NOT BETWEEN 1 AND 12
            SET @Month = MONTH(GETDATE());

        IF @Year IS NULL OR @Year NOT BETWEEN 1900 AND 9999
            SET @Year = YEAR(GETDATE());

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

        DECLARE @OrderBy NVARCHAR(200) =
            QUOTENAME(@SortBy) + N' ' + @SortDirection
            + CASE WHEN @SortBy = 'CAPAID' THEN N'' ELSE N', CAPAID DESC' END;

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
        -- Store filtered records once
        SELECT *
        INTO #FilteredCAPA
        FROM FilteredCAPA
        OPTION (MAXRECURSION 100);

        -- Paginated records
        SELECT *
        FROM #FilteredCAPA
         ORDER BY ' + @OrderBy + N'
        OFFSET (@Page - 1) * @PageSize ROWS
        FETCH NEXT @PageSize ROWS ONLY;

        -- Total count from temporary table
        SELECT COUNT(1) AS TotalCount
        FROM #FilteredCAPA;
        ';

        EXEC sp_executesql
            @SQL,
            N'@LoggedInUserId INT,
              @RoleId VARCHAR(10),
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
            ('referenceId', 'Reference ID', 'text', 1, 'ReferenceID'),
            ('issueType', 'Issue Type', 'text', 1, 'IssueType'),
            ('issueDate', 'Issue Date', 'date', 1, 'IssueDate'),

            ('clientName', 'Client Name', 'text', 1, 'ClientName'),
            ('processName', 'Process', 'text', 1, 'ProcessName'),
            ('subProcessName', 'Sub Process', 'text', 1, 'SubProcessName'),
            ('activityName', 'Activity', 'text', 1, 'ActivityName'),
            ('taskType', 'Task Type', 'text', 1, 'TaskType'), 
            ('NoOfErrors', 'No. Of Errors', 'text', 0, 'NoOfErrors'),             
            ('errorCategory', 'Error Category', 'text', 1, 'ErrorCategory'),
            ('errorSubCategory', 'Error Sub Category', 'text', 1, 'ErrorSubCategory'),        
            ('criticality', 'Criticality', 'text', 1, 'Criticality'),
             ('status', 'Status', 'text', 1, 'Status'),
          --  ('frequencyOfIssue', 'Frequency', 'text', 1, 'FrequencyOfIssue'),        
            ('processorName', 'Processed By', 'text', 1, 'ProcessorName'),
            ('reportedBy', 'Reported By', 'text', 1, 'ReportedBy'),
         --   ('issueCorrectedDate', 'Corrected Date', 'date', 1, 'IssueCorrectedDate'),
          --  ('employeesAffected', 'Employees Affected', 'number', 1, 'EmployeesAffected'),
       
            ('createdByName', 'Created By', 'text', 1, 'CreatedByName'),
            ('createdDate', 'Created Date', 'date', 1, 'CreatedDate')--,
          --  ('modifiedByName', 'Modified By', 'text', 1, 'ModifiedByName'),
           -- ('modifiedDate', 'Modified Date', 'date', 1, 'ModifiedDate')
        ) C(Field, Header, Type, Sortable, SortKey);    

        -- Grid actions      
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

                -- View in separate column
                ('actions', 'Actions', 'link', 'viewCAPA',
                    NULL,  Null, Null, 'pi pi-eye',
                    'text-center', '80px', NULL),

                -- Edit and Delete in same column
                ('actions', 'Actions', 'button', 'editCAPA',
                    NULL, 'AllowedRole', '500', 'pi pi-pencil',
                    'text-center', '120px', NULL),

                ('actions', 'Actions', 'button', 'deleteCAPA',
                    'danger','AllowedRole', '500', 'pi pi-trash',
                    'text-center', '120px', NULL),

                -- Created Date formatting
                ('createdDate', 'Date Format', 'format', 'createdDate',
                    NULL, NULL, NULL, NULL,
                    'text-nowrap', '150px', 'MM-dd-yyyy hh:mm a'),

                -- Error Category yellow badge
                ('errorCategory', 'Style', 'badge', 'errorCategory',
                    'warning', NULL, NULL, NULL,
                    'background-color: #fef9c3 !important; color: #854d0e !important; padding: 4px 8px !important; border-radius: 6px !important;',
                    Null, NULL)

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

        -- Grid filters (4th result set)
          -- Grid filters
        SELECT Field, Label, InputType, Format, DropdownFunction, IsRequired, DefaultValue
        FROM (VALUES
            ('loggedInUserId', 'Logged In User', 'hidden', CAST(NULL AS NVARCHAR(20)), CAST(NULL AS NVARCHAR(100)), 1,
                CAST(@LoggedInUserId AS NVARCHAR(50))),
            ('month', 'Month', 'date', 'MM', NULL, 1,
                RIGHT('0' + CAST(MONTH(GETDATE()) AS NVARCHAR(2)), 2)),
            ('year', 'Year', 'date', 'YYYY', NULL, 1,
                CAST(YEAR(GETDATE()) AS NVARCHAR(4))),
            ('capaId', 'CAPA ID', 'number', NULL, NULL, 0, NULL),
            ('referenceId', 'Reference ID', 'number', NULL, NULL, 0, NULL),
            ('status', 'Status', 'dropdown', NULL, 'getCAPAStatusList', 0, NULL)
        ) F(Field, Label, InputType, Format, DropdownFunction, IsRequired, DefaultValue);

    END;